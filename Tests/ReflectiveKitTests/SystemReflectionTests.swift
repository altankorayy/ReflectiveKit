//
//  SystemReflectionTests.swift
//  ReflectiveKit
//
//  Created by Altan Koray Benli on 26.11.2026.
//

import SwiftUI
import Testing

@testable import ReflectiveKit

@Suite("System reflection placement")
struct SystemReflectionPlacementTests {

    private let host = CGRect(x: 0, y: 0, width: 440, height: 956)

    @Test("Frames match only within a hundredth of a point on every side")
    func frameMatching() {
        let frame = CGRect(x: 83, y: 873, width: 274, height: 62)
        #expect(SystemReflectionPlacement.matches(frame, frame))
        #expect(SystemReflectionPlacement.matches(frame, frame.offsetBy(dx: 0.005, dy: -0.005)))
        #expect(!SystemReflectionPlacement.matches(frame, frame.offsetBy(dx: 0, dy: 0.5)))
        #expect(!SystemReflectionPlacement.matches(frame, frame.insetBy(dx: 0.02, dy: 0)))
    }

    @Test("Opacity multiplies down the chain and a hidden step hides everything")
    func opacityAccumulation() {
        #expect(SystemReflectionPlacement.opacity(of: []) == 1)
        let half = SystemReflectionLayer(isHidden: false, opacity: 0.5)
        let full = SystemReflectionLayer(isHidden: false, opacity: 1)
        #expect(SystemReflectionPlacement.opacity(of: [half, full, half]) == 0.25)
        #expect(SystemReflectionPlacement.opacity(of: [full, SystemReflectionLayer(isHidden: true, opacity: 1)]) == 0)
        #expect(SystemReflectionPlacement.opacity(of: [SystemReflectionLayer(isHidden: false, opacity: 1.4)]) == 1)
        #expect(SystemReflectionPlacement.opacity(of: [SystemReflectionLayer(isHidden: false, opacity: -1)]) == 0)
    }

    @Test("A flat bar background is as visible as its most visible content, so a scroll-edge bar draws nothing")
    func backgroundVisibility() {
        let transparentEffect = SystemReflectionNode(opacity: 0, children: [SystemReflectionNode()])
        let shadowWithClearImage = SystemReflectionNode(children: [SystemReflectionNode(opacity: 0)])
        #expect(SystemReflectionPlacement.visibility(of: [transparentEffect, shadowWithClearImage]) == 0)
        let opaqueEffect = SystemReflectionNode(children: [SystemReflectionNode()])
        #expect(SystemReflectionPlacement.visibility(of: [opaqueEffect, shadowWithClearImage]) == 1)
        let fading = SystemReflectionNode(opacity: 0.5, children: [SystemReflectionNode(opacity: 0.5)])
        #expect(SystemReflectionPlacement.visibility(of: [fading]) == 0.25)
        #expect(SystemReflectionPlacement.visibility(of: [SystemReflectionNode(isHidden: true)]) == 0)
        #expect(SystemReflectionPlacement.visibility(of: []) == 1)
    }

    @Test("A tab bar is drawn only while it sits in the lower half, so an iPad top tab bar draws nothing")
    func placeability() {
        let bottomCapsule = CGRect(x: 83, y: 873, width: 274, height: 62)
        let topTabBar = CGRect(x: 300, y: 32, width: 234, height: 44)
        #expect(SystemReflectionPlacement.isPlaceable(bottomCapsule, in: host))
        #expect(!SystemReflectionPlacement.isPlaceable(topTabBar, in: host))
    }

    @Test("Off-screen, empty or non-finite frames are never placed")
    func failsClosedOnBadFrames() {
        #expect(!SystemReflectionPlacement.isPlaceable(CGRect(x: 0, y: 1000, width: 440, height: 83), in: host))
        #expect(!SystemReflectionPlacement.isPlaceable(CGRect(x: 0, y: 900, width: 0, height: 83), in: host))
        #expect(!SystemReflectionPlacement.isPlaceable(CGRect(x: 0, y: 900, width: 440, height: 83), in: .zero))
        #expect(!SystemReflectionPlacement.isPlaceable(.null, in: host))
    }

