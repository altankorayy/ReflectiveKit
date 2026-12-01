//
//  InAnAppEntry.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 29.11.2026.
//

import Foundation

struct InAnAppEntry: Identifiable, Sendable {
    let film: InAnAppFilm
    var progress: Double?

    var id: String { film.id }
}
