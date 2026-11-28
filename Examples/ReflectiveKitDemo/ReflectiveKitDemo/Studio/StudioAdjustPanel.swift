//
//  StudioAdjustPanel.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import SwiftUI

struct StudioAdjustPanel: View {

    @Binding var config: StudioConfig
    @Binding var isExpanded: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            StudioDisclosureRow(isExpanded: $isExpanded)
                .overlay(alignment: .top) {
                    Rectangle()
                        .fill(V2Surface.hairline)
                        .frame(height: 1)
                }
            if isExpanded {
                VStack(alignment: .leading, spacing: 0) {
                    StudioShapeGroup(config: $config)
                    StudioLineGroup(config: $config)
                    StudioSamplingGroup(config: $config)
                }
                .transition(.opacity)
            }
        }
    }
}
