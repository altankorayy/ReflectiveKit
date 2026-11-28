//
//  ReflectionRegion.swift
//  ReflectiveKit
//
//  Created by Altan Koray Benli on 26.11.2026.
//

import SwiftUI

struct ReflectionRegion: View {

    let edges: Edge.Set
    let reach: Double

    var body: some View {
        let ramps = Self.ramps(for: edges)
        ZStack {
            if edges == .all {
                Rectangle()
            }
            ForEach(ramps.indices, id: \.self) { index in
                Self.ramp(from: ramps[index], reach: reach)
            }
        }
    }

    static func ramp(from start: UnitPoint, reach: Double) -> LinearGradient {
        LinearGradient(stops: fade, startPoint: start, endPoint: end(from: start, reach: reach))
    }

    nonisolated static func ramps(for edges: Edge.Set) -> [UnitPoint] {
        guard edges != .all else { return [] }
        let sides: [(Edge.Set, UnitPoint)] = [
            (.top, .top), (.bottom, .bottom), (.leading, .leading), (.trailing, .trailing)
        ]
        return sides.filter { edges.contains($0.0) }.map(\.1)
    }

    nonisolated static func end(from start: UnitPoint, reach: Double) -> UnitPoint {
        UnitPoint(
            x: start.x + (UnitPoint.center.x - start.x) * reach,
            y: start.y + (UnitPoint.center.y - start.y) * reach
        )
    }

    private static let fade: [Gradient.Stop] = [
        Gradient.Stop(color: Color(.sRGB, red: 0, green: 0, blue: 0, opacity: 1), location: 0),
        Gradient.Stop(color: Color(.sRGB, red: 0, green: 0, blue: 0, opacity: 0), location: 1)
    ]
}
