//
//  V2TryItDiscLayer.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import SwiftUI

struct V2TryItDiscLayer: View {

    @Binding var discs: [V2TryItDisc]
    let size: CGSize
    let diameter: CGFloat
    var isInteractive = true

    @State private var dragStart: [Int: CGPoint] = [:]
    @State private var grabs = 0
    @State private var releases = 0

    private static let heldRadius = V2Disc.heldScale / 2
    private static let edgeGap = V2Space.m

    var body: some View {
        ZStack {
            ForEach(discs) { disc in
                let position = clamped(disc.position)
                V2Disc(hue: disc.hue, diameter: diameter, isHeld: dragStart[disc.id] != nil)
                    .contentShape([.interaction, .accessibility], Circle())
                    .gesture(drag(disc.id), including: isInteractive ? .all : .none)
                    .accessibilityElement()
                    .accessibilityLabel("\(disc.hue.name) disc")
                    .accessibilityValue(describe(position))
                    .accessibilityHint("Drag to move it under the glass. Swipe up or down to move it sideways.")
                    .accessibilityAdjustableAction { direction in
                        nudge(disc.id, by: direction == .increment ? 0.1 : -0.1)
                    }
                    .position(x: position.x * size.width, y: position.y * size.height)
            }
        }
        .frame(width: size.width, height: size.height)
        .grabFeedback(trigger: grabs)
        .releaseFeedback(trigger: releases)
    }

    private func drag(_ id: Int) -> some Gesture {
        DragGesture(minimumDistance: 0, coordinateSpace: .global)
            .onChanged { value in
                guard let index = discs.firstIndex(where: { $0.id == id }) else { return }
                if dragStart[id] == nil {
                    dragStart[id] = clamped(discs[index].position)
                    grabs += 1
                }
                move(id, by: value.translation)
            }
            .onEnded { value in
                guard dragStart[id] != nil else { return }
                move(id, by: value.translation)
                dragStart[id] = nil
                releases += 1
            }
    }

    private func move(_ id: Int, by translation: CGSize) {
        guard let start = dragStart[id], let index = discs.firstIndex(where: { $0.id == id }) else { return }
        discs[index].position = clamped(
            CGPoint(
                x: start.x + translation.width / max(size.width, 1),
                y: start.y + translation.height / max(size.height, 1)
            )
        )
    }

    private func clamped(_ point: CGPoint) -> CGPoint {
        let inset = diameter * Self.heldRadius + Self.edgeGap
        let minX = min(inset / max(size.width, 1), 0.5)
        let minY = min(inset / max(size.height, 1), 0.5)
        return CGPoint(x: min(max(point.x, minX), 1 - minX), y: min(max(point.y, minY), 1 - minY))
    }

    private func nudge(_ id: Int, by amount: CGFloat) {
        guard let index = discs.firstIndex(where: { $0.id == id }) else { return }
        withAnimation(V2Motion.settle) {
            discs[index].position = clamped(CGPoint(x: discs[index].position.x + amount, y: discs[index].position.y))
        }
    }

    private func describe(_ point: CGPoint) -> String {
        "\(Int((point.x * 100).rounded())) percent across, \(Int((point.y * 100).rounded())) percent down"
    }
}
