//
//  SystemBarItemReflection.swift
//  ReflectiveKit
//
//  Created by Altan Koray Benli on 26.11.2026.
//

#if os(iOS)
import ObjectiveC
import SwiftUI
import UIKit

// MARK: - SwiftUI

extension View {

    public func reflectiveBarItem(in shape: some InsettableShape = Capsule()) -> some View {
        modifier(ReflectiveBarItemModifier(request: .defaults(edges: nil), shape: shape))
    }

    public func reflectiveBarItem(
        _ reflection: Reflection?,
        in shape: some InsettableShape = Capsule()
    ) -> some View {
        modifier(ReflectiveBarItemModifier(request: .explicit(reflection), shape: shape))
    }
}

private struct ReflectiveBarItemModifier<Surface: InsettableShape>: ViewModifier {

    let request: SystemReflectionRequest
    let shape: Surface

    @Environment(\.reflectionDefaults) private var defaults
    @State private var drawsOnContent = !SystemReflectionLocator.supportsItemPlatters

    func body(content: Content) -> some View {
        let reflection = request.resolved(defaults: defaults)
        content
            .overlay {
                if drawsOnContent, let reflection, reflection.isVisible {
                    ReflectiveEdge(shape, reflection: reflection)
                }
            }
            .background {
                SystemBarItemProbeRepresentable(reflection: reflection) { drawsOnContent = $0 }
                    .frame(width: 0, height: 0)
                    .accessibilityHidden(true)
            }
    }
}

private struct SystemBarItemProbeRepresentable: UIViewRepresentable {

    let reflection: Reflection?
    let drawsOnContent: @MainActor (Bool) -> Void

    func makeUIView(context: Context) -> SystemBarItemProbe {
        let probe = SystemBarItemProbe()
        let claimant = SystemBarItemClaimant()
        claimant.start = { [weak probe] in probe }
        probe.onWindowChange = { [weak claimant] in claimant?.refresh() }
        probe.claimant = claimant
        return probe
    }

    func updateUIView(_ probe: SystemBarItemProbe, context: Context) {
        probe.claimant?.drawsOnContent = drawsOnContent
        probe.claimant?.reflection = reflection
    }

    static func dismantleUIView(_ probe: SystemBarItemProbe, coordinator: ()) {
        probe.claimant?.reflection = nil
    }
}

// MARK: - UIKit

extension UIBarButtonItem {

    @available(iOSApplicationExtension, unavailable)
    public var reflection: Reflection? {
        get { SystemBarItemClaimant.existing(on: self)?.reflection }
        set {
            guard let claimant = SystemBarItemClaimant.existing(on: self) ?? newValue.map({ _ in SystemBarItemClaimant.attach(to: self) }) else {
                return
            }
            claimant.reflection = newValue
        }
    }
}

final class SystemBarItemProbe: UIView {

    var claimant: SystemBarItemClaimant?
    var onWindowChange: @MainActor () -> Void = {}
    var isOrphaned: @MainActor () -> Bool = { false }
    weak var fallback: ReflectionView?

    override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = false
        accessibilityElementsHidden = true
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        guard !removeIfOrphaned() else { return }
        onWindowChange()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        removeIfOrphaned()
    }

    @discardableResult
    private func removeIfOrphaned() -> Bool {
        guard superview != nil, isOrphaned() else { return false }
        fallback?.removeFromSuperview()
        removeFromSuperview()
        return true
    }
}

// MARK: - Claimant

@MainActor
final class SystemBarItemClaimant {

