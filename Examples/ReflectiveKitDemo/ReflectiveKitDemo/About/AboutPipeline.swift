//
//  AboutPipeline.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import SwiftUI

struct AboutPipeline: View {

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            AboutBlock(title: "How it works", text: "Seven steps turn the backdrop into one thin line of light.")
                .padding(.bottom, V2Space.s)
            ForEach(PipelineStep.allCases) { step in
                AboutPipelineRow(step: step)
            }
        }
    }
}
