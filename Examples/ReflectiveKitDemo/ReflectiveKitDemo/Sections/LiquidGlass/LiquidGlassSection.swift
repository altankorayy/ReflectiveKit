//
//  LiquidGlassSection.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import SwiftUI

struct LiquidGlassSection: View {

    @Binding var isReflecting: Bool

    var body: some View {
        V2SectionPage(title: "Liquid Glass", line: line, isReflecting: $isReflecting) {
            LiquidGlassSectionStage(isReflecting: isReflecting)
        }
    }

    private var line: LocalizedStringKey {
        LiquidGlassSectionSupport.hasLiquidGlass
            ? "Add the reflection before the glass, and the rim sits inside it."
            : "Liquid Glass needs iOS 26. Here the rim sits on a material."
    }
}
