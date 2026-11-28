//
//  ReflectionRegionTests.swift
//  ReflectiveKit
//
//  Created by Altan Koray Benli on 26.11.2026.
//

import SwiftUI
import Testing

@testable import ReflectiveKit

@Suite("Reflection region")
struct ReflectionRegionTests {

    @Test("The whole rim needs no ramp, and no edges give none")
    func wholeAndEmpty() {
        #expect(ReflectionRegion.ramps(for: .all) == [])
        #expect(ReflectionRegion.ramps(for: []) == [])
    }

    @Test("A region lights from each named edge toward the centre, in top, bottom, leading, trailing order")
    func ramps() {
        #expect(ReflectionRegion.ramps(for: [.top, .leading]) == [.top, .leading])
        #expect(ReflectionRegion.ramps(for: .bottom) == [.bottom])
        #expect(ReflectionRegion.ramps(for: [.trailing, .leading, .top]) == [.top, .leading, .trailing])
        #expect(ReflectionRegion.ramps(for: [.trailing, .leading, .bottom]) == [.bottom, .leading, .trailing])
        #expect(ReflectionRegion.ramps(for: [.trailing, .leading, .bottom, .top]) == [])
        #expect(ReflectionRegion.ramps(for: .vertical) == [.top, .bottom])
        #expect(ReflectionRegion.ramps(for: .horizontal) == [.leading, .trailing])
    }

    @Test("A full reach fades out at the centre, a shorter one closer to the edge")
    func reach() {
        #expect(ReflectionRegion.end(from: .top, reach: 1) == .center)
        #expect(ReflectionRegion.end(from: .bottom, reach: 1) == .center)
        #expect(ReflectionRegion.end(from: .leading, reach: 1) == .center)
        #expect(ReflectionRegion.end(from: .trailing, reach: 1) == .center)
        #expect(ReflectionRegion.end(from: .top, reach: 0.5) == UnitPoint(x: 0.5, y: 0.25))
        #expect(ReflectionRegion.end(from: .trailing, reach: 0.5) == UnitPoint(x: 0.75, y: 0.5))
        #expect(ReflectionRegion.end(from: .bottom, reach: 2) == UnitPoint(x: 0.5, y: 0))
    }
}
