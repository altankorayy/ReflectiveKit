//
//  StatusBarScrim.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 26.11.2026.
//

import SwiftUI

extension EnvironmentValues {
    @Entry var statusBarInset: CGFloat = 0
}

extension View {

    func statusBarScrim() -> some View {
        overlay(alignment: .top) { StatusBarScrim() }
    }

    func measuresStatusBarInset() -> some View {
        modifier(StatusBarInsetReader())
    }
}

private struct StatusBarInsetReader: ViewModifier {

    @State private var inset: CGFloat = 0

    func body(content: Content) -> some View {
        content
            .onGeometryChange(for: CGFloat.self) { $0.safeAreaInsets.top } action: { inset = $0 }
            .environment(\.statusBarInset, inset)
    }
}

struct StatusBarScrim: View {

    @Environment(\.statusBarInset) private var inset

    private static let fade: CGFloat = 34

    private var height: CGFloat {
        max(inset, 44) + Self.fade
    }

    var body: some View {
        LinearGradient(stops: stops, startPoint: .top, endPoint: .bottom)
            .frame(height: height)
            .frame(maxWidth: .infinity)
            .ignoresSafeArea(edges: .top)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }

    private var stops: [Gradient.Stop] {
        let band = max(inset, 44)
        let points: [(CGFloat, Double)] = [
            (0, 0.97),
            (band * 0.8, 0.94),
            (band, 0.74),
            (band + Self.fade * 0.35, 0.36),
            (band + Self.fade * 0.7, 0.1),
            (height, 0)
        ]
        return points.map { Gradient.Stop(color: .black.opacity($0.1), location: $0.0 / height) }
    }
}
