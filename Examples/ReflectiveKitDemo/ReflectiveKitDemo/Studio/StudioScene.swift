//
//  StudioScene.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import SwiftUI

enum StudioScene: String, CaseIterable, Identifiable, Sendable {
    case horizon
    case sun
    case columns
    case paper

    var id: String { rawValue }

    var title: LocalizedStringKey {
        switch self {
        case .horizon: "Horizon"
        case .sun: "Sun"
        case .columns: "Columns"
        case .paper: "Paper"
        }
    }

    var description: String {
        switch self {
        case .horizon: "An ultramarine band above a vermilion band"
        case .sun: "A saffron sun over a vermilion floor"
        case .columns: "Jade and ultramarine columns"
        case .paper: "Paper with an orchid quarter circle"
        }
    }
}
