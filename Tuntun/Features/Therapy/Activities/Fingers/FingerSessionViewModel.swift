//
//  FingerSessionViewModel.swift
//  Tuntun
//
//  Created by Amelia Putri Aftiana on 29/10/2026.
//

import Combine
import Observation
import UIKit

@MainActor
protocol FingerSessionViewModelProtocol: AnyObject, Observable {
    var sessionLanguage: AppLanguage { get }
    var sessionElapsedSeconds: Double { get }
    var activity: FingerActivity { get }
    var routine: FingerRoutine { get }
    /// The current movement's position in the routine.
    var exerciseIndex: Int { get }
    var paused: Bool { get }
    var canResume: Bool { get }
    var hasFinished: Bool { get }
    var finalSummary: FingerSessionSummary? { get }
    var finalSummarySaved: Bool { get }
    var saving: Bool { get }
    /// True until `start()` has configured audio, listening and capture.
    var isPreparing: Bool { get }
    /// True from End until the page is replaced by the complete page.
    var isFinishing: Bool { get }
    var errorKey: String? { get }
    var trackingReady: Bool { get }
    var waitingForCamera: Bool { get }
    var recovering: Bool { get }
    var needsPermissionSettings: Bool { get }
    var recoveryGuidanceKey: String? { get }
    var recoveryPanelKey: String? { get }
    var calibrationMessage: String? { get }
    var calibrationNeedsHelp: Bool { get }
    var isCalibrating: Bool { get }
    var countdown: Int { get }
    var restBreath: RestBreath? { get }
    var scriptedRest: BreathingRest? { get }
    var usesFingerScript: Bool { get }
    /// The countdown's title and the scripted rest's cue prefix.
    var countdownTitleKey: String { get }
    var scriptRestPrefix: String { get }
    var upcoming: (exercise: FingerExercise, set: Int)? { get }
    var showsUpcomingPreview: Bool { get }
    var showsGuideIndicators: Bool { get }
    var showsGuideTimer: Bool { get }
    var guideEvidence: HandEvidence? { get }
    var instructionKey: String { get }
    var fingerKey: String { get }
    var exerciseTitle: String { get }
    var demoRevision: Int { get }
    var demoTitleKey: String { get }
    /// The phase the live example plays, following the current step from the setup cue on.
    var examplePhase: FingerPhase { get }
    /// Whether the live example plays the return half of the movement.
    var exampleReturning: Bool { get }
    var demoAnnouncement: String { get }
    /// The capture owner the camera preview attaches to.
    var cameraService: HandCameraService { get }

    func start() async
    func pause()
    func handleCommand(_ command: VoiceCommand)
    func finish(completed: Bool)
    func end() async
    func saveFinalSummary() async
    func skipRest()
    func remeasureRange()
    func retryCalibration()
    func retryRecovery() async
    func holdCompletionPresented(_ id: UUID)
    func previewReady(_ ready: Bool)
    func background()
    func foreground()
    #if DEBUG
    func finishExerciseForDebug()
    #endif
}

@MainActor
@Observable
final class FingerSessionViewModel: FingerSessionViewModelProtocol {
    let sessionLanguage = AppLanguage.selected
    private(set) var sessionElapsedSeconds = 0.0
    @ObservationIgnored private var durationClock = SessionDurationClock()
    @ObservationIgnored private var overlaySmoother = HandOverlaySmoother()
    /// Steadies Vision's left/right reading so a one-frame flip is not treated as the other hand.
    @ObservationIgnored private var sideStabilizer = HandSideStabilizer()
    private(set) var engine: FingerSessionEngine
    private(set) var evidence: HandEvidence?
    private(set) var trackingReady = false
    private(set) var previewAttached = false
    private(set) var waitingForCamera = true
    private(set) var errorKey: String?
    private(set) var voiceEnabled = false
    private(set) var voiceNeedsAcknowledgment = false
    private(set) var saving = false
    private(set) var recovering = false
    private(set) var storageNeedsRetry = false
    private(set) var finalSummary: FingerSessionSummary?
    private(set) var finalSummarySaved = false
    var hasFinished: Bool { finalSummary != nil }
    private(set) var hasStarted = false
    private(set) var isPreparing = true
    private(set) var isFinishing = false
    private(set) var celebrationID = 0
    private(set) var trackingRecovery = FingerTrackingRecovery()
    private(set) var trackingRecoveryPaused = false
    private(set) var calibrationNeedsHelp = false
    @ObservationIgnored private var instructionSince = 0.0
    @ObservationIgnored private var celebratedSets: [Int: Int] = [:]
    /// Key repetitions of the current exercise and set; saved when either moves on.
    @ObservationIgnored private var recorder: KeyRepRecorder?
    @ObservationIgnored private var recordingKey: RecordingKey?
    /// Read once at session start, so a settings change never affects a running session.
    @ObservationIgnored private var replayRecording = ReplayRecording.off
    @ObservationIgnored private var lastCountdownCue = ""
    let cameraService: HandCameraService
    @ObservationIgnored private let guidanceAudioService: GuidanceAudioService
    @ObservationIgnored private let permissionService: any PermissionServiceProtocol
    @ObservationIgnored private let repository: any FingerSessionRepository
    @ObservationIgnored private var subscriptions = Set<AnyCancellable>()
    @ObservationIgnored private var timer: AnyCancellable?
    @ObservationIgnored private var generation: UUID?
    @ObservationIgnored private var lastFrame = 0.0
    @ObservationIgnored private var hasPresentedCamera = false
    @ObservationIgnored private var lastHandFrame = 0.0
    private(set) var lastGuideEvidence: HandEvidence?
    private var announcedCalibrationIndex: Int?
    private(set) var practiceCountdownReady = false
    @ObservationIgnored private var spokenFlowKey: String?
    private(set) var scriptedRest: BreathingRest?
    @ObservationIgnored private var lastHoldCount = ""

