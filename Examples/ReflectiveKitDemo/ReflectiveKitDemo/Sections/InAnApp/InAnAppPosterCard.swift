//
//  InAnAppPosterCard.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 29.11.2026.
//

import SwiftUI

struct InAnAppPosterCard: View {

    let entry: InAnAppEntry
    let style: InAnAppRowStyle
    let height: CGFloat

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: V2Radius.thumbnail, style: .continuous)
        Image(decorative: entry.film.imageName)
            .resizable()
            .scaledToFill()
            .frame(width: (height * style.aspectRatio).rounded(), height: height)
            .overlay(alignment: .bottom) {
                if let progress = entry.progress {
                    InAnAppProgressLine(progress: progress)
                        .padding(10)
                        .frame(maxWidth: .infinity)
                        .background(LinearGradient(colors: [.clear, .black.opacity(0.5)], startPoint: .top, endPoint: .bottom))
                }
            }
            .clipShape(shape)
            .v2Hairline(shape)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text(entry.film.title))
            .accessibilityValue(accessibilityValue)
    }

    private var accessibilityValue: Text {
        if let progress = entry.progress {
            Text("\(Text(entry.film.genre)), \(progress, format: .percent) watched")
        } else {
            Text(entry.film.genre)
        }
    }
}
