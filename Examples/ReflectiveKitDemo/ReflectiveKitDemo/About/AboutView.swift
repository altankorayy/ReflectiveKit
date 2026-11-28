//
//  AboutView.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import SwiftUI

struct AboutView: View {

    let openLab: (LabScene) -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    V2PageHeader(title: "About", line: "ReflectiveKit gives glass an edge that reflects.")
                        .padding(.top, V2Space.m)
                    AboutBlock(
                        title: "What it is",
                        text: "A small Swift package for SwiftUI and UIKit. Add one modifier, and the edge of your glass picks up the colours behind and around it, live."
                    )
                    .padding(.top, V2Space.xl)
                    AboutPipeline()
                        .padding(.top, V2Space.xl)
                    AboutBlock(
                        title: "App Store safe",
                        text: "Public API only. A standard blur view and SwiftUI colour filters do the work. No private classes, no selectors, no swizzling."
                    )
                    .padding(.top, V2Space.xl)
                    AboutFacts()
                        .padding(.top, V2Space.xl)
                    AboutBlock(
                        title: "Born in an IPTV app",
                        text: "The rim began on the tab bar and filter chips of an IPTV app by Altan Koray Benli, then was rebuilt on public API for any app."
                    )
                    .padding(.top, V2Space.xl)
                    if !DemoLaunch.isCapture {
                        NavigationLink(value: AboutDestination.diagnostics) {
                            AboutDiagnosticsRow()
                        }
                        .buttonStyle(.plain)
                        .padding(.top, V2Space.xxl)
                    }
                }
                .padding(.horizontal, V2Space.margin)
                .padding(.bottom, V2Space.xxl)
                .background {
                    ScrollDriver(offset: DemoLaunch.scrollOffset(for: .about))
                }
            }
            .scrollIndicators(.hidden)
            .background(V2Surface.canvas.ignoresSafeArea())
            .statusBarScrim()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: AboutDestination.self) { _ in
                DiagnosticsView(openLab: openLab)
            }
        }
    }
}

enum AboutDestination: Hashable {
    case diagnostics
}
