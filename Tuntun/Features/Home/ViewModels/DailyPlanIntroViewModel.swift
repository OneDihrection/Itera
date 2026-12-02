//
//  DailyPlanIntroViewModel.swift
//  Tuntun
//
//  Created by dimaswisodewo on 16/11/2026.
//

import Combine
import Foundation
import Observation

/// The instruction example an intro shows for its exercise.
enum DailyPlanIntroDemonstration {
    case finger(FingerExercise, side: HandSide)
    case towel
    case movement(ExerciseAnimationAsset, mirrored: Bool)
    case balance(BalanceExercise, settings: BalancePracticeSettings)
}

@MainActor
protocol DailyPlanIntroViewModelProtocol: AnyObject, Observable {
    var itemID: String { get }
    var row: DailyPlanRow? { get }
    /// The sets and repetitions this exercise runs with now, Settings' choices included.
    var counts: (sets: Int, repetitions: Int) { get }
    /// About how long the exercise takes, in whole minutes (`DailyPlanDuration`).
    var estimatedMinutes: ClosedRange<Int> { get }
    var demonstration: DailyPlanIntroDemonstration? { get }
    /// The countdown to the session opening by itself; nil once it has run out or while
    /// readiness opens the session.
    var autoStart: TMTherapyAutoStartProgress? { get }
    /// Opened by the plan inside its full-screen cover after a rest, rather than pushed on
    /// Beranda's stack, so it brings its own navigation bar.
    var isAfterRest: Bool { get }
    /// The bar's one control, shown only when the intro cannot go on by itself: the readiness
    /// action ("Buka Pengaturan", "Coba lagi"…) when a missing permission or voice failure
    /// stopped the session opening.
    var actionTitleKey: String? { get }
    var actionDisabled: Bool { get }
    /// True while readiness validates listening and opens the session.
    var isPreparingSession: Bool { get }
    /// Set only when something blocks the start, such as a missing permission.
    var readinessMessageKey: String? { get }
    /// Pause, End and Skip are shown, except while readiness opens the session.
    var showsFlowActions: Bool { get }
    /// The countdown is paused by Pause, by voice "stop" or by leaving the app.
    var countdownPaused: Bool { get }
    /// How many papers support this exercise; 0 hides the sources link.
    var evidenceCount: Int { get }

    func appear()
    func disappear()
    func pauseCountdown()
    /// Pause on the page: pauses the countdown, or resumes it.
    func togglePause()
    /// The app is active again: resume a paused countdown, or open the session if readiness
    /// was what held it back and is now satisfied (for example after Settings).
    func becameActive()
    func performAction()
    /// End on the page: stops the countdown and ends today's plan.
    func exit()
    /// Skip on the page: stops the countdown and opens the session at once.
    func skip()
    /// Pauses the countdown and floats this exercise's scientific sources over the page.
    /// Closing them leaves the countdown paused until the caregiver resumes it.
    func showSources()
}

/// The page before each daily-plan exercise. It reads nothing aloud: the page shows what the
/// exercise trains, its targets and the safety and voice notes, and a bar counts down
/// `autoStartSeconds` before it validates readiness and opens the session on its own; there is
/// no Start button (2026-11-29, replacing the narrated brief). Pause, End and Skip stay at the
/// bottom of the page; a bar control appears only when a permission or voice check blocks the
/// session.
@MainActor
@Observable
final class DailyPlanIntroViewModel: DailyPlanIntroViewModelProtocol {
    /// How long the intro waits before opening the session by itself.
    static let autoStartSeconds = 8.0
    /// How often the countdown updates its bar.
    private static let tick = Duration.milliseconds(100)

    let itemID: String
    private(set) var starting = false
    private(set) var countdownPaused = false
    /// Seconds counted so far; kept across a pause so the countdown resumes where it stopped.
    private var elapsed = 0.0
    /// The countdown ran out or was skipped; a later readiness pass opens the session.
    private var countdownFinished = false

    @ObservationIgnored private let automatic: Bool
    private let plan: DailyPlanViewModel
    @ObservationIgnored private let audioService: SessionAudioService
    private let readiness: TherapyReadinessViewModel
    @ObservationIgnored private let router: any DailyPlanRouterProtocol
    @ObservationIgnored private var countdownTask: Task<Void, Never>?
    @ObservationIgnored private var audioSubscription: AnyCancellable?

    /// - Parameters:
    ///   - automatic: the intro was opened by the plan after a rest, so its countdown leads
    ///     straight into the session.
    init(
        itemID: String,
        automatic: Bool,
        plan: DailyPlanViewModel,
        audioService: SessionAudioService,
        readiness: TherapyReadinessViewModel,
        router: any DailyPlanRouterProtocol
    ) {
        self.itemID = itemID
        self.automatic = automatic
        self.plan = plan
        self.audioService = audioService
        self.readiness = readiness
        self.router = router
    }

    // MARK: - State

    var evidenceCount: Int {
        ExerciseEvidence.topic(forExerciseID: itemID)?.sources.count ?? 0
    }

    var row: DailyPlanRow? {
        plan.rows().first { $0.id == itemID }
    }

    var counts: (sets: Int, repetitions: Int) {
        guard let item = row?.item else {
            return (1, 1)
        }

        return plan.counts(for: item)
    }

    var estimatedMinutes: ClosedRange<Int> {
        let counts = counts

        return DailyPlanDuration.minutes(
            sets: counts.sets,
            repetitions: counts.repetitions,
            restSeconds: plan.shortRestSeconds
        )
    }

