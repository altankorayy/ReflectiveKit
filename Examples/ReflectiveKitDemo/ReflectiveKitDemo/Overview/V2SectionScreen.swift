//
//  V2SectionScreen.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import SwiftUI

struct V2SectionScreen: View {

    let section: V2Section
    @Binding var isReflecting: Bool

    var body: some View {
        switch section {
        case .tryIt:
            V2TryItPage(isReflecting: $isReflecting)
        case .inAnApp:
            InAnAppSection(isReflecting: $isReflecting)
        case .shapesAndEdges:
            ShapesEdgesSection(isReflecting: $isReflecting)
        case .liquidGlass:
            LiquidGlassSection(isReflecting: $isReflecting)
        case .uikit:
            UIKitSection(isReflecting: $isReflecting)
        }
    }
}
