//
//  SystemIntegrationTests.swift
//  ReflectiveKit
//
//  Created by Altan Koray Benli on 01.12.2026.
//

#if os(iOS)
import SwiftUI
import Testing
import UIKit

@testable import ReflectiveKit

private final class FakePlatterView: UIView {}
private final class FakeTabBarPlatterView: UIView {}
private final class FakeItemWrapperView: UIView {}
private final class FakePlatterGlassView: UIView {}

@MainActor
@Suite("System integrations in UIKit")
struct SystemIntegrationTests {

    private let reflection = Reflection.rim.edges(.top)

    // MARK: - Tab bar

    @Test("tabBarReflection round-trips and setting nil removes the installer and its association")
    func tabBarRoundTrip() {
        let tabs = UITabBarController()
        tabs.loadViewIfNeeded()

        tabs.tabBarReflection = reflection
        #expect(tabs.tabBarReflection == reflection)
        let installer = SystemReflectionInstaller.existing(.tabBar, on: tabs)
        #expect(installer?.superview === tabs.view)

        tabs.tabBarReflection = nil
        #expect(tabs.tabBarReflection == nil)
        #expect(SystemReflectionInstaller.existing(.tabBar, on: tabs) == nil)
        #expect(installer?.superview == nil)
    }

    @Test("tabBarReflection set right after init attaches at once, because the controller loads its view in init")
    func tabBarAttachesAfterInit() throws {
        let tabs = UITabBarController()
        tabs.tabBarReflection = reflection
        let installer = try #require(SystemReflectionInstaller.existing(.tabBar, on: tabs))
        #expect(installer.superview === tabs.view)

        tabs.tabBarReflection = nil
    }

    @Test("Setting nil on a tab bar that never had a reflection installs nothing")
    func tabBarNilWithoutClaim() {
        let tabs = UITabBarController()
        tabs.tabBarReflection = nil
        #expect(SystemReflectionInstaller.existing(.tabBar, on: tabs) == nil)
    }

    // MARK: - Bar items

    @Test("A custom-view bar item gets a hidden probe on set and loses it on nil")
    func customViewItemProbe() {
        let customView = UIView(frame: CGRect(x: 0, y: 0, width: 44, height: 44))
        let item = UIBarButtonItem(customView: customView)

        item.reflection = reflection
        #expect(item.reflection == reflection)
        #expect(customView.subviews.contains { $0 is SystemBarItemProbe })

        item.reflection = nil
        #expect(item.reflection == nil)
        #expect(!customView.subviews.contains { $0 is SystemBarItemProbe })
    }

    @Test("A system bar item round-trips its reflection")
    func systemItemRoundTrip() {
        let item = UIBarButtonItem(systemItem: .add)
        #expect(item.reflection == nil)

        item.reflection = reflection
        #expect(item.reflection == reflection)

        item.reflection = nil
        #expect(item.reflection == nil)
    }

    // MARK: - Controller lookup

