//
//  SystemReflectionInstaller.swift
//  ReflectiveKit
//
//  Created by Altan Koray Benli on 26.11.2026.
//

#if os(iOS)
import ObjectiveC
import UIKit

enum SystemReflectionKind: Hashable, Sendable {
    case tabBar
    case barItem
}

struct SystemReflectionClaimHooks {
    let isValid: @MainActor () -> Bool
    let lost: @MainActor () -> Void
}

final class SystemReflectionInstaller: UIView {

    private static let yieldDuration: TimeInterval = 0.12
    private static let settleDelay: TimeInterval = 0.15
    private static let returnDuration: TimeInterval = 0.3

    let kind: SystemReflectionKind

    private weak var owner: NSObject?
    private var claims = SystemReflectionClaims()
    private var hooks: [ObjectIdentifier: SystemReflectionClaimHooks] = [:]
    private var slots = SystemReflectionSlots<SystemReflectionOverlay>()
    private var displayLink: CADisplayLink?
    private var pacer = SystemReflectionPacer()
    private var rate: SystemReflectionPacer.Rate?
    private var revalidation = SystemReflectionRevalidation()
    private var attachBackoff = SystemReflectionBackoff(initial: .milliseconds(500), limit: .seconds(8))
    private var restore: Task<Void, Never>?
    private var attachment: Task<Void, Never>?
    private var isTouched = false
    private var isTransitioning = false
    private var isShownLit = true
    private lazy var touches = SystemReflectionTouchRecognizer { [weak self] isTouched in
        self?.touch(isTouched)
    }

    private init(kind: SystemReflectionKind, owner: NSObject) {
        self.kind = kind
        self.owner = owner
        super.init(frame: .zero)
        isUserInteractionEnabled = false
        accessibilityElementsHidden = true
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(reduceTransparencyDidChange),
            name: UIAccessibility.reduceTransparencyStatusDidChangeNotification,
            object: nil
        )
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Registry

    static func existing(_ kind: SystemReflectionKind, on owner: NSObject) -> SystemReflectionInstaller? {
        objc_getAssociatedObject(owner, SystemReflectionKeys.key(for: kind)) as? SystemReflectionInstaller
    }