    @Test("Frames with a non-finite or negative width or height are never placed")
    func failsClosedOnBadSizes() {
        let origin = CGPoint(x: 83, y: 873)
        #expect(!SystemReflectionPlacement.isPlaceable(CGRect(origin: origin, size: CGSize(width: CGFloat.infinity, height: 62)), in: host))
        #expect(!SystemReflectionPlacement.isPlaceable(CGRect(origin: origin, size: CGSize(width: 274, height: CGFloat.infinity)), in: host))
        #expect(!SystemReflectionPlacement.isPlaceable(CGRect(origin: origin, size: CGSize(width: CGFloat.nan, height: 62)), in: host))
        #expect(!SystemReflectionPlacement.isPlaceable(CGRect(origin: origin, size: CGSize(width: 274, height: CGFloat.nan)), in: host))
        #expect(!SystemReflectionPlacement.isPlaceable(CGRect(origin: origin, size: CGSize(width: -274, height: 62)), in: host))
        #expect(!SystemReflectionPlacement.isPlaceable(CGRect(origin: origin, size: CGSize(width: 274, height: -62)), in: host))
        #expect(!SystemReflectionPlacement.isPlaceable(CGRect(origin: origin, size: CGSize(width: 274, height: 62)),
                                                       in: CGRect(x: 0, y: 0, width: CGFloat.infinity, height: 956)))
        #expect(SystemReflectionPlacement.isPlaceable(CGRect(origin: origin, size: CGSize(width: 274, height: 62)), in: host))
    }

    @Test("A flat bar lights only its top edge, facing the content; the glass capsule keeps the requested edges")
    func edgeChoice() {
        #expect(SystemReflectionPlacement.edges(.all, on: .rectangle) == .top)
        #expect(SystemReflectionPlacement.edges(.bottom, on: .rectangle) == .top)
        #expect(SystemReflectionPlacement.edges([], on: .rectangle) == [])
        #expect(SystemReflectionPlacement.edges(.top, on: .capsule) == .top)
        #expect(SystemReflectionPlacement.edges([.top, .leading], on: .capsule) == [.top, .leading])
        #expect(SystemReflectionPlacement.edges([], on: .capsule) == [])
    }

    @Test("An upright capsule turns the requested edges so the one that faced the content still faces it")
    func uprightCapsuleEdges() {
        let foldedWindow = CGRect(x: 0, y: 0, width: 466, height: 678)
        let rightTabBar = CGRect(x: 394, y: 492, width: 48, height: 162)
        let leftTabBar = CGRect(x: 24, y: 492, width: 48, height: 162)
        let rightItems = CGRect(x: 394, y: 174, width: 48, height: 100)

        #expect(SystemReflectionPlacement.edges(.top, on: .capsule, frame: rightTabBar, in: foldedWindow) == .leading)
        #expect(SystemReflectionPlacement.edges(.top, on: .capsule, frame: leftTabBar, in: foldedWindow) == .trailing)
        #expect(SystemReflectionPlacement.edges(.bottom, on: .capsule, frame: rightTabBar, in: foldedWindow) == .trailing)
        #expect(SystemReflectionPlacement.edges(.trailing, on: .capsule, frame: rightTabBar, in: foldedWindow) == .bottom)
        #expect(SystemReflectionPlacement.edges(.all, on: .capsule, frame: rightTabBar, in: foldedWindow) == .all)
        #expect(SystemReflectionPlacement.edges(.bottom, on: .capsule, frame: rightItems, in: foldedWindow, home: .top) == .leading)
        #expect(SystemReflectionPlacement.edges(.bottom, on: .rectangle, frame: rightTabBar, in: foldedWindow) == .top)
    }

    @Test("On an upright bar the leading end is always the first item's end at the top, whatever the side, bar or direction")
    func uprightBarEnds() {
        let foldedWindow = CGRect(x: 0, y: 0, width: 466, height: 678)
        let rightTabBar = CGRect(x: 394, y: 492, width: 48, height: 162)
        let leftTabBar = CGRect(x: 24, y: 492, width: 48, height: 162)
        let rightItems = CGRect(x: 394, y: 174, width: 48, height: 100)

        #expect(SystemReflectionPlacement.edges(.leading, on: .capsule, frame: rightTabBar, in: foldedWindow) == .top)
        #expect(SystemReflectionPlacement.edges(.leading, on: .capsule, frame: leftTabBar, in: foldedWindow) == .top)
        #expect(SystemReflectionPlacement.edges(.leading, on: .capsule, frame: rightItems, in: foldedWindow, home: .top) == .top)
        #expect(SystemReflectionPlacement.edges(.leading, on: .capsule, frame: rightTabBar, in: foldedWindow, isRightToLeft: true) == .top)
        #expect(SystemReflectionPlacement.edges(.trailing, on: .capsule, frame: rightItems, in: foldedWindow, home: .top, isRightToLeft: true) == .bottom)
        #expect(SystemReflectionPlacement.edges([.top, .leading], on: .capsule, frame: rightTabBar, in: foldedWindow) == [.leading, .top])
    }

    @Test("Requested sides are read in the host's direction and handed to a left-to-right rim")
    func rightToLeftEdges() {
        let bottomCapsule = CGRect(x: 83, y: 873, width: 274, height: 62)
        let rightTabBar = CGRect(x: 394, y: 492, width: 48, height: 162)
        let foldedWindow = CGRect(x: 0, y: 0, width: 466, height: 678)

        #expect(SystemReflectionPlacement.edges(.leading, on: .capsule, frame: bottomCapsule, in: host, isRightToLeft: true) == .trailing)
        #expect(SystemReflectionPlacement.edges([.top, .trailing], on: .capsule, frame: bottomCapsule, in: host, isRightToLeft: true) == [.top, .leading])
        #expect(SystemReflectionPlacement.edges(.top, on: .capsule, frame: rightTabBar, in: foldedWindow, isRightToLeft: true) == .leading)
    }

    @Test("Only a capsule clearly taller than wide is upright, so a round or squarish platter keeps its edges")
    func uprightness() {
        #expect(SystemReflectionPlacement.isUpright(CGRect(x: 0, y: 0, width: 48, height: 162)))
        #expect(SystemReflectionPlacement.isUpright(CGRect(x: 0, y: 0, width: 48, height: 100)))
        #expect(!SystemReflectionPlacement.isUpright(CGRect(x: 0, y: 0, width: 48, height: 48)))
        #expect(!SystemReflectionPlacement.isUpright(CGRect(x: 0, y: 0, width: 44, height: 52)))
        #expect(SystemReflectionPlacement.edges(.bottom, on: .capsule, frame: CGRect(x: 400, y: 20, width: 44, height: 52), in: host, home: .top) == .bottom)
    }

    @Test("A bar known to stand upright turns its edges even on a round platter, and a flat one never turns")
    func uprightByBar() {
        let foldedWindow = CGRect(x: 0, y: 0, width: 466, height: 678)
        let roundPocket = CGRect(x: 394, y: 234, width: 48, height: 48)
        let rightTabBar = CGRect(x: 394, y: 492, width: 48, height: 162)
        #expect(SystemReflectionPlacement.edges(.bottom, on: .capsule, frame: roundPocket, in: foldedWindow, home: .top, standsUpright: true) == .leading)
        #expect(SystemReflectionPlacement.edges(.bottom, on: .capsule, frame: roundPocket, in: foldedWindow, home: .top) == .bottom)
        #expect(SystemReflectionPlacement.edges(.top, on: .capsule, frame: rightTabBar, in: foldedWindow, standsUpright: false) == .top)
    }

    @Test("Upright platters of bar width count as item platters, as the iPhone Duo's side pocket draws them")
    func uprightPlatterSize() {
        #expect(SystemReflectionPlacement.isPlatterSized(CGSize(width: 48, height: 100)))
        #expect(SystemReflectionPlacement.isPlatterSized(CGSize(width: 48, height: 60)))
        #expect(!SystemReflectionPlacement.isPlatterSized(CGSize(width: 20, height: 100)))
        #expect(!SystemReflectionPlacement.isPlatterSized(CGSize(width: 106, height: 440)))
        #expect(SystemReflectionPlacement.isPlatterSized(CGSize(width: 48, height: 61)))
        #expect(SystemReflectionPlacement.isPlatterSized(CGSize(width: 48, height: 66)))
        #expect(SystemReflectionPlacement.isPlatterSized(CGSize(width: 48, height: 72)))
        #expect(!SystemReflectionPlacement.isPlatterSized(CGSize(width: 48, height: 2000)))
    }

    @Test("An upright tab bar is placed wherever it stands; a flat one still needs the lower half")
    func uprightPlaceability() {
        let foldedWindow = CGRect(x: 0, y: 0, width: 466, height: 678)
        let centredSideBar = CGRect(x: 394, y: 200, width: 48, height: 162)
        let topTabBar = CGRect(x: 116, y: 32, width: 234, height: 44)
        #expect(SystemReflectionPlacement.isPlaceable(centredSideBar, in: foldedWindow))
        #expect(!SystemReflectionPlacement.isPlaceable(topTabBar, in: foldedWindow))
    }

    @Test("A re-parenting capsule holds its rim only while it is visible, or while its chain cannot be read")
    func holdingPlacement() {
        #expect(SystemReflectionPlacement.holdsPlacement(isReparenting: true, opacity: 1))
        #expect(SystemReflectionPlacement.holdsPlacement(isReparenting: true, opacity: nil))
        #expect(!SystemReflectionPlacement.holdsPlacement(isReparenting: true, opacity: 0))
        #expect(!SystemReflectionPlacement.holdsPlacement(isReparenting: false, opacity: 1))
    }

    @Test("Flat bars overhang the screen sideways so their side strokes stay off-screen")
    func flatOverhang() {
        let bar = CGRect(x: 0, y: 873, width: 440, height: 83)
        let placed = SystemReflectionPlacement.frame(bar, on: .rectangle)
        #expect(placed.minX < -SystemReflectionPlacement.flatOverhang + 0.5)
        #expect(placed.maxX > 440 + SystemReflectionPlacement.flatOverhang - 0.5)
        #expect(placed.minY == bar.minY && placed.height == bar.height)
        #expect(SystemReflectionPlacement.frame(bar, on: .capsule) == bar)
    }

    @Test("Bar-item platters may sit anywhere; only the tab bar needs the lower half")
    func barItemPlacement() {
        let topPlatter = CGRect(x: 20, y: 62, width: 62.3, height: 44)
        #expect(SystemReflectionPlacement.isPlaceable(topPlatter, in: host, requiresLowerHalf: false))
        #expect(!SystemReflectionPlacement.isPlaceable(topPlatter, in: host, requiresLowerHalf: true))
        #expect(!SystemReflectionPlacement.isPlaceable(CGRect(x: 20, y: -100, width: 62, height: 44), in: host, requiresLowerHalf: false))
    }

    @Test("Only bar-sized, roughly capsule-shaped views count as item platters")
    func platterSize() {
        #expect(SystemReflectionPlacement.isPlatterSized(CGSize(width: 62.3, height: 44)))
        #expect(SystemReflectionPlacement.isPlatterSized(CGSize(width: 99.3, height: 44)))
        #expect(SystemReflectionPlacement.isPlatterSized(CGSize(width: 44, height: 44)))
        #expect(!SystemReflectionPlacement.isPlatterSized(CGSize(width: 440, height: 106)))
        #expect(!SystemReflectionPlacement.isPlatterSized(CGSize(width: 20, height: 44)))
        #expect(!SystemReflectionPlacement.isPlatterSized(.zero))
    }

    @Test("Shared glass shows as a side inset around the item; a hidden shared background has none")
    func sharedGlass() {
        let platter = CGRect(x: 0, y: 0, width: 99.7, height: 44)
        #expect(SystemReflectionPlacement.hasSharedGlass(content: CGRect(x: 4, y: 4, width: 91.7, height: 36), in: platter))
        #expect(!SystemReflectionPlacement.hasSharedGlass(content: CGRect(x: 0, y: 4, width: 99.7, height: 36), in: platter))
        let group = CGRect(x: 0, y: 0, width: 99.3, height: 44)
        #expect(SystemReflectionPlacement.hasSharedGlass(content: CGRect(x: 4, y: 4, width: 37.3, height: 36), in: group))
        #expect(SystemReflectionPlacement.hasSharedGlass(content: CGRect(x: 57.3, y: 4, width: 38, height: 36), in: group))
    }

    @Test("A container change after a known container is a re-parent")
    func reparenting() {
        let first = ObjectIdentifier(NSObject.self)
        let second = ObjectIdentifier(NSString.self)
        #expect(!SystemReflectionPlacement.isReparenting(from: nil, to: first))
        #expect(!SystemReflectionPlacement.isReparenting(from: first, to: first))
        #expect(SystemReflectionPlacement.isReparenting(from: first, to: second))
        #expect(SystemReflectionPlacement.isReparenting(from: first, to: nil))
    }
}

