//
//  ReflectionUIKitTests.swift
//  ReflectiveKit
//
//  Created by Altan Koray Benli on 28.11.2026.
//

#if os(iOS)
import SwiftUI
import Testing
import UIKit

@testable import ReflectiveKit

@MainActor
@Suite("Reflection in UIKit")
struct ReflectionUIKitTests {

    private let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 400, height: 800))
    private let parent = UIView(frame: CGRect(x: 0, y: 0, width: 400, height: 800))

    init() {
        window.addSubview(parent)
        window.isHidden = false
    }

    private func makeHost(clips: Bool) -> UIView {
        let host = UIView(frame: CGRect(x: 40, y: 60, width: 200, height: 120))
        host.clipsToBounds = clips
        host.layer.cornerRadius = 24
        parent.addSubview(host)
        return host
    }

    private func reflectionViews(in views: UIView...) -> Int {
        views.map { $0.subviews.filter { $0 is ReflectionView }.count }.reduce(0, +)
    }

    @Test("The rim installs inside the host whether or not it clips", arguments: [false, true])
    func installsInside(clips: Bool) {
        let host = makeHost(clips: clips)
        let view = host.addReflection()

        #expect(view.superview === host)
        #expect(view.frame == host.bounds)
        #expect(view.autoresizingMask == [.flexibleWidth, .flexibleHeight])
        #expect(view.cornerSourceView === host)
        #expect(host.reflectionView === view)
        #expect(reflectionViews(in: parent) == 0)
        #expect(!view.isUserInteractionEnabled)
        #expect(view.accessibilityElementsHidden)
    }

    @Test("A host without a superview gets its rim at once and keeps it when it joins a window")
    func detachedHost() {
        let host = UIView(frame: CGRect(x: 10, y: 10, width: 120, height: 60))
        let view = host.addReflection()
        #expect(view.superview === host)

        parent.addSubview(host)
        #expect(view.superview === host)
    }

    @Test("A visual effect view gets its rim inside its content view")
    func effectView() {
        let effect = UIVisualEffectView(effect: UIBlurEffect(style: .dark))
        effect.frame = CGRect(x: 20, y: 20, width: 200, height: 100)
        effect.clipsToBounds = true
        parent.addSubview(effect)
        let view = effect.addReflection()

        #expect(view.superview === effect.contentView)
        #expect(view.frame == effect.contentView.bounds)
        #expect(view.cornerSourceView === effect)
        #expect(effect.reflectionView === view)

        effect.removeReflection()
        #expect(effect.reflectionView == nil)
        #expect(reflectionViews(in: effect.contentView) == 0)
    }

    @Test("Adding twice never stacks rims, updates the one view and raises it")
    func reAdding() {
        let host = makeHost(clips: true)
        let first = host.addReflection()
        let cover = UIView(frame: host.bounds)
        host.addSubview(cover)
        let second = host.addReflection(.solid(), shape: .capsule)

        #expect(first === second)
        #expect(reflectionViews(in: host) == 1)
        #expect(second.reflection == .solid())
        #expect(host.subviews.last === second)
    }

    @Test("A corner source set by the caller survives until the reflection is added again")
    func callerCornerSource() {
        let host = makeHost(clips: false)
        let view = host.addReflection()
        let other = UIView()
        view.cornerSourceView = other

        host.frame.origin.x += 12
        host.clipsToBounds = true
        #expect(view.cornerSourceView === other)

        host.addReflection()
        #expect(view.cornerSourceView === host)
    }

    @Test("Removing the reflection takes the managed view off the host")
    func removing() {
        let host = makeHost(clips: true)
        host.addReflection()
        host.removeReflection()

        #expect(host.reflectionView == nil)
        #expect(host.subviews.isEmpty)
        host.removeReflection()
    }

    @Test("Hand-placed reflection views are neither adopted nor removed")
    func handPlacedViews() {
        let host = makeHost(clips: false)
        let manual = ReflectionView()
        host.addSubview(manual)
        #expect(host.reflectionView == nil)

        let managed = host.addReflection()
        #expect(managed !== manual)
        #expect(host.reflectionView === managed)

        host.removeReflection()
        #expect(manual.superview === host)
        #expect(host.reflectionView == nil)
    }

    @Test("A view kept after removeReflection is free to reuse, and adding again makes a new one")
    func keptAfterRemoval() {
        let host = makeHost(clips: true)
        let view = host.addReflection()
        host.removeReflection()
        parent.addSubview(view)
        view.layoutIfNeeded()
        #expect(view.superview === parent)

        let fresh = host.addReflection()
        #expect(fresh !== view)
        #expect(view.superview === parent)
    }

    @Test("Moving the host to another superview keeps its rim inside it")
    func reparenting() {
        let host = makeHost(clips: true)
        let view = host.addReflection()
        let other = UIView(frame: CGRect(x: 0, y: 400, width: 400, height: 400))
        parent.addSubview(other)

        other.addSubview(host)
        #expect(view.superview === host)
        host.frame.size = CGSize(width: 260, height: 90)
        #expect(view.frame == host.bounds)
    }

    @Test("An automatic rim follows the host layer's corners")
    func tracksCorners() async {
        let host = makeHost(clips: true)
        host.layer.cornerCurve = .continuous
        let view = host.addReflection()
        view.layoutIfNeeded()
        #expect(view.renderedAutomatic == .rounded(24, style: .continuous))

        host.layer.cornerRadius = 10
        await settle(view, at: .rounded(10, style: .continuous))
        #expect(view.renderedAutomatic == .rounded(10, style: .continuous))

        host.layer.maskedCorners = [.layerMinXMinYCorner]
        let topLeading = ReflectionCornerShape.uneven(RectangleCornerRadii(topLeading: 10), style: .continuous)
        await settle(view, at: topLeading)
        #expect(view.renderedAutomatic == topLeading)
    }

    @Test("When the corner source goes away, the rim falls back to its superview and keeps tracking it")
    func cornerSourceDeallocation() async {
        let host = makeHost(clips: true)
        host.layer.cornerCurve = .continuous
        let view = ReflectionView()
        view.frame = host.bounds
        host.addSubview(view)
        autoreleasepool {
            let source = UIView()
            source.layer.cornerRadius = 6
            view.cornerSourceView = source
            view.layoutIfNeeded()
        }
        #expect(view.cornerSourceView == nil)

        view.setNeedsLayout()
        view.layoutIfNeeded()
        #expect(view.renderedAutomatic == .rounded(24, style: .continuous))

        host.layer.cornerRadius = 14
        await settle(view, at: .rounded(14, style: .continuous))
        #expect(view.renderedAutomatic == .rounded(14, style: .continuous))
    }

    private func settle(_ view: ReflectionView, at shape: ReflectionCornerShape) async {
        for _ in 0..<20 where view.renderedAutomatic != shape {
            await Task.yield()
            view.layoutIfNeeded()
        }
    }

    @Test("A deallocated host takes its rim with it")
    func hostDeallocation() {
        weak var weakHost: UIView?
        weak var weakView: ReflectionView?
        autoreleasepool {
            let host = makeHost(clips: true)
            weakHost = host
            weakView = host.addReflection()
            host.removeFromSuperview()
        }

        #expect(weakHost == nil)
        #expect(weakView == nil)
    }
}
#endif
