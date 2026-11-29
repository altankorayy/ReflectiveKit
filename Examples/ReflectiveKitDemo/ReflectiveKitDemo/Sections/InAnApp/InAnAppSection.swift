//
//  InAnAppSection.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import SwiftUI

struct InAnAppSection: View {

    @Binding var isReflecting: Bool

    @State private var headerHeight: CGFloat = 100
    @State private var visibleTop: CGFloat = 0

    private static var tabBarOverlap: CGFloat { 104 }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                V2PageHeader(title: "In an app", line: "The chips and the player pick up colour from the posters around them.")
                    .padding(.top, V2Space.s)
                    .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { headerHeight = $0 }
                InAnAppStage(isReflecting: isReflecting, hiddenBottom: Self.tabBarOverlap, visibleTop: visibleTop)
                    .containerRelativeFrame(.vertical) { length, _ in
                        max(length - V2Space.s - headerHeight - V2Space.l + Self.tabBarOverlap, 520)
                    }
                    .padding(.top, V2Space.l)
                V2ReflectionSwitch(isOn: $isReflecting)
                    .padding(.top, V2Space.s)
            }
            .padding(.horizontal, V2Space.margin)
            .padding(.bottom, V2Space.m)
        }
        .defaultScrollAnchor(DemoLaunch.scrollOffset(for: .section(.inAnApp)) == nil ? .top : .bottom)
        .scrollIndicators(.hidden)
        .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).minY } action: { visibleTop = $0 }
        .background(V2Surface.canvas.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
    }
}
