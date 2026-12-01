//
//  V2TryItPage.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import SwiftUI

struct V2TryItPage: View {

    @Binding var isReflecting: Bool

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                V2PageHeader(title: "Try it", line: "Bring a colour close to the glass. The edge picks it up.")
                    .padding(.top, V2Space.s)
                V2TryItStage(isReflecting: isReflecting)
                    .aspectRatio(V2TryItLayout.aspect, contentMode: .fit)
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
