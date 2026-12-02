// SPDX-FileCopyrightText: 2026 YoungBar contributors
// SPDX-License-Identifier: GPL-3.0-only

import Foundation
import Testing
@testable import YoungBarCore

/// When the ••• leaves with its menu bar. The answers MenuBarAgent gives are
/// the ones measured on macOS 27 (2026-12-02); the displays are made up.
@Suite struct BarPresenceTests {
    static let builtIn = ControlLayoutTests.builtIn
    static let clock = BarPresence.Spot(key: "clock", point: CGPoint(x: 1715, y: 19))
    static let controlCenter = BarPresence.Spot(key: "controlCenter", point: CGPoint(x: 1633, y: 19))

    /// A verdict where the older signs must not even be looked at.
    static func verdict(fullScreen: Bool = false, autoHides: Bool = false, _ witness: BarPresence.Witness) -> BarPresence.Verdict {
        BarPresence.verdict(fullScreenDesktop: fullScreen, autoHides: autoHides, witness: witness,
                            barWindowListed: { Issue.record("looked at the bar's window"); return nil },
                            frontWindowFullScreen: { Issue.record("asked the front window"); return false },
                            pointerInBar: false)
    }

    // MARK: - Asking MenuBarAgent

    @Test func anIconMeansTheBarIsDrawn() {
        var proven: Set<BarPresence.Proof> = []
        let witness = BarPresence.witness(spots: [Self.clock, Self.controlCenter], onActiveBar: true, proven: &proven) { _ in .item }
        #expect(witness == .item)
        #expect(proven == [BarPresence.Proof(key: "clock", onActiveBar: true)])
    }

    /// The case behind issue #10: a sign that was never checked took the •••
    /// away for good. An agent that never answers with an icon is not believed.
    @Test func nothingIsNotBelievedBeforeAnIconWasSeenThere() {
        var proven: Set<BarPresence.Proof> = []
        let witness = BarPresence.witness(spots: [Self.clock, Self.controlCenter], onActiveBar: true, proven: &proven) { _ in .nothing }
        #expect(witness == .unknown)
        #expect(proven.isEmpty)
    }

    @Test func nothingCountsWhereAnIconWasSeenBefore() {
        var proven: Set<BarPresence.Proof> = []
        _ = BarPresence.witness(spots: [Self.clock, Self.controlCenter], onActiveBar: true, proven: &proven) { _ in .item }
        let witness = BarPresence.witness(spots: [Self.clock, Self.controlCenter], onActiveBar: true, proven: &proven) { _ in .nothing }
        #expect(witness == .nothing)
    }

    /// One icon moved away from where the last walk saw it; the other is
    /// still under its spot, so the bar is there.
    @Test func oneIconFoundIsEnough() {
        var proven: Set<BarPresence.Proof> = [BarPresence.Proof(key: "clock", onActiveBar: true)]
        var asked: [CGPoint] = []
        let witness = BarPresence.witness(spots: [Self.clock, Self.controlCenter], onActiveBar: true, proven: &proven) { point in
            asked.append(point)
            return point == Self.clock.point ? .nothing : .item
        }
        #expect(witness == .item)
        #expect(asked == [Self.clock.point, Self.controlCenter.point])
        #expect(proven.contains(BarPresence.Proof(key: "controlCenter", onActiveBar: true)))
    }

    /// MenuBarAgent draws real buttons on the active display's bar only:
    /// an answer there proves nothing about the same bar once it isn't active.
    @Test func aProofOnTheActiveBarDoesntCountOnAnInactiveOne() {
        var proven: Set<BarPresence.Proof> = []
        _ = BarPresence.witness(spots: [Self.clock], onActiveBar: true, proven: &proven) { _ in .item }
        let witness = BarPresence.witness(spots: [Self.clock], onActiveBar: false, proven: &proven) { _ in .nothing }
        #expect(witness == .unknown)
    }

    @Test func aBusyAgentIsNotAskedTwice() {
        var proven: Set<BarPresence.Proof> = [BarPresence.Proof(key: "clock", onActiveBar: true)]
        var asked = 0
        let witness = BarPresence.witness(spots: [Self.clock, Self.controlCenter], onActiveBar: true, proven: &proven) { _ in
            asked += 1
            return .unanswered
        }
        #expect(witness == .unanswered)
        #expect(asked == 1)
    }

    @Test func noSpotsNoWord() {
        var proven: Set<BarPresence.Proof> = []
        #expect(BarPresence.witness(spots: [], onActiveBar: true, proven: &proven) { _ in .item } == .unknown)
    }

    // MARK: - Where to ask

    @Test func asksAtApplesIconsFirstRightmostFirst() {
        // icon0 is rightmost; icon1 and icon3 are Apple's.
        let icons = ControlLayoutTests.row(5, on: Self.builtIn)
        let spots = BarPresence.spots(icons: icons, on: Self.builtIn) { $0 == "icon1" || $0 == "icon3" }
        #expect(spots.map(\.key) == ["icon1", "icon3"])
        let frame = icons[1].frame ?? .zero
        #expect(spots.first?.point == CGPoint(x: frame.midX, y: frame.midY))
    }

