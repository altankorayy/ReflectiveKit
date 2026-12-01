//
//  V2PageHeader.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import SwiftUI

struct V2PageHeader: View {

    let title: LocalizedStringKey
    let line: LocalizedStringKey

    var body: some View {
        VStack(alignment: .leading, spacing: V2Space.s) {
            Text(title)
                .v2Text(.display)
                .foregroundStyle(V2Ink.primary)
                .accessibilityAddTraits(.isHeader)
            Text(line)
                .v2Text(.body)
                .foregroundStyle(V2Ink.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
