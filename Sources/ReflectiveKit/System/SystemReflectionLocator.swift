//
//  SystemReflectionLocator.swift
//  ReflectiveKit
//
//  Created by Altan Koray Benli on 26.11.2026.
//

#if os(iOS)
import UIKit

struct SystemReflectionTarget {
    let view: UIView
    let surface: SystemReflectionSurface
    var visibility: CGFloat = 1
    var requiresLowerHalf = true
}

struct SystemReflectionLocation {
    let bar: UIView
    let targets: [SystemReflectionTarget]
    let yieldsToTouches: Bool
    var isTransitioning = false
}

@MainActor
enum SystemReflectionLocator {

    static let platterMarker = "PlatterView"
    static let barBackgroundMarker = "BarBackground"
    static let itemPlatterMarkers = ["GlassInteractionView", "PlatterView"]
    static let itemWrapperMarker = "ItemWrapperView"
    static let platterGlassMarker = "PlatterGlassView"
    static let tabBarMarker = "TabBar"
    static let ancestorLimit = 16

    static var layout: SystemReflectionLayout {
        SystemReflectionLayout.layout(majorVersion: ProcessInfo.processInfo.operatingSystemVersion.majorVersion)
    }

    static var supportsItemPlatters: Bool {
        SystemReflectionLayout.supportsItemPlatters(
            majorVersion: ProcessInfo.processInfo.operatingSystemVersion.majorVersion,
            isMac: SystemReflectionPlatform.isMac
        )
    }

    static func locate(_ component: ReflectiveSystem.Component, in controller: UIViewController) -> SystemReflectionLocation? {
        switch component {
        case .tabBar:
            guard let tabs = controller as? UITabBarController,
                  ReflectiveSystem.isSupported(.tabBar, in: tabs.traitCollection)
            else { return nil }
            return tabBar(of: tabs)
        case .barItems:
            return nil
        }
    }

    private static func tabBar(of tabs: UITabBarController) -> SystemReflectionLocation? {
        let bar = tabs.tabBar
        guard bar.window != nil, !bar.isHidden, !isTabBarHidden(in: tabs) else { return nil }
        switch layout {
        case .glass:
            let platters = bar.subviews.filter { matches($0, platterMarker) }
            guard let platter = platters.first else { return nil }
            return SystemReflectionLocation(
                bar: bar,
                targets: [SystemReflectionTarget(view: platter, surface: .capsule)],
                yieldsToTouches: true
            )
        case .flat:
            guard let background = bar.subviews.first(where: { matches($0, barBackgroundMarker) }) else { return nil }
            return SystemReflectionLocation(
                bar: bar,
                targets: [flatTarget(background)],
                yieldsToTouches: false
            )
        }
    }

    private static func isTabBarHidden(in tabs: UITabBarController) -> Bool {
        guard #available(iOS 18, *) else { return false }
        return tabs.isTabBarHidden
    }

    private static func flatTarget(_ background: UIView) -> SystemReflectionTarget {
        SystemReflectionTarget(
            view: background,
            surface: .rectangle,
            visibility: SystemReflectionPlacement.visibility(of: background.subviews.map { node($0, depth: 2) })
        )
    }

    private static func node(_ view: UIView, depth: Int) -> SystemReflectionNode {
        SystemReflectionNode(
            isHidden: view.isHidden,
            opacity: (view.layer.presentation() ?? view.layer).opacity,
            children: depth > 0 ? view.subviews.map { node($0, depth: depth - 1) } : []
        )
    }

    // MARK: - Bar item platters

    static func itemPlatter(above start: UIView) -> UIView? {
        guard supportsItemPlatters else { return nil }
        var current = start.superview
        var steps = 0
        while let view = current, steps < ancestorLimit, !(view is UINavigationBar), !(view is UIToolbar), !(view is UIWindow) {
            let name = String(describing: type(of: view))
            if !name.contains(tabBarMarker), itemPlatterMarkers.contains(where: { name.contains($0) }),
               SystemReflectionPlacement.isPlatterSized(view.bounds.size), bar(of: view) != nil {
                return view
            }
            current = view.superview
            steps += 1
        }
        return nil
    }

    static func sharesGlass(_ platter: UIView, with start: UIView) -> Bool {
        var current: UIView? = start
        var content: CGRect?
        while let view = current, view !== platter {
            if matches(view, platterGlassMarker), view.layer.cornerRadius <= 0 { return false }
            if content == nil, matches(view, itemWrapperMarker) {
                content = view.convert(view.bounds, to: platter)
            }
            current = view.superview
        }
        guard let content else { return false }
        return SystemReflectionPlacement.hasSharedGlass(content: content, in: platter.bounds)
    }

    static func bar(of view: UIView) -> UIView? {
        var current = view.superview
        var steps = 0
        while let candidate = current, steps < ancestorLimit {
            if candidate is UINavigationBar || candidate is UIToolbar { return candidate }
            current = candidate.superview
            steps += 1
        }
        return nil
    }

    static func barHost(of platter: UIView) -> UIView? {
        bar(of: platter)?.superview
    }

    static func platterLocation(of platter: UIView) -> SystemReflectionLocation? {
        guard platter.window != nil, supportsItemPlatters,
              SystemReflectionPlacement.isPlatterSized(platter.bounds.size),
              let bar = bar(of: platter), !bar.isHidden
        else { return nil }
        let navigation = sequence(first: bar as UIResponder) { $0.next }.lazy.compactMap { $0 as? UINavigationController }.first
        return SystemReflectionLocation(
            bar: bar,
            targets: [SystemReflectionTarget(view: platter, surface: .capsule, requiresLowerHalf: false)],
            yieldsToTouches: true,
            isTransitioning: navigation?.transitionCoordinator != nil
        )
    }

    static func child(of host: UIView, containing view: UIView) -> UIView? {
        var current: UIView? = view
        while let step = current {
            if step.superview === host { return step }
            current = step.superview
        }
        return nil
    }

    static func matches(_ view: UIView, _ marker: String) -> Bool {
        String(describing: type(of: view)).contains(marker)
    }

    static func chain(from view: UIView, below host: UIView) -> [SystemReflectionLayer]? {
        var layers: [SystemReflectionLayer] = []
        var current: UIView? = view
        while let step = current, step !== host {
            layers.append(SystemReflectionLayer(
                isHidden: step.isHidden,
                opacity: (step.layer.presentation() ?? step.layer).opacity
            ))
            current = step.superview
        }
        return current === host ? layers : nil
    }
}
#endif
