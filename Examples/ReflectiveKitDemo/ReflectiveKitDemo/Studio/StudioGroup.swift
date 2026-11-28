//
//  StudioGroup.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import SwiftUI

struct StudioGroup<Content: View>: View {

    let title: LocalizedStringKey
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: V2Space.xs) {
            Text(title)
                .v2Text(.footnote)
                .foregroundStyle(V2Ink.tertiary)
                .accessibilityAddTraits(.isHeader)
                .padding(.bottom, V2Space.xs)
            content
        }
        .padding(.top, V2Space.l)
        .padding(.bottom, V2Space.m)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: .top) {
            Rectangle()
                .fill(V2Surface.hairline)
                .frame(height: 1)
        }
    }
}
