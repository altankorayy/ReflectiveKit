//
//  V2TryItPage.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import SwiftUI

struct V2TryItPage: View {

    @Binding var isReflecting: Bool

    private static let stageAspect: CGFloat = 1

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                V2PageHeader(title: "Try it", line: "Drag a colour under the glass. The edge follows it.")
                    .padding(.top, V2Space.s)
                V2TryItStage(isReflecting: isReflecting)
                    .aspectRatio(Self.stageAspect, contentMode: .fit)
                    .frame(maxWidth: 520)
                    .frame(maxWidth: .infinity)
                    .padding(.top, V2Space.l)
                V2ReflectionSwitch(isOn: $isReflecting)
                    .padding(.top, V2Space.s)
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
