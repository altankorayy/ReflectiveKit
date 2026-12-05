//
//  SystemDemoSupport.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 26.11.2026.
//

import SwiftUI
import UIKit

enum SystemDemoConfig {

    static var defaults: UserDefaults { .standard }

    static var scene: String { defaults.string(forKey: "scene") ?? "" }
    static var isSystemScene: Bool { scene.hasPrefix("system-") }
    static var reflects: Bool { defaults.object(forKey: "reflect") == nil ? true : defaults.bool(forKey: "reflect") }
    static var hidesBar: Bool { defaults.bool(forKey: "hideBar") }
    static var pushAfter: Double? { seconds("push") }
    static var popAfter: Double? { seconds("pop") }
    static var removeAfter: Double? { seconds("remove") }
    static var hideAfter: Double? { seconds("hideLater") }
    static var dumpAfter: Double? { seconds("dump") }
    static var pushHidesBar: Bool { defaults.bool(forKey: "pushHidesBar") }
    static var showsItems: Bool { defaults.bool(forKey: "items") }
    static var appliesOutside: Bool { defaults.bool(forKey: "outside") }
    static var hidesSharedBackground: Bool { defaults.string(forKey: "shared") == "hidden" }
    static var scheme: UIUserInterfaceStyle {
        switch defaults.string(forKey: "scheme") {
        case "dark": .dark
        case "light": .light
        default: .unspecified
        }
    }

    static var colorScheme: ColorScheme? {
        switch defaults.string(forKey: "scheme") {
        case "dark": .dark
        case "light": .light
        default: nil
        }
    }

    private static func seconds(_ key: String) -> Double? {
        defaults.object(forKey: key) == nil ? nil : defaults.double(forKey: key)
    }
}

@MainActor
enum HierarchyDump {

    static func schedule(label: String = "") {
        guard let delay = SystemDemoConfig.dumpAfter else { return }
        Task { @MainActor in
            try? await Task.sleep(for: .seconds(delay))
            write(label: label)
        }
    }

    static func write(label: String) {
        guard let window = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .flatMap(\.windows)
            .first(where: \.isKeyWindow)
        else { return }
        var lines = ["# \(label) os=\(UIDevice.current.systemVersion) window=\(window.bounds)"]
        describe(window, in: window, depth: 0, into: &lines)
        let url = URL.documentsDirectory.appending(path: "hierarchy\(label).txt")
        try? lines.joined(separator: "\n").write(to: url, atomically: true, encoding: .utf8)
        LabLog.write("dumped \(url.lastPathComponent)")
    }

    private static func describe(_ view: UIView, in window: UIWindow, depth: Int, into lines: inout [String]) {
        let frame = view.convert(view.bounds, to: window)
        let name = String(describing: type(of: view))
        let flags = [
            view.isHidden ? "hidden" : nil,
            view.alpha < 1 ? String(format: "alpha=%.2f", view.alpha) : nil,
            view.layer.cornerRadius > 0 ? String(format: "r=%.1f", view.layer.cornerRadius) : nil,
            view.next is UIViewController ? "vc=\(String(describing: type(of: view.next!)))" : nil
        ].compactMap { $0 }.joined(separator: " ")
        let rect = String(format: "(%.1f %.1f; %.1f %.1f)", frame.minX, frame.minY, frame.width, frame.height)
        lines.append(String(repeating: "  ", count: depth) + "\(name) \(rect) \(flags)")
        let isContent = view is UIScrollView && !(view is UITextView) && view.subviews.count > 6
        guard !isContent, depth < 40 else {
            if !view.subviews.isEmpty {
                lines.append(String(repeating: "  ", count: depth + 1) + "… \(view.subviews.count) subviews")
            }
            return
        }
        for subview in view.subviews {
            describe(subview, in: window, depth: depth + 1, into: &lines)
        }
    }
}

struct ColorfulGrid: View {

    var rows = 40

    var body: some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)], spacing: 8) {
            ForEach(0..<rows * 2, id: \.self) { index in
                ColorfulTile(index: index)
                    .frame(height: 120)
            }
        }
        .padding(8)
    }
}

struct ColorfulTile: View {

    let index: Int

    var body: some View {
        let hue = Double(index % 12) / 12
        RoundedRectangle(cornerRadius: 14, style: .continuous)
            .fill(
                LinearGradient(
                    colors: [
                        Color(hue: hue, saturation: 0.9, brightness: 1),
                        Color(hue: (hue + 0.18).truncatingRemainder(dividingBy: 1), saturation: 0.95, brightness: 0.8)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .overlay(alignment: .bottomLeading) {
                Text("Tile \(index + 1)")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .padding(10)
            }
    }
}

final class ColorfulGridView: UIScrollView {

    init(rows: Int = 40) {
        super.init(frame: .zero)
        alwaysBounceVertical = true
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 8
        stack.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stack)
        for row in 0..<rows {
            let line = UIStackView()
            line.axis = .horizontal
            line.spacing = 8
            line.distribution = .fillEqually
            for column in 0..<2 {
                let tile = UIView()
                let hue = CGFloat((row * 2 + column) % 12) / 12
                tile.backgroundColor = UIColor(hue: hue, saturation: 0.9, brightness: 0.95, alpha: 1)
                tile.layer.cornerRadius = 14
                tile.layer.cornerCurve = .continuous
                tile.heightAnchor.constraint(equalToConstant: 120).isActive = true
                line.addArrangedSubview(tile)
            }
            stack.addArrangedSubview(line)
        }
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: contentLayoutGuide.topAnchor, constant: 8),
            stack.bottomAnchor.constraint(equalTo: contentLayoutGuide.bottomAnchor, constant: -8),
            stack.leadingAnchor.constraint(equalTo: frameLayoutGuide.leadingAnchor, constant: 8),
            stack.trailingAnchor.constraint(equalTo: frameLayoutGuide.trailingAnchor, constant: -8)
        ])
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

struct SystemAutoScroller: UIViewRepresentable {

    func makeUIView(context: Context) -> AutoScrollerView {
        AutoScrollerView()
    }

    func updateUIView(_ uiView: AutoScrollerView, context: Context) {}
}
