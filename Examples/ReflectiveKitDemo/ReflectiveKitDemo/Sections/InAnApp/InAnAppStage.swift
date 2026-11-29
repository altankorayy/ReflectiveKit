//
//  InAnAppStage.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import SwiftUI

struct InAnAppStage: View {

    let isReflecting: Bool
    let hiddenBottom: CGFloat
    let visibleTop: CGFloat

    @State private var filter = InAnAppFilter.forYou
    @State private var chipsInset: CGFloat = 0
    @State private var titleHeight: CGFloat = 20

    private let isScripted = DemoLaunch.isScripted(.inAnApp)

    var body: some View {
        GeometryReader { proxy in
            let metrics = InAnAppMetrics(size: proxy.size, hiddenBottom: hiddenBottom, titleHeight: titleHeight)
            if isScripted {
                InAnAppScriptedFeed(filter: filter, metrics: metrics, titleHeight: $titleHeight)
            } else {
                ScrollView {
                    InAnAppFeed(filter: filter, metrics: metrics, scriptedSlide: nil, titleHeight: $titleHeight)
                }
                .defaultScrollAnchor(.top)
                .scrollIndicators(.hidden)
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
        .onGeometryChange(for: CGFloat.self) { [visibleTop] proxy in
            max(0, visibleTop - proxy.frame(in: .global).minY).rounded()
        } action: {
            chipsInset = $0
        }
        .overlay(alignment: .top) {
            InAnAppChips(selection: $filter, isReflecting: isReflecting)
                .padding(.top, 7 + chipsInset)
        }
        .overlay(alignment: .bottom) {
            InAnAppPlayerBar(isReflecting: isReflecting)
                .padding(.horizontal, InAnAppMetrics.inset)
                .padding(.bottom, hiddenBottom + InAnAppMetrics.playerLift)
        }
        .sectionStage()
    }
}
