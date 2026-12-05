//
//  SystemReflectionOverlay.swift
//  ReflectiveKit
//
//  Created by Altan Koray Benli on 26.11.2026.
//

#if os(iOS)
import SwiftUI
import UIKit
import UIKit.UIGestureRecognizerSubclass

struct SystemReflectionShape: InsettableShape {

    var surface: SystemReflectionSurface
    var inset: CGFloat = 0

    nonisolated func path(in rect: CGRect) -> Path {
        let frame = rect.insetBy(dx: inset, dy: inset)
        guard frame.width > 0, frame.height > 0 else { return Path() }
        return switch surface {
        case .capsule: Capsule(style: .continuous).path(in: frame)
        case .rectangle: Rectangle().path(in: frame)
        }
    }

    nonisolated func inset(by amount: CGFloat) -> SystemReflectionShape {
        var shape = self
        shape.inset += amount
        return shape
    }
}

final class SystemReflectionOverlay: UIView {

    private struct Look: Equatable {
        let reflection: Reflection
        let surface: SystemReflectionSurface
    }

    private var look: Look?
    private let content: UIView & UIContentView

    init(reflection: Reflection, surface: SystemReflectionSurface) {
        content = Self.configuration(reflection: reflection, surface: surface).makeContentView()
        look = Look(reflection: reflection, surface: surface)
        super.init(frame: .zero)
        isUserInteractionEnabled = false
        accessibilityElementsHidden = true
        isHidden = true
        content.isUserInteractionEnabled = false
        content.frame = bounds
        content.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        addSubview(content)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override var safeAreaInsets: UIEdgeInsets { .zero }

    func apply(_ reflection: Reflection, on surface: SystemReflectionSurface) {
        let next = Look(reflection: reflection, surface: surface)
        guard next != look else { return }
        look = next
        content.configuration = Self.configuration(reflection: reflection, surface: surface)
    }

    func setLit(_ isLit: Bool, duration: TimeInterval) {
        UIView.animate(withDuration: duration, delay: 0, options: [.beginFromCurrentState, .curveEaseOut]) {
            self.content.alpha = isLit ? 1 : 0
        }
    }

    private static func configuration(reflection: Reflection, surface: SystemReflectionSurface) -> some UIContentConfiguration {
        UIHostingConfiguration {
            ReflectiveEdge(SystemReflectionShape(surface: surface), reflection: reflection)
                .environment(\.layoutDirection, .leftToRight)
                .ignoresSafeArea()
        }
        .margins(.all, 0)
    }
}

final class SystemReflectionTouchRecognizer: UIGestureRecognizer, UIGestureRecognizerDelegate {

    private let onChange: (Bool) -> Void
    private var tracked: Set<UITouch> = []

    init(onChange: @escaping (Bool) -> Void) {
        self.onChange = onChange
        super.init(target: nil, action: nil)
        cancelsTouchesInView = false
        delaysTouchesBegan = false
        delaysTouchesEnded = false
        delegate = self
    }

    func gestureRecognizer(
        _ gestureRecognizer: UIGestureRecognizer,
        shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer
    ) -> Bool {
        true
    }

    override func canPrevent(_ preventedGestureRecognizer: UIGestureRecognizer) -> Bool {
        false
    }

    override func canBePrevented(by preventingGestureRecognizer: UIGestureRecognizer) -> Bool {
        false
    }

    override func shouldRequireFailure(of otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        false
    }

    override func shouldBeRequiredToFail(by otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        false
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent) {
        let wasIdle = tracked.isEmpty
        tracked.formUnion(touches)
        if wasIdle { onChange(true) }
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent) {
        lift(touches)
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent) {
        lift(touches)
    }

    override func reset() {
        super.reset()
        forgetTouches()
    }

    func forgetTouches() {
        guard !tracked.isEmpty else { return }
        tracked.removeAll()
        onChange(false)
    }

    private func lift(_ touches: Set<UITouch>) {
        guard !tracked.isEmpty else { return }
        tracked.subtract(touches)
        guard tracked.isEmpty else { return }
        onChange(false)
        state = .failed
    }
}
#endif