    var autoStart: TMTherapyAutoStartProgress? {
        guard !countdownFinished, !isPreparingSession else {
            return nil
        }

        let remaining = max(0, Self.autoStartSeconds - elapsed)

        return TMTherapyAutoStartProgress(
            fraction: elapsed / Self.autoStartSeconds,
            remainingSeconds: Int(remaining.rounded(.up))
        )
    }

    var isAfterRest: Bool {
        automatic
    }

    var actionTitleKey: String? {
        guard countdownFinished,
              !starting,
              readinessMessageKey != nil else {
            return nil
        }

        return readiness.action
    }

    var actionDisabled: Bool {
        starting
    }

    var isPreparingSession: Bool {
        readiness.preparingSession
    }

    var showsFlowActions: Bool {
        !isPreparingSession
    }

    var readinessMessageKey: String? {
        guard !readiness.ready, readiness.message != "home.setup" else {
            return nil
        }

        return readiness.message
    }

    var demonstration: DailyPlanIntroDemonstration? {
        guard let item = row?.item else {
            return nil
        }

        switch item.exercise {
        case .finger(let exercise):
            return .finger(exercise, side: plan.fingerSide(for: exercise))

        case .therapy(.foldTowel):
            return .towel

        case .therapy(let kind):
            let exercise = plan.routineExercise(for: kind)
            return .movement(
                Self.asset(for: kind),
                mirrored: exercise.activities.first?.side == .right
            )

        case .balance(let exercise):
            return .balance(exercise, settings: plan.balanceSettings(for: exercise))
        }
    }

    // MARK: - Actions

    func appear() {
        readiness.refresh()
        listenForVoiceCommands()

        guard !countdownFinished, !countdownPaused else {
            return
        }

        runCountdown()
    }

    func disappear() {
        stopCountdown()
        audioSubscription = nil
    }

    func pauseCountdown() {
        guard !countdownFinished else {
            return
        }

        countdownPaused = true
        stopCountdown()
    }

    func togglePause() {
        guard countdownPaused else {
            pauseCountdown()
            return
        }

        resumeCountdown()
    }

    func becameActive() {
        if countdownPaused {
            // Returning from a paper opened in Safari keeps the countdown paused under the
            // sources; only Pause or voice "go" resumes it then.
            guard !router.isShowingEvidence else {
                return
            }

            resumeCountdown()
            return
        }

        guard !starting else {
            return
        }

        readiness.refresh()

        // The countdown already ran out but readiness held the session back; it can open now.
        guard countdownFinished, readiness.ready else {
            return
        }

        openSession(validating: true)
    }

    /// The readiness action ("Aktifkan izin", "Coba lagi"…) shown after a blocked start.
    func performAction() {
        openSession(validating: true)
    }

    func skip() {
        finishCountdown()
    }

    func showSources() {
        pauseCountdown()
        router.showEvidence(itemID: itemID)
    }

    /// Ends today's plan from either intro: `plan.end()` dismisses the cover and clears
    /// Beranda's stack, so a pushed intro leaves too.
    func exit() {
        stopCountdown()

        if automatic {
            // The long rest's last line may still be playing under the intro.
            audioService.cancelSpeech()
        }

        plan.end()
    }

    // MARK: - Countdown

    private func runCountdown() {
        stopCountdown()

        let startedAt = ProcessInfo.processInfo.systemUptime - elapsed
        countdownTask = Task { [weak self] in
            while !Task.isCancelled {
                guard let self else {
                    return
                }

                self.elapsed = min(
                    Self.autoStartSeconds,
                    ProcessInfo.processInfo.systemUptime - startedAt
                )

                if self.elapsed >= Self.autoStartSeconds {
                    self.finishCountdown()
                    return
                }

                do {
                    try await Task.sleep(for: Self.tick)
                } catch {
                    return
                }
            }
        }
    }

    private func resumeCountdown() {
        countdownPaused = false

        guard !countdownFinished else {
            return
        }

        runCountdown()
    }

    private func stopCountdown() {
        countdownTask?.cancel()
        countdownTask = nil
    }

    /// The countdown ran out or was skipped: open the session the way the plan expects.
    private func finishCountdown() {
        stopCountdown()
        elapsed = Self.autoStartSeconds
        countdownPaused = false
        countdownFinished = true
        openSession(validating: !automatic)
    }

    /// After a rest the plan launches the next session itself, which validates readiness on
    /// entry; an intro opened from Beranda validates readiness first, so a blocked start can
    /// show its message and action here.
    private func openSession(validating: Bool) {
        guard !starting else {
            return
        }

        starting = true
        Task {
            if validating {
                await plan.startCurrent(readiness: readiness)
            } else {
                audioService.cancelSpeech()
                plan.launchAfterRest()
            }

            starting = false
        }
    }

    /// Voice "stop" and "go" pause and resume the countdown, and an audio interruption pauses it,
    /// as they did the narrated intro.
    private func listenForVoiceCommands() {
        audioSubscription = audioService.events.sink { [weak self] event in
            guard let self else {
                return
            }

            switch event {
            case .interrupted, .command(.pause):
                self.pauseCountdown()
            case .command(.resume):
                if self.countdownPaused {
                    self.resumeCountdown()
                }
            default:
                break
            }
        }
    }

    // MARK: - Helpers

    private static func asset(for kind: TherapyKind) -> ExerciseAnimationAsset {
        switch kind {
        case .elbowBend:
            return .elbowBend
        case .directionalReach:
            return .directionalReach
        default:
            return .armRaise
        }
    }
}
