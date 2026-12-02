// SPDX-FileCopyrightText: 2026 YoungBar contributors
// SPDX-License-Identifier: GPL-3.0-only

#if canImport(CoreGraphics)
import CoreGraphics
#else
import Foundation // CGFloat / CGRect on Linux, where only the core is built and tested
#endif

/// Whether a display's menu bar is drawn right now. The ••• floats over the
/// bar in a window of its own, so it has to leave and come back with the bar:
/// in an app's full screen, with "Automatically hide and show the menu bar",
/// and while the app in front hides the bar for itself (a player's own full
/// screen, a game). Left behind, it floated over the video (user reports,
/// 0.1.4 to 0.2.3; only full screen was handled, and by guessing).
///
/// macOS 27 has no call for it. Measured there (2026-12-02, one notched
/// display): the window server lists the bar's window in place through a
/// whole full screen, hidden or not, and takes it off the list only when the
/// bar hides outside full screen. MenuBarAgent, asked what it has where one
/// of the bar's icons is, answers with the icon exactly while the bar is
/// drawn, in both cases, within a tenth of a second of the bar itself. So
/// MenuBarAgent is asked, and the older signs decide where it can't say.
public enum BarPresence {
    /// MenuBarAgent's answer about one spot.
    public enum Answer: Equatable, Sendable {
        case item
        case nothing
        /// No answer in time, or none allowed.
        case unanswered
    }

    /// What one round of asking says about the bar.
    public enum Witness: Equatable, Sendable {
        /// An icon is there: the bar is drawn.
        case item
        /// Nothing where it has answered with an icon before: the bar is away.
        case nothing
        /// It can't say: no spot to ask about, or none it ever answered at.
        case unknown
        /// It didn't answer this time.
        case unanswered
    }

    /// Where to ask: the middle of an icon in sight on the bar.
    public struct Spot: Equatable, Sendable {
        public let key: String
        public let point: CGPoint

        public init(key: String, point: CGPoint) {
            self.key = key
            self.point = point
        }
    }

    /// An icon MenuBarAgent has answered for, on a bar that was the active
    /// one or not: it draws real buttons on the active display's bar only,
    /// so one says nothing about the other.
    public struct Proof: Hashable, Sendable {
        public let key: String
        public let onActiveBar: Bool

        public init(key: String, onActiveBar: Bool) {
            self.key = key
            self.onActiveBar = onActiveBar
        }
    }

    /// What decided a verdict.
    public enum Basis: Equatable, Sendable {
        case agent
        case barWindow
        case frontWindow
    }

    public struct Verdict: Equatable, Sendable {
        public let away: Bool
        /// Nil when nothing keeps this bar away at all.
        public let basis: Basis?

        public init(away: Bool, basis: Basis?) {
            self.away = away
            self.basis = basis
        }
    }

    /// The spots to ask about on one bar: icons of the run in sight at its
    /// right end, Apple's own first, rightmost first. MenuBarAgent answers
    /// for Apple's in under a millisecond; for another app's icon it asks
    /// that app (20–30 ms, measured). The clock and Control Center, which
    /// macOS keeps at the right end, come first when they are there.
    public static func spots(icons: [BarIcon], on display: BarDisplay, limit: Int = 2,
                             isApples: (String) -> Bool) -> [Spot] {
        let hidden = ControlLayout.outOfSight(icons, on: display)
        let run = ControlLayout.run(icons, on: display, outOfSight: hidden).filter { $0.frame.width >= 8 }
        let ordered = run.filter { isApples($0.key) } + run.filter { !isApples($0.key) }
        return ordered.prefix(limit).map { Spot(key: $0.key, point: CGPoint(x: $0.frame.midX, y: $0.frame.midY)) }
    }

    /// One round: each spot is asked until one has an icon. "Nothing" counts
    /// only at a spot that has answered with an icon before (`proven`): on a
    /// display, or a macOS, where MenuBarAgent never answers, the ••• must
    /// not take that for a hidden bar and vanish (it did once on a wrong
    /// sign of full screen: issue #10, 0.2.1-beta.1).
    public static func witness(spots: [Spot], onActiveBar: Bool, proven: inout Set<Proof>,
                               ask: (CGPoint) -> Answer) -> Witness {
        var provenNothing = false
        for spot in spots {
            let proof = Proof(key: spot.key, onActiveBar: onActiveBar)
            switch ask(spot.point) {
            case .item:
                proven.insert(proof)
                return .item
            case .nothing:
                if proven.contains(proof) { provenNothing = true }
            case .unanswered:
                // Busy (a desktop is sliding by): asking on would only wait again.
                return .unanswered
            }
        }
        return provenNothing ? .nothing : .unknown
    }

    /// Whether the ••• leaves this bar.
    /// - Parameters:
    ///   - fullScreenDesktop: the display shows an app in full screen.
    ///   - autoHides: macOS keeps the bar away outside full screen too (the
    ///     setting, or the app in front hiding it).
    ///   - barWindowListed: whether the window server lists the bar's window
    ///     on this display; nil when "not listed" can't be trusted there.
    ///     Asked only outside full screen, where it means something.
    ///   - frontWindowFullScreen: the front window on this display says it
    ///     is in full screen. With the pointer off the bar, the sign used
    ///     before MenuBarAgent was asked.
    public static func verdict(fullScreenDesktop: Bool, autoHides: Bool, witness: Witness,
                               barWindowListed: () -> Bool?, frontWindowFullScreen: () -> Bool,
                               pointerInBar: Bool) -> Verdict {
        guard fullScreenDesktop || autoHides else { return Verdict(away: false, basis: nil) }
        switch witness {
        case .item: return Verdict(away: false, basis: .agent)
        case .nothing: return Verdict(away: true, basis: .agent)
        case .unknown, .unanswered: break
        }
        if fullScreenDesktop {
            return Verdict(away: frontWindowFullScreen() && !pointerInBar, basis: .frontWindow)
        }
        return Verdict(away: barWindowListed() == false, basis: .barWindow)
    }
}
