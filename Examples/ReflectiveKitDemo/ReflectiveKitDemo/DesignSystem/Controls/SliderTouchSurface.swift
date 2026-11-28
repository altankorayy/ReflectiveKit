//
//  SliderTouchSurface.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import SwiftUI
import UIKit

struct SliderTouchHandlers {
    var began: () -> Void = {}
    var changed: (CGFloat) -> Void = { _ in }
    var ended: (CGFloat) -> Void = { _ in }
    var tapped: (CGFloat) -> Void = { _ in }
}

struct SliderTouchSurface: UIViewRepresentable {

    let handlers: SliderTouchHandlers

    func makeCoordinator() -> Coordinator {
        Coordinator(handlers: handlers)
    }

    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        view.backgroundColor = .clear
        view.isAccessibilityElement = false
        view.accessibilityElementsHidden = true

        let pan = SliderPanRecognizer(target: context.coordinator, action: #selector(Coordinator.pan(_:)))
        pan.maximumNumberOfTouches = 1
        pan.delegate = context.coordinator
        view.addGestureRecognizer(pan)

        let tap = UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.tap(_:)))
        tap.delegate = context.coordinator
        view.addGestureRecognizer(tap)
        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {
        context.coordinator.handlers = handlers
    }

    @MainActor
    final class Coordinator: NSObject, UIGestureRecognizerDelegate {

        var handlers: SliderTouchHandlers

        init(handlers: SliderTouchHandlers) {
            self.handlers = handlers
        }

        @objc func pan(_ recognizer: SliderPanRecognizer) {
            let translation = recognizer.travel.x
            switch recognizer.state {
            case .began:
                handlers.began()
                handlers.changed(translation)
            case .changed:
                handlers.changed(translation)
            case .ended:
                handlers.changed(translation)
                handlers.ended(translation)
            case .cancelled, .failed:
                handlers.ended(translation)
            default:
                break
            }
        }

        @objc func tap(_ recognizer: UITapGestureRecognizer) {
            guard recognizer.state == .ended else { return }
            handlers.tapped(recognizer.location(in: recognizer.view).x)
        }

        func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
            guard let pan = gestureRecognizer as? SliderPanRecognizer else { return true }
            let moved = pan.travel
            let velocity = pan.velocity(in: pan.view)
            let dx = abs(moved.x) + abs(velocity.x) * 0.01
            let dy = abs(moved.y) + abs(velocity.y) * 0.01
            return dx > dy
        }

        func gestureRecognizer(
            _ gestureRecognizer: UIGestureRecognizer,
            shouldBeRequiredToFailBy otherGestureRecognizer: UIGestureRecognizer
        ) -> Bool {
            gestureRecognizer is SliderPanRecognizer && otherGestureRecognizer.view is UIScrollView
        }
    }
}

final class SliderPanRecognizer: UIPanGestureRecognizer {

    private var start: CGPoint?
    private var latest: CGPoint?

    var travel: CGPoint {
        guard let start, let latest else { return .zero }
        return CGPoint(x: latest.x - start.x, y: latest.y - start.y)
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent) {
        if start == nil, let point = touches.first?.location(in: view) {
            start = point
            latest = point
        }
        super.touchesBegan(touches, with: event)
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent) {
        latest = touches.first?.location(in: view) ?? latest
        super.touchesMoved(touches, with: event)
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent) {
        latest = touches.first?.location(in: view) ?? latest
        super.touchesEnded(touches, with: event)
    }

    override func reset() {
        super.reset()
        start = nil
        latest = nil
    }
}

extension View {

    func sliderTouches(_ handlers: SliderTouchHandlers) -> some View {
        overlay { SliderTouchSurface(handlers: handlers) }
    }
}
