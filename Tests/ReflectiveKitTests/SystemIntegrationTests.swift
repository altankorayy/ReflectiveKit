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
}
#endif