    @Test func withoutApplesIconsAsksAtTheRightmost() {
        let spots = BarPresence.spots(icons: ControlLayoutTests.row(5, on: Self.builtIn), on: Self.builtIn) { _ in false }
        #expect(spots.map(\.key) == ["icon0", "icon1"])
    }

    /// A hidden icon's slot is parked at the far left of the bar, and
    /// YoungBar's own item isn't drawn while anything is hidden: MenuBarAgent
    /// has nothing at either, bar or no bar.
    @Test func neverAsksAtAParkedSlotOrYoungBarsOwn() {
        let parked = BarIcon(key: "parked", frame: CGRect(x: 7, y: 0, width: 30, height: 40))
        let own = BarIcon(key: "own", frame: CGRect(x: 1500, y: 0, width: 34, height: 40), isOwn: true)
        let icons = ControlLayoutTests.row(1, on: Self.builtIn) + [parked, own]
        let spots = BarPresence.spots(icons: icons, on: Self.builtIn) { $0 == "parked" || $0 == "own" }
        #expect(spots.map(\.key) == ["icon0"])
    }

    @Test func aBarWithNoIconsHasNoSpots() {
        let elsewhere = BarIcon(key: "there", frame: nil, drawnElsewhere: true)
        #expect(BarPresence.spots(icons: [elsewhere], on: Self.builtIn) { _ in true }.isEmpty)
    }

    // MARK: - The verdict

    /// An ordinary desktop with nothing hiding the bar: no sign is consulted,
    /// whatever MenuBarAgent last said.
    @Test func aBarNothingHidesStays() {
        for witness in [BarPresence.Witness.item, .nothing, .unknown, .unanswered] {
            #expect(Self.verdict(witness) == BarPresence.Verdict(away: false, basis: nil))
        }
    }

    @Test func goesWithTheBarInFullScreen() {
        #expect(Self.verdict(fullScreen: true, .nothing) == BarPresence.Verdict(away: true, basis: .agent))
        // The pointer brought the bar down; or the menu bar is set to stay
        // in full screen ("Never"), where it was taken away before.
        #expect(Self.verdict(fullScreen: true, .item) == BarPresence.Verdict(away: false, basis: .agent))
    }

    /// The reports this is for: "Automatically hide and show the menu bar",
    /// and a player hiding the bar without a full-screen desktop.
    @Test func goesWithABarThatHidesItself() {
        #expect(Self.verdict(autoHides: true, .nothing) == BarPresence.Verdict(away: true, basis: .agent))
        #expect(Self.verdict(autoHides: true, .item) == BarPresence.Verdict(away: false, basis: .agent))
    }

    @Test func withoutAWordFullScreenGoesByTheFrontWindowAndThePointer() {
        func verdict(front: Bool, pointerInBar: Bool, _ witness: BarPresence.Witness = .unknown) -> BarPresence.Verdict {
            BarPresence.verdict(fullScreenDesktop: true, autoHides: false, witness: witness,
                                barWindowListed: { Issue.record("the bar's window says nothing in full screen"); return false },
                                frontWindowFullScreen: { front }, pointerInBar: pointerInBar)
        }
        #expect(verdict(front: true, pointerInBar: false) == BarPresence.Verdict(away: true, basis: .frontWindow))
        #expect(verdict(front: true, pointerInBar: true) == BarPresence.Verdict(away: false, basis: .frontWindow))
        // Issue #10: a desktop type of 4 on an ordinary desktop.
        #expect(verdict(front: false, pointerInBar: false) == BarPresence.Verdict(away: false, basis: .frontWindow))
        #expect(verdict(front: true, pointerInBar: false, .unanswered) == BarPresence.Verdict(away: true, basis: .frontWindow))
    }

    @Test func withoutAWordAHidingBarGoesByItsWindow() {
        func verdict(listed: Bool?) -> BarPresence.Verdict {
            BarPresence.verdict(fullScreenDesktop: false, autoHides: true, witness: .unknown,
                                barWindowListed: { listed },
                                frontWindowFullScreen: { Issue.record("not a full-screen desktop"); return true },
                                pointerInBar: false)
        }
        #expect(verdict(listed: false) == BarPresence.Verdict(away: true, basis: .barWindow))
        #expect(verdict(listed: true) == BarPresence.Verdict(away: false, basis: .barWindow))
        // Never seen listed on this display: its absence proves nothing.
        #expect(verdict(listed: nil) == BarPresence.Verdict(away: false, basis: .barWindow))
    }

    /// The setting is on and the display shows an app in full screen: the
    /// bar's window is listed there either way, so it isn't asked.
    @Test func fullScreenComesFirstWhenBothHold() {
        let verdict = BarPresence.verdict(fullScreenDesktop: true, autoHides: true, witness: .unknown,
                                          barWindowListed: { Issue.record("looked at the bar's window"); return false },
                                          frontWindowFullScreen: { true }, pointerInBar: false)
        #expect(verdict == BarPresence.Verdict(away: true, basis: .frontWindow))
    }
}
