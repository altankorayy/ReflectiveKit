//
//  LabView.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 26.11.2026.
//

import SwiftUI

enum LabScene: String, CaseIterable, Identifiable, Sendable {
    case tabView
    case toolbar
    case uikitTabBar
    case uikitBarItems
    case scrollHost

    var id: String { rawValue }

    var title: String {
        switch self {
        case .tabView: "SwiftUI TabView"
        case .toolbar: "SwiftUI toolbar items"
        case .uikitTabBar: "UITabBarController"
        case .uikitBarItems: "UIBarButtonItem"
        case .scrollHost: "Scroll hosts"
        }
    }

    var detail: String {
        switch self {
        case .tabView: ".reflectiveTabBar() over a scrolling grid"
        case .toolbar: ".reflectiveBarItem() on leading, principal and trailing items"
        case .uikitTabBar: "tabBarReflection on a UIKit tab bar"
        case .uikitBarItems: "reflection on system and custom-view bar items"
        case .scrollHost: "addReflection() on a UITableView and a UIScrollView"
        }
    }

    var symbol: String {
        switch self {
        case .tabView: "dock.rectangle"
        case .toolbar: "menubar.rectangle"
        case .uikitTabBar: "rectangle.split.3x1.fill"
        case .uikitBarItems: "button.horizontal.top.press.fill"
        case .scrollHost: "list.bullet.rectangle"
        }
    }
}

struct LabSection: View {

    let open: (LabScene) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: V2Space.m) {
            AboutBlock(
                title: "Lab",
                text: "The scenes used to verify the system integrations. Each one also opens straight from the -lab launch argument."
            )
            VStack(spacing: 0) {
                ForEach(LabScene.allCases) { scene in
                    Button {
                        open(scene)
                    } label: {
                        HStack(spacing: 14) {
                            Image(systemName: scene.symbol)
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundStyle(V2Ink.primary)
                                .frame(width: 32, height: 32)
                                .background(Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 9, style: .continuous))
                            VStack(alignment: .leading, spacing: 2) {
                                Text(scene.title)
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundStyle(.primary)
                                Text(scene.detail)
                                    .font(.system(size: 13))
                                    .foregroundStyle(.secondary)
                                    .multilineTextAlignment(.leading)
                            }
                            Spacer(minLength: 8)
                            Image(systemName: "chevron.right")
                                .font(.system(size: 13, weight: .semibold))
                                .foregroundStyle(.tertiary)
                        }
                        .padding(14)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    if scene != LabScene.allCases.last {
                        Divider().padding(.leading, 60)
                    }
                }
            }
            .background(V2Surface.raised, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .v2Hairline(RoundedRectangle(cornerRadius: 22, style: .continuous))
        }
    }
}

struct LabSceneHost: View {

    let scene: LabScene

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        content
            .preferredColorScheme(SystemDemoConfig.colorScheme ?? .dark)
            .overlay(alignment: .bottom) {
                Button {
                    dismiss()
                } label: {
                    Label("Close Lab", systemImage: "xmark")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 18)
                        .frame(height: 44)
                        .background(Color.black.opacity(0.75), in: Capsule())
                }
                .buttonStyle(.plain)
                .padding(.bottom, scene.hasTabBar ? 104 : 28)
            }
    }

    @ViewBuilder
    private var content: some View {
        switch scene {
        case .tabView: SystemTabViewScene()
        case .toolbar: ToolbarItemScene()
        case .uikitTabBar: UIKitTabBarScene().ignoresSafeArea()
        case .uikitBarItems: UIKitBarItemScene().ignoresSafeArea()
        case .scrollHost: ScrollHostLabScene().ignoresSafeArea()
        }
    }
}

private extension LabScene {

    var hasTabBar: Bool {
        self == .tabView || self == .uikitTabBar
    }
}