    private static let retryDelay: Duration = .milliseconds(250)
    private static let retryLimit = 8
    private static let key = UnsafeRawPointer(UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1))

    var reflection: Reflection? {
        didSet {
            guard reflection != oldValue else { return }
            refresh()
        }
    }
    var start: @MainActor () -> UIView? = { nil }
    var windows: @MainActor () -> [UIWindow] = { [] }
    var sharesBackground: @MainActor () -> Bool = { true }
    var drawsOnContent: @MainActor (Bool) -> Void = { _ in }

    private weak var platter: UIView?
    private weak var item: UIBarButtonItem?
    private var probe: SystemBarItemProbe?
    private var contentReflection: ReflectionView?
    private var pending: Task<Void, Never>?
    private var attempts = 0
    private var scanBackoff = SystemReflectionBackoff(initial: .milliseconds(250), limit: .seconds(1))
    private var isDrawingOnContent: Bool?

    static func existing(on item: UIBarButtonItem) -> SystemBarItemClaimant? {
        objc_getAssociatedObject(item, key) as? SystemBarItemClaimant
    }

    @available(iOSApplicationExtension, unavailable)
    static func attach(to item: UIBarButtonItem) -> SystemBarItemClaimant {
        let claimant = SystemBarItemClaimant()
        claimant.item = item
        claimant.windows = {
            UIApplication.shared.connectedScenes
                .compactMap { $0 as? UIWindowScene }
                .flatMap(\.windows)
        }
        claimant.sharesBackground = { [weak item] in
            guard let item else { return false }
            if #available(iOS 26, *) { return !item.hidesSharedBackground }
            return true
        }
        objc_setAssociatedObject(item, key, claimant, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        return claimant
    }

    func refresh() {
        pending?.cancel()
        attempts = 0
        scanBackoff.reset()
        resolve()
    }

    private func resolve() {
        prepareItemProbe()
        guard let reflection else {
            release()
            showOnContent(false)
            return
        }
        guard SystemReflectionLocator.supportsItemPlatters else {
            release()
            showOnContent(true)
            return
        }
        guard let start = currentStart(), start.window != nil else {
            release()
            scheduleScanIfNeeded()
            return
        }
        guard sharesBackground(),
              let found = SystemReflectionLocator.itemPlatter(above: start),
              SystemReflectionLocator.sharesGlass(found, with: start)
        else {
            release()
            showOnContent(true)
            if isSystemItem { scheduleScanIfNeeded() } else { scheduleRetry() }
            return
        }
        guard isItemOnTop(of: found) else {
            release()
            showOnContent(false)
            scheduleScanIfNeeded()
            return
        }
        if let platter, platter !== found { release() }
        platter = found
        showOnContent(false)
        SystemReflectionInstaller.claim(
            reflection,
            for: .barItem,
            on: found,
            by: ObjectIdentifier(self),
            hooks: SystemReflectionClaimHooks(
                isValid: { [weak self, weak found] in
                    guard let self, let found else { return false }
                    return self.isAttached(to: found)
                },
                lost: { [weak self] in self?.platterLost() }
            )
        )
    }

    private func isAttached(to platter: UIView) -> Bool {
        guard reflection != nil, self.platter === platter, platter.window != nil else { return false }
        guard isItemOnTop(of: platter) else { return false }
        if let item, item.customView == nil {
            guard let frame = item.frame(in: platter) else { return false }
            return platter.bounds.contains(CGPoint(x: frame.midX, y: frame.midY))
        }
        guard let start = currentStart(), start.window != nil else { return false }
        return start.isDescendant(of: platter)
    }

    private func isItemOnTop(of platter: UIView) -> Bool {
        guard let item, let bar = SystemReflectionLocator.bar(of: platter) as? UINavigationBar else { return true }
        guard let top = bar.topItem else { return false }
        return Self.shownItems(of: top).contains { $0 === item }
    }

    private static func shownItems(of navigationItem: UINavigationItem) -> [UIBarButtonItem] {
        var groups = navigationItem.leadingItemGroups + navigationItem.centerItemGroups + navigationItem.trailingItemGroups
        if let pinned = navigationItem.pinnedTrailingGroup {
            groups.append(pinned)
        }
        let grouped = groups.flatMap { group in group.barButtonItems + (group.representativeItem.map { [$0] } ?? []) }
        return (navigationItem.leftBarButtonItems ?? []) + (navigationItem.rightBarButtonItems ?? []) + grouped
    }

    private func platterLost() {
        platter = nil
        pending?.cancel()
        pending = Task { [weak self] in
            await Task.yield()
            guard !Task.isCancelled else { return }
            self?.refresh()
        }
    }

    private func release() {
        guard let platter else { return }
        self.platter = nil
        SystemReflectionInstaller.claim(nil, for: .barItem, on: platter, by: ObjectIdentifier(self))
    }

    private func scheduleRetry() {
        guard attempts < Self.retryLimit else { return }
        attempts += 1
        pending?.cancel()
        pending = Task { [weak self] in
            try? await Task.sleep(for: Self.retryDelay)
            guard !Task.isCancelled else { return }
            self?.resolve()
        }
    }

    private var isSystemItem: Bool {
        item.map { $0.customView == nil } ?? false
    }

    private func scheduleScanIfNeeded() {
        guard isSystemItem, reflection != nil, SystemReflectionLocator.supportsItemPlatters else { return }
        let delay = scanBackoff.next()
        pending?.cancel()
        pending = Task { [weak self] in
            try? await Task.sleep(for: delay)
            guard !Task.isCancelled else { return }
            self?.resolve()
        }
    }

    // MARK: - Item sources

    private func currentStart() -> UIView? {
        guard let item else { return start() }
        if item.customView != nil { return probe }
        return Self.view(showing: item, in: windows())
    }

    private func prepareItemProbe() {
        guard let item else { return }
        guard let customView = item.customView, reflection != nil else {
            removeItemProbe()
            return
        }
        let container = customView.reflectionContainer
        guard probe?.superview !== container else { return }
        removeItemProbe()
        let probe = SystemBarItemProbe()
        probe.isHidden = true
        probe.onWindowChange = { [weak self] in self?.refresh() }
        probe.isOrphaned = { [weak item] in item == nil }
        container.addSubview(probe)
        self.probe = probe
    }

    private func removeItemProbe() {
        probe?.removeFromSuperview()
        probe = nil
    }

    private static func view(showing item: UIBarButtonItem, in windows: [UIWindow]) -> UIView? {
        for window in windows where !window.isHidden {
            guard let frame = item.frame(in: window), !frame.isEmpty, window.bounds.intersects(frame) else { continue }
            if let hit = window.hitTest(CGPoint(x: frame.midX, y: frame.midY), with: nil), hit !== window {
                return hit
            }
        }
        return nil
    }

    // MARK: - Content fallback

    private func showOnContent(_ isShown: Bool) {
        let shows = isShown && reflection?.isVisible == true
        if let item, let customView = item.customView {
            if shows, let reflection {
                let container = customView.reflectionContainer
                let view = contentReflection ?? ReflectionView(reflection: reflection)
                view.reflection = reflection
                view.cornerSourceView = customView
                if view.superview !== container {
                    view.frame = container.bounds
                    view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
                    view.isOrphaned = { [weak item] in item == nil }
                    container.addSubview(view)
                }
                contentReflection = view
                probe?.fallback = view
            } else {
                contentReflection?.removeFromSuperview()
                contentReflection = nil
            }
        }
        guard isDrawingOnContent != shows else { return }
        isDrawingOnContent = shows
        let notify = drawsOnContent
        Task { @MainActor in notify(shows) }
    }
}
#endif