    /// Any Indonesian hand script: the 2026-11-23 left-hand scripts, or the right hand's
    /// approved thumb-opposition script.
    var usesFingerScript: Bool {
        sessionLanguage == .indonesian
            && FingerScriptGuidance.isScripted(activity.kind, side: routine.side)
    }

    /// The 2026-11-23 script of the current exercise, or nil for the older opposition script and
    /// unscripted sessions.
    private var fingerScript: FingerScript? {
        guard sessionLanguage == .indonesian else {
            return nil
        }

        return FingerScriptGuidance.script(for: activity.kind, side: routine.side)
    }

    var countdownTitleKey: String {
        guard usesFingerScript, activity.set > 1 else {
            return "calibration.countdown"
        }

        return fingerScript == nil ? OppositionGuidance.prefix(for: routine.side) + "countdown.next" : "scripted.countdown.next"
    }

    var scriptRestPrefix: String {
        fingerScript == nil ? OppositionGuidance.prefix(for: routine.side) : "scripted."
    }

    private var scriptedNarrationLines: [NarrationLine] {
        if let fingerScript {
            return newScriptNarrationLines(fingerScript)
        }

        let prefix = OppositionGuidance.prefix(for: routine.side)
        if calibrationMessage == "calibration.intro" {
            return [NarrationLine(key: prefix + "calibration.position")]
        }
        if activity.phase == .rest, let scriptedRest {
            // The quiet step speaks nothing.
            return scriptedRest.key.map { [NarrationLine(key: prefix + $0)] } ?? []
        }
        return OppositionGuidance.movementLines(for: activity, side: routine.side)
    }

    private func newScriptNarrationLines(_ script: FingerScript) -> [NarrationLine] {
        if calibrationMessage == "calibration.intro" {
            return FingerScriptGuidance.setupLines(for: script)
        }
        if activity.phase == .rest, let scriptedRest {
            // The quiet step speaks nothing.
            return scriptedRest.key.map { [NarrationLine(key: scriptRestPrefix + $0)] } ?? []
        }
        return FingerScriptGuidance.movementLines(for: activity, script: script)
    }

    /// The scripted short rest after the set just finished.
    private func makeScriptedRest() -> BreathingRest {
        guard fingerScript != nil else {
            return BreathingRest(
                opensAfterFirstSet: activity.completedSets == 1,
                minimumSeconds: Double(routine.restSeconds)
            )
        }

        return BreathingRest(
            openingAfterSet: activity.completedSets,
            minimumSeconds: Double(routine.restSeconds)
        )
    }

    var calibrationMessage: String? {
        switch activity.phase {
        case .baseline, .target, .range:
            return announcedCalibrationIndex == engine.summary.exerciseIndex ? "calibration.try" : "calibration.intro"
        case .rangeResult, .demonstration:
            return "calibration.complete"
        default:
            return nil
        }
    }

    var isCalibrating: Bool { calibrationMessage != nil }

    /// The progression cue being spoken. Recovery speech never takes a gate.
    @ObservationIgnored private var speechGate: GuidanceGate?
    @ObservationIgnored private var previousInstruction = ""
    @ObservationIgnored private var lastRecoverySpoken: String?
    @ObservationIgnored private var previousProgress = -1
    /// Increases each time the live demonstration moves to a new step, so the screen can highlight it.
    private(set) var demoRevision = 0
    /// What VoiceOver hears for the latest step change.
    private(set) var demoAnnouncementKey = "session.followMovement"
    /// The last example step the live screen has shown, pulsed or accepted silently.
    @ObservationIgnored fileprivate var announcedDemoStep: FingerDemoStep?
    @ObservationIgnored private var previousExercise = 0
    @ObservationIgnored private var wasIdleTimerDisabled = false
    @ObservationIgnored private var language = "id-ID"

    init(routine: FingerRoutine, checkpoint: FingerSessionSummary?, cameraService: HandCameraService,
         guidanceAudioService: GuidanceAudioService, permissionService: any PermissionServiceProtocol,
         repository: any FingerSessionRepository) {
        engine = FingerSessionEngine(
            routine: routine,
            checkpoint: checkpoint,
            scriptedOpposition: AppLanguage.selected == .indonesian
        )
        self.cameraService = cameraService
        self.guidanceAudioService = guidanceAudioService
        self.permissionService = permissionService
        self.repository = repository
        celebratedSets[engine.summary.exerciseIndex] = engine.activity.completedSets
    }




    var activity: FingerActivity { engine.activity }
    var exerciseIndex: Int { engine.summary.exerciseIndex }
    var paused: Bool { engine.paused }
    var routine: FingerRoutine { engine.summary.routine }
    /// Brief misses retain a drawing anchor only; stale positions are never scored again.
    var guideEvidence: HandEvidence? {
        if trackingReady {
            return lastGuideEvidence
        }
        // A frozen partial hold keeps its bubble at the last drawn position, so the timer
        // visibly pauses instead of disappearing while a bystander passes. Without a hold, a
        // detector dropout shorter than the recovery tolerance keeps the hand drawn, so the
        // overlay does not blink.
        let displayGrace: Double

        if activity.holdCompletionID != nil {
            displayGrace = 0.5
        } else if activity.isHolding {
            displayGrace = InterruptibleHold.trackingGrace
        } else {
            displayGrace = FingerTrackingRecovery.frameTolerance
        }

        guard previewAttached,
              !waitingForCamera,
              ProcessInfo.processInfo.systemUptime - lastHandFrame <= displayGrace else {
            return nil
        }

        return lastGuideEvidence
    }

    var showsGuideIndicators: Bool {
        !paused && guideEvidence != nil && [.baseline, .target, .range, .active].contains(activity.phase)
    }

