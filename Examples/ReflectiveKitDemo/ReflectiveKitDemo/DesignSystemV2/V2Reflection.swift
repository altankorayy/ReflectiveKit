//
//  V2Reflection.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import ReflectiveKit

enum V2Reflection {
    static let glass = Reflection.rim.lineWidth(2).bloom(opacity: 0.3)
    static let tabBar = glass.edges(.top)
}
