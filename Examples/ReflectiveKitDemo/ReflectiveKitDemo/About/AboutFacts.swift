//
//  AboutFacts.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import SwiftUI

struct AboutFacts: View {

    static let version = "0.1.0"

    static let repository: URL? = {
        var components = URLComponents()
        components.scheme = "https"
        components.host = "github.com"
        components.path = "/altankorayy/ReflectiveKit"
        return components.url
    }()

    var body: some View {
        VStack(spacing: 0) {
            AboutFactRow(label: "Version", value: Self.version)
            AboutFactRow(label: "Licence", value: "MIT")
            AboutFactRow(label: "Platforms", value: "iOS 17 and later")
            if let repository = Self.repository {
                AboutLinkRow(url: repository)
            }
        }
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(V2Surface.hairline)
                .frame(height: 1)
        }
    }
}
