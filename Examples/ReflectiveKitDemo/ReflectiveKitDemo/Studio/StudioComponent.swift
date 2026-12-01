//
//  StudioComponent.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import ReflectiveKit
import SwiftUI

struct StudioComponent: View {

    let reflection: Reflection

    static let size = CGSize(width: 268, height: 68)

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "waveform")
                .font(.system(size: 15, weight: .semibold))
                .frame(width: 44, height: 44)
                .background(Color.white.opacity(0.1), in: Circle())
            VStack(alignment: .leading, spacing: 2) {
                Text(verbatim: "Midnight Drive")
                    .font(.system(size: 16, weight: .semibold))
                Text(verbatim: "Lumen Avenue")
                    .font(.system(size: 13))
                    .foregroundStyle(V2Ink.secondary)
            }
            .lineLimit(1)
            Spacer(minLength: V2Space.s)
            Image(systemName: "pause.fill")
                .font(.system(size: 20, weight: .semibold))
        }
        .foregroundStyle(V2Ink.primary)
        .padding(.leading, 12)
        .padding(.trailing, 24)
        .frame(width: Self.size.width, height: Self.size.height)
        .v2BlackGlass(reflection, in: Capsule())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Black glass player bar")
    }
}
