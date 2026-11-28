//
//  ReflectiveModifiers.swift
//  ReflectiveKit
//
//  Created by Altan Koray Benli on 26.11.2026.
//

import SwiftUI

extension View {

    public func reflective(
        in shape: some InsettableShape = Capsule(),
        style: Reflection.Style? = nil
    ) -> some View {
        modifier(ReflectiveModifier(shape: shape, request: .edges(nil, style: style)))
    }

    public func reflective(
        _ edges: Edge.Set,
        in shape: some InsettableShape = Capsule(),
        style: Reflection.Style? = nil
    ) -> some View {
        modifier(ReflectiveModifier(shape: shape, request: .edges(edges, style: style)))
    }

    public func reflective(_ reflection: Reflection?, in shape: some InsettableShape = Capsule()) -> some View {
        modifier(ReflectiveModifier(shape: shape, request: .explicit(reflection)))
    }

    public func reflective(_ isEnabled: Bool, in shape: some InsettableShape = Capsule()) -> some View {
        modifier(ReflectiveModifier(shape: shape, request: .enabled(isEnabled)))
    }

    public func reflectionDefaults(_ reflection: Reflection) -> some View {
        environment(\.reflectionDefaults, reflection)
    }
}

enum ReflectionRequest: Sendable {
    case edges(Edge.Set?, style: Reflection.Style?)
    case explicit(Reflection?)
    case enabled(Bool)

    func resolved(defaults: Reflection) -> Reflection? {
        let reflection: Reflection? = switch self {
        case .edges(let edges, let style): defaults.edges(edges ?? defaults.edges).style(style ?? defaults.style)
        case .explicit(let reflection): reflection
        case .enabled(let isEnabled): isEnabled ? defaults : nil
        }
        return reflection.flatMap { $0.isVisible ? $0 : nil }
    }
}

private struct ReflectiveModifier<Surface: InsettableShape>: ViewModifier {

    let shape: Surface
    let request: ReflectionRequest

    @Environment(\.reflectionDefaults) private var defaults

    func body(content: Content) -> some View {
        content.overlay {
            if let reflection = request.resolved(defaults: defaults) {
                ReflectiveEdge(shape, reflection: reflection)
            }
        }
    }
}

private struct ReflectionDefaultsKey: EnvironmentKey {
    static let defaultValue = Reflection.rim
}

extension EnvironmentValues {

    var reflectionDefaults: Reflection {
        get { self[ReflectionDefaultsKey.self] }
        set { self[ReflectionDefaultsKey.self] = newValue }
    }
}
