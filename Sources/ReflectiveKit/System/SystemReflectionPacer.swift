//
//  SystemReflectionPacer.swift
//  ReflectiveKit
//
//  Created by Altan Koray Benli on 26.11.2026.
//

import Foundation

nonisolated struct SystemReflectionPacer: Sendable {

    enum Rate: Hashable, Sendable {
        case search
        case idle
        case settling

        var preferred: Float {
            switch self {
            case .search: 2
            case .idle: 15
            case .settling: 120
            }
        }

        var minimum: Float {
            switch self {
            case .search: 1
            case .idle: 10
            case .settling: 60
            }
        }

        var maximum: Float {
            switch self {
            case .search: 4
            case .idle: 20
            case .settling: 120
            }
        }
    }

    static let settlingWindow: TimeInterval = 0.7

    private(set) var settlesUntil: TimeInterval = 0

    init() {}

    mutating func searching() -> Rate {
        settlesUntil = 0
        return .search
    }

    mutating func tracking(isChanging: Bool, now: TimeInterval) -> Rate {
        if isChanging { settlesUntil = now + Self.settlingWindow }
        return now < settlesUntil ? .settling : .idle
    }
}
