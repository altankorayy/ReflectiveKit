//
//  Haptics.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 26.11.2026.
//

import SwiftUI

enum Haptics {
    static var grab: SensoryFeedback { .impact(weight: .light, intensity: 0.85) }
    static var release: SensoryFeedback { .impact(flexibility: .soft, intensity: 0.6) }
    static var toggle: SensoryFeedback { .selection }
    static var confirm: SensoryFeedback { .success }
}

extension View {

    func grabFeedback(trigger: some Equatable) -> some View {
        sensoryFeedback(Haptics.grab, trigger: trigger)
    }

    func releaseFeedback(trigger: some Equatable) -> some View {
        sensoryFeedback(Haptics.release, trigger: trigger)
    }

    func toggleFeedback(trigger: some Equatable) -> some View {
        sensoryFeedback(Haptics.toggle, trigger: trigger)
    }

    func confirmFeedback(trigger: some Equatable) -> some View {
        sensoryFeedback(Haptics.confirm, trigger: trigger)
    }
}
