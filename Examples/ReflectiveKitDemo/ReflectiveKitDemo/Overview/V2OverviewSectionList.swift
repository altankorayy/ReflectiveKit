//
//  V2OverviewSectionList.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import SwiftUI

struct V2OverviewSectionList: View {

    var body: some View {
        VStack(spacing: 0) {
            ForEach(V2Section.allCases) { section in
                NavigationLink(value: section) {
                    V2OverviewSectionRow(section: section)
                }
                .buttonStyle(.plain)
            }
        }
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(V2Surface.hairline)
                .frame(height: 1)
        }
    }
}