    var showsGuideTimer: Bool {
        // A frozen hold keeps its paused timer on screen; it receives no time while frozen.
        guard !paused, guideEvidence != nil,
              trackingReady || activity.isHolding else {
            return false
        }
        switch activity.phase {
        case .baseline, .target, .active:
            return true
        case .range:
            // The ready countdown shows its timer; the sweep that follows does not.
            return !activity.rangeReady
        case .rangeResult, .demonstration, .countdown, .feedback, .rest, .finished:
            return false
        }
    }

    var fingerKey: String { "finger." + String(activity.finger) }
    var restBreath: RestBreath? {
        guard activity.phase == .rest, activity.completedSets < routine.sets else {
            return nil
        }
        return RestBreath(elapsed: Double(routine.restSeconds) - activity.remaining)
    }

    var instructionKey: String {
        switch activity.phase {
        case .baseline: return "baseline." + activity.kind.rawValue
        case .target: return "move." + activity.kind.rawValue
        case .range: return activity.rangeReady ? "range.instruction" : "range.ready"
        case .rangeResult: return "calibration.complete"
        case .demonstration: return "calibration.complete"
        case .active: return (activity.returning || activity.needsStart) ? "return." + activity.kind.rawValue : "move." + activity.kind.rawValue
        case .countdown: return "calibration.countdown"
        case .feedback: return "session.good"
        case .rest: return restBreath?.phase.key ?? "session.restInstruction"
        case .finished: return "session.complete"
        }
    }
    var stageKey: String {
        switch activity.phase {
        case .baseline, .target, .range: return "stage.calibration"
        case .rangeResult: return "stage.calibrationResult"
        case .demonstration: return "stage.demonstration"
        case .countdown: return "stage.countdown"
        case .active: return "stage.exercise"
        case .feedback: return "stage.feedback"
        case .rest: return "stage.rest"
        case .finished: return "stage.finished"
        }
    }
    var timeText: String {
        let value = Int(sessionElapsedSeconds)
        return String(format: "%02d:%02d", value / 60, value % 60)
    }
    var countdown: Int { max(0, Int(ceil(activity.remaining))) }

    // MARK: - Page presentation

    /// The current exercise's name in the session language, for composed titles.
    var exerciseTitle: String {
        localized(activity.kind.title)
    }

    /// What follows the current rest: another set of this exercise, or the next exercise.
    var upcoming: (exercise: FingerExercise, set: Int)? {
        if activity.completedSets < routine.sets {
            return (activity.kind, activity.completedSets + 1)
        }

        let next = engine.summary.exerciseIndex + 1

        guard routine.exercises.indices.contains(next) else {
            return nil
        }

        return (routine.exercises[next], 1)
    }

    /// The end of a rest previews what comes next, with its demonstration playing.
    var showsUpcomingPreview: Bool {
        guard activity.phase == .rest, upcoming != nil else {
            return false
        }

        let window = min(Self.upcomingPreviewSeconds, Double(routine.restSeconds) / 2)
        return activity.remaining <= window
    }

    /// Length of the "next up" preview at the end of each rest.
    private static let upcomingPreviewSeconds = 5.0

    /// Shortens the current rest; ignored while paused or outside a rest.
    func skipRest() {
        guard !paused, activity.phase == .rest else {
            return
        }

        engine.skipRest()
    }

    private func localized(_ key: String) -> String {
        String(localized: String.LocalizationValue(key), bundle: sessionLanguage.resourceBundle)
    }

    private func updateRewards() {
        guard !paused, !hasFinished else {
            return
        }
        let index = engine.summary.exerciseIndex
        let sets = activity.completedSets
        if sets > celebratedSets[index, default: 0] {
            celebratedSets[index] = sets
            celebrationID += 1
        }
        if activity.phase == .countdown, practiceCountdownReady {
            let cue = "\(index)-\(activity.set)-\(countdown)"
            if cue != lastCountdownCue {
                lastCountdownCue = cue
                // Marizka says "tiga, dua, satu" when recorded; otherwise the beep as before.
                if countdown > 0, !guidanceAudioService.playCountdown(countdown) {
                    // Countdown time is authoritative, so the number never waits for a hand-off.
                    guidanceAudioService.cancelSpeech()
                    _ = guidanceAudioService.speak(String(countdown))
                }
            }
        }
    }

    func start() async {
        guard !hasStarted else {
            return
        }
        hasStarted = true
        defer { isPreparing = false }

        // Configuring audio blocks the main actor, so the loading overlay is drawn first.
        try? await Task.sleep(for: TMLoadingOverlay.presentationDelay)
        wasIdleTimerDisabled = UIApplication.shared.isIdleTimerDisabled
        UIApplication.shared.isIdleTimerDisabled = true
        if engine.finished {
            finish(completed: true)
            return
        }
        language = sessionLanguage.speechIdentifier
        subscribe()
        let cameraStatus = await permissionService.request(.camera)
        guard !hasFinished else {
            return
        }
        guard cameraStatus == .authorized else {
            errorKey = "camera.permission"
            trackingRecoveryPaused = true
            pause()
            return
        }
        do {
            try await guidanceAudioService.configure(language: language)
        } catch {
            errorKey = "audio.unavailable"
        }
        // Voice commands are mandatory in every session; the saved `voiceControl` no longer gates them.
        await setVoice(true)
        guard !hasFinished else {
            return
        }
        replayRecording = PracticePreferences.replayRecordingLevel
        cameraService.clips.reset()
        cameraService.clips.configure(privacy: PracticePreferences.repClipPrivacy)
        cameraService.track(side: routine.side)
        cameraService.start()
        if !paused {
            guidanceAudioService.startMusic()
            durationClock.resume(at: ProcessInfo.processInfo.systemUptime)
        }
        startTimer()
        // The checkpoint is written off the main actor, so the session shows without waiting.
        isPreparing = false
        await saveCheckpoint()
    }

    private func startTimer() {
        guard timer == nil else {
            return
        }
        timer = Timer.publish(every: 0.1, on: .main, in: .common).autoconnect().sink { [weak self] _ in
            self?.tick()
        }
    }

