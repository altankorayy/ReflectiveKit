//
//  DemoLaunch.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 26.11.2026.
//

import Foundation

enum DemoLaunch {

    private static var defaults: UserDefaults { .standard }

    static let route: DemoRoute = {
        guard lab == nil else { return .about }
        return defaults.string(forKey: "route").flatMap(DemoRoute.init(argument:)) ?? .overview
    }()

    static let isCapture: Bool = defaults.bool(forKey: "capture")

    static let startsReflecting: Bool = defaults.string(forKey: "reflection") != "off"

    static let motion: DemoMotion? = defaults.string(forKey: "demoMotion").flatMap(DemoMotion.init(rawValue:))

    static let scrollOffset: CGFloat? = {
        guard defaults.object(forKey: "scroll") != nil else { return nil }
        let value = defaults.double(forKey: "scroll")
        return value > 0 ? CGFloat(value) : nil
    }()

    static let sectionShape: String? = defaults.string(forKey: "sectionShape")

    static let sectionEdges: String? = defaults.string(forKey: "sectionEdges")

    static let studioPreset: String? = defaults.string(forKey: "studioPreset")

    static let studioScene: String? = defaults.string(forKey: "studioScene")

    static let studioAdjustOpen: Bool = defaults.bool(forKey: "studioAdjust")

    static let pipelineStep: Int? = {
        guard defaults.object(forKey: "pipelineStep") != nil else { return nil }
        let step = defaults.integer(forKey: "pipelineStep")
        return (1...7).contains(step) ? step : nil
    }()

    static let lab: LabScene? = defaults.string(forKey: "lab").flatMap(LabScene.init(rawValue:))

    static func isScripted(_ section: V2Section) -> Bool {
        guard let motion, !isCapture else { return false }
        return motion.rawValue == section.rawValue
    }

    static func scrollOffset(for route: DemoRoute) -> CGFloat? {
        self.route == route ? scrollOffset : nil
    }
}
