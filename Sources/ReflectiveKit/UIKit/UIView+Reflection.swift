//
//  UIView+Reflection.swift
//  ReflectiveKit
//
//  Created by Altan Koray Benli on 26.11.2026.
//

#if os(iOS)
import UIKit

extension UIView {

    @discardableResult
    public func addReflection(
        _ reflection: Reflection = .rim,
        shape: ReflectionShape = .automatic
    ) -> ReflectionView {
        let container = reflectionContainer
        if let view = reflectionView {
            view.reflection = reflection
            view.shape = shape
            view.cornerSourceView = self
            container.bringSubviewToFront(view)
            return view
        }
        let view = ReflectionView(reflection: reflection, shape: shape)
        view.isManaged = true
        view.cornerSourceView = self
        view.frame = container.bounds
        view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        container.addSubview(view)
        return view
    }

    public func removeReflection() {
        guard let view = reflectionView else { return }
        view.isManaged = false
        view.removeFromSuperview()
    }

    public var reflectionView: ReflectionView? {
        reflectionContainer.subviews.lazy.compactMap { $0 as? ReflectionView }.first { $0.isManaged }
    }

    var reflectionContainer: UIView {
        (self as? UIVisualEffectView)?.contentView ?? self
    }
}
#endif
