//
//  ShapesEdgesGlass.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import ReflectiveKit
import SwiftUI

struct ShapesEdgesGlass: View, Animatable {

    var geometry: ShapesEdgesGeometry
    let reflection: Reflection?

    nonisolated var animatableData: AnimatablePair<AnimatablePair<CGFloat, CGFloat>, AnimatablePair<CGFloat, CGFloat>> {
        get {
            AnimatablePair(
                AnimatablePair(geometry.width, geometry.height),
                AnimatablePair(geometry.cornerRadius, geometry.notchRadius)
            )
        }
        set {
            geometry.width = newValue.first.first
            geometry.height = newValue.first.second
            geometry.cornerRadius = newValue.second.first
            geometry.notchRadius = newValue.second.second
        }
    }

    var body: some View {
        Color.clear
            .frame(width: geometry.width, height: geometry.height)
            .sectionGlass(
                in: ShapesEdgesOutline(cornerRadius: geometry.cornerRadius, notchRadius: geometry.notchRadius),
                reflection: reflection
            )
    }
}
