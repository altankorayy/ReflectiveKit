//
//  InAnAppRow.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 29.11.2026.
//

import Foundation

struct InAnAppRow: Identifiable, Sendable {
    let id: String
    let title: LocalizedStringResource
    let style: InAnAppRowStyle
    let entries: [InAnAppEntry]
}