    private func subscribe() {
        // Slightly under the 15 Hz inference interval, so throttling never drops a fresh sample.
        cameraService.events.throttle(for: .milliseconds(60), scheduler: DispatchQueue.main, latest: true)
            .sink { [weak self] event in self?.receive(event) }.store(in: &subscriptions)
        guidanceAudioService.events.sink { [weak self] event in
            guard let self else {
                return
            }
            switch event {
            case .completed(let id):
                guard self.speechGate?.id == id else {
                    return
                }
                self.speechGate = nil
                self.completeNarration()
            case .narrationUnavailable(let id):
                guard self.speechGate?.id == id else {
                    return
                }
                self.speechGate = nil
                self.errorKey = "audio.unavailable"
                self.completeNarration()
            case .command(let command):
                self.handleCommand(command)
            case .voiceUnavailable:
                self.voiceEnabled = false
                self.voiceNeedsAcknowledgment = true
                self.errorKey = "voice.unavailable"
                self.pause()
            case .interrupted:
                self.voiceNeedsAcknowledgment = true
                self.voiceEnabled = false
                self.errorKey = "recovery.interrupted"
                self.pause()
            }
        }.store(in: &subscriptions)
    }

    func holdCompletionPresented(_ id: UUID) {
        guard guideEvidence != nil, !paused, !waitingForCamera else {
            return
        }
        engine.holdCompletionPresented(id)
    }

    func previewReady(_ ready: Bool) { previewAttached = ready }

    private func receive(_ event: HandCameraEvent) {
        guard !hasFinished else {
            return
        }
        switch event {
        case .failure(let key):
            trackingReady = false
            evidence = nil
            lastGuideEvidence = nil
            overlaySmoother.reset()
            sideStabilizer.reset()
            errorKey = key
            trackingRecoveryPaused = true
            trackingRecovery.missing(.camera, at: ProcessInfo.processInfo.systemUptime)
            engine.recalibrate()
            pause()
        case .sample(let sample):
            let now = ProcessInfo.processInfo.systemUptime
            guard now - sample.timestamp >= 0, now - sample.timestamp <= 0.3 else {
                return
            }
            if generation != sample.generation {
                generation = sample.generation
                lastGuideEvidence = nil
                overlaySmoother.reset()
                sideStabilizer.reset()
                engine.recalibrate()
                announcedCalibrationIndex = nil
                trackingRecovery.reset()
                trackingRecovery.missing(.position, at: now)
                calibrationNeedsHelp = false
                previousInstruction = ""
            }
            lastFrame = sample.timestamp
            if previewAttached && errorKey?.hasPrefix("camera.") == true {
                errorKey = nil
            }
            if !requiresHandTracking && previewAttached {
                trackingRecovery.reset()
            }
            let detected = attributedToExercisedHand(sample.evidence)
            evidence = detected
            guard let hand = detected, hand.side == routine.side,
                  hand.metric(for: activity.kind, finger: activity.finger) != nil else {
                trackingReady = false
                // Keep the drawing filter warm across a brief miss; scoring is suspended immediately.
                let problem: FingerTrackingProblem
                if sample.issue == .multipleHands {
                    problem = .multipleHands
                } else if let hand = detected {
                    problem = hand.side == nil || hand.side == routine.side ? .fingers : .selectedHand
                } else {
                    problem = .position
                }
                if requiresHandTracking {
                    trackingRecovery.missingFrame(problem, at: now)
                }
                handleMissingHand(now: now)
                return
            }
            lastHandFrame = sample.timestamp
            lastGuideEvidence = overlaySmoother.consume(hand)
            let stable: Bool
            if previewAttached {
                stable = trackingRecovery.visible(at: sample.timestamp)
            } else {
                trackingRecovery.missing(.camera, at: now)
                stable = false
            }
            trackingReady = previewAttached && stable
            // Until the reacquired hand is steady, the hold stays frozen rather than reset.
            if !stable {
                engine.suspendEvidence(at: now)
            }
            if errorKey?.hasPrefix("camera.") == true {
                errorKey = nil
            }
            if trackingReady, calibrationMessage == "calibration.intro" {
                // Tracking runs through the opening narration; only scoring waits for it.
                engine.preview(hand, now: now)
            } else if trackingReady {
                let previousCompletion = activity.holdCompletionID
                engine.observe(hand, now: now)
                if previousCompletion == nil, activity.holdCompletionID != nil {
                    // The pop matches the circle's burst animation.
                    guidanceAudioService.playCue(.holdPopped)
                }
            }
            record(hand)
            updateRewards()
            updateHoldCount()
            updateGuidance()
        }
    }

    /// Forearm rotation turns the palm toward and away from the camera, which makes a hand's
    /// reported chirality unreliable. Capture accepts a single hand, so credit it to the
    /// exercised side instead of rejecting the end of the movement.
    ///
    /// Every other exercise reads the side through `HandSideStabilizer`, which ignores the
    /// brief chirality flips Vision makes while fingers curl or touch.
    private func attributedToExercisedHand(_ hand: HandEvidence?) -> HandEvidence? {
        guard let hand else {
            return nil
        }

        guard activity.kind == .forearmRotation else {
            return sideStabilizer.stabilize(hand)
        }

        return hand.assigning(side: routine.side)
    }

    /// A brief miss (a bystander, an occluded hand) freezes the hold; a long one restarts the cycle.
    private func handleMissingHand(now: Double) {
        if now - lastHandFrame <= InterruptibleHold.trackingGrace {
            engine.suspendEvidence(at: now)
        } else {
            engine.loseEvidence()
        }
    }

