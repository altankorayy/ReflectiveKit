//
//  InAnAppCatalog.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import Foundation

enum InAnAppCatalog {

    // MARK: Films

    static let starfall = InAnAppFilm(id: "hero-starfall", title: "Starfall", genre: "Sci-fi adventure")
    static let neonSaints = InAnAppFilm(id: "neon-city", title: "Neon Saints", genre: "Thriller")
    static let amberRun = InAnAppFilm(id: "desert-run", title: "Amber Run", genre: "Adventure")
    static let deepHours = InAnAppFilm(id: "deep-blue", title: "The Deep Hours", genre: "Mystery series")
    static let verdant = InAnAppFilm(id: "emerald-temple", title: "Verdant", genre: "Fantasy series")
    static let redSignal = InAnAppFilm(id: "red-signal", title: "Red Signal", genre: "Thriller")
    static let lilacOrbit = InAnAppFilm(id: "violet-orbit", title: "Lilac Orbit", genre: "Sci-fi series")
    static let coastlineSummer = InAnAppFilm(id: "golden-hour", title: "Coastline Summer", genre: "Drama")
    static let frostcrown = InAnAppFilm(id: "ice-kingdom", title: "Frostcrown", genre: "Fantasy series")
    static let underPetals = InAnAppFilm(id: "cherry-blossom", title: "Under Petals", genre: "Romance series")
    static let emberLine = InAnAppFilm(id: "wild-fire", title: "Ember Line", genre: "Action")
    static let greenLightCrew = InAnAppFilm(id: "lime-heist", title: "Green Light Crew", genre: "Heist comedy")

    static let hero = starfall
    static let nowPlaying = emberLine

    // MARK: Feeds

    static func rows(for filter: InAnAppFilter) -> [InAnAppRow] {
        switch filter {
        case .forYou: forYou
        case .films: films
        case .series: series
        case .live: live
        }
    }

    private static let forYou = [
        InAnAppRow(id: "trending", title: "Trending now", style: .portrait, entries: [
            InAnAppEntry(film: amberRun), InAnAppEntry(film: neonSaints), InAnAppEntry(film: coastlineSummer),
            InAnAppEntry(film: frostcrown), InAnAppEntry(film: underPetals), InAnAppEntry(film: redSignal),
            InAnAppEntry(film: greenLightCrew)
        ]),
        InAnAppRow(id: "continue", title: "Continue watching", style: .landscape, entries: [
            InAnAppEntry(film: lilacOrbit, progress: 0.58), InAnAppEntry(film: verdant, progress: 0.2),
            InAnAppEntry(film: redSignal, progress: 0.44), InAnAppEntry(film: deepHours, progress: 0.35)
        ]),
        InAnAppRow(id: "new", title: "New this week", style: .portrait, entries: [
            InAnAppEntry(film: verdant), InAnAppEntry(film: redSignal), InAnAppEntry(film: lilacOrbit),
            InAnAppEntry(film: greenLightCrew), InAnAppEntry(film: deepHours), InAnAppEntry(film: emberLine)
        ])
    ]

    private static let films = [
        InAnAppRow(id: "popular", title: "Popular films", style: .portrait, entries: [
            InAnAppEntry(film: coastlineSummer), InAnAppEntry(film: amberRun), InAnAppEntry(film: neonSaints),
            InAnAppEntry(film: emberLine), InAnAppEntry(film: redSignal), InAnAppEntry(film: greenLightCrew)
        ]),
        InAnAppRow(id: "continue", title: "Continue watching", style: .landscape, entries: [
            InAnAppEntry(film: redSignal, progress: 0.44), InAnAppEntry(film: greenLightCrew, progress: 0.81),
            InAnAppEntry(film: amberRun, progress: 0.27)
        ]),
        InAnAppRow(id: "added", title: "Just added", style: .portrait, entries: [
            InAnAppEntry(film: emberLine), InAnAppEntry(film: greenLightCrew), InAnAppEntry(film: neonSaints),
            InAnAppEntry(film: amberRun), InAnAppEntry(film: coastlineSummer)
        ])
    ]

    private static let series = [
        InAnAppRow(id: "popular", title: "Popular series", style: .portrait, entries: [
            InAnAppEntry(film: underPetals), InAnAppEntry(film: frostcrown), InAnAppEntry(film: verdant),
            InAnAppEntry(film: deepHours), InAnAppEntry(film: lilacOrbit)
        ]),
        InAnAppRow(id: "continue", title: "Continue watching", style: .landscape, entries: [
            InAnAppEntry(film: verdant, progress: 0.2), InAnAppEntry(film: lilacOrbit, progress: 0.58),
            InAnAppEntry(film: deepHours, progress: 0.35)
        ]),
        InAnAppRow(id: "episodes", title: "New episodes", style: .portrait, entries: [
            InAnAppEntry(film: frostcrown), InAnAppEntry(film: lilacOrbit), InAnAppEntry(film: underPetals),
            InAnAppEntry(film: deepHours), InAnAppEntry(film: verdant)
        ])
    ]

    private static let live = [
        InAnAppRow(id: "now", title: "On now", style: .portrait, entries: [
            InAnAppEntry(film: neonSaints), InAnAppEntry(film: frostcrown), InAnAppEntry(film: coastlineSummer),
            InAnAppEntry(film: underPetals), InAnAppEntry(film: amberRun), InAnAppEntry(film: emberLine)
        ]),
        InAnAppRow(id: "next", title: "Up next", style: .landscape, entries: [
            InAnAppEntry(film: greenLightCrew), InAnAppEntry(film: redSignal), InAnAppEntry(film: verdant),
            InAnAppEntry(film: deepHours)
        ]),
        InAnAppRow(id: "later", title: "Later tonight", style: .portrait, entries: [
            InAnAppEntry(film: lilacOrbit), InAnAppEntry(film: emberLine), InAnAppEntry(film: deepHours),
            InAnAppEntry(film: redSignal), InAnAppEntry(film: underPetals)
        ])
    ]
}
