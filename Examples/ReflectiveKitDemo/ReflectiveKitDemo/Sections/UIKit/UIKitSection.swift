//
//  UIKitSection.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import SwiftUI

struct UIKitSection: View {

    @Binding var isReflecting: Bool

    var body: some View {
        V2SectionPage(
            title: "UIKit",
            line: "One call on any view. The rim follows its corners.",
            isReflecting: $isReflecting
        ) {
            UIKitSectionStage(isReflecting: isReflecting)
                .sectionStage()
        }
    }
}
