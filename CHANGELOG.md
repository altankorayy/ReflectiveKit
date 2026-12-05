# Changelog

All notable changes to ReflectiveKit are listed here. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and the project uses [Semantic Versioning](https://semver.org/).

## [0.1.1] - 2026-12-05

### Fixed

- **iPhone Duo.** The system integrations now work when the iPhone Duo stands its bars upright beside the content:
  - the tab bar rim finds the glass capsule the system keeps outside `UITabBar`, and lights the side that faces the content;
  - navigation bar items that move into the upright side pocket keep their rim there, in SwiftUI and UIKit, instead of falling back to the item content's bounds;
  - the edges you ask for are read as if the bar lay flat: the edge that faced the content still faces it, and `.leading` and `.trailing` stay at the first and last item's ends, in any direction.
- The system rim no longer narrows inside the unsafe strip beside a side bar, and goes out with a tab bar that hides while it moves to a new container.
- Moving the touch watcher to another view while a finger is down no longer leaves the rim dimmed.

## [0.1.0] - 2026-12-01

First public release.

### Added

- **SwiftUI.** `.reflective(...)` draws a live reflective rim on any view, in any `InsettableShape` (a `Capsule` by default). It has four overloads: by the environment defaults with an optional style, by edges and style, by an explicit `Reflection?`, and by a `Bool`.
- **`ReflectiveEdge`**, the same rim as a standalone overlay view.
- **`Reflection`**, a `Hashable`, `Sendable` value type:
  - edges, style, line width, bloom, sampling, lighting, edge reach, intensity and blend mode;
  - the presets `.rim` and `.solid(_:)`, the latter with a default #0B0B0B backing;
  - `Reflection.Style.solid`, the same default backing for the `style:` argument, as in `.reflective(.bottom, style: .solid)`;
  - chainable builders.
- **`.reflectionDefaults(_:)`** sets the reflection for a whole view hierarchy. `.reflective()`, `.reflective(true)`, `ReflectiveEdge(shape)` and `.reflectiveBarItem()` follow it entirely. `.reflective(_ edges:)` replaces only the edges, and `.reflectiveTabBar()` always uses `.top`.
- **Declared light sources.** `.reflectionLight(_:)` inside a `.reflectionLighting()` scope adds coloured glints on nearby rims.
- **UIKit:**
  - `UIView.addReflection(_:shape:)`, `removeReflection()` and `reflectionView`. The rim installs inside the host, or inside the `contentView` of a `UIVisualEffectView`. On a scroll view host (`UIScrollView`, `UITableView`, `UICollectionView`, `UITextView`) it stays on the visible bounds while the content scrolls;
  - `ReflectionView`, with automatic corners that follow `layer.cornerRadius`, `maskedCorners`, `cornerCurve` and the iOS 26 corner configuration;
  - `cornerSourceView`;
  - `ReflectionShape`.
- **Experimental system integrations:**
  - `.reflectiveTabBar()` and `UITabBarController.tabBarReflection`. With several `.reflectiveTabBar(...)` modifiers in one hierarchy, the deepest wins, and the latest among equal depths; `nil` releases a claim;
  - `.reflectiveBarItem()` and `UIBarButtonItem.reflection`. Without a glass platter (iOS 17–18, hidden shared background, Mac), `.reflectiveBarItem()` falls back to the item content's own bounds, in the shape you pass; in UIKit, only custom-view items fall back, following the custom view's corners;
  - `ReflectiveSystem.isSupported(_:in:)` for `.tabBar` and `.barItems`, and `isSupported(_:)`, which reads the key window's traits. `isSupported(_:)` and `UIBarButtonItem.reflection` are unavailable in app extensions.
- **Backdrop sampling through public API only:** an untouched `UIVisualEffectView` with `UIBlurEffect(style: .light)`, inverted with SwiftUI colour filters.
- **Accessibility.** The rim is removed under Reduce Transparency. It is never hit-testable, is hidden from VoiceOver, and mirrors its corners in right-to-left layouts.
- **A demo app** that opens and runs with no setup. It is dark only, with three tabs and no code on screen:
  - **Overview:** a mesh-gradient hero and five sections, each with an Off · On switch:
    - Try it;
    - In an app, a small streaming home screen with original poster art;
    - Shapes & edges;
    - Liquid Glass;
    - UIKit.
  - **Studio:** scenes, presets, an Adjust panel and Copy code.
  - **About:** a seven-step How it works, plus diagnostics.

  Every scene places its light beside the glass rather than behind it, and lights one or two edges. Launch arguments support repeatable screenshots.

[0.1.1]: https://github.com/altankorayy/ReflectiveKit/releases/tag/0.1.1
[0.1.0]: https://github.com/altankorayy/ReflectiveKit/releases/tag/0.1.0
