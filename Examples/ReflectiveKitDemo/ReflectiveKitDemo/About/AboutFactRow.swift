//
//  AboutFactRow.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import SwiftUI

struct AboutFactRow: View {

    let label: LocalizedStringKey
    let value: String

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(label)
                .v2Text(.subheadline)
                .foregroundStyle(V2Ink.secondary)
            Spacer(minLength: V2Space.m)
            Text(value)
                .v2Text(.subheadline)
                .foregroundStyle(V2Ink.primary)
        }
        .frame(minHeight: 48)
        .overlay(alignment: .top) {
            Rectangle()
                .fill(V2Surface.hairline)
                .frame(height: 1)
        }
        .accessibilityElement(children: .combine)
    }
}
