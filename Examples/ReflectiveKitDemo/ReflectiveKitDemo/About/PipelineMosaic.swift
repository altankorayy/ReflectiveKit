//
//  PipelineMosaic.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import SwiftUI

struct PipelineMosaic: View {

    var showsGaps = true

    var body: some View {
        Canvas { context, _ in
            let inset = showsGaps ? PipelineTuning.tileGap / 2 : 0
            for tile in PipelineMosaicTile.all {
                let rect = tile.rect.insetBy(dx: inset, dy: inset)
                context.fill(Path(rect), with: .color(V2Hue.vermilion.shade(tile.level)))
            }
        }
        .frame(width: PipelineTuning.region.width, height: PipelineTuning.region.height)
        .background(V2Surface.canvas)
    }
}

struct PipelineMosaicTile: Sendable {

    let rect: CGRect
    let level: Double

    static let all: [PipelineMosaicTile] = {
        let region = PipelineTuning.region
        let side = PipelineTuning.tile
        let columns = Int((region.width / side).rounded(.up))
        let rows = Int((region.height / side).rounded(.up))
        let origin = CGPoint(
            x: (region.width - CGFloat(columns) * side) / 2,
            y: (region.height - CGFloat(rows) * side) / 2
        )
        let disc = CGPoint(
            x: PipelineTuning.sourceCenter.x - (PipelineTuning.canvas.width - region.width) / 2,
            y: PipelineTuning.sourceCenter.y - (PipelineTuning.canvas.height - region.height) / 2
        )
        var tiles: [PipelineMosaicTile] = []
        for row in 0..<rows {
            for column in 0..<columns {
                let cell = CGRect(
                    x: origin.x + CGFloat(column) * side,
                    y: origin.y + CGFloat(row) * side,
                    width: side,
                    height: side
                )
                let level = quantized(coverage(of: cell.insetBy(dx: -side * PipelineTuning.tileReach, dy: -side * PipelineTuning.tileReach), disc: disc))
                guard level > 0 else { continue }
                tiles.append(PipelineMosaicTile(rect: cell, level: level))
            }
        }
        return tiles
    }()

    private static func coverage(of box: CGRect, disc: CGPoint) -> Double {
        let samples = 14
        let radius = PipelineTuning.sourceDiameter / 2
        var inside = 0
        for i in 0..<samples {
            for j in 0..<samples {
                let x = box.minX + (CGFloat(i) + 0.5) / CGFloat(samples) * box.width
                let y = box.minY + (CGFloat(j) + 0.5) / CGFloat(samples) * box.height
                if hypot(x - disc.x, y - disc.y) <= radius { inside += 1 }
            }
        }
        return Double(inside) / Double(samples * samples)
    }

    private static func quantized(_ coverage: Double) -> Double {
        let steps = Double(PipelineTuning.tileLevels)
        return (coverage * steps).rounded() / steps
    }
}
