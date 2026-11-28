//
//  ReflectionBackdrop.swift
//  ReflectiveKit
//
//  Created by Altan Koray Benli on 26.11.2026.
//

import SwiftUI

struct ReflectionBackdrop: View {

    let radius: CGFloat
    let outset: CGFloat

    init(radius: CGFloat, outset: CGFloat) {
        self.radius = radius
        self.outset = outset
    }

    var body: some View {
        #if os(iOS)
        ReflectionBackdropCapture()
            .blur(radius: radius * ReflectionBackdropCalibration.blurPerRadius, opaque: true)
            .compositingGroup()
            .saturation(ReflectionBackdropCalibration.saturation)
            .brightness(ReflectionBackdropCalibration.brightness)
            .contrast(ReflectionBackdropCalibration.contrast)
            .padding(-outset)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        #else
        Color.clear
            .padding(-outset)
        #endif
    }
}

enum ReflectionBackdropCalibration {
    static let tintAlpha = 0.3
    static let systemSaturation = 1.8
    static let blurPerRadius: CGFloat = 1.4
    static let saturation = 1 / systemSaturation
    static let contrast = 1 / (1 - tintAlpha)
    static let brightness = 0.5 - tintAlpha - 0.5 * (1 - tintAlpha)
}

#if os(iOS)
import UIKit

private struct ReflectionBackdropCapture: UIViewRepresentable {

    func makeUIView(context: Context) -> UIVisualEffectView {
        let view = UIVisualEffectView(effect: UIBlurEffect(style: .light))
        view.isUserInteractionEnabled = false
        view.accessibilityElementsHidden = true
        return view
    }

    func updateUIView(_ view: UIVisualEffectView, context: Context) {}
}
#endif