    private func tick() {
        guard !hasFinished else {
            return
        }
        let now = ProcessInfo.processInfo.systemUptime
        sessionElapsedSeconds = durationClock.elapsed(at: now)
        if let speechGate, speechGate.expired(at: now), !paused {
            self.speechGate = nil
            guidanceAudioService.cancelSpeech()
            completeNarration()
            errorKey = "audio.unavailable"
        }
        if now - lastFrame > 0.3 {
            trackingReady = false
            evidence = nil
            handleMissingHand(now: now)
        }
        // Demonstrations/countdown require a fresh frame, not a detected patient.
        let frameReady = previewAttached && now - lastFrame <= 0.3
        waitingForCamera = !frameReady
        if frameReady {
            hasPresentedCamera = true
        }
        if !frameReady, speechGate != nil {
            speechGate = nil
            spokenFlowKey = nil
            guidanceAudioService.cancelSpeech()
            previousInstruction = ""
        }
        updateRecovery(now: now, frameReady: frameReady)
        speakRecoveryIfNeeded()
        if activity.phase != .countdown {
            practiceCountdownReady = false
        }
        if usesFingerScript, activity.phase == .rest,
           activity.completedSets < routine.sets, activity.remaining > 0 {
            if scriptedRest == nil {
                scriptedRest = makeScriptedRest()
            }
            scriptedRest?.tick(now, ready: frameReady && !paused)
            if scriptedRest?.finished == true {
                engine.skipRest()
                engine.tick(now, ready: frameReady)
            } else {
                engine.tick(now, ready: false)
            }
        } else if activity.phase != .countdown || practiceCountdownReady {
            scriptedRest = nil
            engine.tick(now, ready: frameReady)
        }
        updateHoldCount()
        updateRewards()
        updateGuidance()
        syncRecorder()
        let progress = engine.summary.exerciseIndex * 1000 + activity.totalRepetitions
        if progress != previousProgress {
            previousProgress = progress
            Task { await saveCheckpoint() }
        }
        if engine.finished {
            finish(completed: true)
        }
    }

    private func updateHoldCount() {
        guard usesFingerScript, !paused, trackingReady,
              speechGate == nil, activity.isHolding, activity.holdCompletionID == nil,
              activity.holdElapsed > 0,
              [.baseline, .target, .active].contains(activity.phase) else {
            lastHoldCount = ""
            return
        }

        let second = max(1, Int(ceil(activity.holdRemaining)))
        let identity = "\(activity.phase)-\(activity.set)-\(activity.repetitions)-\(activity.finger)-\(activity.returning)-\(activity.needsStart)-\(second)"
        guard identity != lastHoldCount else {
            return
        }
        if guidanceAudioService.playHoldSecond(second) {
            lastHoldCount = identity
        }
    }

    private var requiresHandTracking: Bool {
        [.baseline, .target, .active].contains(activity.phase)
    }

    private func updateRecovery(now: Double, frameReady: Bool) {
        guard !paused else {
            return
        }
        if !frameReady {
            trackingRecovery.missing(.camera, at: now)
        } else if !requiresHandTracking {
            trackingRecovery.reset()
        }
        if trackingRecovery.requiresPause(at: now, cameraStartup: !hasPresentedCamera) {
            trackingRecoveryPaused = true
            if trackingRecovery.problem == .camera {
                errorKey = "camera.interrupted"
            }
            pause()
            return
        }
        if activity.phase == .target, trackingReady, instructionSince > 0,
           now - instructionSince >= 15, activity.holdElapsed == 0 {
            calibrationNeedsHelp = true
        }
    }

    var recoveryGuidanceKey: String? {
        if trackingRecovery.showsGuidance(at: ProcessInfo.processInfo.systemUptime) {
            if let fingerScript,
               let problem = trackingRecovery.problem,
               let key = FingerScriptGuidance.recoveryKey(for: problem, script: fingerScript) {
                return key
            }

            switch trackingRecovery.problem {
            case .position: return "recovery.position"
            case .selectedHand: return routine.side == .left ? "recovery.left" : "recovery.right"
            case .fingers: return "recovery.fingers"
            case .multipleHands: return "recovery.oneHand"
            case .camera: return "recovery.camera"
            case nil: break
            }
        }
        return calibrationNeedsHelp ? "recovery.calibration" : nil
    }

    private func speakRecoveryIfNeeded() {
        guard !paused, calibrationMessage != "calibration.intro",
              calibrationMessage != "calibration.complete", activity.phase != .countdown else {
            return
        }
        guard let key = recoveryGuidanceKey else {
            lastRecoverySpoken = nil
            return
        }
        guard speechGate == nil, key != lastRecoverySpoken else {
            return
        }
        lastRecoverySpoken = key
        // Recovery speech is not a progression effect; its completion cannot accept a hold.
        guidanceAudioService.speak(
            String(localized: String.LocalizationValue(key), bundle: sessionLanguage.resourceBundle),
            lines: [NarrationLine(key: key)]
        )
        if trackingRecovery.problem != nil {
            previousInstruction = ""
        }
    }

    private func updateGuidance() {
        // Runs on every exit, after any new narration has started, so the chime sits beneath it.
        defer {
            updateDemoStep()
        }

        guard !paused, previewAttached,
              ProcessInfo.processInfo.systemUptime - lastFrame <= 0.3 else { return }

        if usesFingerScript, activity.phase == .rest,
           activity.completedSets < routine.sets, scriptedRest == nil {
            scriptedRest = makeScriptedRest()
        }

        let flow = calibrationMessage
        if flow == nil, activity.phase != .countdown,
           trackingRecovery.showsGuidance(at: ProcessInfo.processInfo.systemUptime) {
            return
        }
        if activity.phase == .countdown, practiceCountdownReady {
            return
        }

        if usesFingerScript,
           flow == "calibration.try", activity.phase == .baseline, activity.finger == 0,
           !trackingReady {
            return
        }

        let scriptIdentity = usesFingerScript
            ? "\(activity.set)-\(activity.repetitions)-\(activity.needsStart)-\(scriptedRest?.step ?? -1)"
            : ""
        let key = scriptIdentity + (flow ?? instructionKey) + instructionKey
            + (activity.kind.isSequential ? fingerKey : "") + String(engine.summary.exerciseIndex)
        guard key != previousInstruction else {
            return
        }
        previousInstruction = key
        instructionSince = ProcessInfo.processInfo.systemUptime
        calibrationNeedsHelp = false
        narrate()
    }

