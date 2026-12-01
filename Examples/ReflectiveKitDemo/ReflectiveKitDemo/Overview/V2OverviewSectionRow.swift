//
//  V2OverviewSectionRow.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import SwiftUI

struct V2OverviewSectionRow: View {

    let section: V2Section

    @ScaledMetric(relativeTo: .footnote) private var numberWidth: CGFloat = 24

    var body: some View {
        HStack(spacing: V2Space.m) {
            Text(section.number)
                .v2Text(.index)
                .foregroundStyle(V2Ink.tertiary)
                .fixedSize()
                .frame(minWidth: numberWidth, alignment: .leading)
            VStack(alignment: .leading, spacing: 3) {
                Text(section.title)
                    .v2Text(.headline)
                    .foregroundStyle(V2Ink.primary)
                Text(section.line)
                    .v2Text(.subheadline)
                    .foregroundStyle(V2Ink.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            V2SectionThumbnail(section: section)
            Image(systemName: "chevron.right")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(V2Ink.tertiary)
                .accessibilityHidden(true)
        }
        .padding(.vertical, 14)
        .contentShape(Rectangle())
        .overlay(alignment: .top) {
            Rectangle()
                .fill(V2Surface.hairline)
                .frame(height: 1)
        }
        .accessibilityElement(children: .combine)
    }
}
