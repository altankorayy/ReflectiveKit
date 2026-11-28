//
//  V2Choice.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import SwiftUI

protocol V2Choice: Hashable, CaseIterable, Sendable where AllCases == [Self] {
    var title: LocalizedStringKey { get }
}
