//
//  ReflectionScrollHostTests.swift
//  ReflectiveKit
//
//  Created by Altan Koray Benli on 28.11.2026.
//

#if os(iOS)
import SwiftUI
import Testing
import UIKit

@testable import ReflectiveKit

@MainActor
private final class Rows: NSObject, UITableViewDataSource, UICollectionViewDataSource {

    func numberOfSections(in tableView: UITableView) -> Int { 4 }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int { 60 }

    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? { "Section \(section)" }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "row", for: indexPath)
        var content = cell.defaultContentConfiguration()
        content.text = "Row \(indexPath.row)"
        cell.contentConfiguration = content
        return cell
    }

    func numberOfSections(in collectionView: UICollectionView) -> Int { 4 }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int { 60 }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        collectionView.dequeueReusableCell(withReuseIdentifier: "item", for: indexPath)
    }

    func collectionView(
        _ collectionView: UICollectionView,
        viewForSupplementaryElementOfKind kind: String,
        at indexPath: IndexPath
    ) -> UICollectionReusableView {
        collectionView.dequeueReusableSupplementaryView(ofKind: kind, withReuseIdentifier: "header", for: indexPath)
    }
}

@MainActor
@Suite("Reflection on scroll hosts", .serialized)
struct ReflectionScrollHostTests {

    private static let sharedWindow = UIWindow(frame: CGRect(x: 0, y: 0, width: 400, height: 800))
    private static let sharedRows = Rows()

    private var window: UIWindow { Self.sharedWindow }
    private var rows: Rows { Self.sharedRows }

    init() {
        Self.sharedWindow.subviews.forEach { $0.removeFromSuperview() }
        Self.sharedWindow.isHidden = false
    }

    private func makeScrollView() -> UIScrollView {
        let scroll = UIScrollView(frame: CGRect(x: 20, y: 40, width: 360, height: 600))
        scroll.contentSize = CGSize(width: 1200, height: 6000)
        scroll.layer.cornerRadius = 24
        window.addSubview(scroll)
        return scroll
    }

    private func makeTable() -> UITableView {
        let table = UITableView(frame: window.bounds, style: .plain)
        table.register(UITableViewCell.self, forCellReuseIdentifier: "row")
        table.dataSource = rows
        window.addSubview(table)
        table.layoutIfNeeded()
        return table
    }

    private func makeCollection() -> UICollectionView {
        let size = NSCollectionLayoutSize(widthDimension: .fractionalWidth(1), heightDimension: .absolute(44))
        let layout = UICollectionViewCompositionalLayout { _, _ in
            let group = NSCollectionLayoutGroup.vertical(layoutSize: size, subitems: [NSCollectionLayoutItem(layoutSize: size)])
            let section = NSCollectionLayoutSection(group: group)
            let header = NSCollectionLayoutBoundarySupplementaryItem(
                layoutSize: NSCollectionLayoutSize(widthDimension: .fractionalWidth(1), heightDimension: .absolute(30)),
                elementKind: UICollectionView.elementKindSectionHeader,
                alignment: .top
            )
            header.pinToVisibleBounds = true
            section.boundarySupplementaryItems = [header]
            return section
        }
        let collection = UICollectionView(frame: window.bounds, collectionViewLayout: layout)
        collection.register(UICollectionViewCell.self, forCellWithReuseIdentifier: "item")
        collection.register(
            UICollectionReusableView.self,
            forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader,
            withReuseIdentifier: "header"
        )
        collection.dataSource = rows
        window.addSubview(collection)
        collection.layoutIfNeeded()
        return collection
    }

    private func isRenderedOnTop(_ view: UIView) -> Bool {
        guard let siblings = view.superview?.subviews else { return false }
        return siblings.allSatisfy { $0 === view || $0.layer.zPosition < view.layer.zPosition }
    }

    @Test("The rim keeps the scroll view's visible bounds at every content offset, insets included")
    func followsContentOffset() {
        let scroll = makeScrollView()
        scroll.contentInset = UIEdgeInsets(top: 100, left: 0, bottom: 80, right: 0)
        let view = scroll.addReflection()

        let offsets = [
            CGPoint(x: 0, y: 120),
            CGPoint(x: 0, y: 2400),
            CGPoint(x: 0, y: -100),
            CGPoint(x: 300, y: 900),
            CGPoint(x: 0, y: 6000 + 80 - 600),
            .zero
        ]
        for offset in offsets {
            scroll.contentOffset = offset
            #expect(view.frame == scroll.bounds)
            #expect(view.frame.origin == offset)
        }
        scroll.setContentOffset(CGPoint(x: 0, y: 3000), animated: false)
        #expect(view.frame == scroll.bounds)
    }

    @Test("Resizing a scrolled host keeps the rim on its bounds without applying the size change twice")
    func resizeWhileScrolled() {
        let scroll = makeScrollView()
        let view = scroll.addReflection()
        scroll.contentOffset = CGPoint(x: 0, y: 500)

        scroll.frame.size = CGSize(width: 300, height: 420)
        #expect(view.frame == scroll.bounds)
        scroll.frame.size = CGSize(width: 380, height: 700)
        scroll.layoutIfNeeded()
        #expect(view.frame == scroll.bounds)
        #expect(view.autoresizingMask == [])
    }

