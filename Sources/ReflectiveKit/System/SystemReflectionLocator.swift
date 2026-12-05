//
//  SystemReflectionLocator.swift
//  ReflectiveKit
//
//  Created by Altan Koray Benli on 26.11.2026.
//

#if os(iOS)
import SwiftUI
import UIKit

struct SystemReflectionTarget {
    let view: UIView
    let surface: SystemReflectionSurface
    var visibility: CGFloat = 1
    var requiresLowerHalf = true
    var home: VerticalEdge = .bottom
    var standsUpright: Bool?
}

struct SystemReflectionLocation {
    let bar: UIView
    let targets: [SystemReflectionTarget]
    let yieldsToTouches: Bool
    var isTransitioning = false
    var touchAnchor: UIView?
    var barRaisesItself = false
}

@MainActor
enum SystemReflectionLocator {

    static let platterMarker = "PlatterView"
    static let detachedPlatterMarker = "TabBarItemPlatterView"
    static let barBackgroundMarker = "BarBackground"
    static let itemPlatterMarkers = ["GlassInteractionView", "PlatterView"]
    static let itemWrapperMarkers = ["ItemWrapperView", "CorePlatformViewHost"]
    static let floatingBarMarker = "FloatingBarContainerView"
    static let verticalPocketMarker = "VerticalBarPocket"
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
            guard let platter = tabPlatter(of: bar, below: tabs.view, idiom: tabs.traitCollection.userInterfaceIdiom) else {
                return nil
            }
            return SystemReflectionLocation(
                bar: bar,
                targets: [SystemReflectionTarget(view: platter, surface: .capsule)],
                yieldsToTouches: true,
                touchAnchor: touchAnchor(for: platter, in: bar)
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

    static func tabPlatter(of bar: UIView, below host: UIView, idiom: UIUserInterfaceIdiom) -> UIView? {
        if let attached = bar.subviews.first(where: { matches($0, platterMarker) }) { return attached }
        guard idiom == .phone, let chrome = child(of: host, containing: bar) else { return nil }
        return outermost(under: chrome, matching: detachedPlatterMarker)
    }

    static func touchAnchor(for platter: UIView, in bar: UIView) -> UIView {
        platter.isDescendant(of: bar) ? bar : platter
    }

    private static func outermost(under view: UIView, matching marker: String) -> UIView? {
        for subview in view.subviews {
            if matches(subview, marker) { return subview }
            if let found = outermost(under: subview, matching: marker) { return found }
        }
        return nil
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
        while let view = current, steps < ancestorLimit, !(view is UINavigationBar), !(view is UIToolbar), !(view is UIWindow),
              !isNavigationPocket(view) {
            if !matches(view, tabBarMarker), itemPlatterMarkers.contains(where: { matches(view, $0) }),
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
            if content == nil, itemWrapperMarkers.contains(where: { matches(view, $0) }) {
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
            if isNavigationPocket(candidate) { return holdsInPocket(view, candidate) ? candidate : nil }
            current = candidate.superview
            steps += 1
        }
        return nil
    }

    static func isNavigationPocket(_ view: UIView) -> Bool {
        guard matches(view, floatingBarMarker), view.subviews.contains(where: { matches($0, verticalPocketMarker) }) else {
            return false
        }
        let owner = owner(of: view)
        return owner is UINavigationController || owner is UITabBarController
    }

    static func navigation(owning pocket: UIView) -> UINavigationController? {
        switch owner(of: pocket) {
        case let navigation as UINavigationController: navigation
        case let tabs as UITabBarController: tabs.selectedViewController.flatMap(firstNavigation(in:))
        default: nil
        }
    }

    private static func owner(of view: UIView) -> UIViewController? {
        sequence(first: view as UIResponder) { $0.next }.lazy.compactMap { $0 as? UIViewController }.first
    }

    private static func firstNavigation(in controller: UIViewController) -> UINavigationController? {
        if let navigation = controller as? UINavigationController { return navigation }
        return controller.children.lazy.compactMap(firstNavigation(in:)).first
    }

    private static func holdsInPocket(_ view: UIView, _ bar: UIView) -> Bool {
        guard let pocket = bar.subviews.first(where: { matches($0, verticalPocketMarker) }) else { return false }
        let frame = view.convert(view.bounds, to: bar)
        return (pocket.frame.minX...pocket.frame.maxX).contains(frame.midX)
    }

    static func navigationBar(of platter: UIView) -> UINavigationBar? {
        guard let bar = bar(of: platter) else { return nil }
        if let navigationBar = bar as? UINavigationBar { return navigationBar }
        guard isNavigationPocket(bar) else { return nil }
        return navigation(owning: bar)?.navigationBar
    }

    static func barHost(of platter: UIView) -> UIView? {
        bar(of: platter)?.superview
    }

    static func platterLocation(of platter: UIView) -> SystemReflectionLocation? {
        guard platter.window != nil, supportsItemPlatters,
              SystemReflectionPlacement.isPlatterSized(platter.bounds.size),
              let bar = bar(of: platter), !bar.isHidden
        else { return nil }
        let isPocket = isNavigationPocket(bar)
        let navigation = isPocket
            ? navigation(owning: bar)
            : sequence(first: bar as UIResponder) { $0.next }.lazy.compactMap { $0 as? UINavigationController }.first
        return SystemReflectionLocation(
            bar: bar,
            targets: [SystemReflectionTarget(
                view: platter,
                surface: .capsule,
                requiresLowerHalf: false,
                home: bar is UIToolbar ? .bottom : .top,
                standsUpright: isPocket ? true : nil
            )],
            yieldsToTouches: true,
            isTransitioning: navigation?.transitionCoordinator != nil,
            barRaisesItself: isPocket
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

    private static var typeNames: [ObjectIdentifier: String] = [:]

    static func matches(_ view: UIView, _ marker: String) -> Bool {
        let kind = ObjectIdentifier(type(of: view))
        if let name = typeNames[kind] { return name.contains(marker) }
        let name = String(describing: type(of: view))
        typeNames[kind] = name
        return name.contains(marker)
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
