//
//  V2OverviewHero.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import SwiftUI

struct V2OverviewHero: View {

    let isReflecting: Bool

    @State private var isVisible = false

    private let shape = RoundedRectangle(cornerRadius: V2Radius.stage, style: .continuous)

    var body: some View {
        V2MeshField(isActive: isVisible, isScripted: DemoLaunch.motion == .overview)
            .overlay {
                V2HeroCapsule(isReflecting: isReflecting)
            }
            .clipShape(shape)
            .v2Hairline(shape)
            .trackVisibility($isVisible)
            .accessibilityElement(children: .contain)
            .accessibilityLabel("A calm colour field behind a black glass button")
    }
}
