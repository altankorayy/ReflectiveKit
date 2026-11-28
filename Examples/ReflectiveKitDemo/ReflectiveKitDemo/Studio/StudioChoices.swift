//
//  StudioChoices.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import SwiftUI

struct StudioChoices: View {

    @Binding var config: StudioConfig

    var body: some View {
        VStack(spacing: 0) {
            V2TextPicker(
                label: "Scene",
                options: StudioScene.allCases,
                isSelected: { $0 == config.scene },
                title: { $0.title },
                select: { config.scene = $0 }
            )
            V2TextPicker(
                label: "Preset",
                options: StudioPreset.allCases,
                isSelected: { $0 == config.preset },
                title: { $0.title },
                select: { config.reflection = $0.reflection }
            )
        }
    }
}
