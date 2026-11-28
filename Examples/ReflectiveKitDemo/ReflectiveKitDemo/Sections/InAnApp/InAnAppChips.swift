//
//  InAnAppChips.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import ReflectiveKit
import SwiftUI

struct InAnAppChips: View {

    @Binding var selection: InAnAppFilter
    let isReflecting: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        HStack(spacing: V2Space.s) {
            ForEach(InAnAppFilter.allCases) { filter in
                InAnAppChip(title: filter.title, isSelected: filter == selection, isReflecting: isReflecting) {
                    guard filter != selection else { return }
                    withAnimation(reduceMotion ? nil : V2Motion.settle) { selection = filter }
                }
            }
        }
        .padding(.horizontal, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .toggleFeedback(trigger: selection)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Filters")
    }
}

private struct InAnAppChip: View {

    let title: LocalizedStringKey
    let isSelected: Bool
    let isReflecting: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.weight(isSelected ? .semibold : .medium))
                .foregroundStyle(isSelected ? V2Ink.primary : V2Ink.secondary)
                .fixedSize()
                .padding(.horizontal, 14)
                .frame(height: 34)
                .contentShape(Capsule())
                .sectionGlass(
                    in: Capsule(),
                    reflection: reflection,
                    hairline: isSelected ? V2Surface.hairlineStrong : V2Surface.hairline,
                    isInteractive: true
                )
                .padding(.vertical, 5)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var reflection: Reflection? {
        guard isReflecting else { return nil }
        return isSelected ? Reflection.solid().edges(.bottom).lineWidth(2) : V2Reflection.glass.edges(.bottom)
    }
}
