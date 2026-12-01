//
//  StudioShapeGroup.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import SwiftUI

struct StudioShapeGroup: View {

    @Binding var config: StudioConfig

    var body: some View {
        StudioGroup(title: "Edges and style") {
            StudioEdgesRow(edges: $config.reflection.edges)
            V2TextPicker(
                label: "Style",
                options: [false, true],
                animation: V2Motion.quick,
                isSelected: { $0 == config.isSolid },
                title: { $0 ? "Solid" : "Rim" },
                select: { config.isSolid = $0 }
            )
        }
    }
}
