//
//  VisibilityTracking.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 26.11.2026.
//

import SwiftUI

private struct VisibilityTracking: ViewModifier {

    @Binding var isVisible: Bool
    @State private var isOnScreen = false
    @State private var isPresent = false

    func body(content: Content) -> some View {
        tracked(content)
            .onAppear { isPresent = true }
            .onDisappear { isPresent = false }
            .onChange(of: isOnScreen) { update() }
            .onChange(of: isPresent) { update() }
    }

    @ViewBuilder
    private func tracked(_ content: Content) -> some View {
        if #available(iOS 18, *) {
            content.onScrollVisibilityChange(threshold: 0.02) { isOnScreen = $0 }
        } else {
            content.onAppear { isOnScreen = true }
        }
    }

    private func update() {
        let visible = isOnScreen && isPresent
        if visible != isVisible { isVisible = visible }
    }
}

extension View {

    func trackVisibility(_ isVisible: Binding<Bool>) -> some View {
        modifier(VisibilityTracking(isVisible: isVisible))
    }
}