    @Test("A view inside a tab finds its tab bar controller")
    func lookupFromInsideTab() {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 400, height: 800))
        let child = UIViewController()
        let tabs = UITabBarController()
        tabs.viewControllers = [child]
        window.rootViewController = tabs
        window.isHidden = false
        window.layoutIfNeeded()

        let view = UIView()
        child.view.addSubview(view)
        #expect(SystemReflectionControllerLookup.controller(for: .tabBar, from: view) === tabs)
        #expect(SystemReflectionControllerLookup.controller(for: .barItems, from: view) == nil)
        window.isHidden = true
    }

    @Test("A view in a parent controller finds the tab bar controller it contains")
    func lookupFromParent() {
        let parent = UIViewController()
        let tabs = UITabBarController()
        parent.addChild(tabs)
        parent.view.addSubview(tabs.view)
        tabs.didMove(toParent: parent)

        let sibling = UIView()
        parent.view.addSubview(sibling)
        #expect(SystemReflectionControllerLookup.controller(for: .tabBar, from: sibling) === tabs)
    }

    @Test("A view with no tab bar controller around it finds none")
    func lookupWithoutTabs() {
        let controller = UIViewController()
        let view = UIView()
        controller.view.addSubview(view)
        #expect(SystemReflectionControllerLookup.controller(for: .tabBar, from: view) == nil)
    }

    // MARK: - Locator

    private func makeBar(platter: UIView) -> UINavigationBar {
        let bar = UINavigationBar(frame: CGRect(x: 0, y: 0, width: 400, height: 54))
        platter.frame = CGRect(x: 300, y: 5, width: 80, height: 44)
        bar.addSubview(platter)
        return bar
    }

    @Test("A platter-named, platter-sized view inside a navigation bar is the item platter")
    func itemPlatterInsideBar() {
        let platter = FakePlatterView()
        let bar = makeBar(platter: platter)
        let start = UIView(frame: CGRect(x: 4, y: 0, width: 72, height: 44))
        platter.addSubview(start)

        #expect(SystemReflectionLocator.bar(of: start) === bar)
        let expected: UIView? = SystemReflectionLocator.supportsItemPlatters ? platter : nil
        #expect(SystemReflectionLocator.itemPlatter(above: start) === expected)
    }

    @Test("Tab bar platters, platters outside a bar and wrongly sized platters are not item platters")
    func itemPlatterRejections() {
        let tabPlatter = FakeTabBarPlatterView()
        _ = makeBar(platter: tabPlatter)
        let inTab = UIView()
        tabPlatter.addSubview(inTab)
        #expect(SystemReflectionLocator.itemPlatter(above: inTab) == nil)

        let loose = FakePlatterView(frame: CGRect(x: 0, y: 0, width: 80, height: 44))
        let inLoose = UIView()
        loose.addSubview(inLoose)
        #expect(SystemReflectionLocator.bar(of: inLoose) == nil)
        #expect(SystemReflectionLocator.itemPlatter(above: inLoose) == nil)

        let tall = FakePlatterView()
        _ = makeBar(platter: tall)
        tall.frame.size.height = 120
        let inTall = UIView()
        tall.addSubview(inTall)
        #expect(SystemReflectionLocator.itemPlatter(above: inTall) == nil)
    }

    @Test("Shared glass needs an item wrapper inset from the platter and no square glass in between")
    func sharedGlass() {
        let platter = FakePlatterView()
        _ = makeBar(platter: platter)

        let inset = FakeItemWrapperView(frame: CGRect(x: 4, y: 0, width: 72, height: 44))
        platter.addSubview(inset)
        let insetStart = UIView()
        inset.addSubview(insetStart)
        #expect(SystemReflectionLocator.sharesGlass(platter, with: insetStart))

        let flush = FakeItemWrapperView(frame: CGRect(x: 0, y: 0, width: 80, height: 44))
        platter.addSubview(flush)
        let flushStart = UIView()
        flush.addSubview(flushStart)
        #expect(!SystemReflectionLocator.sharesGlass(platter, with: flushStart))

        let squareGlass = FakePlatterGlassView(frame: platter.bounds)
        platter.addSubview(squareGlass)
        let wrapped = FakeItemWrapperView(frame: CGRect(x: 4, y: 0, width: 72, height: 44))
        squareGlass.addSubview(wrapped)
        let glassStart = UIView()
        wrapped.addSubview(glassStart)
        #expect(!SystemReflectionLocator.sharesGlass(platter, with: glassStart))

        let unwrapped = UIView()
        platter.addSubview(unwrapped)
        #expect(!SystemReflectionLocator.sharesGlass(platter, with: unwrapped))
    }

    // MARK: - Detached tab bar

    @Test("A capsule the system keeps outside the tab bar is found beside it by its full name, on a phone only and never in the content")
    func detachedTabPlatter() {
        let host = UIView()
        let content = UIView()
        let chrome = UIView()
        let barGroup = UIView()
        let bar = UIView()
        let floatingBar = UIView()
        let glass = UIView()
        let platter = FakeTabBarItemPlatterView()
        host.addSubview(content)
        host.addSubview(chrome)
        chrome.addSubview(floatingBar)
        chrome.addSubview(barGroup)
        barGroup.addSubview(bar)
        floatingBar.addSubview(FakePlatterView())
        floatingBar.addSubview(glass)
        content.addSubview(FakeTabBarItemPlatterView())

        #expect(SystemReflectionLocator.tabPlatter(of: bar, below: host, idiom: .phone) == nil)

        glass.addSubview(platter)
        platter.addSubview(FakeTabBarItemPlatterView())
        #expect(SystemReflectionLocator.tabPlatter(of: bar, below: host, idiom: .phone) === platter)
        #expect(SystemReflectionLocator.tabPlatter(of: bar, below: host, idiom: .pad) == nil)

        let attached = FakePlatterView()
        bar.addSubview(attached)
        #expect(SystemReflectionLocator.tabPlatter(of: bar, below: host, idiom: .phone) === attached)
        #expect(SystemReflectionLocator.tabPlatter(of: bar, below: host, idiom: .pad) === attached)
    }

    @Test("Touches are watched on the tab bar while it holds the capsule, and on the capsule itself when it does not")
    func touchAnchorFollowsThePlatter() {
        let bar = UIView()
        let attached = UIView()
        let detached = UIView()
        bar.addSubview(attached)

        #expect(SystemReflectionLocator.touchAnchor(for: attached, in: bar) === bar)
        #expect(SystemReflectionLocator.touchAnchor(for: detached, in: bar) === detached)
    }

    @Test("A recogniser that is moved while a finger is down reports the touch as lifted, once")
    func movedRecogniserLetsGoOfItsTouches() {
        var changes: [Bool] = []
        let recogniser = SystemReflectionTouchRecognizer { changes.append($0) }

        recogniser.forgetTouches()
        #expect(changes.isEmpty)

        recogniser.touchesBegan([UITouch()], with: UIEvent())
        recogniser.forgetTouches()
        recogniser.forgetTouches()
        #expect(changes == [true, false])
    }

    @Test("An overlay that lies inside an unsafe strip takes no insets, so its rim is never laid out narrower than the capsule")
    func overlayTakesNoSafeAreaInsets() {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 466, height: 678))
        let root = UIViewController()
        root.additionalSafeAreaInsets = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 84)
        window.rootViewController = root
        window.isHidden = false
        defer { window.isHidden = true }

        let capsule = CGRect(x: root.view.bounds.maxX - 72, y: 100, width: 48, height: 162)
        let plain = UIView(frame: capsule)
        let overlay = SystemReflectionOverlay(reflection: reflection, surface: .capsule)
        overlay.frame = capsule
        root.view.addSubview(plain)
        root.view.addSubview(overlay)
        window.layoutIfNeeded()

        #expect(plain.safeAreaInsets.right > 0)
        #expect(overlay.safeAreaInsets == .zero)
        #expect(overlay.subviews.allSatisfy { $0.safeAreaInsets == .zero })
    }

    // MARK: - Navigation pocket

    @Test("Items a navigation controller moves into its upright side pocket are found, oriented and watched there")
    func navigationPocketItems() throws {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 466, height: 678))
        let navigation = UINavigationController(rootViewController: UIViewController())
        window.rootViewController = navigation
        window.isHidden = false
        defer { window.isHidden = true }

        let pocket = FakeFloatingBarContainerView(frame: navigation.view.bounds)
        let platter = FakeGlassInteractionView(frame: CGRect(x: 394, y: 174, width: 48, height: 100))
        let slot = FakeCorePlatformViewHost(frame: CGRect(x: 5, y: 5, width: 38, height: 38))
        let start = UIView(frame: slot.bounds)
        navigation.view.addSubview(pocket)
        pocket.addSubview(platter)
        platter.addSubview(slot)
        slot.addSubview(start)
        #expect(!SystemReflectionLocator.isNavigationPocket(pocket))
        #expect(SystemReflectionLocator.bar(of: start) == nil)

        pocket.insertSubview(FakeVerticalBarPocketView(frame: CGRect(x: 411, y: 0, width: 55, height: 678)), at: 0)
        #expect(SystemReflectionLocator.isNavigationPocket(pocket))
        #expect(SystemReflectionLocator.bar(of: start) === pocket)
        #expect(SystemReflectionLocator.navigationBar(of: platter) === navigation.navigationBar)
        #expect(SystemReflectionLocator.barHost(of: platter) === navigation.view)
        #expect(SystemReflectionLocator.sharesGlass(platter, with: start))
        guard SystemReflectionLocator.supportsItemPlatters else { return }
        #expect(SystemReflectionLocator.itemPlatter(above: start) === platter)

        let location = try #require(SystemReflectionLocator.platterLocation(of: platter))
        let target = try #require(location.targets.first)
        #expect(location.bar === pocket)
        #expect(location.touchAnchor == nil)
        #expect(location.barRaisesItself)
        #expect(target.home == .top)
        #expect(target.standsUpright == true)

        let flatPlatter = FakeGlassInteractionView(frame: CGRect(x: 120, y: 600, width: 226, height: 48))
        let flatStart = UIView(frame: CGRect(x: 4, y: 4, width: 40, height: 40))
        pocket.addSubview(flatPlatter)
        flatPlatter.addSubview(flatStart)
        #expect(SystemReflectionLocator.bar(of: flatStart) == nil)
        #expect(SystemReflectionLocator.itemPlatter(above: flatStart) == nil)
    }

    @Test("A floating bar that no navigation controller owns, like the tab bar's, is not a navigation pocket")
    func floatingBarOutsideNavigation() {
        let tabs = UITabBarController()
        tabs.loadViewIfNeeded()
        let chrome = UIView()
        let floating = FakeFloatingBarContainerView()
        tabs.view.addSubview(chrome)
        chrome.addSubview(floating)
        floating.addSubview(FakeVerticalBarPocketView())

        #expect(!SystemReflectionLocator.isNavigationPocket(floating))
        let platter = FakeGlassInteractionView(frame: CGRect(x: 0, y: 0, width: 48, height: 162))
        floating.addSubview(platter)
        let start = UIView()
        platter.addSubview(start)
        #expect(SystemReflectionLocator.itemPlatter(above: start) == nil)
    }
}

private final class FakeTabBarItemPlatterView: UIView {}
private final class FakeFloatingBarContainerView: UIView {}
private final class FakeGlassInteractionView: UIView {}
private final class FakeCorePlatformViewHost: UIView {}
private final class FakeVerticalBarPocketView: UIView {}
#endif
