//
//  V2ReflectionSwitch.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import SwiftUI

struct V2ReflectionSwitch: View {

    @Binding var isOn: Bool

    @State private var offFrame = CGRect.zero
    @State private var onFrame = CGRect.zero

    private nonisolated static let space = "V2ReflectionSwitch"

    var body: some View {
        HStack(spacing: 0) {
            Text("Reflection")
                .foregroundStyle(V2Ink.tertiary)
                .padding(.trailing, V2Space.m)
            V2SwitchOption(title: "Off", isSelected: !isOn)
                .onGeometryChange(for: CGRect.self) { $0.frame(in: .named(Self.space)) } action: { offFrame = $0 }
            Text("·")
                .foregroundStyle(V2Ink.tertiary)
                .padding(.horizontal, 2)
            V2SwitchOption(title: "On", isSelected: isOn)
                .onGeometryChange(for: CGRect.self) { $0.frame(in: .named(Self.space)) } action: { onFrame = $0 }
        }
        .v2Text(.control)
        .contentShape(Rectangle())
        .coordinateSpace(.named(Self.space))
        .onTapGesture(coordinateSpace: .local) { location in tap(at: location) }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Reflection")
        .accessibilityValue(isOn ? "On" : "Off")
        .accessibilityAddTraits([.isButton, .isToggle])
        .accessibilityAction { set(!isOn) }
        .frame(maxWidth: .infinity)
        .toggleFeedback(trigger: isOn)
    }

    private func tap(at location: CGPoint) {
        if offFrame.contains(location) {
            set(false)
        } else if onFrame.contains(location) {
            set(true)
        } else {
            set(!isOn)
        }
    }

    private func set(_ value: Bool) {
        guard value != isOn else { return }
        withAnimation(V2Motion.quick) { isOn = value }
    }
}

private struct V2SwitchOption: View {

    let title: LocalizedStringKey
    let isSelected: Bool

    var body: some View {
        Text(title)
            .foregroundStyle(isSelected ? V2Ink.primary : V2Ink.tertiary)
            .padding(.horizontal, 8)
            .frame(minHeight: 44)
    }
}