    private func completeNarration() {
        if spokenFlowKey == "calibration.intro" {
            announcedCalibrationIndex = engine.summary.exerciseIndex
            if usesFingerScript {
                spokenFlowKey = nil
                engine.guidanceStarted()
                return
            }
        } else if spokenFlowKey == "calibration.countdown" {
            practiceCountdownReady = true
            lastCountdownCue = ""
        }
        spokenFlowKey = nil
        if usesFingerScript, activity.phase == .rest {
            scriptedRest?.guidanceCompleted()
        }
        engine.guidanceCompleted()
    }

    func narrate() {
        guard !paused, !hasFinished else {
            return
        }

        // The scripted rest's quiet step lets the short rest run out without a cue.
        if usesFingerScript, activity.phase == .rest, let scriptedRest, scriptedRest.key == nil {
            return
        }

        let flow = calibrationMessage
        let key = flow ?? instructionKey
        var lines: [NarrationLine]
        if usesFingerScript, !scriptedNarrationLines.isEmpty {
            lines = scriptedNarrationLines
        } else if flow == "calibration.try" {
            lines = [NarrationLine(key: key)] + narrationLines
        } else if flow != nil || activity.phase == .countdown {
            lines = [NarrationLine(key: key)]
        } else {
            lines = narrationLines
        }

        let bundle = sessionLanguage.resourceBundle
        let text = lines.map { line in
            if line.isNumber, let number = line.argument {
                return String(number)
            }
            let value = String(localized: String.LocalizationValue(line.key), bundle: bundle)
            if let argument = line.argument {
                return String.localizedStringWithFormat(value, Int64(argument))
            }
            return value
        }.joined(separator: ". ")
        spokenFlowKey = key
        engine.guidanceStarted()
        let startedAt = ProcessInfo.processInfo.systemUptime
        speechGate = GuidanceGate(
            id: guidanceAudioService.speak(text, lines: lines),
            startedAt: startedAt,
            watchdog: max(15, Double(text.count) * 0.25)
        )
    }

    /// The String Catalog keys behind `narrate()`'s text, in the same order, so a bundled
    /// recording of each line can be played instead of the system voice.
    private var narrationLines: [NarrationLine] {
        var lines = [NarrationLine(key: instructionKey)]

        if activity.kind.isSequential && [.baseline, .target, .active].contains(activity.phase) {
            lines.append(NarrationLine(key: fingerKey))
        }

        if narratesHoldDuration {
            lines.append(NarrationLine(key: "guide.holdDuration %lld", argument: Int(activity.holdDuration)))
        }

        return lines
    }

    /// "Tahan 2 detik" closes a hold instruction only when the numbers are not spoken live.
    /// With recorded numbers, "dua, satu" says the same thing, and leaving the line out keeps
    /// the instruction from still playing when the hold, and its first number, begins.
    private var narratesHoldDuration: Bool {
        (activity.phase == .target || activity.phase == .active) && !guidanceAudioService.hasRecordedCounts
    }

    var needsPermissionSettings: Bool {
        errorKey == "camera.permission" || (voiceNeedsAcknowledgment &&
            (permissionService.status(for: .microphone) != .authorized ||
             permissionService.status(for: .speechRecognition) != .authorized))
    }

    var recoveryPanelKey: String? {
        if storageNeedsRetry || errorKey == "storage.error" {
            return "recovery.storage"
        }
        if errorKey == "camera.permission" {
            return "recovery.cameraPermission"
        }
        if errorKey?.hasPrefix("camera.") == true {
            return "recovery.camera"
        }
        if voiceNeedsAcknowledgment {
            return needsPermissionSettings ? "recovery.voicePermission" : "recovery.voice"
        }
        return errorKey ?? recoveryGuidanceKey
    }

    /// Hand evidence gates movement scoring, while camera readiness gates recovery from a pause.
    var canResume: Bool {
        paused && !hasFinished && !voiceNeedsAcknowledgment && !saving && !recovering && !storageNeedsRetry
            && errorKey != "storage.error"
            && errorKey?.hasPrefix("camera.") != true
            && (!trackingRecoveryPaused || (previewAttached && !waitingForCamera))
    }

    /// Touch and recognized speech enter the same actions and presentation state.
    func handleCommand(_ command: VoiceCommand) {
        switch command {
        case .pause: pause()
        case .resume: resume()
        }
    }

    func pause() {
        guard !hasFinished else {
            return
        }
        engine.pause()
        scriptedRest?.suspend()
        guidanceAudioService.stopCount()
        lastHoldCount = ""
        let now = ProcessInfo.processInfo.systemUptime
        durationClock.pause(at: now)
        sessionElapsedSeconds = durationClock.elapsed(at: now)
        speechGate = nil
        guidanceAudioService.cancelSpeech()
        guidanceAudioService.pauseAmbient()
    }

    func resume() {
        guard canResume else {
            return
        }
        trackingRecoveryPaused = false
        calibrationNeedsHelp = false
        lastRecoverySpoken = nil
        if errorKey == "recovery.interrupted" {
            errorKey = nil
        }
        trackingRecovery.reset()
        if requiresHandTracking && !trackingReady {
            trackingRecovery.missing(.position, at: ProcessInfo.processInfo.systemUptime)
        }
        engine.resume()
        durationClock.resume(at: ProcessInfo.processInfo.systemUptime)
        cameraService.start()
        guidanceAudioService.resumeAmbient()
        previousInstruction = ""
        updateGuidance()
    }

    func retryCamera() async {
        guard await permissionService.request(.camera) == .authorized else {
            errorKey = "camera.permission"
            return
        }
        errorKey = nil
        do {
            try await guidanceAudioService.configure(language: language)
        } catch {
            errorKey = "audio.unavailable"
        }
        if !voiceEnabled {
            await setVoice(true)
        }
        cameraService.start()
        if !paused {
            durationClock.resume(at: ProcessInfo.processInfo.systemUptime)
        }
        startTimer()
    }

