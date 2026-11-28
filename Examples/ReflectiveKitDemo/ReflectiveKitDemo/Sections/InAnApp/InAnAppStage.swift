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

    private let isScripted = DemoLaunch.isScripted(.inAnApp)

    var body: some View {
        GeometryReader { proxy in
            let rowHeight = ((proxy.size.height - 32) / CGFloat(InAnAppCatalog.rows)).rounded(.down)
            InAnAppShelf(
                posters: InAnAppCatalog.posters(for: filter),
                rowHeight: max(rowHeight, 80),
                isScripted: isScripted
            )
            .id(filter)
            .transition(.opacity)
        }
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
                .padding(.horizontal, 12)
                .padding(.bottom, hiddenBottom + 12)
        }
        .sectionStage()
    }
}
