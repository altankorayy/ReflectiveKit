//
//  StudioEdgesRow.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import SwiftUI

struct StudioEdgesRow: View {

    @Binding var edges: Edge.Set

    private static let options: [StudioEdge] = [.top, .bottom, .leading, .trailing]

    var body: some View {
        V2TextPicker(
            label: "Edges",
            options: Self.options,
            animation: V2Motion.quick,
            isSelected: { edges.contains($0.set) },
            title: { $0.title },
            select: toggle
        )
    }

    private func toggle(_ edge: StudioEdge) {
        if edges.contains(edge.set) {
            edges.remove(edge.set)
        } else {
            edges.insert(edge.set)
        }
    }
}

private enum StudioEdge: Hashable {
    case top
    case bottom
    case leading
    case trailing

    var set: Edge.Set {
        switch self {
        case .top: .top
        case .bottom: .bottom
        case .leading: .leading
        case .trailing: .trailing
        }
    }

    var title: LocalizedStringKey {
        switch self {
        case .top: "Top"
        case .bottom: "Bottom"
        case .leading: "Leading"
        case .trailing: "Trailing"
        }
    }
}