    func retryRecovery() async {
        guard !recovering, !saving else {
            return
        }
        recovering = true
        defer { recovering = false }
        if storageNeedsRetry || errorKey == "storage.error" {
            await saveCheckpoint()
        } else if errorKey?.hasPrefix("camera.") == true {
            await retryCamera()
        } else if voiceNeedsAcknowledgment || errorKey == "voice.unavailable" {
            await setVoice(true)
        } else if calibrationNeedsHelp {
            retryCalibration()
        } else {
            await retryCamera()
        }
    }

    func skipCurrent() {
        guard paused else {
            return
        }
        engine.skipCurrent()
        calibrationNeedsHelp = false
        trackingRecoveryPaused = false
        trackingRecovery.reset()
        previousInstruction = ""
        if engine.finished {
            finish(completed: true)
        }
        else { Task { await saveCheckpoint() } }
    }

    #if DEBUG
    /// Developer shortcut: records the current exercise as completed at its goal, like a real finish.
    func finishExerciseForDebug() {
        guard !hasFinished, !engine.finished else {
            return
        }

        engine.completeCurrentForDebug()
        calibrationNeedsHelp = false
        trackingRecoveryPaused = false
        trackingRecovery.reset()
        previousInstruction = ""

        if engine.finished {
            finish(completed: true)
        } else {
            Task { await saveCheckpoint() }
        }
    }
    #endif

    func remeasureRange() {
        engine.remeasureRange()
        previousInstruction = ""
        updateGuidance()
    }

    func retryCalibration() {
        announcedCalibrationIndex = nil
        calibrationNeedsHelp = false
        trackingRecoveryPaused = false
        trackingRecovery.reset()
        engine.recalibrate()
        previousInstruction = ""
        if !paused {
            updateRewards()
            updateGuidance()
        }
    }

    func setVoice(_ enabled: Bool) async {
        if !enabled {
            guidanceAudioService.disableVoice()
            voiceEnabled = false
            return
        }
        let microphone = await permissionService.request(.microphone)
        guard !hasFinished else {
            return
        }
        let speech = await permissionService.request(.speechRecognition)
        guard !hasFinished else {
            return
        }
        guard microphone == .authorized, speech == .authorized else {
            errorKey = "voice.unavailable"
            voiceNeedsAcknowledgment = true
            pause()
            return
        }
        do {
            try await guidanceAudioService.configure(language: language)
            voiceEnabled = try await guidanceAudioService.enableVoice()
        } catch {
            voiceEnabled = false
        }
        if !voiceEnabled {
            voiceNeedsAcknowledgment = true
            errorKey = "voice.unavailable"
            pause()
        } else {
            voiceNeedsAcknowledgment = false
            if errorKey == "voice.unavailable" {
                errorKey = nil
            }
        }
    }


    func background() {
        guard hasStarted, !hasFinished else {
            return
        }
        voiceNeedsAcknowledgment = true
        trackingRecoveryPaused = true
        waitingForCamera = true
        pause()
        cameraService.stop()
        guidanceAudioService.suspend()
        voiceEnabled = false
        trackingReady = false
        Task { await saveCheckpoint() }
    }

    func foreground() {
        guard hasStarted, !hasFinished else {
            return
        }
        permissionService.refresh()
        guard permissionService.status(for: .camera) == .authorized else {
            errorKey = "camera.permission"
            return
        }
        cameraService.start()
        startTimer()
    }

    func finish(completed: Bool = false) {
        guard !hasFinished else {
            return
        }
        errorKey = nil
        finalSummary = engine.snapshot(outcome: completed ? .completed : .stopped)
        cleanup()
    }

    /// Ends the session behind the loading overlay; finishing tears down capture and audio on
    /// the main actor.
    func end() async {
        guard !hasFinished, !isFinishing else {
            return
        }

        isFinishing = true
        try? await Task.sleep(for: TMLoadingOverlay.presentationDelay)
        finish(completed: false)
    }

    func saveForLater() async -> Bool {
        guard !saving else {
            return false
        }
        pause()
        saving = true
        defer { saving = false }
        let snapshot = engine.snapshot(outcome: .savedForLater)
        do {
            try await repository.checkpoint(snapshot)
            storageNeedsRetry = false
            cleanup()
            return true
        } catch {
            storageNeedsRetry = true
            errorKey = "storage.error"
            return false
        }
    }

    func saveFinalSummary() async {
        guard !saving, !finalSummarySaved, let summary = finalSummary else {
            return
        }

        saving = true
        defer { saving = false }

        do {
            try await repository.finalize(summary)
            storageNeedsRetry = false
            errorKey = nil
            finalSummarySaved = true
        } catch {
            storageNeedsRetry = true
            errorKey = "storage.error"
        }
    }

    func saveCheckpoint() async {
        guard hasStarted, !hasFinished else {
            return
        }
        let snapshot = engine.snapshot(outcome: .interrupted)
        do {
            try await repository.checkpoint(snapshot)
            guard !hasFinished else {
                return
            }
            storageNeedsRetry = false
            if errorKey == "storage.error" {
                errorKey = nil
            }
        } catch {
            guard !hasFinished else {
                return
            }
            storageNeedsRetry = true
            errorKey = "storage.error"
            pause()
        }
    }

    func cleanup() {
        flushRecording()
        cameraService.clips.setEnabled(false)
        cameraService.clips.releaseFrames()
        hasStarted = false
        let now = ProcessInfo.processInfo.systemUptime
        durationClock.pause(at: now)
        sessionElapsedSeconds = durationClock.elapsed(at: now)
        overlaySmoother.reset()
        lastGuideEvidence = nil
        evidence = nil
        trackingReady = false
        timer?.cancel()
        timer = nil
        subscriptions.removeAll()
        cameraService.stop()
        guidanceAudioService.stop()
        UIApplication.shared.isIdleTimerDisabled = wasIdleTimerDisabled
    }