@Suite("System reflection pacing")
struct SystemReflectionPacerTests {

    @Test("Searching runs at 2 Hz and a change settles at 120 Hz for 0.7 s before idling at 15 Hz")
    func pacing() {
        var pacer = SystemReflectionPacer()
        #expect(pacer.searching() == .search)
        #expect(SystemReflectionPacer.Rate.search.preferred == 2)
        #expect(pacer.tracking(isChanging: false, now: 10) == .idle)
        #expect(SystemReflectionPacer.Rate.idle.preferred == 15)
        #expect(pacer.tracking(isChanging: true, now: 10) == .settling)
        #expect(SystemReflectionPacer.Rate.settling.preferred == 120)
        #expect(pacer.tracking(isChanging: false, now: 10.5) == .settling)
        #expect(pacer.tracking(isChanging: false, now: 10.71) == .idle)
    }

    @Test("Losing the target drops any pending settle")
    func searchingResetsSettle() {
        var pacer = SystemReflectionPacer()
        _ = pacer.tracking(isChanging: true, now: 5)
        _ = pacer.searching()
        #expect(pacer.tracking(isChanging: false, now: 5.1) == .idle)
    }

    @Test("Every rate keeps its preferred value inside its range")
    func ranges() {
        for rate in [SystemReflectionPacer.Rate.search, .idle, .settling] {
            #expect(rate.minimum <= rate.preferred && rate.preferred <= rate.maximum)
        }
    }
}

