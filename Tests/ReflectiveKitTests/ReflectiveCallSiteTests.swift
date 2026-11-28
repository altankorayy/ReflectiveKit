//
//  ReflectiveCallSiteTests.swift
//  ReflectiveKit
//
//  Created by Altan Koray Benli on 26.11.2026.
//

import ReflectiveKit
import SwiftUI
import Testing

private struct ReflectiveCallSites: View {

    let isEnabled: Bool

    var body: some View {
        VStack {
            VStack {
                Text(verbatim: "All").reflective()
                Text(verbatim: "Top").reflective(.top)
                Text(verbatim: "Solid").reflective(.bottom, in: .rect(cornerRadius: 12), style: .solid(.black))
                Text(verbatim: "Empty").reflective([])
                Text(verbatim: "Circle").reflective(in: Circle())
                Text(verbatim: "Preset").reflective(.rim)
                Text(verbatim: "Solid preset").reflective(.solid())
                Text(verbatim: "Solid default").reflective(.bottom, style: .solid)
                Text(verbatim: "Solid built").reflective(Reflection.rim.style(.solid))
            }
            VStack {
                Text(verbatim: "Built").reflective(Reflection.rim.lineWidth(2))
                Text(verbatim: "Nil").reflective(nil)
                Text(verbatim: "Bool").reflective(true)
                Text(verbatim: "Flag").reflective(isEnabled, in: .rect(cornerRadius: 8))
                Text(verbatim: "Light").reflectionLight(.orange)
                Text(verbatim: "No light").reflectionLight(nil)
                ReflectiveEdge(Capsule())
                ReflectiveEdge(RoundedRectangle(cornerRadius: 16), reflection: .solid())
                ReflectiveEdge(Circle(), reflection: Reflection.rim.blendMode(.screen).lighting(.default).sampling(.default).bloom(.rim))
            }
            #if os(iOS)
            VStack {
                Text(verbatim: "Tab bar").reflectiveTabBar()
                Text(verbatim: "Tab bar preset").reflectiveTabBar(.rim)
                Text(verbatim: "Tab bar nil").reflectiveTabBar(nil)
                Text(verbatim: "Tab bar built").reflectiveTabBar(Reflection.rim.edges(.top).sampling(false))
                Text(verbatim: "Item").reflectiveBarItem()
                Text(verbatim: "Item preset").reflectiveBarItem(.rim)
                Text(verbatim: "Item nil").reflectiveBarItem(nil)
                Text(verbatim: "Item shape").reflectiveBarItem(in: Circle())
                Text(verbatim: "Item both").reflectiveBarItem(.solid(), in: RoundedRectangle(cornerRadius: 8))
                Text(verbatim: "Item optional").reflectiveBarItem(optional)
                Text(verbatim: "Item ternary").reflectiveBarItem(isEnabled ? .rim : nil)
                Text(verbatim: "Tab bar ternary").reflectiveTabBar(isEnabled ? .rim.edges(.top) : nil)
            }
            #endif
        }
        .reflectionDefaults(.rim.lineWidth(2))
        .reflectionLighting()
    }

    private var optional: Reflection? { isEnabled ? .rim : nil }
}

#if os(iOS)
import UIKit

@MainActor
private enum UIKitCallSites {

    static func use(_ tabs: UITabBarController, item: UIBarButtonItem, view: UIView) {
        tabs.tabBarReflection = .rim.edges(.top)
        tabs.tabBarReflection = nil
        item.reflection = .rim
        item.reflection = nil
        view.addReflection()
        view.addReflection(.solid(), shape: .rect(cornerRadius: 12))
        view.reflectionView?.cornerSourceView = view
        view.removeReflection()
        view.addReflection(.rim)
        view.addReflection(shape: .capsule)
        let added: ReflectionView = view.addReflection(.solid(), shape: .circle)
        added.reflection = .rim
        let standalone = ReflectionView(reflection: .rim, shape: .capsule)
        standalone.cornerSourceView = view
        _ = ReflectiveSystem.isSupported(.tabBar)
        _ = ReflectiveSystem.isSupported(.tabBar, in: view.traitCollection)
        _ = ReflectiveSystem.isSupported(.barItems)
        _ = ReflectiveSystem.isSupported(.barItems, in: view.traitCollection)
    }
}
#endif

@Suite("Call sites")
struct ReflectiveCallSiteTests {

    @MainActor
    @Test("Every public overload resolves without ambiguity")
    func callSites() {
        let view = ReflectiveCallSites(isEnabled: true)

        #expect(view.isEnabled)
    }
}
