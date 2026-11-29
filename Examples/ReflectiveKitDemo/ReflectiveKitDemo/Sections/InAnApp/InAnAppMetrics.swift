//
//  InAnAppMetrics.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 29.11.2026.
//

import CoreGraphics

struct InAnAppMetrics: Equatable, Sendable {

    static let inset: CGFloat = 12
    static let chipsBottom: CGFloat = 46
    static let heroGap: CGFloat = 10
    static let sectionGap: CGFloat = 20
    static let rowGap: CGFloat = 32
    static let titleGap: CGFloat = 8
    static let cardGap: CGFloat = 10
    static let playerHeight: CGFloat = 64
    static let playerLift: CGFloat = 12
    static let restGap: CGFloat = 10

    let stageWidth: CGFloat
    let contentWidth: CGFloat
    let heroHeight: CGFloat
    let posterHeight: CGFloat
    let landscapeHeight: CGFloat
    let topInset: CGFloat
    let bottomInset: CGFloat
    let scriptedRise: CGFloat
    let scriptedSlide: CGFloat

    init(size: CGSize, hiddenBottom: CGFloat, titleHeight: CGFloat) {
        stageWidth = size.width
        contentWidth = max(size.width - 2 * Self.inset, 0)
        heroHeight = (contentWidth * 9 / 16).rounded()
        topInset = Self.chipsBottom + Self.heroGap
        bottomInset = hiddenBottom + Self.playerLift + Self.playerHeight + Self.restGap

        let titleBlock = titleHeight + Self.titleGap
        let rowTop = topInset + heroHeight + Self.sectionGap + titleBlock
        posterHeight = min(max(size.height - bottomInset - rowTop, 120), 260).rounded(.down)
        landscapeHeight = (posterHeight * 0.56).rounded()
        scriptedRise = Self.rowGap + titleBlock + landscapeHeight
        scriptedSlide = ((posterHeight * InAnAppRowStyle.portrait.aspectRatio).rounded() + Self.cardGap) * 1.5
    }
}
