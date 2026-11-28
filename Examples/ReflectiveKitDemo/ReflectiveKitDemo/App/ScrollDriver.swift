//
//  ScrollDriver.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 26.11.2026.
//

import SwiftUI
import UIKit

struct ScrollDriver: UIViewRepresentable {

    let offset: CGFloat?

    func makeUIView(context: Context) -> ScrollDriverView {
        ScrollDriverView(offset: offset)
    }

    func updateUIView(_ uiView: ScrollDriverView, context: Context) {}
}

final class ScrollDriverView: UIView {

    private let offset: CGFloat?
    private var hasApplied = false

    init(offset: CGFloat?) {
        self.offset = offset
        super.init(frame: .zero)
        isUserInteractionEnabled = false
        isHidden = true
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        guard window != nil, let offset, !hasApplied else { return }
        hasApplied = true
        Task { @MainActor [weak self] in
            try? await Task.sleep(for: .milliseconds(450))
            self?.apply(offset)
        }
    }

    private var scrollView: UIScrollView? {
        var view = superview
        while let current = view {
            if let scrollView = current as? UIScrollView, scrollView.contentSize.height > scrollView.bounds.height {
                return scrollView
            }
            view = current.superview
        }
        return nil
    }

    private func apply(_ offset: CGFloat) {
        guard let scrollView else { return }
        let top = -scrollView.adjustedContentInset.top
        let bottom = scrollView.contentSize.height + scrollView.adjustedContentInset.bottom - scrollView.bounds.height
        scrollView.setContentOffset(CGPoint(x: 0, y: min(max(top + offset, top), max(bottom, top))), animated: false)
    }
}