    static func claim(
        _ reflection: Reflection?,
        for kind: SystemReflectionKind,
        on owner: NSObject,
        by claimant: ObjectIdentifier,
        depth: Int = 0,
        hooks: SystemReflectionClaimHooks? = nil
    ) {
        if let installer = existing(kind, on: owner) {
            installer.claim(reflection, by: claimant, depth: depth, hooks: hooks)
            return
        }
        guard let reflection else { return }
        let installer = SystemReflectionInstaller(kind: kind, owner: owner)
        objc_setAssociatedObject(owner, SystemReflectionKeys.key(for: kind), installer, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        installer.claim(reflection, by: claimant, depth: depth, hooks: hooks)
    }

    func reflection(claimedBy owner: ObjectIdentifier) -> Reflection? {
        claims.reflection(claimedBy: owner)
    }

    private func claim(_ reflection: Reflection?, by claimant: ObjectIdentifier, depth: Int, hooks: SystemReflectionClaimHooks?) {
        claims.claim(reflection, by: claimant, depth: depth)
        self.hooks[claimant] = reflection == nil ? nil : hooks
        guard !claims.isEmpty, owner != nil else {
            uninstall()
            return
        }
        attachBackoff.reset()
        attach()
    }

    private var host: UIView? {
        switch kind {
        case .tabBar: (owner as? UIViewController)?.viewIfLoaded
        case .barItem: (owner as? UIView).flatMap(SystemReflectionLocator.barHost(of:))
        }
    }

    private func locate() -> SystemReflectionLocation? {
        switch kind {
        case .tabBar: (owner as? UIViewController).flatMap { SystemReflectionLocator.locate(.tabBar, in: $0) }
        case .barItem: (owner as? UIView).flatMap(SystemReflectionLocator.platterLocation(of:))
        }
    }

    private func attach() {
        attachment?.cancel()
        guard owner != nil, !claims.isEmpty else { return }
        guard let host else {
            let delay = attachBackoff.next()
            attachment = Task { [weak self] in
                try? await Task.sleep(for: delay)
                guard !Task.isCancelled else { return }
                self?.attach()
            }
            return
        }
        attachBackoff.reset()
        if superview !== host {
            host.addSubview(self)
        } else {
            follow()
        }
    }

    private func uninstall() {
        guard slots.requestUninstall() else { return }
        stopFollowing()
        restore?.cancel()
        attachment?.cancel()
        touches.view?.removeGestureRecognizer(touches)
        slots.removeAll().forEach { $0.removeFromSuperview() }
        removeFromSuperview()
        let lost = hooks.values.map(\.lost)
        hooks.removeAll()
        if let owner {
            objc_setAssociatedObject(owner, SystemReflectionKeys.key(for: kind), nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
        lost.forEach { $0() }
    }

    // MARK: - Following

    override func didMoveToWindow() {
        super.didMoveToWindow()
        stopFollowing()
        guard window != nil, !claims.isEmpty else {
            conceal()
            return
        }
        let link = CADisplayLink(target: SystemReflectionLinkTarget(self), selector: #selector(SystemReflectionLinkTarget.tick))
        displayLink = link
        rate = nil
        apply(pacer.searching())
        link.add(to: .main, forMode: .common)
        follow()
    }

    private func stopFollowing() {
        displayLink?.invalidate()
        displayLink = nil
    }

    @objc private func reduceTransparencyDidChange() {
        displayLink?.isPaused = UIAccessibility.isReduceTransparencyEnabled
        follow()
    }

    func follow() {
        guard slots.beginPlacing() else { return }
        defer {
            if slots.endPlacing(), claims.isEmpty || owner == nil { uninstall() }
        }
        guard owner != nil else {
            uninstall()
            return
        }
        let now = CACurrentMediaTime()
        if revalidation.isDue(now: now) {
            guard dropInvalidClaims() else { return }
        }
        if UIAccessibility.isReduceTransparencyEnabled {
            conceal()
            displayLink?.isPaused = true
            return
        }
        guard window != nil, let host, superview === host, claims.current != nil else {
            conceal()
            apply(pacer.searching())
            return
        }
        guard let location = locate() else {
            if revalidation.force(now: now) {
                guard dropInvalidClaims() else { return }
            }
            conceal()
            apply(pacer.searching())
            return
        }
        guard let reflection = claims.current else { return }
        if location.yieldsToTouches {
            let anchor = location.touchAnchor ?? location.bar
            if touches.view !== anchor {
                touches.forgetTouches()
                touches.view?.removeGestureRecognizer(touches)
                anchor.addGestureRecognizer(touches)
            }
        } else if touches.view != nil {
            touches.forgetTouches()
            touches.view?.removeGestureRecognizer(touches)
        }
        if location.isTransitioning != isTransitioning {
            isTransitioning = location.isTransitioning
            updateLit(duration: isTransitioning ? Self.yieldDuration : Self.returnDuration)
        }
        prepareOverlays(count: location.targets.count, reflection: reflection, in: host, for: location)
        var isChanging = isTransitioning
        for (index, target) in location.targets.enumerated() where slots.mayPlace {
            guard let overlay = slots.overlay(at: index) else { break }
            isChanging = place(overlay, index: index, on: target, reflection: reflection, in: host) || isChanging
        }
        apply(pacer.tracking(isChanging: isChanging, now: CACurrentMediaTime()))
    }

    private func dropInvalidClaims() -> Bool {
        let invalid = hooks.filter { !$0.value.isValid() }
        guard !invalid.isEmpty else { return true }
        for (claimant, _) in invalid {
            claims.claim(nil, by: claimant)
            hooks[claimant] = nil
        }
        if claims.isEmpty {
            uninstall()
        }
        invalid.values.forEach { $0.lost() }
        return !claims.isEmpty
    }

    private func place(
        _ overlay: SystemReflectionOverlay,
        index: Int,
        on target: SystemReflectionTarget,
        reflection: Reflection,
        in host: UIView
    ) -> Bool {
        let shown = target.view.layer.presentation() ?? target.view.layer
        let container = (shown.superlayer?.model()).map(ObjectIdentifier.init)
        let chainOpacity = SystemReflectionLocator.chain(from: target.view, below: host).map(SystemReflectionPlacement.opacity(of:))
        let isReparenting = slots.moveContainer(at: index, to: container)
        guard !SystemReflectionPlacement.holdsPlacement(isReparenting: isReparenting, opacity: chainOpacity) else { return true }
        guard let chainOpacity else {
            overlay.isHidden = true
            return false
        }
        let frame = host.layer.convert(shown.bounds, from: shown)
        let isPlaceable = SystemReflectionPlacement.isPlaceable(frame, in: host.bounds, requiresLowerHalf: target.requiresLowerHalf)
        let opacity = isPlaceable ? chainOpacity * target.visibility : 0
        let edges = SystemReflectionPlacement.edges(
            reflection.edges,
            on: target.surface,
            frame: frame,
            in: host.bounds,
            home: target.home,
            standsUpright: target.standsUpright,
            isRightToLeft: host.effectiveUserInterfaceLayoutDirection == .rightToLeft
        )
        overlay.apply(reflection.edges(edges), on: target.surface)
        let hasFaded = abs(overlay.alpha - opacity) > SystemReflectionPlacement.opacityTolerance
        overlay.isHidden = opacity == 0
        overlay.alpha = opacity
        let placed = SystemReflectionPlacement.frame(frame, on: target.surface)
        let hasMoved = !SystemReflectionPlacement.matches(overlay.frame, placed)
        if hasMoved { overlay.frame = placed }
        return hasMoved || hasFaded
    }

    private func prepareOverlays(count: Int, reflection: Reflection, in host: UIView, for location: SystemReflectionLocation) {
        let fresh = (0..<slots.shortfall(to: count)).map { _ in
            let overlay = SystemReflectionOverlay(reflection: reflection, surface: .capsule)
            overlay.setLit(isShownLit, duration: 0)
            return overlay
        }
        let removed = slots.resize(to: count, adding: fresh)
        removed.forEach { $0.removeFromSuperview() }
        let barChild = SystemReflectionLocator.child(of: host, containing: location.bar)
        let depth = location.barRaisesItself ? SystemReflectionStacking.raisedDepth : 0
        let subviews = host.subviews
        let barIndex = barChild.flatMap { child in subviews.firstIndex { $0 === child } }
        let overlays = slots.overlays
        for overlay in overlays {
            if overlay.layer.zPosition != depth { overlay.layer.zPosition = depth }
            let overlayIndex = overlay.superview === host ? subviews.firstIndex { $0 === overlay } : nil
            switch SystemReflectionStacking.action(overlayIndex: overlayIndex, barIndex: barIndex, barRaisesItself: location.barRaisesItself) {
            case .keep:
                continue
            case .insertAboveBar:
                if let barChild { host.insertSubview(overlay, aboveSubview: barChild) }
            case .addToFront:
                host.addSubview(overlay)
            }
        }
    }

    private func conceal() {
        let overlays = slots.overlays
        overlays.forEach { $0.isHidden = true }
    }

    private func apply(_ next: SystemReflectionPacer.Rate) {
        guard next != rate, let displayLink else { return }
        rate = next
        displayLink.preferredFrameRateRange = CAFrameRateRange(
            minimum: next.minimum,
            maximum: next.maximum,
            preferred: next.preferred
        )
    }

    // MARK: - Touches

    private func touch(_ isTouched: Bool) {
        restore?.cancel()
        if isTouched {
            self.isTouched = true
            updateLit(duration: Self.yieldDuration)
            return
        }
        restore = Task { [weak self] in
            try? await Task.sleep(for: .seconds(Self.settleDelay))
            guard !Task.isCancelled, let self else { return }
            self.isTouched = false
            self.apply(self.pacer.tracking(isChanging: true, now: CACurrentMediaTime()))
            self.follow()
            self.updateLit(duration: Self.returnDuration)
        }
    }

    private func updateLit(duration: TimeInterval) {
        let isLit = !isTouched && !isTransitioning
        guard isLit != isShownLit else { return }
        isShownLit = isLit
        let overlays = slots.overlays
        overlays.forEach { $0.setLit(isLit, duration: duration) }
    }
}

@MainActor
private enum SystemReflectionKeys {

    static let tabBar = UnsafeRawPointer(UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1))
    static let barItem = UnsafeRawPointer(UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1))

    static func key(for kind: SystemReflectionKind) -> UnsafeRawPointer {
        switch kind {
        case .tabBar: tabBar
        case .barItem: barItem
        }
    }
}

private final class SystemReflectionLinkTarget: NSObject {

    private weak var installer: SystemReflectionInstaller?

    init(_ installer: SystemReflectionInstaller) {
        self.installer = installer
    }

    @MainActor @objc func tick(_ link: CADisplayLink) {
        guard let installer else {
            link.invalidate()
            return
        }
        installer.follow()
    }
}
#endif
