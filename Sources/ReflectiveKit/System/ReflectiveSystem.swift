//
//  ReflectiveSystem.swift
//  ReflectiveKit
//
//  Created by Altan Koray Benli on 26.11.2026.
//

import Foundation

public enum ReflectiveSystem {

    public enum Component: Hashable, Sendable, CaseIterable {
        case tabBar
        case barItems
    }
}

nonisolated enum SystemReflectionLayout: Hashable, Sendable {
    case flat
    case glass

    static func layout(majorVersion: Int) -> SystemReflectionLayout {
        majorVersion >= 26 ? .glass : .flat
    }

    static func isSupported(
        _ component: ReflectiveSystem.Component,
        majorVersion: Int,
        isPhoneOrPad: Bool,
        isPad: Bool,
        isCompactWidth: Bool,
        isMac: Bool
    ) -> Bool {
        switch component {
        case .tabBar:
            guard isPhoneOrPad, !isMac, majorVersion >= 17 else { return false }
            return !isPad || majorVersion < 18 || isCompactWidth
        case .barItems:
            return supportsItemPlatters(majorVersion: majorVersion, isMac: isMac)
        }
    }

    static func supportsItemPlatters(majorVersion: Int, isMac: Bool) -> Bool {
        !isMac && layout(majorVersion: majorVersion) == .glass
    }
}

#if os(iOS)
import UIKit

extension ReflectiveSystem {

    @MainActor
    public static func isSupported(_ component: Component, in traits: UITraitCollection) -> Bool {
        let traitIdiom = traits.userInterfaceIdiom
        let idiom = traitIdiom == .unspecified ? UIDevice.current.userInterfaceIdiom : traitIdiom
        return SystemReflectionLayout.isSupported(
            component,
            majorVersion: ProcessInfo.processInfo.operatingSystemVersion.majorVersion,
            isPhoneOrPad: idiom == .phone || idiom == .pad,
            isPad: idiom == .pad,
            isCompactWidth: traits.horizontalSizeClass == .compact,
            isMac: SystemReflectionPlatform.isMac
        )
    }

    @MainActor
    @available(iOSApplicationExtension, unavailable)
    public static func isSupported(_ component: Component) -> Bool {
        let keyWindow = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap(\.windows)
            .first(where: \.isKeyWindow)
        return isSupported(component, in: keyWindow?.traitCollection ?? UITraitCollection.current)
    }
}

enum SystemReflectionPlatform {

    static var isMac: Bool {
        ProcessInfo.processInfo.isiOSAppOnMac || ProcessInfo.processInfo.isMacCatalystApp
    }
}
#endif
