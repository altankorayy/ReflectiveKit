//
//  ReadmeSnippetTests.swift
//  ReflectiveKit
//
//  Created by Altan Koray Benli on 26.11.2026.
//

import ReflectiveKit
import SwiftUI

// MARK: - Quick start

private struct MiniPlayer: View {

    var body: some View {
        HStack {
            Image(systemName: "music.note")
            Text("Midnight Drive")
            Spacer()
            Image(systemName: "pause.fill")
        }
        .padding(.horizontal, 20)
        .frame(height: 62)
        .reflective(.top)
        .background(.ultraThinMaterial, in: Capsule())
    }
}

// MARK: - Edges, shapes and styles

@MainActor
private enum ReadmeEdgesAndShapes {

    @ViewBuilder
    static func snippet(isSelected: Bool, showsRim: Bool) -> some View {
        Text("Top only").reflective(.top)
        Text("Card").reflective([.top, .leading], in: .rect(cornerRadius: 22))
        Image(systemName: "heart.fill").reflective(.top, in: Circle())
        Text("Selected").reflective(.bottom, style: .solid)
        Text("Pressed").reflective(.bottom, style: .solid(.black))

        Text("Bold").reflective(bold, in: .rect(cornerRadius: 28))
        Text("Chip").reflective(isSelected ? .solid().edges(.bottom) : .rim.edges(.bottom))
        Text("Toggle").reflective(showsRim)
        Text("Off").reflective(nil)
    }

    static let bold = Reflection.rim
        .edges([.top, .leading])
        .lineWidth(3)
        .bloom(width: 14, opacity: 0.7)
        .saturation(3.5)
}

// MARK: - Customisation

@MainActor
private enum ReadmeCustomisation {

    static let softer = Reflection.rim
        .sampleRadius(20)
        .sampleOutset(40)
        .contrast(1.8)
        .brightness(nil)
        .intensity(0.8)

    static let stronger = Reflection.rim
        .sampling(Reflection.Sampling(radius: 24, saturation: 3))
        .bloom(.lightGlint)
        .edgeReach(0.6)
        .blendMode(.screen)

    static let glints = Reflection.rim
        .lighting(Reflection.Lighting(peak: 1, range: 280))

    static let memberwise = Reflection(edges: .bottom, lineWidth: 2, intensity: 0.8)

    static let lightsOnly = Reflection.rim.sampling(false)

    static func defaults(_ content: some View) -> some View {
        content.reflectionDefaults(.rim.lineWidth(2).saturation(3))
    }

    static var standalone: some View {
        RoundedRectangle(cornerRadius: 20)
            .fill(.black.opacity(0.3))
            .overlay { ReflectiveEdge(RoundedRectangle(cornerRadius: 20)) }
    }
}

// MARK: - Light sources

private struct Stage: View {

    var body: some View {
        ZStack {
            Circle()
                .fill(.pink)
                .frame(width: 40, height: 40)
                .offset(x: -120, y: -80)
                .reflectionLight(.pink)
            Text("Panel")
                .frame(width: 200, height: 120)
                .reflective(.rim.edges([.top, .leading]).sampling(false).lineWidth(2), in: .rect(cornerRadius: 24))
                .background(.ultraThinMaterial, in: .rect(cornerRadius: 24))
        }
        .reflectionLighting()
    }
}

// MARK: - Light from around

private struct LightFromAround: View {

    var body: some View {
        VStack(spacing: 12) {
            Text("Live")
                .padding(.horizontal, 16)
                .frame(height: 38)
                .reflective(.bottom)
                .background(.ultraThinMaterial, in: Capsule())
                .zIndex(1)
            Image("featured")
                .resizable()
                .aspectRatio(16 / 9, contentMode: .fit)
        }
    }
}

#if os(iOS)
import UIKit

// MARK: - Liquid Glass

private struct ChipSurface: ViewModifier {

    func body(content: Content) -> some View {
        if #available(iOS 26, *) {
            content.glassEffect(.regular, in: Capsule())
        } else {
            content.background(.ultraThinMaterial, in: Capsule())
        }
    }
}

private struct FilterChip: View {

    var body: some View {
        Text("Live")
            .padding(.horizontal, 16)
            .frame(height: 38)
            .reflective(.bottom)
            .modifier(ChipSurface())
    }
}

// MARK: - UIKit

@MainActor
private enum ReadmeUIKit {

    static func automaticCorners() {
        let tile = UIView()
        tile.layer.cornerRadius = 28
        tile.layer.cornerCurve = .continuous
        tile.addReflection(.rim.edges(.top))

        tile.reflectionView?.reflection = .solid().edges(.top)
        tile.removeReflection()
    }

