//
//  SystemReflectionModifiers.swift
//  ReflectiveKit
//
//  Created by Altan Koray Benli on 26.11.2026.
//

#if os(iOS)
import SwiftUI
import UIKit

extension View {

    public func reflectiveTabBar() -> some View {
        modifier(SystemReflectionAnchorModifier(component: .tabBar, request: .defaults(edges: .top)))
    }

    public func reflectiveTabBar(_ reflection: Reflection?) -> some View {
        modifier(SystemReflectionAnchorModifier(component: .tabBar, request: .explicit(reflection)))
    }
}

private struct SystemReflectionAnchorModifier: ViewModifier {

    let component: ReflectiveSystem.Component
    let request: SystemReflectionRequest

    @Environment(\.reflectionDefaults) private var defaults

    func body(content: Content) -> some View {
        content.background {
            SystemReflectionAnchor(component: component, reflection: request.resolved(defaults: defaults))
                .frame(width: 0, height: 0)
                .accessibilityHidden(true)
        }
    }
}

private struct SystemReflectionAnchor: UIViewRepresentable {

    let component: ReflectiveSystem.Component
    let reflection: Reflection?

    func makeUIView(context: Context) -> SystemReflectionAnchorView {
        SystemReflectionAnchorView(component: component, reflection: reflection)
    }

    func updateUIView(_ view: SystemReflectionAnchorView, context: Context) {
        view.reflection = reflection
    }

    static func dismantleUIView(_ view: SystemReflectionAnchorView, coordinator: ()) {
        view.release()
    }
}

final class SystemReflectionAnchorView: UIView {

    private static let retryDelay: Duration = .milliseconds(250)
    private static let retryLimit = 8

    let component: ReflectiveSystem.Component
    var reflection: Reflection? {
        didSet {
            guard reflection != oldValue else { return }
            publish()
        }
    }

    private weak var controller: UIViewController?
    private var retry: Task<Void, Never>?

    init(component: ReflectiveSystem.Component, reflection: Reflection?) {
        self.component = component
        self.reflection = reflection
        super.init(frame: .zero)
        isUserInteractionEnabled = false
        accessibilityElementsHidden = true
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        guard window != nil else { return }
        publish()
    }

    func release() {
        retry?.cancel()
        if let controller {
            SystemReflectionInstaller.claim(nil, for: .tabBar, on: controller, by: ObjectIdentifier(self))
        }
        controller = nil
    }

    private func claimLost() {
        retry?.cancel()
        controller = nil
    }

    private func claim(_ reflection: Reflection?, on controller: UIViewController) {
        SystemReflectionInstaller.claim(
            reflection,
            for: .tabBar,
            on: controller,
            by: ObjectIdentifier(self),
            depth: sequence(first: self as UIView) { $0.superview }.reduce(0) { count, _ in count + 1 },
            hooks: SystemReflectionClaimHooks(
                isValid: { [weak self] in self?.window != nil },
                lost: { [weak self] in self?.claimLost() }
            )
        )
    }

    private func publish(attempt: Int = 0) {
        retry?.cancel()
        guard window != nil else {
            release()
            return
        }
        guard let found = SystemReflectionControllerLookup.controller(for: component, from: self) else {
            guard attempt < Self.retryLimit else { return }
            retry = Task { [weak self] in
                try? await Task.sleep(for: Self.retryDelay)
                guard !Task.isCancelled else { return }
                self?.publish(attempt: attempt + 1)
            }
            return
        }
        if let controller, controller !== found {
            SystemReflectionInstaller.claim(nil, for: .tabBar, on: controller, by: ObjectIdentifier(self))
        }
        controller = found
        claim(reflection, on: found)
    }
}

@MainActor
enum SystemReflectionControllerLookup {

    static func controller(for component: ReflectiveSystem.Component, from view: UIView) -> UIViewController? {
        let responders = sequence(first: view as UIResponder) { $0.next }
        switch component {
        case .tabBar:
            if let tabs = responders.lazy.compactMap({ $0 as? UITabBarController }).first { return tabs }
        case .barItems:
            return nil
        }
        guard let nearest = sequence(first: view as UIResponder, next: { $0.next }).lazy
            .compactMap({ $0 as? UIViewController }).first
        else { return nil }
        return descendant(for: component, under: nearest)
    }

    private static func descendant(for component: ReflectiveSystem.Component, under controller: UIViewController) -> UIViewController? {
        for child in controller.children {
            switch component {
            case .tabBar: if child is UITabBarController { return child }
            case .barItems: return nil
            }
            if let found = descendant(for: component, under: child) { return found }
        }
        return nil
    }
}
#endif