@Suite("System reflection claims")
struct SystemReflectionClaimsTests {

    private final class Owner {}

    @Test("The latest claim wins, and releasing it falls back to the earlier one")
    func latestWins() {
        let first = Owner()
        let second = Owner()
        var claims = SystemReflectionClaims()
        #expect(claims.isEmpty && claims.current == nil)
        claims.claim(.rim, by: ObjectIdentifier(first))
        claims.claim(.rim.edges(.top), by: ObjectIdentifier(second))
        #expect(claims.current == .rim.edges(.top))
        claims.claim(nil, by: ObjectIdentifier(second))
        #expect(claims.current == .rim)
        #expect(claims.reflection(claimedBy: ObjectIdentifier(second)) == nil)
        claims.claim(nil, by: ObjectIdentifier(first))
        #expect(claims.isEmpty)
    }

    @Test("Updating a claim keeps its place, and releasing an unknown owner changes nothing")
    func updateInPlace() {
        let first = Owner()
        let second = Owner()
        var claims = SystemReflectionClaims()
        claims.claim(.rim, by: ObjectIdentifier(first))
        claims.claim(.rim.edges(.top), by: ObjectIdentifier(second))
        claims.claim(.rim.intensity(0.5), by: ObjectIdentifier(first))
        #expect(claims.current == .rim.edges(.top))
        #expect(claims.reflection(claimedBy: ObjectIdentifier(first)) == .rim.intensity(0.5))
        claims.claim(nil, by: ObjectIdentifier(Owner()))
        #expect(claims.current == .rim.edges(.top))
    }