    static func shapes(badge: UIView, avatar: UIView, panel: UIView, ticket: UIView) {
        badge.addReflection(.rim.edges(.bottom), shape: .capsule)
        avatar.addReflection(.rim.edges(.top), shape: .circle)
        panel.addReflection(.rim.edges(.top), shape: .rect(cornerRadius: 16))
        ticket.addReflection(.rim.edges([.top, .leading]), shape: .shape(UnevenRoundedRectangle(topLeadingRadius: 16, bottomTrailingRadius: 16)))
    }

    static func glass() {
        if #available(iOS 26, *) {
            let glass = UIVisualEffectView(effect: UIGlassEffect(style: .clear))
            glass.cornerConfiguration = .corners(radius: .fixed(26))
            glass.addReflection(.rim.edges(.top))
        }
    }

    static func standalone(card: UIView, container: UIView) {
        let rim = ReflectionView(reflection: .rim.edges(.bottom), shape: .automatic)
        rim.cornerSourceView = card
        rim.frame = card.frame
        container.addSubview(rim)
    }

    static func barItems(navigationItem: UINavigationItem, pillView: UIView) {
        let share = UIBarButtonItem(systemItem: .action)
        share.reflection = .rim

        let pill = UIBarButtonItem(customView: pillView)
        if #available(iOS 26, *) {
            pill.hidesSharedBackground = true
        }
        pill.reflection = .rim

        navigationItem.rightBarButtonItems = [share, pill]
    }

    static func tabBar() {
        let tabs = UITabBarController()
        tabs.tabBarReflection = .rim.edges(.top)
    }

    static func support(_ traitCollection: UITraitCollection) -> [Bool] {
        let tabBar = ReflectiveSystem.isSupported(.tabBar, in: traitCollection)
        let platters = ReflectiveSystem.isSupported(.barItems, in: traitCollection)
        let fromKeyWindow = ReflectiveSystem.isSupported(.tabBar)
        return [tabBar, platters, fromKeyWindow]
    }
}

// MARK: - Hero

@available(iOS 26, *)
private struct HeroSnippet: View {

    var body: some View {
        MiniPlayer()
            .reflective(.top)
            .glassEffect(.clear, in: Capsule())
    }
}

// MARK: - System components

private struct RootTabs: View {

    var body: some View {
        TabView {
            Text("Home").tabItem { Label("Home", systemImage: "house") }
            Text("Search").tabItem { Label("Search", systemImage: "magnifyingglass") }
        }
        .reflectiveTabBar()
    }
}

private struct LibraryTabs: View {

    var body: some View {
        TabView {
            NavigationStack {
                List {
                    NavigationLink("Now Playing") { NowPlayingPage() }
                }
            }
            .tabItem { Label("Library", systemImage: "square.stack") }
        }
        .reflectiveTabBar()
    }
}

private struct NowPlayingPage: View {

    var body: some View {
        Text("Now Playing")
            .reflectiveTabBar(.rim.edges(.top).saturation(3.5))
    }
}

private struct QuietPage: View {

    var body: some View {
        Text("Quiet")
            .reflectiveTabBar(.rim.edges(.top).intensity(0))
    }
}

private struct IconBarItem: View {

    var body: some View {
        Button {} label: { Image(systemName: "bell") }
            .reflectiveBarItem(in: Circle())
    }
}

private struct Library: View {

    var body: some View {
        NavigationStack {
            List { Text("Row") }
                .navigationTitle("Library")
                .toolbar {
                    ToolbarItemGroup(placement: .topBarTrailing) {
                        Button {} label: { Image(systemName: "plus") }
                            .reflectiveBarItem()
                        Button {} label: { Image(systemName: "ellipsis") }
                            .reflectiveBarItem()
                    }
                }
        }
    }
}

@available(iOS 26, *)
private struct LiveToolbar: View {

    var body: some View {
        NavigationStack {
            List { Text("Row") }
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) {
                        Button {} label: {
                            Label("Live", systemImage: "dot.radiowaves.left.and.right")
                                .labelStyle(.titleAndIcon)
                                .fixedSize()
                                .padding(.horizontal, 14)
                                .frame(height: 36)
                                .background(.black.opacity(0.35), in: Capsule())
                        }
                        .buttonStyle(.plain)
                        .reflectiveBarItem()
                    }
                    .sharedBackgroundVisibility(.hidden)
                }
        }
    }
}
#endif
