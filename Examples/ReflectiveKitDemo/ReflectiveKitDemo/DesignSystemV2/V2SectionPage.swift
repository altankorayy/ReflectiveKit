//
//  V2SectionPage.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import SwiftUI

struct V2SectionPage<Stage: View, Controls: View>: View {

    let title: LocalizedStringKey
    let line: LocalizedStringKey
    @Binding var isReflecting: Bool
    @ViewBuilder let stage: Stage
    @ViewBuilder let controls: Controls

    @State private var headerHeight: CGFloat = 100
    @State private var controlsHeight: CGFloat = 0

    private static var switchHeight: CGFloat { 44 }
    private static var bottomClearance: CGFloat { 12 }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                V2PageHeader(title: title, line: line)
                    .padding(.top, V2Space.s)
                    .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { headerHeight = $0 }
                stage
                    .containerRelativeFrame(.vertical) { length, _ in
                        let fit = length - V2Space.s - headerHeight - V2Space.l - V2Space.s
                            - Self.switchHeight - controlsHeight - Self.bottomClearance
                        return min(max(fit, 380), 640)
                    }
                    .padding(.top, V2Space.l)
                V2ReflectionSwitch(isOn: $isReflecting)
                    .padding(.top, V2Space.s)
                controls
                    .frame(maxWidth: .infinity)
                    .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { controlsHeight = $0 }
            }
            .padding(.horizontal, V2Space.margin)
            .padding(.bottom, V2Space.m)
        }
        .scrollIndicators(.hidden)
        .scrollBounceBehavior(.basedOnSize)
        .background(V2Surface.canvas.ignoresSafeArea())
        .navigationBarTitleDisplayMode(.inline)
    }
}

extension V2SectionPage where Controls == EmptyView {

    init(
        title: LocalizedStringKey,
        line: LocalizedStringKey,
        isReflecting: Binding<Bool>,
        @ViewBuilder stage: () -> Stage
    ) {
        self.init(title: title, line: line, isReflecting: isReflecting, stage: stage, controls: { EmptyView() })
    }
}