    @Test("A deeper claim wins over a shallower one, whichever resolved first")
    func deeperWins() {
        let root = Owner()
        let page = Owner()
        var claims = SystemReflectionClaims()
        claims.claim(.rim.intensity(0), by: ObjectIdentifier(page), depth: 12)
        claims.claim(.rim.edges(.top), by: ObjectIdentifier(root), depth: 3)
        #expect(claims.current == .rim.intensity(0))
        claims.claim(nil, by: ObjectIdentifier(page))
        #expect(claims.current == .rim.edges(.top))
    }
}

@Suite("System layouts")
struct SystemReflectionLayoutTests {

    @Test("iOS 26 and later use glass bars, earlier versions flat bars")
    func layoutByVersion() {
        #expect(SystemReflectionLayout.layout(majorVersion: 17) == .flat)
        #expect(SystemReflectionLayout.layout(majorVersion: 18) == .flat)
        #expect(SystemReflectionLayout.layout(majorVersion: 26) == .glass)
        #expect(SystemReflectionLayout.layout(majorVersion: 27) == .glass)
    }

    @Test("The iPad top tab bar of iOS 18 and later, Mac idioms and pre-17 systems are not supported; a compact iPad is")
    func support() {
        func supported(_ major: Int, pad: Bool = false, phoneOrPad: Bool = true, compact: Bool = false, mac: Bool = false) -> Bool {
            SystemReflectionLayout.isSupported(
                .tabBar,
                majorVersion: major,
                isPhoneOrPad: phoneOrPad,
                isPad: pad,
                isCompactWidth: compact,
                isMac: mac
            )
        }
        #expect(supported(27))
        #expect(supported(18))
        #expect(supported(17, pad: true))
        #expect(!supported(18, pad: true))
        #expect(!supported(27, pad: true))
        #expect(supported(27, pad: true, compact: true))
        #expect(supported(18, pad: true, compact: true))
        #expect(!supported(27, phoneOrPad: false))
        #expect(!supported(27, phoneOrPad: false, compact: true))
        #expect(!supported(16))
        #expect(!supported(27, mac: true))
        #expect(!supported(18, mac: true))
    }

