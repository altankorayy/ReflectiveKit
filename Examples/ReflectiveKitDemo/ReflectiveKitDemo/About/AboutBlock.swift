//
//  AboutBlock.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import SwiftUI

struct AboutBlock: View {

    let title: LocalizedStringKey
    let text: LocalizedStringKey

    var body: some View {
        VStack(alignment: .leading, spacing: V2Space.s) {
            Text(title)
                .v2Text(.title)
                .foregroundStyle(V2Ink.primary)
                .accessibilityAddTraits(.isHeader)
            Text(text)
                .v2Text(.body)
                .foregroundStyle(V2Ink.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
