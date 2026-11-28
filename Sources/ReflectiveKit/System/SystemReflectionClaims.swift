//
//  SystemReflectionClaims.swift
//  ReflectiveKit
//
//  Created by Altan Koray Benli on 26.11.2026.
//

import Foundation

nonisolated struct SystemReflectionClaims: Sendable {

    private var claims: [(owner: ObjectIdentifier, reflection: Reflection, depth: Int)] = []

    init() {}

    var current: Reflection? {
        claims.enumerated()
            .max { ($0.element.depth, $0.offset) < ($1.element.depth, $1.offset) }?
            .element.reflection
    }

    var isEmpty: Bool { claims.isEmpty }

    func reflection(claimedBy owner: ObjectIdentifier) -> Reflection? {
        claims.first { $0.owner == owner }?.reflection
    }

    mutating func claim(_ reflection: Reflection?, by owner: ObjectIdentifier, depth: Int = 0) {
        if let index = claims.firstIndex(where: { $0.owner == owner }) {
            guard let reflection else {
                claims.remove(at: index)
                return
            }
            claims[index].reflection = reflection
            claims[index].depth = depth
            return
        }
        guard let reflection else { return }
        claims.append((owner, reflection, depth))
    }
}