    @Test("Bar items are supported exactly where item platters are: glass systems, not on a Mac, on any idiom or width")
    func barItemSupport() {
        func supported(_ major: Int, pad: Bool = false, phoneOrPad: Bool = true, compact: Bool = false, mac: Bool = false) -> Bool {
            SystemReflectionLayout.isSupported(
                .barItems,
                majorVersion: major,
                isPhoneOrPad: phoneOrPad,
                isPad: pad,
                isCompactWidth: compact,
                isMac: mac
            )
        }
        #expect(supported(26))
        #expect(supported(27))
        #expect(supported(27, pad: true))
        #expect(supported(27, pad: true, compact: true))
        #expect(!supported(18))
        #expect(!supported(17, pad: true))
        #expect(!supported(26, mac: true))
        #expect(!supported(27, phoneOrPad: false, mac: true))
        for major in [17, 18, 26, 27] {
            for mac in [false, true] {
                #expect(supported(major, mac: mac) == SystemReflectionLayout.supportsItemPlatters(majorVersion: major, isMac: mac))
            }
        }
        #expect(ReflectiveSystem.Component.allCases.contains(.barItems))
    }

    @Test("Bar-item platters exist only on glass systems, never on a Mac")
    func itemPlatterSupport() {
        #expect(SystemReflectionLayout.supportsItemPlatters(majorVersion: 26, isMac: false))
        #expect(SystemReflectionLayout.supportsItemPlatters(majorVersion: 27, isMac: false))
        #expect(!SystemReflectionLayout.supportsItemPlatters(majorVersion: 18, isMac: false))
        #expect(!SystemReflectionLayout.supportsItemPlatters(majorVersion: 26, isMac: true))
    }
}

