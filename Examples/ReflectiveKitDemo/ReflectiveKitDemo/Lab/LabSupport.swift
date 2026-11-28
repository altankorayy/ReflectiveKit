//
//  LabSupport.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 26.11.2026.
//

import SwiftUI
import UIKit

enum LabLog {

    nonisolated(unsafe) private static var handle: FileHandle? = {
        let url = URL.documentsDirectory.appending(path: "lab.log")
        FileManager.default.createFile(atPath: url.path(), contents: nil)
        return try? FileHandle(forWritingTo: url)
    }()

    static func write(_ line: String) {
        let stamped = String(format: "%.3f ", CACurrentMediaTime()) + line + "\n"
        handle?.write(Data(stamped.utf8))
        print(stamped, terminator: "")
    }
}

final class AutoScrollerView: UIView {

    private static var isEnabled: Bool { UserDefaults.standard.bool(forKey: "autoscroll") }
    private static var speed: Double {
        let defaults = UserDefaults.standard
        return defaults.object(forKey: "scrollSpeed") == nil ? 240 : defaults.double(forKey: "scrollSpeed")
    }

    private var link: CADisplayLink?
    private var start: CFTimeInterval = 0

    override func didMoveToWindow() {
        super.didMoveToWindow()
        link?.invalidate()
        link = nil
        guard window != nil, Self.isEnabled else { return }
        let link = CADisplayLink(target: self, selector: #selector(tick))
        link.preferredFrameRateRange = CAFrameRateRange(minimum: 60, maximum: 120, preferred: 120)
        link.add(to: .main, forMode: .common)
        self.link = link
        start = CACurrentMediaTime() + 1
    }

    @objc private func tick(_ link: CADisplayLink) {
        guard let window else { return }
        let elapsed = max(0, link.targetTimestamp - start)
        let scrollViews = Self.verticalScrollViews(in: window)
        let travel = scrollViews.map { $0.contentSize.height - $0.bounds.height }.min() ?? 0
        guard travel > 0 else { return }
        let span = min(travel, 900)
        let distance = elapsed * Self.speed
        let phase = distance.truncatingRemainder(dividingBy: span * 2)
        let offset = phase < span ? phase : span * 2 - phase
        for scrollView in scrollViews {
            scrollView.contentOffset = CGPoint(x: scrollView.contentOffset.x, y: offset - scrollView.adjustedContentInset.top)
        }
    }

    private static func verticalScrollViews(in view: UIView) -> [UIScrollView] {
        var found: [UIScrollView] = []
        if let scrollView = view as? UIScrollView, scrollView.contentSize.height > scrollView.bounds.height + 1 {
            found.append(scrollView)
        }
        for subview in view.subviews {
            found.append(contentsOf: verticalScrollViews(in: subview))
        }
        return found
    }
}
