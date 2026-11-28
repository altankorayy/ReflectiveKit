//
//  V2Motion.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import SwiftUI

enum V2Motion {
    static let quick = Animation.spring(response: 0.3, dampingFraction: 1)
    static let settle = Animation.spring(response: 0.5, dampingFraction: 1)
}