@Suite("System reflection bookkeeping")
struct SystemReflectionBookkeepingTests {

    private final class Overlay {}

    @Test("Overlays grow and shrink to the target count, handing back the ones removed")
    func resizing() {
        var slots = SystemReflectionSlots<Overlay>()
        let none = slots.resize(to: 2, adding: (0..<slots.shortfall(to: 2)).map { _ in Overlay() })
        #expect(none.isEmpty)
        #expect(slots.overlays.count == 2)
        let last = slots.overlays[1]
        let removed = slots.resize(to: 1, adding: (0..<slots.shortfall(to: 1)).map { _ in Overlay() })
        #expect(removed.count == 1 && removed[0] === last)
        #expect(slots.overlay(at: 1) == nil)
        let rest = slots.resize(to: -1, adding: (0..<slots.shortfall(to: -1)).map { _ in Overlay() })
        #expect(rest.count == 1)
        #expect(slots.overlays.isEmpty)
        #expect(slots.shortfall(to: 3) == 3)
        let capped = slots.resize(to: 1, adding: [Overlay(), Overlay()])
        #expect(capped.isEmpty && slots.overlays.count == 1)
    }

    @Test("A container change on a known slot is a re-parent, and writes past the end are ignored")
    func containers() {
        var slots = SystemReflectionSlots<Overlay>()
        _ = slots.resize(to: 1, adding: (0..<slots.shortfall(to: 1)).map { _ in Overlay() })
        let first = ObjectIdentifier(NSObject.self)
        let second = ObjectIdentifier(NSString.self)
        let moves = [
            slots.moveContainer(at: 0, to: first),
            slots.moveContainer(at: 0, to: first),
            slots.moveContainer(at: 0, to: second),
            slots.moveContainer(at: 3, to: first)
        ]
        #expect(moves == [false, false, true, false])
        _ = slots.resize(to: 2, adding: (0..<slots.shortfall(to: 2)).map { _ in Overlay() })
        let fresh = slots.moveContainer(at: 1, to: first)
        #expect(!fresh)
    }

    @Test("Placement does not re-enter, and an uninstall outside placement runs at once")
    func reentrantPlacement() {
        var slots = SystemReflectionSlots<Overlay>()
        let steps = [
            slots.requestUninstall(),
            slots.beginPlacing(),
            slots.beginPlacing(),
            slots.endPlacing(),
            slots.beginPlacing()
        ]
        #expect(steps == [true, true, false, false, true])
    }

    @Test("A release during placement is deferred, stops placement, survives the overlays shrinking, and uninstalls once at the end")
    func releaseDuringPlacement() {
        var slots = SystemReflectionSlots<Overlay>()
        _ = slots.resize(to: 2, adding: (0..<slots.shortfall(to: 2)).map { _ in Overlay() })
        let began = slots.beginPlacing()
        #expect(began)
        var placed: [Int] = []
        var deferred: [Bool] = []
        var lateWrites: [Bool] = []
        for index in 0..<2 where slots.mayPlace {
            guard slots.overlay(at: index) != nil else { break }
            placed.append(index)
            _ = slots.moveContainer(at: index, to: ObjectIdentifier(Overlay.self))
            deferred.append(slots.requestUninstall())
            deferred.append(slots.requestUninstall())
            #expect(slots.overlays.count == 2)
            _ = slots.resize(to: 0, adding: (0..<slots.shortfall(to: 0)).map { _ in Overlay() })
            lateWrites.append(slots.moveContainer(at: index, to: nil))
        }
        #expect(placed == [0])
        #expect(deferred == [false, false])
        #expect(lateWrites == [false])
        #expect(slots.overlay(at: 1) == nil)
        let due = slots.endPlacing()
        let dueAgain = slots.endPlacing()
        #expect(due && !dueAgain)
        #expect(slots.mayPlace)
        let immediate = slots.requestUninstall()
        #expect(immediate)
        let leftover = slots.removeAll()
        #expect(leftover.isEmpty)
    }

