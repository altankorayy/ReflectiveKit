//
//  SystemScenes.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 26.11.2026.
//

import ReflectiveKit
import SwiftUI
import UIKit

struct SystemSceneRoot: View {

    var body: some View {
        Group {
            switch SystemDemoConfig.scene {
            case "system-toolbar": ToolbarItemScene()
            case "system-uikit-tabbar": UIKitTabBarScene().ignoresSafeArea()
            case "system-uikit-baritem": UIKitBarItemScene().ignoresSafeArea()
            default: SystemTabViewScene()
            }
        }
        .background(SystemAutoScroller().frame(width: 0, height: 0))
        .onAppear {
            LabLog.write("launch scene=\(SystemDemoConfig.scene) os=\(UIDevice.current.systemVersion) tab=\(ReflectiveSystem.isSupported(.tabBar))")
            HierarchyDump.schedule()
        }
        .task {
            try? await Task.sleep(for: .seconds(1.5))
            LabLog.write("settled")
        }
    }
}

// MARK: - SwiftUI TabView

struct SystemTabViewScene: View {

    @State private var selection = 0
    @State private var path: [Int] = []
    @State private var isReflecting = SystemDemoConfig.reflects
    @State private var hidesBar = SystemDemoConfig.hidesBar

    var body: some View {
        TabView(selection: $selection) {
            NavigationStack(path: $path) {
                ScrollView { ColorfulGrid() }
                    .navigationTitle("Tab bar")
                    .navigationDestination(for: Int.self) { value in
                        ScrollView { ColorfulGrid(rows: 20) }
                            .navigationTitle("Pushed \(value)")
                            .toolbar(SystemDemoConfig.pushHidesBar ? .hidden : .automatic, for: .tabBar)
                    }
                    .toolbar(hidesBar ? .hidden : .automatic, for: .tabBar)
                    .toolbar {
                        if SystemDemoConfig.showsItems {
                            ToolbarItemGroup(placement: .topBarTrailing) {
                                Button {} label: { Image(systemName: "plus") }
                                    .reflectiveBarItem(.rim.edges(.bottom))
                                Button {} label: { Image(systemName: "ellipsis") }
                                    .reflectiveBarItem(.rim.edges(.bottom))
                            }
                        }
                    }
                    .reflectiveTabBar(isReflecting && !SystemDemoConfig.appliesOutside ? .rim.edges(.top) : nil)
            }
            .tabItem { Label("Home", systemImage: "house.fill") }
            .tag(0)
            ScrollView { ColorfulGrid() }
                .tabItem { Label("Live", systemImage: "play.tv.fill") }
                .tag(1)
            ScrollView { ColorfulGrid() }
                .tabItem { Label("Search", systemImage: "magnifyingglass") }
                .tag(2)
        }
        .reflectiveTabBar(isReflecting && SystemDemoConfig.appliesOutside ? .rim.edges(.top) : nil)
        .task { await runScript() }
    }

    private func runScript() async {
        await SystemScript.run { step in
            switch step {
            case .push: path.append(1)
            case .pop: path.removeAll()
            case .remove: isReflecting = false
            case .hide: hidesBar = true
            }
        }
    }
}

// MARK: - Script

enum SystemScript {

    enum Step: Sendable {
        case push
        case pop
        case remove
        case hide
    }

    @MainActor
    static func run(_ perform: @MainActor (Step) -> Void) async {
        let steps: [(Double, Step)] = [
            SystemDemoConfig.pushAfter.map { ($0, Step.push) },
            SystemDemoConfig.popAfter.map { ($0, Step.pop) },
            SystemDemoConfig.removeAfter.map { ($0, Step.remove) },
            SystemDemoConfig.hideAfter.map { ($0, Step.hide) }
        ].compactMap { $0 }.sorted { $0.0 < $1.0 }
        var elapsed = 0.0
        for (time, step) in steps {
            try? await Task.sleep(for: .seconds(time - elapsed))
            elapsed = time
            LabLog.write("script \(step)")
            perform(step)
        }
    }
}

// MARK: - UIKit

struct UIKitTabBarScene: UIViewControllerRepresentable {

    func makeUIViewController(context: Context) -> UITabBarController {
        let tabs = UITabBarController()
        let symbols = [("Home", "house.fill"), ("Live", "play.tv.fill"), ("Search", "magnifyingglass")]
        tabs.viewControllers = symbols.map { title, symbol in
            let content = UIKitGridController()
            content.title = title
            if SystemDemoConfig.showsItems {
                let add = UIBarButtonItem(systemItem: .add)
                let more = UIBarButtonItem(image: UIImage(systemName: "ellipsis"), style: .plain, target: nil, action: nil)
                [add, more].forEach { $0.reflection = .rim.edges(.bottom) }
                content.navigationItem.rightBarButtonItems = [more, add]
            }
            let navigation = UINavigationController(rootViewController: content)
            navigation.tabBarItem = UITabBarItem(title: title, image: UIImage(systemName: symbol), tag: 0)
            return navigation
        }
        tabs.overrideUserInterfaceStyle = SystemDemoConfig.scheme
        if SystemDemoConfig.reflects { tabs.tabBarReflection = .rim.edges(.top) }
        Task { @MainActor [weak tabs] in
            await SystemScript.run { step in
                guard let tabs, let navigation = tabs.selectedViewController as? UINavigationController else { return }
                switch step {
                case .push:
                    let pushed = UIKitGridController()
                    pushed.title = "Pushed"
                    pushed.hidesBottomBarWhenPushed = SystemDemoConfig.pushHidesBar
                    navigation.pushViewController(pushed, animated: true)
                case .pop: navigation.popToRootViewController(animated: true)
                case .remove: tabs.tabBarReflection = nil
                case .hide:
                    if #available(iOS 18, *) { tabs.setTabBarHidden(true, animated: true) } else { tabs.tabBar.isHidden = true }
                }
            }
        }
        return tabs
    }

    func updateUIViewController(_ controller: UITabBarController, context: Context) {}
}

final class UIKitGridController: UIViewController {

    override func loadView() {
        view = ColorfulGridView()
        view.backgroundColor = .systemBackground
    }
}
