//
//  DemoRoot.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 26.11.2026.
//

import ReflectiveKit
import SwiftUI

struct DemoRoot: View {

    var body: some View {
        if let step = DemoLaunch.pipelineStep.flatMap(PipelineStep.init(rawValue:)) {
            PipelineFullFrame(step: step)
                .statusBarHidden(DemoLaunch.isCapture)
                .persistentSystemOverlays(DemoLaunch.isCapture ? .hidden : .automatic)
                .preferredColorScheme(.dark)
        } else {
            DemoTabs()
        }
    }
}

private struct DemoTabs: View {

    @State private var tab = DemoLaunch.route.tab
    @State private var overviewPath = DemoLaunch.route.sectionPath
    @State private var isReflecting = DemoLaunch.startsReflecting
    @State private var labScene = DemoLaunch.lab

    var body: some View {
        TabView(selection: $tab) {
            V2OverviewView(path: $overviewPath, isReflecting: $isReflecting)
                .tabItem { Label("Overview", systemImage: "list.number") }
                .tag(DemoTab.overview)
            StudioView()
                .tabItem { Label("Studio", systemImage: "slider.horizontal.3") }
                .tag(DemoTab.studio)
            AboutView { labScene = $0 }
                .tabItem { Label("About", systemImage: "circle.hexagongrid.fill") }
                .tag(DemoTab.about)
        }
        .reflectiveTabBar(tabBarReflection)
        .measuresStatusBarInset()
        .tint(V2Ink.primary)
        .toggleFeedback(trigger: tab)
        .preferredColorScheme(.dark)
        .fullScreenCover(item: $labScene) { scene in
            LabSceneHost(scene: scene)
        }
    }

    private var tabBarReflection: Reflection? {
        tab == .overview && !isReflecting ? nil : V2Reflection.tabBar
    }
}
