//
//  SystemReflectionControllers.swift
//  ReflectiveKit
//
//  Created by Altan Koray Benli on 26.11.2026.
//

#if os(iOS)
import UIKit

extension UITabBarController {

    public var tabBarReflection: Reflection? {
        get { SystemReflectionInstaller.existing(.tabBar, on: self)?.reflection(claimedBy: ObjectIdentifier(self)) }
        set { SystemReflectionInstaller.claim(newValue, for: .tabBar, on: self, by: ObjectIdentifier(self)) }
    }
}
#endif
