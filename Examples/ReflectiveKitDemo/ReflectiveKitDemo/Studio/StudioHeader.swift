//
//  StudioHeader.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import SwiftUI

struct StudioHeader: View {

    let isCopied: Bool
    let copy: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        if dynamicTypeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: V2Space.xs) {
                header
                StudioCopyButton(isCopied: isCopied, action: copy)
            }
        } else {
            header
                .overlay(alignment: .topTrailing) {
                    StudioCopyButton(isCopied: isCopied, action: copy)
                        .padding(.top, -2)
                }
        }
    }

    private var header: some View {
        V2PageHeader(title: "Studio", line: "Tune one rim. Copy the code.")
    }
}
