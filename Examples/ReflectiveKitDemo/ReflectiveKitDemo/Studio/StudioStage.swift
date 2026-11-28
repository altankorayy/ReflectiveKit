//
//  StudioStage.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import ReflectiveKit
import SwiftUI

struct StudioStage: View {

    let scene: StudioScene
    let reflection: Reflection

    private let shape = RoundedRectangle(cornerRadius: V2Radius.stage, style: .continuous)

    var body: some View {
        ZStack {
            StudioSceneArt(scene: scene)
                .id(scene)
                .transition(.opacity)
            StudioComponent(reflection: reflection)
        }
        .clipShape(shape)
        .v2Hairline(shape)
        .accessibilityElement(children: .contain)
    }
}
