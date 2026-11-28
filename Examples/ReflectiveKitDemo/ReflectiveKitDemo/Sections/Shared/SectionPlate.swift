//
//  SectionPlate.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import SwiftUI

struct SectionPlate: View {

    let first: V2Hue
    let second: V2Hue
    var axis: Axis = .vertical

    var body: some View {
        let layout = axis == .vertical ? AnyLayout(VStackLayout(spacing: 0)) : AnyLayout(HStackLayout(spacing: 0))
        layout {
            first.color
            second.color
        }
        .accessibilityHidden(true)
    }
}