    @Test("Overlays are raised above the bar only when they sit at or below it, and the order is otherwise left alone")
    func stacking() {
        #expect(SystemReflectionStacking.action(overlayIndex: 5, barIndex: 2) == .keep)
        #expect(SystemReflectionStacking.action(overlayIndex: 2, barIndex: 2) == .insertAboveBar)
        #expect(SystemReflectionStacking.action(overlayIndex: 1, barIndex: 2) == .insertAboveBar)
        #expect(SystemReflectionStacking.action(overlayIndex: nil, barIndex: 2) == .insertAboveBar)
        #expect(SystemReflectionStacking.action(overlayIndex: nil, barIndex: nil) == .addToFront)
        #expect(SystemReflectionStacking.action(overlayIndex: 0, barIndex: nil) == .keep)
    }

    @Test("Above a bar that raises itself, an overlay is added once and then left where it is, so it never fights the system")
    func stackingAboveSelfRaisingBar() {
        #expect(SystemReflectionStacking.action(overlayIndex: nil, barIndex: 4, barRaisesItself: true) == .addToFront)
        #expect(SystemReflectionStacking.action(overlayIndex: 1, barIndex: 4, barRaisesItself: true) == .keep)
        #expect(SystemReflectionStacking.action(overlayIndex: 5, barIndex: 4, barRaisesItself: true) == .keep)
    }

    @Test("Claims are revalidated at most four times a second, and a forced check never repeats within one tick")
    func revalidation() {
        var revalidation = SystemReflectionRevalidation()
        let checks = [
            revalidation.isDue(now: 10),
            revalidation.isDue(now: 10.1),
            revalidation.isDue(now: 10.24),
            revalidation.isDue(now: 10.25),
            revalidation.force(now: 10.25),
            revalidation.force(now: 10.3),
            revalidation.isDue(now: 10.4),
            revalidation.isDue(now: 10.6),
            revalidation.isDue(now: 2)
        ]
        #expect(checks == [true, false, false, true, false, true, false, true, true])
    }

    @Test("Retries back off by doubling up to the limit and start over after a reset")
    func backoff() {
        var backoff = SystemReflectionBackoff(initial: .milliseconds(500), limit: .seconds(5))
        let delays = (0..<6).map { _ in backoff.next() }
        #expect(delays == [.milliseconds(500), .seconds(1), .seconds(2), .seconds(4), .seconds(5), .seconds(5)])
        backoff.reset()
        let restarted = backoff.next()
        #expect(restarted == .milliseconds(500))
        var inverted = SystemReflectionBackoff(initial: .seconds(2), limit: .seconds(1))
        let pinned = [inverted.next(), inverted.next()]
        #expect(pinned == [.seconds(2), .seconds(2)])
    }

    @Test("No-argument system forms follow the reflection defaults; explicit forms keep their value, nil included")
    func requests() {
        let defaults = Reflection.rim.lineWidth(3)
        #expect(SystemReflectionRequest.defaults(edges: .top).resolved(defaults: defaults) == defaults.edges(.top))
        #expect(SystemReflectionRequest.defaults(edges: nil).resolved(defaults: defaults) == defaults)
        #expect(SystemReflectionRequest.explicit(.rim).resolved(defaults: defaults) == .rim)
        #expect(SystemReflectionRequest.explicit(nil).resolved(defaults: defaults) == nil)
        #expect(SystemReflectionRequest.explicit(.rim.edges([])).resolved(defaults: defaults) == .rim.edges([]))
    }
}
