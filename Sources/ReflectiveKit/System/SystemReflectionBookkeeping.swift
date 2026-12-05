//
//  SystemReflectionBookkeeping.swift
//  ReflectiveKit
//
//  Created by Altan Koray Benli on 26.11.2026.
//

import SwiftUI

nonisolated struct SystemReflectionSlots<Overlay: AnyObject> {

    private(set) var overlays: [Overlay] = []
    private var containers: [ObjectIdentifier?] = []
    private(set) var isPlacing = false
    private(set) var needsUninstall = false

    init() {}

    var mayPlace: Bool { !needsUninstall }

    mutating func beginPlacing() -> Bool {
        guard !isPlacing else { return false }
        isPlacing = true
        return true
    }

    mutating func endPlacing() -> Bool {
        isPlacing = false
        defer { needsUninstall = false }
        return needsUninstall
    }

    mutating func requestUninstall() -> Bool {
        guard isPlacing else { return true }
        needsUninstall = true
        return false
    }

    func shortfall(to count: Int) -> Int {
        max(0, count - overlays.count)
    }

    mutating func resize(to count: Int, adding fresh: [Overlay]) -> [Overlay] {
        var removed: [Overlay] = []
        while overlays.count > max(0, count) {
            removed.append(overlays.removeLast())
            containers.removeLast()
        }
        for overlay in fresh where overlays.count < count {
            overlays.append(overlay)
            containers.append(nil)
        }
        return removed
    }

    mutating func removeAll() -> [Overlay] {
        let removed = overlays
        overlays.removeAll()
        containers.removeAll()
        return removed
    }

    func overlay(at index: Int) -> Overlay? {
        overlays.indices.contains(index) ? overlays[index] : nil
    }

    mutating func moveContainer(at index: Int, to container: ObjectIdentifier?) -> Bool {
        guard containers.indices.contains(index) else { return false }
        let isReparenting = SystemReflectionPlacement.isReparenting(from: containers[index], to: container)
        containers[index] = container
        return isReparenting
    }
}

nonisolated enum SystemReflectionStacking: Hashable, Sendable {
    case keep
    case insertAboveBar
    case addToFront

    static let raisedDepth: CGFloat = 1

    static func action(overlayIndex: Int?, barIndex: Int?, barRaisesItself: Bool = false) -> SystemReflectionStacking {
        if barRaisesItself { return overlayIndex == nil ? .addToFront : .keep }
        guard let overlayIndex else { return barIndex == nil ? .addToFront : .insertAboveBar }
        guard let barIndex else { return .keep }
        return overlayIndex > barIndex ? .keep : .insertAboveBar
    }
}

nonisolated struct SystemReflectionRevalidation: Sendable {

    static let interval: TimeInterval = 0.25

    private(set) var checkedAt: TimeInterval = -.infinity

    init() {}

    mutating func isDue(now: TimeInterval) -> Bool {
        guard now - checkedAt >= Self.interval || now < checkedAt else { return false }
        checkedAt = now
        return true
    }

    mutating func force(now: TimeInterval) -> Bool {
        guard checkedAt != now else { return false }
        checkedAt = now
        return true
    }
}

nonisolated struct SystemReflectionBackoff: Sendable {

    let initial: Duration
    let limit: Duration
    private(set) var current: Duration

    init(initial: Duration, limit: Duration) {
        self.initial = initial
        self.limit = max(initial, limit)
        current = initial
    }

    mutating func next() -> Duration {
        let delay = current
        current = min(current * 2, limit)
        return delay
    }

    mutating func reset() {
        current = initial
    }
}

nonisolated enum SystemReflectionRequest: Equatable, Sendable {
    case defaults(edges: Edge.Set?)
    case explicit(Reflection?)

    func resolved(defaults: Reflection) -> Reflection? {
        switch self {
        case .defaults(let edges): edges.map { defaults.edges($0) } ?? defaults
        case .explicit(let reflection): reflection
        }
    }
}
