<h1 align="center">
  <img src="docs/images/banner.jpg" width="100%" alt="ReflectiveKit">
</h1>

**Glass edges that catch the colour around them.** ReflectiveKit draws a reflective rim on any SwiftUI or UIKit view: the edge of a component picks up the colours of the content behind and around it, live, as if that content's light were reflecting off the edge.

[![iOS 17+](https://img.shields.io/badge/iOS-17%2B-0A84FF)](#requirements)
[![Swift 6](https://img.shields.io/badge/Swift-6-F05138)](#requirements)
[![SwiftPM](https://img.shields.io/badge/SwiftPM-compatible-34C759)](#installation)
[![License: MIT](https://img.shields.io/badge/License-MIT-8E8E93)](#license)

<p align="center">
  <img src="docs/images/try-it.gif" width="300" alt="Try it: a vermilion disc circles above a black glass panel and an ultramarine disc below it, never behind it; the top rim turns vermilion and the bottom rim blue as each disc passes">
</p>

<p align="center">
  <img src="docs/images/overview.png" width="250" alt="Overview: a black glass Try it capsule on a blue and vermilion mesh gradient; its top rim turns blue on the left and pink on the right">
  &nbsp;
  <img src="docs/images/in-an-app.png" width="250" alt="In an app: a small streaming home screen with glass filter chips above a colourful sci-fi hero, a row of film posters and a mini player; the chips' bottom rims and the player's top rim pick up the artwork beside them">
  &nbsp;
  <img src="docs/images/uikit.png" width="250" alt="UIKit: three glass tiles with radius 12, two rounded corners and a capsule, each with a jade or ultramarine block beside one edge and a rim on that edge that follows the tile's corners">
</p>

```swift
import ReflectiveKit

MiniPlayer()
    .reflective(.top)
    .glassEffect(.clear, in: Capsule())
```

<sub>`glassEffect` is iOS 26 and later. On iOS 17 and later, any material or colour works as the surface: see [Quick start](#quick-start).</sub>

- **One modifier.** `.reflective()` works on any view and any `InsettableShape`.
- **Light from around, not only behind.** Artwork beside a component lights the edge that faces it. Nothing has to scroll underneath. [Details](#light-from-around).
- **Live.** It samples what is behind and around the view every frame: scrolling content, animations and video.
- **Public API only.** Sampling needs no private classes, selectors or KVC. The experimental system integrations find system views by class name. [Details](#app-store-safety).
- **Bring your own surface.** It works with Liquid Glass, materials and plain colours, on iOS 17 and later.
- **UIKit too.** `view.addReflection()` reads the view's corner radius and keeps following it.
- **Experimental system support.** One line each for the tab bar and navigation bar items. [Details](#system-components-experimental).

## Contents

- [Requirements](#requirements)
- [Installation](#installation)
- [Quick start](#quick-start)
- [Light from around](#light-from-around)
- [Applying it with Liquid Glass](#applying-it-with-liquid-glass)
- [System components (experimental)](#system-components-experimental)
- [Customisation](#customisation)
- [Light sources](#light-sources)
- [UIKit](#uikit)
- [How it works](#how-it-works)
- [App Store safety](#app-store-safety)
- [Accessibility](#accessibility)
- [Performance](#performance)
- [Known limitations](#known-limitations)
- [Demo app](#demo-app)
- [FAQ](#faq)
- [License](#license)

## Requirements

| | |
|---|---|
| iOS | 17.0+ |
| Xcode | 26 or later. The sources reference iOS 26 SDK symbols behind availability checks. |
| Swift | Swift 6.2 toolchain (`swift-tools-version: 6.2`). The package builds in Swift 6 language mode and works in apps that use Swift 5 or Swift 6 mode. |
| Dependencies | None |

**Other platforms**
- **Mac Catalyst and iPad apps on Mac** work through UIKit.
- **macOS 14+** builds for host tests only. The backdrop sampler is iOS-only, so there is no sampling on macOS.

## Installation

**Package.swift**

```swift
dependencies: [
    .package(url: "https://github.com/altankorayy/ReflectiveKit.git", from: "0.1.1")
],
targets: [
    .target(
        name: "MyApp",
        dependencies: [.product(name: "ReflectiveKit", package: "ReflectiveKit")]
    )
]
```

**Xcode**
1. Choose **File › Add Package Dependencies…**
2. Paste `https://github.com/altankorayy/ReflectiveKit.git`.
3. Add the **ReflectiveKit** library to your app target.

## Quick start

Add `.reflective()` after your content and before your surface:

```swift
import ReflectiveKit
import SwiftUI

struct MiniPlayer: View {

    var body: some View {
        HStack {
            Image(systemName: "music.note")
            Text("Midnight Drive")
            Spacer()
            Image(systemName: "pause.fill")
        }
        .padding(.horizontal, 20)
        .frame(height: 62)
        .reflective(.top)
        .background(.ultraThinMaterial, in: Capsule())
    }
}
```

With no edges, the rim lights every edge of a `Capsule`. It usually looks best on the one or two edges that face your content: `.top` for a player above a list, `.bottom` for chips above a banner. Choose the edges, the shape and the style:

```swift
Text("Top only").reflective(.top)
Text("Card").reflective([.top, .leading], in: .rect(cornerRadius: 22))
Image(systemName: "heart.fill").reflective(.top, in: Circle())
Text("Selected").reflective(.bottom, style: .solid)
Text("Pressed").reflective(.bottom, style: .solid(.black))
```

`style: .solid` draws an opaque #0B0B0B stroke under the sample; `.solid(color)` picks the backing colour.

<table>
  <tr>
    <td width="25%"><img src="docs/images/studio-sun.jpg" alt="A black glass player below a saffron sun; only its top edge lights up, in warm orange"></td>
    <td width="25%"><img src="docs/images/studio-horizon.jpg" alt="A black glass player between an ultramarine band above and a vermilion band below; the top edge turns blue and the bottom edge red"></td>
    <td width="25%"><img src="docs/images/studio-columns.jpg" alt="A black glass player between rows of jade and ultramarine columns; the bottom edge and the trailing end light up in cyan and blue"></td>
    <td width="25%"><img src="docs/images/studio-paper.jpg" alt="A grey glass player on cream paper under an orchid circle; the top edge and the leading end light up"></td>
  </tr>
  <tr>
    <td align="center"><sub><code>.top</code></sub></td>
    <td align="center"><sub><code>[.top, .bottom]</code></sub></td>
    <td align="center"><sub><code>[.bottom, .trailing]</code></sub></td>
    <td align="center"><sub><code>[.top, .leading]</code></sub></td>
  </tr>
</table>

<table>
  <tr>
    <td width="25%"><img src="docs/images/shape-capsule.jpg" alt="A black glass capsule between a saffron bar above and an ultramarine bar below; only its top edge lights up, in saffron"></td>
    <td width="25%"><img src="docs/images/shape-circle.jpg" alt="A black glass circle between a saffron bar above and an ultramarine bar below; only its top edge lights up, in saffron"></td>
    <td width="25%"><img src="docs/images/shape-rounded.jpg" alt="A black glass rounded rectangle between a saffron bar above and an ultramarine bar below; only its bottom edge lights up, in blue"></td>
    <td width="25%"><img src="docs/images/shape-ticket.jpg" alt="A black glass ticket shape with notched sides between a saffron bar above and an ultramarine bar below; only its bottom edge lights up, in blue"></td>
  </tr>
  <tr>
    <td align="center"><sub><code>Capsule</code> · <code>.top</code></sub></td>
    <td align="center"><sub><code>Circle</code> · <code>.top</code></sub></td>
    <td align="center"><sub><code>.rect</code> · <code>.bottom</code></sub></td>
    <td align="center"><sub>Your own shape · <code>.bottom</code></sub></td>
  </tr>
  <tr>
    <td colspan="4" align="center"><sub>Any <code>InsettableShape</code>, including your own</sub></td>
  </tr>
</table>

## Light from around

The rim samples a band around the view as well as what lies behind it. A banner beside a row of chips, or the artwork above a player, lights the edge that faces it, so nothing has to scroll underneath.

How far the light reaches:
- within about 16 pt of the edge, colour reads clearly;
- by 32 pt it is soft;
- by about 56 pt it is gone.

`sampleOutset(_:)` sets how far the sample reaches; the default is 64 pt.

**Draw order matters.** A view reflects only what is drawn before it:
- In a `ZStack`, or with content under an `.overlay`, this happens on its own.
- In a `VStack`, the views after the glass are drawn over its sample, so the rim misses them. Raise the glass with `zIndex`:

```swift
VStack(spacing: 12) {
    Text("Live")
        .padding(.horizontal, 16)
        .frame(height: 38)
        .reflective(.bottom)
        .background(.ultraThinMaterial, in: Capsule())
        .zIndex(1)
    Image("featured")
        .resizable()
        .aspectRatio(16 / 9, contentMode: .fit)
}
```

In UIKit, keep the reflective view above the light in its superview: add the light first, or bring the reflective view to the front.

<p align="center">
  <img src="docs/images/player.png" width="600" alt="A mini player resting just below a row of film posters, not over them; its top rim picks up the posters' orange and magenta, and the floating tab bar below picks up the posters beneath it">
  <br>
  <sub>The player's top edge catches the posters just above it.</sub>
</p>

## Applying it with Liquid Glass

On iOS 26 and later, put `.reflective()` **before** `.glassEffect(...)`. Glass then treats the rim as content, so the rim sits inside the glass. Below iOS 26, use any material or colour as the surface.

Filter chips with a glass surface where it exists and a material elsewhere:

```swift
struct ChipSurface: ViewModifier {

    func body(content: Content) -> some View {
        if #available(iOS 26, *) {
            content.glassEffect(.regular, in: Capsule())
        } else {
            content.background(.ultraThinMaterial, in: Capsule())
        }
    }
}

struct FilterChip: View {

    var body: some View {
        Text("Live")
            .padding(.horizontal, 16)
            .frame(height: 38)
            .reflective(.bottom)
            .modifier(ChipSurface())
    }
}
```

<p align="center">
  <img src="docs/images/chips.png" width="600" alt="Glass filter chips For you, Films, Series and Live just above a colourful sci-fi hero image; each bottom edge picks up the colour of the artwork beneath it">
  <br>
  <sub>The selected chip uses <code>Reflection.solid()</code>; the others use <code>.rim</code>. Both light only the bottom edge.</sub>
</p>

## System components (experimental)

> [!WARNING]
> The tab bar and bar item integrations are **experimental**.
> - **How they work:** they find system views by class-name substring, using public API calls only, and they fail closed: if the hierarchy is not the one they expect, they draw nothing.
> - **The risk:** an OS update can make them silently draw nothing, or fall back to the content rim, until ReflectiveKit is updated.
> - **Not affected:** `.reflective()`, `ReflectiveEdge` and `addReflection()` do not depend on any system hierarchy.

<table>
  <tr>
    <td width="50%"><img src="docs/images/toolbar.png" alt="Navigation bar items Edit on the left and plus and ellipsis on the right, each with a bottom rim tinted by the orange and lime tiles just below"></td>
    <td width="50%"><img src="docs/images/tabbar.png" alt="The iOS 26 floating tab bar just below the last row of a colourful grid, Tile 79 and Tile 80, with a rim along its top edge that turns cyan on the left and violet on the right"></td>
  </tr>
  <tr>
    <td align="center"><sub><code>.reflectiveBarItem()</code> · <code>.bottom</code></sub></td>
    <td align="center"><sub><code>.reflectiveTabBar()</code> · <code>.top</code></sub></td>
  </tr>
</table>

### Tab bar

```swift
TabView {
    Text("Home").tabItem { Label("Home", systemImage: "house") }
    Text("Search").tabItem { Label("Search", systemImage: "magnifyingglass") }
}
.reflectiveTabBar()
```

**API**
- `.reflectiveTabBar()` uses the [environment defaults](#defaults-for-a-whole-hierarchy) with `.top` edges.
- `.reflectiveTabBar(_ reflection: Reflection?)` takes an explicit reflection.
- In UIKit: `tabBarController.tabBarReflection = .rim.edges(.top)`.

**Several claims on one tab bar**

Each `.reflectiveTabBar(...)` places a claim on the nearest tab bar controller. When several are in one hierarchy, the deepest one wins, as with SwiftUI environment values: a detail page can override the root, and the root's rim comes back when the page goes away. Among claims at the same depth, the latest wins. Passing `nil` releases that modifier's claim; the rim disappears once no claims remain. To hide the rim while a page is on screen, claim an invisible one from that page: `.reflectiveTabBar(.rim.edges(.top).intensity(0))`. `tabBarReflection` claims at the lowest depth, so any `.reflectiveTabBar(...)` inside the controller takes precedence over it.

```swift
struct LibraryTabs: View {

    var body: some View {
        TabView {
            NavigationStack {
                List {
                    NavigationLink("Now Playing") { NowPlayingPage() }
                }
            }
            .tabItem { Label("Library", systemImage: "square.stack") }
        }
        .reflectiveTabBar()
    }
}

struct NowPlayingPage: View {

    var body: some View {
        Text("Now Playing")
            .reflectiveTabBar(.rim.edges(.top).saturation(3.5))
    }
}
```

**What gets the rim**
- **iOS 26 and later:** the floating glass capsule, with the edges you ask for.
- **iOS 17–18:** the top edge of the flat bar, whatever edges you ask for.
- **iPhone Duo:** when the capsule stands upright beside the content, the edges turn with it: `.top` lights the side that faces the content, and `.leading` and `.trailing` light the ends of the first and last tab.
- **Never:** the iPad top tab bar in regular width, a hidden tab bar, or Mac Catalyst and iPad apps on Mac.

On iOS 26 the rim fades out while a finger is on the bar and returns afterwards.

### Bar items

```swift
NavigationStack {
    List { Text("Row") }
        .navigationTitle("Library")
        .toolbar {
            ToolbarItemGroup(placement: .topBarTrailing) {
                Button {} label: { Image(systemName: "plus") }
                    .reflectiveBarItem()
                Button {} label: { Image(systemName: "ellipsis") }
                    .reflectiveBarItem()
            }
        }
}
```

**API**
- `.reflectiveBarItem(in: shape = Capsule())` uses the [environment defaults](#defaults-for-a-whole-hierarchy), edges included.
- `.reflectiveBarItem(_ reflection: Reflection?, in: shape = Capsule())` takes an explicit reflection. `nil` draws nothing.
- In UIKit: [`UIBarButtonItem.reflection`](#bar-button-items).

**What gets the rim**
- **iOS 26 and later:** the system glass platter behind the item. Items grouped on one platter share one rim. The rim fades out during touches and push/pop transitions.
- **iPhone Duo:** trailing items that move into the upright pocket beside the content keep their rim there, with the edges turned so `.bottom` lights the side that faces the content.
- **Fallback:** iOS 17–18 has no glass platter, so the rim falls back to the item content's own bounds, in the `in:` shape. The same fallback applies on iOS 26 when an item hides the shared background, and always under Mac Catalyst and in iPad apps on Mac.

The fallback shape defaults to `Capsule()`. Icon-only items look best with a circle:

```swift
Button {} label: { Image(systemName: "bell") }
    .reflectiveBarItem(in: Circle())
```

In UIKit the fallback covers custom-view items only, and follows the custom view's corners instead of a shape.

**Gotchas**
- **`Button("Add", systemImage: "plus")` in a toolbar becomes a native bar item that ReflectiveKit cannot see.** Use the label-closure form: `Button { } label: { Image(systemName: "plus") }`.
- **An item that draws its own surface** should hide the shared glass background:
  - in SwiftUI, with `.sharedBackgroundVisibility(.hidden)` on the `ToolbarItem` (iOS 26+);
  - in UIKit, with `hidesSharedBackground = true` on the item.
- **Custom pills need `.fixedSize()`**, or the toolbar can compress them.

```swift
@available(iOS 26, *)
struct LiveToolbar: View {

    var body: some View {
        NavigationStack {
            List { Text("Row") }
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) {
                        Button {} label: {
                            Label("Live", systemImage: "dot.radiowaves.left.and.right")
                                .labelStyle(.titleAndIcon)
                                .fixedSize()
                                .padding(.horizontal, 14)
                                .frame(height: 36)
                                .background(.black.opacity(0.35), in: Capsule())
                        }
                        .buttonStyle(.plain)
                        .reflectiveBarItem()
                    }
                    .sharedBackgroundVisibility(.hidden)
                }
        }
    }
}
```

**Not covered**
- Navigation bars themselves are not reflected, by design; only the items placed in them are.
- System `Menu` support is not available yet. A custom menu can use `.reflective()`.

### Checking support

`ReflectiveSystem.isSupported(_:in:)` reports whether a component can be reflected for a trait collection on the current OS and device:
- **`.tabBar`** is `true` on iPhone and iPad (in compact width on iPadOS 18 and later), and never on Mac.
- **`.barItems`** is `true` where items get the platter rim: iOS 26 and later, not on Mac. Where it is `false`, `.reflectiveBarItem()` still draws, on the item's own bounds.

```swift
let tabBar = ReflectiveSystem.isSupported(.tabBar, in: traitCollection)
let platters = ReflectiveSystem.isSupported(.barItems, in: traitCollection)
let fromKeyWindow = ReflectiveSystem.isSupported(.tabBar)
```

`ReflectiveSystem.isSupported(_:)`, without a trait collection, uses the key window's traits. It is not available in app extensions, and neither is `UIBarButtonItem.reflection`.

## Customisation

### The `.reflective` modifiers

| Call | Draws |
|---|---|
| `.reflective(in: shape = Capsule(), style: Reflection.Style? = nil)` | The [environment defaults](#defaults-for-a-whole-hierarchy), edges included, with this style when one is given. |
| `.reflective(_ edges: Edge.Set, in: shape = Capsule(), style: Reflection.Style? = nil)` | The environment defaults with these edges, and with this style when one is given. |
| `.reflective(_ reflection: Reflection?, in: shape = Capsule())` | Exactly `reflection`. `nil` draws nothing. |
| `.reflective(_ isEnabled: Bool, in: shape = Capsule())` | The environment defaults, edges included, or nothing. |

```swift
let bold = Reflection.rim
    .edges([.top, .leading])
    .lineWidth(3)
    .bloom(width: 14, opacity: 0.7)
    .saturation(3.5)

Text("Bold").reflective(bold, in: .rect(cornerRadius: 28))
Text("Chip").reflective(isSelected ? .solid().edges(.bottom) : .rim.edges(.bottom))
Text("Toggle").reflective(showsRim)
Text("Off").reflective(nil)
```

For a standalone overlay, `ReflectiveEdge(shape)` uses the environment defaults and `ReflectiveEdge(shape, reflection:)` uses the reflection you pass:

```swift
RoundedRectangle(cornerRadius: 20)
    .fill(.black.opacity(0.3))
    .overlay { ReflectiveEdge(RoundedRectangle(cornerRadius: 20)) }
```

### Presets

| Preset | Look |
|---|---|
| `Reflection.rim` | The default. An additive rim plus a soft bloom inside the edge. |
| `Reflection.solid()`, `Reflection.solid(_ backing: Color)` | An opaque stroke in `backing` with the sample added on top, and no bloom. Use it for selected or filled components. The default backing is #0B0B0B, `Color(red: 11/255, green: 11/255, blue: 11/255)`. |

`Reflection.Style` offers the same choices for the `style:` argument: `.rim`, `.solid` (the default #0B0B0B backing) or `.solid(color)`.

### `Reflection`

`Reflection` is a `Hashable`, `Sendable` value type. Every property has a memberwise initialiser argument with the default below, and a chainable builder.

| Property | Default | What it does |
|---|---|---|
| `edges` | `.all` | The edges that light up. Each lit edge fades toward the centre; `.all` lights the whole rim evenly. |
| `style` | `.rim` | `.rim` adds light only. `.solid(color)` draws an opaque stroke first, adds the sample on top and drops the bloom. |
| `lineWidth` | `1.5` | The width of the rim line, in points. The line is drawn inside the shape. |
| `bloom` | `.rim` (width `8`, blur `5`, opacity `0.5`) | A soft glow just inside the edge. It is not drawn for `.solid`. |
| `sampling` | `.default` | How the backdrop is captured and coloured. See [Sampling](#sampling). |
| `lighting` | `.default` | How declared lights become glints. See [Lighting](#lighting). |
| `edgeReach` | `1` | How far each lit edge's fade reaches toward the centre. `1` reaches the centre, and smaller values keep the light near the edge. It also shapes the fade of light glints. |
| `intensity` | `1` | The overall opacity of the rim. |
| `blendMode` | `.plusLighter` | How the rim and glints composite over your view. |

`isVisible` is `false` when `edges` is empty, `intensity <= 0` or `edgeReach <= 0`. Such a reflection draws nothing.

#### Sampling

`Reflection.Sampling` and its `.default` preset:

| Property | Default | What it does |
|---|---|---|
| `isEnabled` | `true` | Turn it off to draw light glints only, plus the stroke for `.solid`. |
| `radius` | `32` | The blur radius of the sample. ReflectiveKit applies `1.4 × radius` on top of the system blur, which has a floor (see [Known limitations](#known-limitations)). |
| `outset` | `64` | How far, in points, the sample reaches beyond the component. This is why the rim picks up colours *around* the view, not only behind it. |
| `saturation` | `2.5` | The saturation boost. |
| `contrast` | `1.5` | The contrast boost. |
| `brightness` | `nil` | `nil` uses `0.5 − 0.5 / contrast`, the shift that keeps black black under the contrast boost. A number overrides it. The value in use is `resolvedBrightness`. |

#### Bloom

`Reflection.Bloom(width:blur:opacity:)` has two presets:
- `.rim`: `8`, `5`, `0.5`.
- `.lightGlint`: `10`, `6`, `0.35`.

#### Lighting

`Reflection.Lighting` and its `.default` preset:

| Property | Default | What it does |
|---|---|---|
| `peak` | `0.8` | The strength of a glint when the light touches the surface. Strength falls off as `peak × falloff²`. |
| `range` | `240` | The distance, in points, from the light's edge to the surface at which the glint fades out. |
| `reach` | `56...260` | The clamp for the glint's radius along the rim. |
| `spread` | `1.3` | The glint radius as a multiple of the light's own radius. |
| `travel` | `1` | The extra glint radius added per point of distance between the light and the surface. |
| `bloom` | `.lightGlint` | The glow under each glint. |

### Builders

Each builder returns a modified copy:

| Builder | Changes |
|---|---|
| `.edges(_:)`, `.style(_:)`, `.lineWidth(_:)` | The matching property. |
| `.bloom(width:blur:opacity:)`, `.bloom(_:)` | The bloom: only the arguments you pass, or the whole value. |
| `.saturation(_:)`, `.contrast(_:)`, `.brightness(_:)` | The matching sampling value. |
| `.sampleRadius(_:)`, `.sampleOutset(_:)` | `sampling.radius` and `sampling.outset`. |
| `.sampling(_ isEnabled: Bool)`, `.sampling(_ sampling: Sampling)` | Sampling on or off, or the whole value. |
| `.lighting(_:)` | The whole lighting value. There are no per-field lighting builders. |
| `.edgeReach(_:)`, `.intensity(_:)`, `.blendMode(_:)` | The matching property. |

```swift
let softer = Reflection.rim
    .sampleRadius(20)
    .sampleOutset(40)
    .contrast(1.8)
    .brightness(nil)
    .intensity(0.8)

let stronger = Reflection.rim
    .sampling(Reflection.Sampling(radius: 24, saturation: 3))
    .bloom(.lightGlint)
    .edgeReach(0.6)
    .blendMode(.screen)

let glints = Reflection.rim.lighting(Reflection.Lighting(peak: 1, range: 280))
let memberwise = Reflection(edges: .bottom, lineWidth: 2, intensity: 0.8)
```

The [demo's Studio tab](#demo-app) has a control for every value and exports the matching Swift.

### Defaults for a whole hierarchy

`.reflectionDefaults(_:)` sets the reflection that the calls beneath it fall back on:

```swift
ContentView()
    .reflectionDefaults(.rim.lineWidth(2).saturation(3))
```

When no defaults are set, `Reflection.rim` is used.

| Call | Takes from the defaults |
|---|---|
| `.reflective()`, `.reflective(in:style:)`, `.reflective(true)`, `ReflectiveEdge(shape)`, `.reflectiveBarItem()` | Everything, edges included, and `style` when you pass one. |
| `.reflective(_ edges:in:style:)` | Everything but `edges`, which the call sets, and `style` when you pass one. |
| `.reflectiveTabBar()` | Everything but `edges`, which are always `.top`. |
| Any call with an explicit `Reflection` | Nothing. |

UIKit's `addReflection()` does not read the SwiftUI environment. It defaults to `.rim`.

## Light sources

Sampling picks up whatever is behind and around a view. Declared lights add a second, explicit input:
1. Mark any view as a light with `.reflectionLight(color)`. Passing `nil` makes the view stop being a light.
2. Add `.reflectionLighting()` to a common ancestor of the lights and the reflective views.

Each light then adds a glint of its colour to every reflective rim in that scope. The glint sits at the point of the rim nearest the light and faces it, fading with distance as [`Reflection.Lighting`](#lighting) describes.

```swift
struct Stage: View {

    var body: some View {
        ZStack {
            Circle()
                .fill(.pink)
                .frame(width: 40, height: 40)
                .offset(x: -120, y: -80)
                .reflectionLight(.pink)
            Text("Panel")
                .frame(width: 200, height: 120)
                .reflective(.rim.edges([.top, .leading]).sampling(false).lineWidth(2), in: .rect(cornerRadius: 24))
                .background(.ultraThinMaterial, in: .rect(cornerRadius: 24))
        }
        .reflectionLighting()
    }
}
```

Lights are SwiftUI-only. They do not reach UIKit-hosted reflections: `ReflectionView` and `addReflection`, the tab bar, and bar items.

## UIKit

```swift
let tile = UIView()
tile.layer.cornerRadius = 28
tile.layer.cornerCurve = .continuous
tile.addReflection(.rim.edges(.top))

tile.reflectionView?.reflection = .solid().edges(.top)
tile.removeReflection()
```

`addReflection(_:shape:)` returns the `ReflectionView` it installs, and the result is discardable. Calling it again updates that view instead of adding a second rim.

The rim installs inside the host. A host's `clipsToBounds` does not affect the colours it picks up.

On a `UIScrollView`, including `UITableView`, `UICollectionView` and `UITextView`, the rim stays on the visible bounds while the content scrolls, and draws above the scroll view's own subviews. This applies to the rim `addReflection()` manages; a `ReflectionView` you place inside a scroll view yourself scrolls with the content, as any subview does.

**Automatic corners**

With `shape: .automatic`, the default, the rim follows the host's corners:
- `layer.cornerRadius`, `layer.maskedCorners` and `layer.cornerCurve`;
- on iOS 26 and later, the view's corner configuration as well;
- a radius of half the short side or more becomes a capsule.

The corners are re-read on layout and whenever those layer properties change.

**Explicit shapes**

```swift
badge.addReflection(.rim.edges(.bottom), shape: .capsule)
avatar.addReflection(.rim.edges(.top), shape: .circle)
panel.addReflection(.rim.edges(.top), shape: .rect(cornerRadius: 16))
ticket.addReflection(.rim.edges([.top, .leading]), shape: .shape(UnevenRoundedRectangle(topLeadingRadius: 16, bottomTrailingRadius: 16)))
```

`ReflectionShape.rect(cornerRadius:style:)` defaults to a radius of `0` and `.continuous`.

<table>
  <tr>
    <td width="50%"><img src="docs/images/uikit-corners.png" alt="Three UIKit tiles, radius 12, two rounded corners and a capsule; jade bars above and below and an ultramarine block beside the middle tile light one edge each, and each rim follows its tile's corners"></td>
  </tr>
  <tr>
    <td align="center"><sub><code>addReflection()</code> with automatic corners</sub></td>
  </tr>
</table>

### `UIVisualEffectView` and `UIGlassEffect`

```swift
if #available(iOS 26, *) {
    let glass = UIVisualEffectView(effect: UIGlassEffect(style: .clear))
    glass.cornerConfiguration = .corners(radius: .fixed(26))
    glass.addReflection(.rim.edges(.top))
}
```

The rim lands in `glass.contentView` and follows the corner configuration. A `UIBlurEffect` view works the same way on any supported iOS version.

### A standalone `ReflectionView`

When you lay out views yourself, create the view directly:
- `ReflectionView(reflection: .rim, shape: .automatic)` uses those defaults.
- You position and size it.
- `cornerSourceView`, a weak reference, says whose corners `.automatic` follows. Without one, it follows its superview, or the effect view when it sits in a `contentView`.

```swift
let rim = ReflectionView(reflection: .rim.edges(.bottom), shape: .automatic)
rim.cornerSourceView = card
rim.frame = card.frame
container.addSubview(rim)
```

### Bar button items

`UIBarButtonItem.reflection` takes a `Reflection?`; `nil` removes the rim. On iOS 26 and later it lights the glass platter behind system items and custom-view items alike. Without a platter, only custom-view items get a rim, drawn on the custom view and following its corners. See [Bar items](#bar-items) for the full behaviour. The property is not available in app extensions.

```swift
let share = UIBarButtonItem(systemItem: .action)
share.reflection = .rim

let pill = UIBarButtonItem(customView: pillView)
if #available(iOS 26, *) {
    pill.hidesSharedBackground = true
}
pill.reflection = .rim

navigationItem.rightBarButtonItems = [share, pill]
```

## How it works

```mermaid
flowchart LR
    capture["Backdrop capture<br/>64 pt outset"] --> blur["Blur"]
    blur --> untint["Un-tint"]
    untint --> boost["Colour boost<br/>saturation 2.5, contrast 1.5<br/>black kept black"]
    boost --> rim["Rim mask<br/>1.5 pt line + bloom"]
    rim --> region["Edge-region mask"]
    region --> blend[".plusLighter<br/>over your view"]
    lights["Declared lights"] --> glints["Glints"]
    glints --> region
```

1. **Capture.** An untouched `UIVisualEffectView` with `UIBlurEffect(style: .light)` captures the backdrop. It extends `outset` (64 pt) beyond the view on every side, so the rim also sees what is *around* the component.
2. **Blur.** A SwiftUI blur of `1.4 × radius` is added on top of the system blur.
3. **Un-tint.** SwiftUI colour filters invert the `.light` style's tint and saturation exactly: saturation `1/1.8`, brightness `−0.15`, contrast `1/0.7`. What remains is the plain blurred backdrop.
4. **Colour boost.** Saturation `2.5` and contrast `1.5`. The brightness shift keeps black black.
5. **Rim mask.** The result is masked to a 1.5 pt line inside the shape plus a soft bloom.
6. **Edge region.** A second mask keeps only the requested edges, each fading toward the centre.
7. **Blend.** The rim is composited with `.plusLighter`, so it only ever adds light.

Declared light sources run beside the sampler. Each one adds a radial-gradient glint on the rim, masked toward the side that faces the light.

<p align="center">
  <img src="docs/images/pipeline.png" width="300" alt="The demo's How it works diagram: seven numbered steps, Capture, Blur, Un-tint, Boost, Mask, Edge region and Blend, each a small figure of a capsule over a vermilion disc drawn in flat mosaic tiles">
  <br>
  <sub>The demo's About tab shows all seven steps as a calm, numbered, static diagram built from flat mosaic tiles.</sub>
</p>

## App Store safety

**Backdrop sampling uses only documented, public API**:
- an untouched `UIVisualEffectView` with `UIBlurEffect(style: .light)`;
- SwiftUI colour filters that exactly invert that style's tint and saturation.

It uses no private classes, no selectors, no KVC, no subview access and no paused property animators.

**Fidelity.** The effect was first built with a private backdrop filter. The public sampler matches that reference at a rim cosine similarity of at least 0.995 on iOS 18.5, 26.0 and 27.2, measured on tab bars, chips, capsules and glass surfaces.

**The [system integrations](#system-components-experimental) are the only part that inspects system views.** They do it by reading class names through public calls, and are experimental for that reason.

## Accessibility

- **Reduce Transparency** removes the rim, the system integrations included.
- **Not interactive.** The rim is never hit-testable and is hidden from VoiceOver.
- **Right-to-left.** In right-to-left layouts, the leading and trailing corners are mirrored.

## Performance

**The sampler**
- It does no per-frame work on the main thread. The one exception is a rim on a scroll view itself, which moves its frame once per scroll tick to stay on the visible bounds.
- Each reflective view costs one system backdrop and one blur pass on the GPU.
- A row of dozens of reflective views is the intended use. With hundreds on screen, profile first.

**The system integrations**
- They follow their target with an adaptive display link: a few frames per second while searching, 10–20 fps when idle, and up to 120 fps briefly after the bar moves.
- They pause when hidden and under Reduce Transparency.
- A UIKit `UIBarButtonItem` without a custom view that is not on screen (for example, on a tab that is not selected) is looked for about once a second until it appears or its `reflection` is set to `nil`.

**Not yet measured:** GPU cost on a physical device. Profile with Instruments if the rim covers large or numerous views.

## Known limitations

- **Blur floor.** The system blur, σ ≈ 23 pt, always applies. A `radius` below about 12 cannot make the sample any sharper.
- **Snapshots.** `ImageRenderer` and `drawHierarchy` do not include the rim, because the backdrop is a live system view.
- **Animated corners.** An animated `cornerRadius` change jumps to the final value on UIKit rims.
- **OS drift.** The un-tint step depends on Apple's `.light` blur constants (white tint α 0.3, saturation 1.8). A future OS could shift the colours slightly; it cannot crash. The calibration constants live in one place in the package.
- **Lights stay in SwiftUI.** They do not cross into UIKit-hosted reflections.
- **System components are experimental.** See [above](#system-components-experimental).

## Demo app

The demo in `Examples/ReflectiveKitDemo` is a quiet, dark-only app with three tabs. It shows no code: the Swift lives in this README, and Studio copies it for you. Open the project and run; it needs no setup or extra tools:

```sh
open Examples/ReflectiveKitDemo/ReflectiveKitDemo.xcodeproj
```

Run the **ReflectiveKitDemo** scheme on an iOS 17+ simulator. To run on a device, choose your team under Signing.

<p align="center">
  <img src="docs/images/studio.png" width="250" alt="Studio: a black glass player below a saffron sun with its top rim lit, above the Scene and Preset rows and the Adjust list">
</p>

| Tab | Shows |
|---|---|
| **Overview** | A black glass capsule on a calm mesh-gradient hero, then five sections: Try it, In an app (a small streaming home screen with original poster art), Shapes & edges, Liquid Glass and UIKit. Every section has one stage and the same Off · On switch beneath it, and places its light beside the glass rather than behind it. |
| **Studio** | One component between flat-colour shapes. Pick a scene and a preset (Rim, Solid, Subtle, Bold), open **Adjust** for every `Reflection` parameter, and **Copy code** for the matching Swift. |
| **About** | What the package is, a seven-step "How it works" in static figures, why it is App Store safe, and diagnostics. |

**Launch arguments for screenshots and recordings.** Pass them in the scheme's **Arguments Passed On Launch**, or after the bundle identifier, `dev.reflectivekit.demo`, in `xcrun simctl launch`. They are read in `ReflectiveKitDemo/App/DemoLaunch.swift`.

| Argument | Effect |
|---|---|
| `-route <screen>` | Opens `overview`, `studio`, `about`, or a section as `section:<slug>`. The slugs are `try-it`, `in-an-app`, `shapes-edges`, `liquid-glass` and `uikit`. |
| `-capture 1` | Freezes animated backdrops and hides the Diagnostics row. |
| `-reflection off` | Opens with the Off · On switch on Off, for before-and-after pairs. |
| `-demoMotion <name>` | Plays a scripted motion: `overview`, `studio`, `try-it`, `in-an-app` or `shapes-edges`. Only `overview` and `studio` also play under `-capture 1`. |
| `-scroll <points>` | Scrolls Overview, Studio or About, as opened by `-route`, to this offset. On In an app, any value scrolls down to the Off · On switch. |
| `-sectionShape <name>` | Starts Shapes & edges on `capsule`, `circle`, `rounded` or `ticket`. |
| `-sectionEdges <name>` | Starts Shapes & edges on `all`, `top`, `bottom` or `sides`. |
| `-studioPreset <name>` | Starts Studio on `rim`, `solid`, `subtle` or `bold`. |
| `-studioScene <name>` | Starts Studio on `horizon`, `sun`, `columns` or `paper`. |
| `-studioEdges <list>` | Starts Studio with these edges, comma-separated: `top`, `bottom`, `leading`, `trailing` or `all`, as in `top,leading`. |
| `-studioAdjust 1` | Starts Studio with Adjust open. |
| `-pipelineStep <1–7>` | Shows one How it works step full screen, in place of the tabs. |
| `-lab <scene>` | Opens a verification scene: `tabView`, `toolbar`, `uikitTabBar`, `uikitBarItems` or `scrollHost`, which verifies a rim on a scroll view host. |

```sh
xcrun simctl launch booted dev.reflectivekit.demo -route section:in-an-app -capture 1
```

## FAQ

**Does it use private API?**
No. Sampling uses an untouched public `UIVisualEffectView` and SwiftUI colour filters. Only the experimental [system integrations](#system-components-experimental) look at system views, through public calls. See [App Store safety](#app-store-safety).

**Does it work without Liquid Glass?**
Yes. It runs on iOS 17 and later over any surface: materials, colours, images or nothing at all. On iOS 26 and later, apply it before `.glassEffect(...)`.

**Does it work with video?**
Yes. The backdrop capture sees `AVPlayerLayer` content, so rims over a playing video follow each frame.

**Why does my toolbar item show no rim?**
`Button("Title", systemImage:)` in a toolbar becomes a native bar item that ReflectiveKit cannot see. Use `Button { } label: { ... }`. See [Bar items](#bar-items).

**Why does the rim not appear at all?**
Check whether Reduce Transparency is on. Also check that the reflection is visible: `edges` is not empty, and `intensity` and `edgeReach` are above zero.

## License

ReflectiveKit is available under the MIT license. See [LICENSE](LICENSE).
