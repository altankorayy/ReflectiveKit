//
//  StudioConfig.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import ReflectiveKit
import SwiftUI

struct StudioConfig: Equatable, Sendable {

    var reflection = Reflection.rim
    var scene = StudioScene.horizon

    var preset: StudioPreset? {
        StudioPreset.allCases.first { $0.reflection == reflection }
    }

    var isSolid: Bool {
        get {
            if case .solid = reflection.style { return true }
            return false
        }
        set { reflection.style = newValue ? .solid : .rim }
    }

    var lineWidth: Double {
        get { Double(reflection.lineWidth) }
        set { reflection.lineWidth = CGFloat(newValue) }
    }

    var sampleRadius: Double {
        get { Double(reflection.sampling.radius) }
        set { reflection.sampling.radius = CGFloat(newValue) }
    }

    var sampleOutset: Double {
        get { Double(reflection.sampling.outset) }
        set { reflection.sampling.outset = CGFloat(newValue) }
    }

    var blend: StudioBlend {
        get { StudioBlend(reflection.blendMode) }
        set { reflection.blendMode = newValue.mode }
    }

    var isAutomaticBrightness: Bool {
        get { reflection.sampling.brightness == nil }
        set {
            let resolved = (reflection.sampling.resolvedBrightness * 100).rounded() / 100
            reflection.sampling.brightness = newValue ? nil : resolved
        }
    }

    var brightness: Double {
        get { reflection.sampling.resolvedBrightness }
        set { reflection.sampling.brightness = newValue }
    }

    static func launch() -> StudioConfig {
        var config = StudioConfig()
        if let preset = DemoLaunch.studioPreset.flatMap(StudioPreset.init(argument:)) {
            config.reflection = preset.reflection
        }
        if let scene = DemoLaunch.studioScene.flatMap({ StudioScene(rawValue: $0.lowercased()) }) {
            config.scene = scene
        }
        return config
    }
}
