//
//  ReflectionBackdropTests.swift
//  ReflectiveKit
//
//  Created by Altan Koray Benli on 26.11.2026.
//

import Testing
@testable import ReflectiveKit

@Suite("Reflection backdrop")
struct ReflectionBackdropTests {

    @Test("The calibration undoes the light blur's white tint, so every grey comes back unchanged", arguments: [0, 0.25, 0.5, 0.75, 1])
    func tintIsUndone(grey: Double) {
        let calibration = ReflectionBackdropCalibration.self
        let tinted = calibration.tintAlpha + (1 - calibration.tintAlpha) * grey
        let restored = (tinted + calibration.brightness - 0.5) * calibration.contrast + 0.5
        #expect(abs(restored - grey) < 1e-12)
    }

    @Test("The calibration undoes the light blur's saturation boost")
    func saturationIsUndone() {
        let calibration = ReflectionBackdropCalibration.self
        #expect(abs(calibration.saturation * calibration.systemSaturation - 1) < 1e-12)
    }
}
