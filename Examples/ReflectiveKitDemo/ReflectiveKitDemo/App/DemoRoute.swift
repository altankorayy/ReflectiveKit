//
//  DemoRoute.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 26.11.2026.
//

import Foundation

enum DemoRoute: Equatable, Sendable {
    case overview
    case studio
    case about
    case section(V2Section)

    init?(argument: String) {
        switch argument {
        case "overview": self = .overview
        case "studio": self = .studio
        case "about": self = .about
        default:
            guard argument.hasPrefix("section:"),
                  let section = V2Section(rawValue: String(argument.dropFirst("section:".count)))
            else { return nil }
            self = .section(section)
        }
    }

    var tab: DemoTab {
        switch self {
        case .overview, .section: .overview
        case .studio: .studio
        case .about: .about
        }
    }

    var sectionPath: [V2Section] {
        if case .section(let section) = self { [section] } else { [] }
    }
}
