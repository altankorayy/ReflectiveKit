//
//  InAnAppFilter.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 29.11.2026.
//

import SwiftUI

enum InAnAppFilter: String, CaseIterable, Identifiable, Sendable {
    case forYou
    case films
    case series
    case live

    var id: String { rawValue }

    var title: LocalizedStringKey {
        switch self {
        case .forYou: "For you"
        case .films: "Films"
        case .series: "Series"
        case .live: "Live"
        }
    }
}
