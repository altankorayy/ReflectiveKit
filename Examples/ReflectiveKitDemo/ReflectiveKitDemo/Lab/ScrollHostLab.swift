//
//  ScrollHostLab.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import ReflectiveKit
import SwiftUI
import UIKit

struct ScrollHostLabScene: UIViewControllerRepresentable {

    func makeUIViewController(context: Context) -> ScrollHostLabController {
        ScrollHostLabController()
    }

    func updateUIViewController(_ controller: ScrollHostLabController, context: Context) {}
}

final class ScrollHostLabController: UIViewController, UITableViewDataSource {

    static let rowHeight: CGFloat = 160
    static let rowCount = 40
    static let hues: [CGFloat] = [0, 60, 120, 180, 240, 300]

    static func color(at index: Int) -> UIColor {
        UIColor(hue: hues[index % hues.count] / 360, saturation: 1, brightness: 0.6, alpha: 1)
    }

    private let table = UITableView(frame: .zero, style: .plain)
    private let scroll = UIScrollView()
    private var link: CADisplayLink?
    private var linkStart: CFTimeInterval = 0
    private var appliedLaunchOffset = false

    private static var launchOffset: CGFloat? {
        let defaults = UserDefaults.standard
        guard defaults.object(forKey: "scrollOffset") != nil else { return nil }
        return CGFloat(defaults.double(forKey: "scrollOffset"))
    }

    private static var autoscrolls: Bool { UserDefaults.standard.bool(forKey: "autoscroll") }
    private static let autoscrollSpeed: Double = 60

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black

        table.dataSource = self
        table.register(UITableViewCell.self, forCellReuseIdentifier: "row")
        table.rowHeight = Self.rowHeight
        table.estimatedRowHeight = 0
        table.separatorStyle = .none
        table.backgroundColor = .black
        table.contentInsetAdjustmentBehavior = .never
        table.layer.cornerRadius = 24
        table.clipsToBounds = true

        let stack = UIStackView()
        stack.axis = .vertical
        stack.translatesAutoresizingMaskIntoConstraints = false
        for index in 0..<Self.rowCount {
            let block = UIView()
            block.backgroundColor = Self.color(at: index)
            block.heightAnchor.constraint(equalToConstant: Self.rowHeight).isActive = true
            stack.addArrangedSubview(block)
        }
        scroll.addSubview(stack)
        scroll.backgroundColor = .black
        scroll.contentInsetAdjustmentBehavior = .never
        scroll.layer.cornerRadius = 24
        scroll.clipsToBounds = true

        for host in [table, scroll] as [UIScrollView] {
            host.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview(host)
        }

        let guide = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            table.topAnchor.constraint(equalTo: guide.topAnchor, constant: 16),
            table.leadingAnchor.constraint(equalTo: guide.leadingAnchor, constant: 20),
            table.trailingAnchor.constraint(equalTo: guide.trailingAnchor, constant: -20),
            table.heightAnchor.constraint(equalToConstant: 320),
            scroll.topAnchor.constraint(equalTo: table.bottomAnchor, constant: 24),
            scroll.leadingAnchor.constraint(equalTo: table.leadingAnchor),
            scroll.trailingAnchor.constraint(equalTo: table.trailingAnchor),
            scroll.heightAnchor.constraint(equalToConstant: 240),
            stack.topAnchor.constraint(equalTo: scroll.contentLayoutGuide.topAnchor),
            stack.bottomAnchor.constraint(equalTo: scroll.contentLayoutGuide.bottomAnchor),
            stack.leadingAnchor.constraint(equalTo: scroll.contentLayoutGuide.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: scroll.contentLayoutGuide.trailingAnchor),
            stack.widthAnchor.constraint(equalTo: scroll.frameLayoutGuide.widthAnchor)
        ])

        if DemoLaunch.startsReflecting {
            table.addReflection()
            scroll.addReflection()
        }
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        guard !appliedLaunchOffset, table.bounds.height > 0 else { return }
        appliedLaunchOffset = true
        table.layoutIfNeeded()
        scroll.layoutIfNeeded()
        if let offset = Self.launchOffset {
            table.contentOffset = CGPoint(x: 0, y: offset)
            scroll.contentOffset = CGPoint(x: 0, y: offset)
        }
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        guard Self.autoscrolls, link == nil else { return }
        let link = CADisplayLink(target: self, selector: #selector(tick))
        link.preferredFrameRateRange = CAFrameRateRange(minimum: 60, maximum: 120, preferred: 120)
        link.add(to: .main, forMode: .common)
        self.link = link
        linkStart = CACurrentMediaTime() + 1
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        link?.invalidate()
        link = nil
    }

    @objc private func tick(_ link: CADisplayLink) {
        let travel = table.contentSize.height - table.bounds.height
        guard travel > 0 else { return }
        let base = Self.launchOffset ?? 0
        let distance = max(0, link.targetTimestamp - linkStart) * Self.autoscrollSpeed
        let span = max(1, travel - base)
        let phase = distance.truncatingRemainder(dividingBy: span * 2)
        let offset = base + (phase < span ? phase : span * 2 - phase)
        table.contentOffset = CGPoint(x: 0, y: offset)
    }

    // MARK: - UITableViewDataSource

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        Self.rowCount
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "row", for: indexPath)
        cell.selectionStyle = .none
        cell.backgroundConfiguration = nil
        cell.contentConfiguration = nil
        cell.backgroundColor = Self.color(at: indexPath.row)
        cell.contentView.backgroundColor = Self.color(at: indexPath.row)
        return cell
    }
}
