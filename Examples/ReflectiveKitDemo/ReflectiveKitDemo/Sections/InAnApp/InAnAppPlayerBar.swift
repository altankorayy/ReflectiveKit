//
//  InAnAppPlayerBar.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import ReflectiveKit
import SwiftUI

struct InAnAppPlayerBar: View {

    let isReflecting: Bool

    @State private var isPlaying = true

    private let film = InAnAppCatalog.nowPlaying
    private let progress = 0.62

    var body: some View {
        HStack(spacing: 12) {
            Image(decorative: film.imageName)
                .resizable()
                .scaledToFill()
                .frame(width: 40, height: 40)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            VStack(alignment: .leading, spacing: 7) {
                Text(film.title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(V2Ink.primary)
                    .lineLimit(1)
                HStack(spacing: V2Space.s) {
                    InAnAppProgressLine(progress: progress)
                    Text("38 min left")
                        .font(.caption)
                        .foregroundStyle(V2Ink.secondary)
                        .lineLimit(1)
                        .fixedSize()
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text("Now playing, \(Text(film.title))"))
            .accessibilityValue("38 minutes left")
            Button(action: togglePlayback) {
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
        .frame(height: InAnAppMetrics.playerHeight)
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .v2BlackGlass(isReflecting ? V2Reflection.glass.edges(.top) : nil, in: Capsule())
    }

    private func togglePlayback() {
        isPlaying.toggle()
    }
}
