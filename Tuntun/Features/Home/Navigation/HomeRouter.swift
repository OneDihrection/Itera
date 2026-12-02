//
//  HomeRouter.swift
//  Tuntun
//
//  Created by dimaswisodewo on 16/11/2026.
//

import Foundation
import Observation

// MARK: - Routes

/// A page pushed onto Beranda's stack.
enum HomeRoute: Hashable {
    /// The intro page of one daily-plan item, by item id.
    case planIntro(String)

    var isPlanIntro: Bool {
        guard case .planIntro = self else {
            return false
        }

        return true
    }
}

/// A panel floating over Beranda, or over the plan's cover, on a frosted backdrop, like
/// History's exercise detail.
enum HomePanel: Hashable, Identifiable {
    case practicePreferences
    /// One exercise's scientific sources, opened from its intro.
    case evidence(itemID: String)

    var id: Self {
        self
    }
}

/// A page pushed inside the panel's own stack.
enum PreferencesRoute: Hashable {
    /// The index of scientific sources, by group.
    case evidenceSources
    /// One topic's sources, by topic ID.
    case evidenceTopic(String)
}

/// A page in the full-screen cover that runs today's plan. The cover stays mounted while its
/// route changes, so sessions, rest and the next intro hand over without a dismissal.
enum PlanCoverRoute: Hashable {
    /// One guided session running this routine snapshot.
    case therapySession(Routine)
    case balanceSession(exercise: BalanceExercise, settings: BalancePracticeSettings)
    case fingerSession
    case fingerSessionComplete
    /// The rest between daily-plan exercises, or the page after the last one.
    case planNext
}

/// The presented cover. Its identity survives route replacement.
struct PlanCover: Identifiable {
    let id: UUID
    var route: PlanCoverRoute

    init(id: UUID = UUID(), route: PlanCoverRoute) {
        self.id = id
        self.route = route
    }
}

// MARK: - Router protocols

/// Beranda's own navigation.
@MainActor
protocol HomeRouterProtocol: AnyObject {
    func openPracticePreferences()
    func openEvidenceSources()
    func openEvidenceTopic(_ id: String)
    func dismissPanel()
}

/// The navigation today's plan drives while it runs.
@MainActor
protocol DailyPlanRouterProtocol: AnyObject {
    var isCoverPresented: Bool { get }
    /// An intro's scientific sources are floating over it.
    var isShowingEvidence: Bool { get }

    func showIntro(itemID: String)
    /// Floats one exercise's scientific sources over its intro, on Beranda or in the cover.
    func showEvidence(itemID: String)
    func presentCover(_ route: PlanCoverRoute)
    /// Changes the visible cover's page in place; presents one when none is visible.
    func replaceCover(with route: PlanCoverRoute)
    /// Dismisses the cover and returns to Beranda's root.
    func endRun()
}

/// What a session page inside the plan cover may do on its own.
@MainActor
protocol SessionRouterProtocol: AnyObject {
    func showFingerSessionComplete()
    func closeSession()
}

// MARK: - Router

/// Beranda's router: owns its stack path, its floating panel (Preferences, with its own stack
/// path, or an exercise's sources) and the full-screen cover the
/// plan's sessions, rest and next intro share. Beranda's screen model forwards this state to its
/// view; the settings page, the plan and the session pages each receive this router through their
/// initializers as their own narrow protocol.
@MainActor
@Observable
final class HomeRouter: HomeRouterProtocol, DailyPlanRouterProtocol, SessionRouterProtocol {
    var path: [HomeRoute] = []
    var panel: HomePanel?
    /// The panel's own stack (the sources index and topics), cleared whenever the panel closes.
    var preferencesPath: [PreferencesRoute] = []
    var cover: PlanCover?

    var isCoverPresented: Bool {
        cover != nil
    }

    var isShowingEvidence: Bool {
        guard case .evidence = panel else {
            return false
        }

        return true
    }

    func openPracticePreferences() {
        panel = .practicePreferences
    }

    func openEvidenceSources() {
        preferencesPath.append(.evidenceSources)
    }

    func openEvidenceTopic(_ id: String) {
        preferencesPath.append(.evidenceTopic(id))
    }

    func dismissPanel() {
        panel = nil
        preferencesPath.removeAll()
    }

    func showIntro(itemID: String) {
        path.append(.planIntro(itemID))
    }

    func showEvidence(itemID: String) {
        panel = .evidence(itemID: itemID)
    }

    func presentCover(_ route: PlanCoverRoute) {
        closeEvidence()
        cover = PlanCover(route: route)
    }

    /// Keeps the cover's identity so it stays mounted and only its page changes.
    func replaceCover(with route: PlanCoverRoute) {
        closeEvidence()

        guard cover != nil else {
            cover = PlanCover(route: route)
            return
        }

        cover?.route = route
    }

    func endRun() {
        cover = nil
        dismissPanel()
        path.removeAll()
    }

    func showFingerSessionComplete() {
        replaceCover(with: .fingerSessionComplete)
    }

    func closeSession() {
        cover = nil
    }

    /// A session or the next page never opens under an intro's sources.
    private func closeEvidence() {
        guard isShowingEvidence else {
            return
        }

        panel = nil
    }
}
