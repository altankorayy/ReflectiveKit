//
//  InAnAppCatalog.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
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

struct InAnAppPoster: Identifiable, Sendable {
    let id: Int
    let design: V2PosterDesign
}

enum InAnAppCatalog {

    static let rows = 3
    static let hue = V2Hue.ultramarine

    private static let columns = 10

    private static let rowDesigns: [[V2PosterDesign]] = [
        [.sun, .bands, .stack, .title, .bands, .title],
        [.title, .arch, .title, .quarter],
        [.stack, .column, .bands, .title, .column]
    ]

    static func posters(for filter: InAnAppFilter) -> [InAnAppPoster] {
        let shift = InAnAppFilter.allCases.firstIndex(of: filter) ?? 0
        return (0..<rows * columns).map { index in
            let row = index % rows
            let designs = rowDesigns[row]
            return InAnAppPoster(id: index, design: designs[(index / rows + shift) % designs.count])
        }
    }
}
