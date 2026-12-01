//
//  V2TextPicker.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import SwiftUI

struct V2TextPicker<Option: Hashable>: View {

    let label: LocalizedStringKey
    let options: [Option]
    var animation: Animation = V2Motion.settle
    let isSelected: (Option) -> Bool
    let title: (Option) -> LocalizedStringKey
    let select: (Option) -> Void

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: V2Space.m) {
                V2TextPickerLabel(label: label)
                Spacer(minLength: 0)
                V2TextPickerOptions(options: options, isSelected: isSelected, title: title, choose: choose)
                    .padding(.trailing, -V2TextPickerOption.inset)
            }
            VStack(alignment: .leading, spacing: 0) {
                V2TextPickerLabel(label: label)
                    .padding(.top, V2Space.s)
                V2TextPickerOptions(options: options, isSelected: isSelected, title: title, choose: choose)
                    .padding(.leading, -V2TextPickerOption.inset)
            }
            VStack(alignment: .leading, spacing: 0) {
                V2TextPickerLabel(label: label, wraps: true)
                    .padding(.top, V2Space.s)
                ForEach(options, id: \.self) { option in
                    V2TextPickerOption(title: title(option), isSelected: isSelected(option)) {
                        choose(option)
                    }
                }
                .padding(.leading, -V2TextPickerOption.inset)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(minHeight: 44)
        .toggleFeedback(trigger: options.map(isSelected))
        .accessibilityElement(children: .contain)
        .accessibilityLabel(label)
    }

    private func choose(_ option: Option) {
        withAnimation(reduceMotion ? nil : animation) { select(option) }
    }
}

extension V2TextPicker where Option: V2Choice {

    init(_ label: LocalizedStringKey, selection: Binding<Option>) {
        self.init(
            label: label,
            options: Option.allCases,
            isSelected: { $0 == selection.wrappedValue },
            title: { $0.title },
            select: { selection.wrappedValue = $0 }
        )
    }
}

private struct V2TextPickerLabel: View {

    let label: LocalizedStringKey
    var wraps = false

    var body: some View {
        Text(label)
            .v2Text(.subheadline)
            .foregroundStyle(V2Ink.secondary)
            .fixedSize(horizontal: !wraps, vertical: true)
            .accessibilityHidden(true)
    }
}

private struct V2TextPickerOptions<Option: Hashable>: View {

    let options: [Option]
    let isSelected: (Option) -> Bool
    let title: (Option) -> LocalizedStringKey
    let choose: (Option) -> Void

    var body: some View {
        HStack(spacing: 0) {
            ForEach(options, id: \.self) { option in
                if option != options.first {
                    Text("·")
                        .v2Text(.control)
                        .foregroundStyle(V2Ink.tertiary)
                        .accessibilityHidden(true)
                }
                V2TextPickerOption(title: title(option), isSelected: isSelected(option)) {
                    choose(option)
                }
            }
        }
        .lineLimit(1)
        .fixedSize()
    }
}

private struct V2TextPickerOption: View {

    static let inset: CGFloat = 8

    let title: LocalizedStringKey
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .v2Text(.control)
                .foregroundStyle(isSelected ? V2Ink.primary : V2Ink.tertiary)
                .padding(.horizontal, Self.inset)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
