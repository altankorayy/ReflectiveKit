//
//  DiagnosticsView.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 26.11.2026.
//

import SwiftUI

struct DiagnosticsView: View {

    let openLab: (LabScene) -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: V2Space.xl) {
                LabSection(open: openLab)
                AboutBlock(
                    title: "System scenes",
                    text: "Standalone scenes open with -scene system-tabview, system-toolbar, system-uikit-tabbar or system-uikit-baritem."
                )
            }
            .padding(.horizontal, V2Space.margin)
            .padding(.top, V2Space.m)
            .padding(.bottom, 120)
        }
        .background(V2Surface.canvas.ignoresSafeArea())
        .statusBarScrim()
        .navigationTitle("Diagnostics")
        .navigationBarTitleDisplayMode(.inline)
    }
}
