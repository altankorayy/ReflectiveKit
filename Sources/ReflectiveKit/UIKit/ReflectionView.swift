//
//  ReflectionView.swift
//  ReflectiveKit
//
//  Created by Altan Koray Benli on 26.11.2026.
//

#if os(iOS)
import SwiftUI
import UIKit

public final class ReflectionView: UIView {

    public var reflection: Reflection {
        didSet {
            guard reflection != oldValue else { return }
            render()
        }
    }

    public var shape: ReflectionShape {
        didSet {
            guard !shape.rendersSame(as: oldValue) else { return }
            render()
        }
    }

    public weak var cornerSourceView: UIView? {
        didSet {
            guard cornerSourceView !== oldValue else { return }
            observeCorners()
            setNeedsLayout()
        }
    }

    static let scrollHostZPosition: CGFloat = 10_000

    var isOrphaned: @MainActor () -> Bool = { false }
    var isManaged = false

    private let content: UIView & UIContentView
    private(set) var renderedAutomatic: ReflectionCornerShape?
    private var cornerObservations: [NSKeyValueObservation] = []
    private weak var observedLayer: CALayer?
    private var scrollHostObservation: NSKeyValueObservation?

    public init(reflection: Reflection = .rim, shape: ReflectionShape = .automatic) {
        self.reflection = reflection
        self.shape = shape
        content = Self.configuration(shape: AnyReflectionShape(Capsule()), reflection: reflection).makeContentView()
        super.init(frame: .zero)
        setUp()
    }

    public required init?(coder: NSCoder) {
        reflection = .rim
        shape = .automatic
        content = Self.configuration(shape: AnyReflectionShape(Capsule()), reflection: .rim).makeContentView()
        super.init(coder: coder)
        setUp()
    }

    public override func layoutSubviews() {
        super.layoutSubviews()
        guard !removeIfOrphaned() else { return }
        observeCorners()
        guard shape.isAutomatic, automaticShape != renderedAutomatic else { return }
        render()
    }

    public override func didMoveToSuperview() {
        super.didMoveToSuperview()
        followScrollHost()
        observeCorners()
        setNeedsLayout()
    }

    public override func didMoveToWindow() {
        super.didMoveToWindow()
        removeIfOrphaned()
    }

    public override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        nil
    }

    public override func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        false
    }

    @discardableResult
    private func removeIfOrphaned() -> Bool {
        guard superview != nil, isOrphaned() else { return false }
        removeFromSuperview()
        return true
    }

    // MARK: - Rendering

    private func setUp() {
        isUserInteractionEnabled = false
        isAccessibilityElement = false
        accessibilityElementsHidden = true
        clipsToBounds = false
        backgroundColor = nil
        isOpaque = false
        content.isUserInteractionEnabled = false
        content.frame = bounds
        content.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        addSubview(content)
        registerForTraitChanges([UITraitLayoutDirection.self]) { (view: ReflectionView, _: UITraitCollection) in
            view.setNeedsLayout()
        }
        render()
    }

    private func render() {
        let automatic = automaticShape
        renderedAutomatic = shape.isAutomatic ? automatic : nil
        content.configuration = Self.configuration(shape: shape.resolved(automatic: automatic), reflection: reflection)
    }

    private var automaticShape: ReflectionCornerShape {
        let corners = cornerHost.map(ReflectionCorners.init(of:)) ?? .square
        let direction: LayoutDirection = traitCollection.layoutDirection == .rightToLeft ? .rightToLeft : .leftToRight
        return ReflectionCornerShape(corners: corners, size: bounds.size, layoutDirection: direction)
    }

    private static func configuration(shape: AnyReflectionShape, reflection: Reflection) -> UIHostingConfiguration<ReflectionHostedEdge, EmptyView> {
        UIHostingConfiguration {
            ReflectionHostedEdge(shape: shape, reflection: reflection)
        }
        .margins(.all, 0)
    }

    // MARK: - Corner source

    private var cornerHost: UIView? {
        if let cornerSourceView { return cornerSourceView }
        if let effect = superview?.superview as? UIVisualEffectView, effect.contentView === superview {
            return effect
        }
        return superview
    }

    private func observeCorners() {
        let layer = cornerHost?.layer
        guard layer !== observedLayer else { return }
        observedLayer = layer
        guard let layer else {
            cornerObservations = []
            return
        }
        cornerObservations = [
            layer.observe(\.cornerRadius) { @Sendable [weak self] _, _ in self?.cornersDidChange() },
            layer.observe(\.maskedCorners) { @Sendable [weak self] _, _ in self?.cornersDidChange() },
            layer.observe(\.cornerCurve) { @Sendable [weak self] _, _ in self?.cornersDidChange() }
        ]
    }

    private nonisolated func cornersDidChange() {
        Task { @MainActor [weak self] in
            self?.setNeedsLayout()
        }
    }

    // MARK: - Scroll hosts

    var isFollowingScrollHost: Bool {
        scrollHostObservation != nil
    }

    private func followScrollHost() {
        guard isManaged, let host = superview as? UIScrollView else {
            stopFollowingScrollHost()
            return
        }
        autoresizingMask = []
        layer.zPosition = Self.scrollHostZPosition
        scrollHostObservation = host.layer.observe(\.bounds) { @Sendable [weak self] _, _ in
            MainActor.assumeIsolated { self?.matchScrollHost() }
        }
        matchScrollHost()
    }

    private func stopFollowingScrollHost() {
        guard scrollHostObservation != nil else { return }
        scrollHostObservation = nil
        layer.zPosition = 0
        autoresizingMask = [.flexibleWidth, .flexibleHeight]
    }

    private func matchScrollHost() {
        guard let host = superview as? UIScrollView, frame != host.bounds else { return }
        frame = host.bounds
    }
}

// MARK: - Hosted content

struct ReflectionHostedEdge: View {

    let shape: AnyReflectionShape
    let reflection: Reflection

    var body: some View {
        ReflectiveEdge(shape, reflection: reflection)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .ignoresSafeArea()
    }
}

// MARK: - Reading a view's corners

extension ReflectionCorners {

    @MainActor
    init(of view: UIView) {
        let layer = view.layer
        let radius = layer.cornerRadius
        let masked = layer.maskedCorners
        let style: RoundedCornerStyle = layer.cornerCurve == .continuous ? .continuous : .circular
        let corners = ReflectionCorners(
            topLeft: masked.contains(.layerMinXMinYCorner) ? radius : 0,
            topRight: masked.contains(.layerMaxXMinYCorner) ? radius : 0,
            bottomLeft: masked.contains(.layerMinXMaxYCorner) ? radius : 0,
            bottomRight: masked.contains(.layerMaxXMaxYCorner) ? radius : 0,
            style: style
        )
        guard #available(iOS 26, *) else {
            self = corners
            return
        }
        self = corners.merged(with: ReflectionCorners(
            topLeft: view.effectiveRadius(corner: .topLeft),
            topRight: view.effectiveRadius(corner: .topRight),
            bottomLeft: view.effectiveRadius(corner: .bottomLeft),
            bottomRight: view.effectiveRadius(corner: .bottomRight),
            style: style
        ))
    }
}
#endif
