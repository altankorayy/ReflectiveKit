//
//  StudioDisclosureRow.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import SwiftUI

struct StudioDisclosureRow: View {

    @Binding var isExpanded: Bool

    var body: some View {
        Button {
            withAnimation(V2Motion.settle) { isExpanded.toggle() }
        } label: {
            HStack {
                Text("Adjust")
                    .v2Text(.headline)
                    .foregroundStyle(V2Ink.primary)
                Spacer(minLength: V2Space.s)
                Image(systemName: "chevron.down")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(V2Ink.tertiary)
                    .rotationEffect(.degrees(isExpanded ? 180 : 0))
                    .accessibilityHidden(true)
            }
            .frame(minHeight: 52)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .toggleFeedback(trigger: isExpanded)
        .accessibilityValue(isExpanded ? "Expanded" : "Collapsed")
        .accessibilityHint(isExpanded ? "Hides the parameters" : "Shows every parameter")
    }
}