    // MARK: - Key-repetition recording

    private struct RecordingKey: Equatable {
        let exercise: Int
        let set: Int
    }

    /// Starts a recorder for the current exercise and set, first saving the previous one's key
    /// repetitions when the exercise or set has moved on.
    private func syncRecorder() {
        let key = RecordingKey(exercise: engine.summary.exerciseIndex, set: activity.set)

        guard recordingKey != key else {
            return
        }

        flushRecording()
        recordingKey = key
        recorder = KeyRepRecorder(subject: .finger(activity.kind, routine.side))
    }

    /// Feeds the recorder while repetitions can be credited. Feedback still counts, because the
    /// hold that credits a set's last repetition also ends the set; the frame after it closes
    /// that repetition.
    private func record(_ hand: HandEvidence) {
        syncRecorder()

        let counted = !paused
            && trackingReady
            && [.active, .feedback].contains(activity.phase)

        cameraService.clips.setEnabled(replayRecording.savesClips && counted)

        guard let clip = recorder?.observe(
            hand: hand,
            counted: counted,
            count: activity.repetitions,
            fraction: activity.repPeakFraction
        ) else {
            return
        }

        cameraService.clips.keep(
            group: clip.group,
            repNumber: clip.repNumber,
            from: clip.start,
            to: clip.end,
            retaining: clip.retaining
        )
    }

    /// Saves the finished recorder's key repetitions and then its clips, when the caregiver's
    /// privacy level allows. Replays help review but are not history: failures are logged and
    /// never interrupt the session.
    private func flushRecording() {
        defer {
            recorder = nil
            recordingKey = nil
        }

        guard replayRecording.savesSkeletons,
              let recorder,
              let recordingKey,
              let keyReps = recorder.fingerKeyReps(setNumber: recordingKey.set),
              let group = keyReps.clipGroup
        else {
            return
        }

        let sessionID = engine.summary.id
        let repository = repository
        let clips = cameraService.clips

        Task(priority: .utility) {
            do {
                try await repository.saveKeyReps(keyReps, sessionID: sessionID)
            } catch {
                LogManager.shared.error("Finger key repetition save failed", error: error, category: .session)
                return
            }

            let frames = await clips.take(group: group)

            guard !frames.isEmpty else {
                return
            }

            do {
                try await repository.saveRepClips(frames, for: keyReps, sessionID: sessionID)
            } catch {
                LogManager.shared.error("Finger key repetition clip save failed", error: error, category: .session)
            }
        }
    }
}

// MARK: - Demonstration step

extension FingerSessionViewModel {
    /// The demonstration column's title, naming the pose the example is holding.
    var demoTitleKey: String {
        switch demoPose {
        case .start:
            return "demo.step.start"
        case .target:
            return "demo.step.peak"
        case .intro, .practice, .other:
            return "session.followMovement"
        }
    }

    var demoAnnouncement: String {
        localized(demoAnnouncementKey)
    }

    /// The live example follows the current step, as practice does; only the plan intro and the
    /// upcoming-exercise page loop (`.demonstration`). The start pose is held under the setup cue,
    /// the post-calibration demonstration and before the forearm sweep, which plays the turn.
    var examplePhase: FingerPhase {
        switch activity.phase {
        case .range:
            return activity.rangeReady ? .active : .baseline
        case .demonstration, .rangeResult:
            return .baseline
        default:
            return activity.phase
        }
    }

    var exampleReturning: Bool {
        guard activity.phase != .range else {
            return false
        }

        return activity.returning || activity.needsStart
    }

    /// The example's step for highlighting: the setup cue is its own step, so the start pose
    /// pulses when calibration starts rather than under the setup narration; then held poses while
    /// they are calibrated, then practice.
    fileprivate var demoPose: FingerDemoStep.Pose {
        if calibrationMessage == "calibration.intro" {
            return .intro
        }

        switch activity.phase {
        case .baseline:
            return .start
        case .target, .range:
            return .target
        case .active:
            return .practice
        case .rangeResult, .demonstration, .countdown, .feedback, .rest, .finished:
            return .other
        }
    }

    /// Highlights and chimes when the live screen shows an example step it has not shown yet.
    ///
    /// Every held start or target pose pulses as soon as it is visible, since that is when the
    /// patient must make a new movement. The looping intro and practice pulse only when the
    /// finger changes within the same exercise and set; practice after the countdown is accepted
    /// silently. The move and return halves of each repetition are not steps. Nothing is shown
    /// while paused, waiting for the camera or behind a countdown, rest or result page, so a step
    /// reached then pulses once the live screen returns.
    fileprivate func updateDemoStep() {
        let step = FingerDemoStep(
            exerciseIndex: engine.summary.exerciseIndex,
            setNumber: activity.set,
            pose: demoPose,
            finger: activity.kind.isSequential ? activity.finger : 0
        )

        guard step.pose != .other,
              !paused,
              !waitingForCamera,
              step != announcedDemoStep else {
            return
        }

        let previous = announcedDemoStep
        announcedDemoStep = step

        let samePoseRun = previous?.exerciseIndex == step.exerciseIndex
            && previous?.setNumber == step.setNumber
            && previous?.pose == step.pose
        let heldPose = step.pose == .start || step.pose == .target

        guard heldPose || samePoseRun else {
            return
        }

        demoAnnouncementKey = samePoseRun ? "demo.step.nextFinger" : demoTitleKey
        demoRevision += 1
        guidanceAudioService.playCue(.demoChanged)
    }
}

/// The finger example's identity for change detection.
fileprivate struct FingerDemoStep: Equatable {
    enum Pose {
        case intro, start, target, practice, other
    }

    let exerciseIndex: Int
    let setNumber: Int
    let pose: Pose
    let finger: Int
}
