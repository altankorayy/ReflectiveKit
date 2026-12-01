//
//  V2TextRole.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import SwiftUI

enum V2TextRole: Sendable {
    case display
    case title
    case headline
    case body
    case subheadline
    case control
    case footnote
    case index

    fileprivate var size: CGFloat {
        switch self {
        case .display: 34
        case .title: 22
        case .headline, .body: 17
        case .subheadline, .control: 15
        case .footnote, .index: 13
        }
    }

    fileprivate var weight: Font.Weight {
        switch self {
        case .display: .bold
        case .title, .headline: .semibold
        case .control, .index: .medium
        case .body, .subheadline, .footnote: .regular
        }
    }

    fileprivate var tracking: CGFloat {
        switch self {
        case .display: -0.8
        case .title: -0.4
        case .headline: -0.2
        case .index: 0.4
        default: 0
        }
    }

    fileprivate var textStyle: Font.TextStyle {
        switch self {
        case .display: .largeTitle
        case .title: .title2
        case .headline: .headline
        case .body: .body
        case .subheadline, .control: .subheadline
        case .footnote, .index: .footnote
        }
    }

    fileprivate var design: Font.Design {
        self == .index ? .monospaced : .default
    }
}

private struct V2TextRoleModifier: ViewModifier {

    let role: V2TextRole
    @ScaledMetric private var size: CGFloat

    init(role: V2TextRole) {
        self.role = role
        _size = ScaledMetric(wrappedValue: role.size, relativeTo: role.textStyle)
    }

    func body(content: Content) -> some View {
        content
            .font(.system(size: size, weight: role.weight, design: role.design).monospacedDigit())
            .tracking(role.tracking)
    }
}

extension View {

    func v2Text(_ role: V2TextRole) -> some View {
        modifier(V2TextRoleModifier(role: role))
    }
}
