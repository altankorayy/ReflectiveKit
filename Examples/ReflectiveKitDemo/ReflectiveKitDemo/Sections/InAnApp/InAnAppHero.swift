//
//  InAnAppHero.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 29.11.2026.
//

import SwiftUI

struct InAnAppHero: View {

    let film: InAnAppFilm
    let width: CGFloat
    let height: CGFloat

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: 16, style: .continuous)
        Image(decorative: film.imageName)
            .resizable()
            .scaledToFill()
            .frame(width: width, height: height)
            .overlay(alignment: .bottomLeading) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(film.title)
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(V2Ink.primary)
                    Text(film.genre)
                        .font(.footnote)
                        .foregroundStyle(V2Ink.secondary)
                }
                .lineLimit(1)
                .padding(14)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(LinearGradient(colors: [.clear, .black.opacity(0.6)], startPoint: .top, endPoint: .bottom))
            }
            .clipShape(shape)
            .v2Hairline(shape)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text("Featured, \(Text(film.title)), \(Text(film.genre))"))
    }
}
