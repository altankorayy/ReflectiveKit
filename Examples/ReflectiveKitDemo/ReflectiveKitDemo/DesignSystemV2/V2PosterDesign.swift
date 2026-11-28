//
//  V2PosterDesign.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import Foundation

enum V2PosterDesign: Int, CaseIterable, Identifiable, Sendable {
    case sun
    case bands
    case arch
    case quarter
    case column
    case stack
    case title

    var id: Int { rawValue }
}
