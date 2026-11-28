//
//  InAnAppPlayerBar.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import SwiftUI

struct InAnAppPlayerBar: View {

    let isReflecting: Bool

    @State private var isPlaying = true

    var body: some View {
        HStack(spacing: 12) {
            V2Poster(design: .sun, hue: InAnAppCatalog.hue)
                .frame(width: 40, height: 40)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            VStack(alignment: .leading, spacing: 2) {
                Text("Midnight Drive")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(V2Ink.primary)
                Text("Low Tide")
                    .font(.footnote)
                    .foregroundStyle(V2Ink.secondary)
            }
            .lineLimit(1)
            .accessibilityElement(children: .combine)
            .accessibilityLabel("Now playing, Midnight Drive by Low Tide")
            Spacer(minLength: V2Space.s)
            Button {
                isPlaying.toggle()
            } label: {
                Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(V2Ink.primary)
                    .contentTransition(.symbolEffect(.replace))
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(isPlaying ? "Pause" : "Play")
            .toggleFeedback(trigger: isPlaying)
        }
        .padding(.leading, 12)
        .padding(.trailing, 10)
        .frame(height: 64)
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .v2BlackGlass(in: Capsule(), isReflecting: isReflecting)
    }
}
