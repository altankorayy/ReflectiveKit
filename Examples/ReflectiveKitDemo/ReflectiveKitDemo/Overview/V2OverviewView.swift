//
//  V2OverviewView.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import SwiftUI

struct V2OverviewView: View {

    @Binding var path: [V2Section]
    @Binding var isReflecting: Bool

    private static let heroShare: CGFloat = 0.46

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    V2PageHeader(title: "ReflectiveKit", line: "Glass edges that catch the colour around them.")
                        .padding(.top, V2Space.m)
                    V2OverviewHero(isReflecting: isReflecting)
                        .containerRelativeFrame(.vertical) { length, _ in
                            min(max(length * Self.heroShare, 300), 480)
                        }
                        .padding(.top, V2Space.l)
                    V2ReflectionSwitch(isOn: $isReflecting)
                        .padding(.top, V2Space.s)
                    V2OverviewSectionList()
                        .padding(.top, V2Space.l)
                }
                .padding(.horizontal, V2Space.margin)
                .padding(.bottom, V2Space.xl)
                .background {
                    ScrollDriver(offset: DemoLaunch.scrollOffset(for: .overview))
                }
            }
            .scrollIndicators(.hidden)
            .background(V2Surface.canvas.ignoresSafeArea())
            .statusBarScrim()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: V2Section.self) { section in
                V2SectionScreen(section: section, isReflecting: $isReflecting)
            }
        }
    }
}
