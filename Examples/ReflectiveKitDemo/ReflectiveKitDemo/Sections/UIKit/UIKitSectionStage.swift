//
//  UIKitSectionStage.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import SwiftUI

struct UIKitSectionStage: UIViewControllerRepresentable {

    let isReflecting: Bool

    func makeUIViewController(context: Context) -> UIKitSectionController {
        UIKitSectionController(isReflecting: isReflecting)
    }

    func updateUIViewController(_ controller: UIKitSectionController, context: Context) {
        controller.update(isReflecting: isReflecting)
    }
}
