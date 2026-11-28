//
//  ReflectiveKitDemoApp.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 26.11.2026.
//

import SwiftUI

@main
struct ReflectiveKitDemoApp: App {

    var body: some Scene {
        WindowGroup {
            if SystemDemoConfig.isSystemScene {
                SystemSceneRoot()
                    .preferredColorScheme(SystemDemoConfig.colorScheme)
            } else {
                DemoRoot()
            }
        }
    }
}
