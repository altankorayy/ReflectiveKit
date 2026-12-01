//
//  StudioCopyButton.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import SwiftUI

struct StudioCopyButton: View {

    let isCopied: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack(alignment: .trailing) {
                Text("Copy code")
                    .foregroundStyle(V2Ink.primary)
                    .opacity(isCopied ? 0 : 1)
                    .animation(fade(in: !isCopied), value: isCopied)
                Text("Copied")
                    .foregroundStyle(V2Ink.secondary)
                    .opacity(isCopied ? 1 : 0)
                    .animation(fade(in: isCopied), value: isCopied)
            }
            .v2Text(.control)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Copy code")
        .accessibilityHint("Copies the Swift for this configuration")
    }

    private func fade(in isFadingIn: Bool) -> Animation {
        isFadingIn ? .easeOut(duration: 0.18).delay(0.1) : .easeIn(duration: 0.1)
    }
}
