//
//  InAnAppFilm.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 29.11.2026.
//

import Foundation

struct InAnAppFilm: Identifiable, Sendable {
    let id: String
    let title: LocalizedStringResource
    let genre: LocalizedStringResource

    var imageName: String { "Posters/\(id)" }
}
