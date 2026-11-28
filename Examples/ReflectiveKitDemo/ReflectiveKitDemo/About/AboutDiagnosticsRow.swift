//
//  AboutDiagnosticsRow.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import SwiftUI

struct AboutDiagnosticsRow: View {

    var body: some View {
        HStack {
            Text("Diagnostics")
                .v2Text(.subheadline)
                .foregroundStyle(V2Ink.tertiary)
            Spacer(minLength: V2Space.m)
            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(V2Ink.tertiary)
                .accessibilityHidden(true)
        }
        .frame(minHeight: 48)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityHint("Opens the verification scenes")
    }
}
