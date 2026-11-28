//
//  AboutLinkRow.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import SwiftUI

struct AboutLinkRow: View {

    let url: URL

    var body: some View {
        Link(destination: url) {
            HStack(alignment: .firstTextBaseline) {
                Text("Source")
                    .v2Text(.subheadline)
                    .foregroundStyle(V2Ink.secondary)
                Spacer(minLength: V2Space.m)
                Text("GitHub")
                    .v2Text(.subheadline)
                    .foregroundStyle(V2Ink.primary)
                Image(systemName: "arrow.up.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(V2Ink.tertiary)
                    .accessibilityHidden(true)
            }
            .frame(minHeight: 48)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .overlay(alignment: .top) {
            Rectangle()
                .fill(V2Surface.hairline)
                .frame(height: 1)
        }
        .accessibilityLabel("Source on GitHub")
        .accessibilityHint("Opens the repository in Safari. The link arrives with the release.")
    }
}
