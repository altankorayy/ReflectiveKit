//
//  ToolbarItemScenes.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 26.11.2026.
//

import ReflectiveKit
import SwiftUI
import UIKit

// MARK: - SwiftUI toolbar items

struct ToolbarItemScene: View {

    @State private var path: [Int] = []
    @State private var isReflecting = SystemDemoConfig.reflects

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView { ColorfulGrid() }
                .navigationTitle("Toolbar")
                .navigationBarTitleDisplayMode(.inline)
                .modifier(ReflectiveToolbarItems(reflection: isReflecting ? .rim : nil))
                .navigationDestination(for: Int.self) { _ in
                    ScrollView { ColorfulGrid(rows: 20) }
                        .navigationTitle("Pushed")
                        .navigationBarTitleDisplayMode(.inline)
                        .toolbar {
                            ToolbarItem(placement: .topBarTrailing) {
                                Button {} label: { Image(systemName: "square.and.arrow.up") }
                                    .reflectiveBarItem(isReflecting ? .rim : nil)
                            }
                        }
                }
        }
        .task {
            await SystemScript.run { step in
                switch step {
                case .push: path.append(1)
                case .pop: path.removeAll()
                case .remove: isReflecting = false
                case .hide: break
                }
            }
        }
    }
}

private struct ReflectiveToolbarItems: ViewModifier {

    let reflection: Reflection?

    func body(content: Content) -> some View {
        if #available(iOS 26, *) {
            let leading: Visibility = SystemDemoConfig.hidesSharedBackground ? .hidden : .automatic
            content.toolbar {
                ToolbarItem(placement: .topBarLeading) { leadingItem }
                    .sharedBackgroundVisibility(leading)
                ToolbarItem(placement: .principal) { principalItem }
                ToolbarItemGroup(placement: .topBarTrailing) { trailingItems }
            }
        } else {
            content.toolbar {
                ToolbarItem(placement: .topBarLeading) { leadingItem }
                ToolbarItem(placement: .principal) { principalItem }
                ToolbarItemGroup(placement: .topBarTrailing) { trailingItems }
            }
        }
    }

    @ViewBuilder
    private var leadingItem: some View {
        if SystemDemoConfig.hidesSharedBackground {
            ToolbarPill(title: "Live", symbol: "dot.radiowaves.left.and.right")
                .reflectiveBarItem(reflection)
        } else {
            Button("Edit") {}
                .reflectiveBarItem(reflection)
        }
    }

    private var principalItem: some View {
        ToolbarPill(title: "Featured", symbol: "sparkles")
            .reflectiveBarItem(reflection)
    }

    @ViewBuilder
    private var trailingItems: some View {
        if UserDefaults.standard.string(forKey: "variant") == "native" {
            Button("Add", systemImage: "plus") {}
                .reflectiveBarItem(reflection)
            Button("More", systemImage: "ellipsis") {}
                .reflectiveBarItem(reflection)
        } else {
            Button {} label: { Image(systemName: "plus") }
                .reflectiveBarItem(reflection)
            Button {} label: { Image(systemName: "ellipsis") }
                .reflectiveBarItem(reflection)
        }
    }
}

private struct ToolbarPill: View {

    let title: String
    let symbol: String

    var body: some View {
        Button {} label: {
            HStack(spacing: 6) {
                Image(systemName: symbol)
                Text(title)
            }
            .fixedSize()
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(.white)
            .padding(.horizontal, 14)
            .frame(height: 36)
            .background(Color.black.opacity(0.35), in: .capsule)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - UIKit bar button items

struct UIKitBarItemScene: UIViewControllerRepresentable {

    func makeUIViewController(context: Context) -> UINavigationController {
        let content = UIKitGridController()
        content.title = "UIKit items"
        content.navigationItem.largeTitleDisplayMode = .never
        let live = UIBarButtonItem(customView: UIKitBarPill(title: "Live", symbol: "dot.radiowaves.left.and.right"))
        let add = UIBarButtonItem(systemItem: .add)
        let more = UIBarButtonItem(image: UIImage(systemName: "ellipsis"), style: .plain, target: nil, action: nil)
        content.navigationItem.leftBarButtonItem = live
        content.navigationItem.rightBarButtonItems = [more, add]
        if #available(iOS 26, *), SystemDemoConfig.hidesSharedBackground {
            live.hidesSharedBackground = true
        }
        let items = [live, add, more]
        if SystemDemoConfig.reflects {
            items.forEach { $0.reflection = .rim }
        }
        let navigation = UINavigationController(rootViewController: content)
        navigation.overrideUserInterfaceStyle = SystemDemoConfig.scheme
        Task { @MainActor [weak navigation] in
            await SystemScript.run { step in
                guard let navigation else { return }
                switch step {
                case .push:
                    let pushed = UIKitGridController()
                    pushed.title = "Pushed"
                    let share = UIBarButtonItem(systemItem: .action)
                    share.reflection = SystemDemoConfig.reflects ? .rim : nil
                    pushed.navigationItem.rightBarButtonItem = share
                    navigation.pushViewController(pushed, animated: true)
                case .pop: navigation.popToRootViewController(animated: true)
                case .remove: items.forEach { $0.reflection = nil }
                case .hide: break
                }
            }
        }
        return navigation
    }

    func updateUIViewController(_ controller: UINavigationController, context: Context) {}
}

final class UIKitBarPill: UIButton {

    init(title: String?, symbol: String) {
        super.init(frame: .zero)
        var configuration = UIButton.Configuration.plain()
        configuration.title = title
        configuration.image = UIImage(systemName: symbol)
        configuration.imagePadding = 6
        configuration.baseForegroundColor = .white
        let side: CGFloat = title == nil ? 6 : 12
        configuration.contentInsets = NSDirectionalEdgeInsets(top: 7, leading: side, bottom: 7, trailing: side)
        configuration.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { attributes in
            var attributes = attributes
            attributes.font = UIFont.systemFont(ofSize: 15, weight: .semibold)
            return attributes
        }
        self.configuration = configuration
        backgroundColor = UIColor.black.withAlphaComponent(0.35)
        layer.cornerRadius = 17
        layer.cornerCurve = .continuous
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
