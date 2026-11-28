//
//  V2Slider.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import SwiftUI

struct V2Slider: View {

    @Binding var value: Double
    let bounds: ClosedRange<Double>
    var step: Double?
    let label: LocalizedStringKey
    var format: FloatingPointFormatStyle<Double> = .number.precision(.fractionLength(2))

    var body: some View {
        let formattedValue = displayValue
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline) {
                Text(label)
                    .v2Text(.subheadline)
                    .foregroundStyle(V2Ink.secondary)
                Spacer(minLength: V2Space.s)
                Text(verbatim: formattedValue)
                    .v2Text(.index)
                    .foregroundStyle(V2Ink.primary)
                    .fixedSize()
            }
            V2SliderTrack(fraction: fraction, setFraction: setFraction)
        }
        .accessibilityRepresentation {
            Slider(value: $value, in: bounds, step: step ?? (bounds.upperBound - bounds.lowerBound) / 20) {
                Text(label)
            }
            .accessibilityValue(Text(verbatim: formattedValue))
        }
        .toggleFeedback(trigger: stepIndex)
    }

    private static let posix = Locale(identifier: "en_US_POSIX")

    private var displayValue: String {
        value.formatted(format.locale(Self.posix))
    }

    private var span: Double { bounds.upperBound - bounds.lowerBound }

    private var fraction: Double {
        span > 0 ? (value - bounds.lowerBound) / span : 0
    }

    private var stepIndex: Int {
        guard let step, step > 0 else { return 0 }
        return Int(((value - bounds.lowerBound) / step).rounded())
    }

    private func setFraction(_ newFraction: Double) {
        var next = bounds.lowerBound + min(max(newFraction, 0), 1) * span
        if let step, step > 0 {
            next = bounds.lowerBound + ((next - bounds.lowerBound) / step).rounded() * step
        }
        next = min(max(next, bounds.lowerBound), bounds.upperBound)
        if next != value { value = next }
    }
}

private struct V2SliderTrack: View {

    let fraction: Double
    let setFraction: (Double) -> Void

    @Environment(\.isEnabled) private var isEnabled
    @State private var dragStart: Double?
    @State private var grabs = 0
    @State private var releases = 0

    private static let thumb: CGFloat = 20

    var body: some View {
        GeometryReader { proxy in
            let travel = max(proxy.size.width - Self.thumb, 1)
            let center = Self.thumb / 2 + travel * fraction
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color.white.opacity(0.12))
                    .frame(height: 2)
                Capsule()
                    .fill(Color.white.opacity(0.64))
                    .frame(width: max(center, 2), height: 2)
                Circle()
                    .fill(Color.white)
                    .frame(width: Self.thumb, height: Self.thumb)
                    .scaleEffect(dragStart == nil ? 1 : 1.15)
                    .position(x: center, y: proxy.size.height / 2)
            }
            .frame(maxHeight: .infinity)
            .sliderTouches(touches(travel: travel))
            .allowsHitTesting(isEnabled)
        }
        .frame(height: 32)
        .grabFeedback(trigger: grabs)
        .releaseFeedback(trigger: releases)
    }

    private func touches(travel: CGFloat) -> SliderTouchHandlers {
        SliderTouchHandlers(
            began: {
                withAnimation(V2Motion.quick) { dragStart = fraction }
                grabs += 1
            },
            changed: { translation in
                guard let start = dragStart else { return }
                setFraction(start + translation / travel)
            },
            ended: { _ in
                guard dragStart != nil else { return }
                withAnimation(V2Motion.quick) { dragStart = nil }
                releases += 1
            },
            tapped: { x in
                withAnimation(V2Motion.quick) {
                    setFraction((x - Self.thumb / 2) / travel)
                }
            }
        )
    }
}