    @Test("The rim renders above subviews added later and above the scroll indicators")
    func staysOnTop() {
        let scroll = makeScrollView()
        let view = scroll.addReflection()
        for index in 0..<5 {
            let cover = UIView(frame: CGRect(x: 0, y: CGFloat(index) * 100, width: 360, height: 100))
            cover.layer.zPosition = CGFloat(index * 250)
            scroll.addSubview(cover)
        }
        scroll.flashScrollIndicators()
        scroll.contentOffset = CGPoint(x: 0, y: 800)
        scroll.layoutIfNeeded()

        #expect(isRenderedOnTop(view))
        #expect(view.layer.zPosition == ReflectionView.scrollHostZPosition)
        #expect(scroll.reflectionView === view)
    }

    @Test("A table view keeps its rim on its visible bounds and on top while it tiles and reorders rows")
    func tableView() {
        let table = makeTable()
        let view = table.addReflection()

        for step in 1...40 {
            table.contentOffset = CGPoint(x: 0, y: CGFloat(step) * 61)
            table.layoutIfNeeded()
            #expect(view.frame == table.bounds)
            #expect(isRenderedOnTop(view))
        }
        #expect(table.subviews.contains { $0 is UITableViewCell })
        #expect(table.reflectionView === view)
        #expect(table.subviews.filter { $0 is ReflectionView }.count == 1)
    }

    @Test("A collection view with pinned headers keeps its rim on its visible bounds and on top")
    func collectionView() {
        let collection = makeCollection()
        let view = collection.addReflection()

        for step in 1...40 {
            collection.contentOffset = CGPoint(x: 0, y: CGFloat(step) * 53)
            collection.layoutIfNeeded()
            #expect(view.frame == collection.bounds)
            #expect(isRenderedOnTop(view))
        }
        #expect(collection.subviews.contains { $0 is UICollectionViewCell })
    }

    @Test("A text view is a scroll host too")
    func textView() {
        let text = UITextView(frame: CGRect(x: 0, y: 0, width: 300, height: 200))
        text.text = String(repeating: "Line\n", count: 200)
        window.addSubview(text)
        let view = text.addReflection()
        text.layoutIfNeeded()

        text.contentOffset = CGPoint(x: 0, y: 400)
        #expect(view.frame == text.bounds)
        #expect(isRenderedOnTop(view))
    }

    @Test("An automatic rim on a scroll host still follows its corners")
    func tracksCorners() async {
        let scroll = makeScrollView()
        scroll.layer.cornerCurve = .continuous
        let view = scroll.addReflection()
        scroll.contentOffset = CGPoint(x: 0, y: 700)
        view.layoutIfNeeded()
        #expect(view.renderedAutomatic == .rounded(24, style: .continuous))

        scroll.layer.cornerRadius = 12
        for _ in 0..<20 where view.renderedAutomatic != .rounded(12, style: .continuous) {
            await Task.yield()
            view.layoutIfNeeded()
        }
        #expect(view.renderedAutomatic == .rounded(12, style: .continuous))
        #expect(view.frame == scroll.bounds)
    }

    @Test("Removing the rim from a scroll host stops tracking and restores the plain setup")
    func leavingScrollHost() {
        let scroll = makeScrollView()
        let view = scroll.addReflection()
        #expect(view.isFollowingScrollHost)

        scroll.removeReflection()
        #expect(!view.isFollowingScrollHost)
        #expect(view.layer.zPosition == 0)
        #expect(view.autoresizingMask == [.flexibleWidth, .flexibleHeight])

        let other = makeScrollView()
        other.addSubview(view)
        let frame = view.frame
        other.contentOffset = CGPoint(x: 0, y: 900)
        #expect(!view.isFollowingScrollHost)
        #expect(view.frame == frame)
    }

    @Test("A rim held past its scroll host's lifetime survives the host's deallocation")
    func outlivesHost() {
        weak var weakHost: UIScrollView?
        var held: ReflectionView?
        autoreleasepool {
            let scroll = makeScrollView()
            weakHost = scroll
            held = scroll.addReflection()
            scroll.contentOffset = CGPoint(x: 0, y: 300)
            scroll.removeFromSuperview()
        }
        #expect(weakHost == nil)
        let view = held
        #expect(view?.superview == nil)
        #expect(view?.isFollowingScrollHost == false)
        view?.layoutIfNeeded()
        let plain = UIView(frame: CGRect(x: 0, y: 0, width: 100, height: 50))
        window.addSubview(plain)
        if let view { plain.addSubview(view) }
        plain.layer.cornerRadius = 8
        view?.layoutIfNeeded()
        #expect(view?.superview === plain)
    }

    @Test("A plain host keeps autoresizing, no tracking and no lift")
    func plainHostUnchanged() {
        let host = UIView(frame: CGRect(x: 40, y: 60, width: 200, height: 120))
        window.addSubview(host)
        let view = host.addReflection()

        #expect(!view.isFollowingScrollHost)
        #expect(view.layer.zPosition == 0)
        #expect(view.autoresizingMask == [.flexibleWidth, .flexibleHeight])
        host.frame.size = CGSize(width: 260, height: 90)
        #expect(view.frame == host.bounds)
    }
}
#endif
