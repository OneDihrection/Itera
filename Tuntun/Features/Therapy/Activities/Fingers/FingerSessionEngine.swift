//
//  FingerSessionEngine.swift
//  Tuntun
//
//  Created by Amelia Putri Aftiana on 29/10/2026.
//

import Foundation

struct FingerSessionEngine {
    private(set) var summary: FingerSessionSummary
    private(set) var activity: FingerActivity
    private(set) var paused = false
    private(set) var finished = false
    /// Indonesian thumb opposition follows the approved script's hold and countdown timing.
    private let scriptedOpposition: Bool
    #if DEBUG
    /// Exercises finished with the debug shortcut, whose results must not be recaptured.
    private var debugCompletedKinds: Set<FingerExercise> = []
    #endif

    init(routine: FingerRoutine, checkpoint: FingerSessionSummary? = nil, scriptedOpposition: Bool = false) {
        self.scriptedOpposition = scriptedOpposition
        summary = checkpoint ?? FingerSessionSummary(
            id: UUID(), started: Date(), ended: Date(), routine: routine,
            results: [], outcome: .interrupted, exerciseIndex: 0
        )
        var index = min(summary.exerciseIndex, routine.exercises.count - 1)
        if summary.results.contains(where: { $0.kind == routine.exercises[index] && ($0.completed || $0.skipped) }) {
            if index + 1 < routine.exercises.count {
                index += 1
                summary.exerciseIndex = index
            } else {
                finished = true
            }
        }
        let prior = summary.results.first { $0.kind == routine.exercises[index] && !$0.completed && !$0.skipped }
        activity = FingerActivity(
            kind: routine.exercises[index],
            routine: routine,
            restAfterFinalSet: index < routine.exercises.count - 1,
            scriptedGuidance: scriptedOpposition && FingerScriptGuidance.isScripted(routine.exercises[index], side: routine.side)
        )
        if let prior {
            activity.restore(prior)
        }
    }





    mutating func pause() {
        paused = true
        activity.suspendClock()
        activity.breakEvidence()
    }

    mutating func resume() {
        paused = false
        activity.suspendClock()
        activity.breakEvidence()
    }

    mutating func recalibrate() { activity.recalibrate() }

    mutating func remeasureRange() {
        guard !paused, !finished else {
            return
        }
        activity.remeasureRange()
    }

    mutating func holdCompletionPresented(_ id: UUID) {
        guard !paused, !finished else {
            return
        }
        activity.holdCompletionPresented(id)
    }

    mutating func guidanceStarted() { activity.guidanceStarted() }
    mutating func skipRest() { activity.skipRest() }
    mutating func guidanceCompleted() { activity.guidanceCompleted() }

    mutating func observe(_ evidence: HandEvidence, now: Double) {
        guard !paused, !finished else {
            return
        }
        activity.observe(evidence, now: now)
    }

    /// A display-only frame while narration holds scoring back; never credits anything.
    mutating func preview(_ evidence: HandEvidence, now: Double) {
        guard !paused, !finished else {
            return
        }
        activity.preview(evidence, now: now)
    }

    mutating func suspendEvidence(at now: Double) { activity.suspendEvidence(at: now) }

    mutating func loseEvidence() { activity.breakEvidence() }

    mutating func tick(_ now: Double, ready: Bool) {
        guard !paused, !finished else {
            return
        }
        activity.tick(now, ready: ready)
        guard activity.phase == .finished else {
            return
        }
        captureCurrent()
        advanceExercise()
    }

    mutating func skipCurrent() {
        guard paused, !finished else {
            return
        }
        captureCurrent()
        if let index = summary.results.firstIndex(where: { $0.kind == activity.kind }),
           !summary.results[index].completed {
            summary.results[index].skipped = true
        }
        advanceExercise()
    }

    #if DEBUG
    /// Developer shortcut: records the current exercise as every set completed at the goal, then
    /// moves on like a real finish. The credited work is invented, so this exists only in debug builds.
    mutating func completeCurrentForDebug() {
        guard !finished else {
            return
        }

        let routine = summary.routine
        let result = FingerExerciseResult(
            kind: activity.kind,
            completedSets: routine.sets,
            repetitions: routine.sets * routine.repetitions,
            activeSeconds: activity.activeSeconds,
            observedGain: activity.observedGain,
            completed: true
        )

        summary.results.removeAll { $0.kind == activity.kind }
        summary.results.append(result)
        debugCompletedKinds.insert(activity.kind)

        advanceExercise()
    }
    #endif

    private mutating func advanceExercise() {
        guard summary.exerciseIndex + 1 < summary.routine.exercises.count else {
            finished = true
            return
        }

        summary.exerciseIndex += 1
        let kind = summary.routine.exercises[summary.exerciseIndex]
        activity = FingerActivity(
            kind: kind,
            routine: summary.routine,
            restAfterFinalSet: summary.exerciseIndex < summary.routine.exercises.count - 1,
            scriptedGuidance: scriptedOpposition && FingerScriptGuidance.isScripted(kind, side: summary.routine.side)
        )
    }

    mutating func snapshot(outcome: SessionOutcome) -> FingerSessionSummary {
        captureCurrent()
        summary.ended = Date()
        summary.outcome = outcome
        return summary
    }

    private mutating func captureCurrent() {
        if summary.results.contains(where: { $0.kind == activity.kind && $0.skipped }) {
            return
        }
        #if DEBUG
        // Keep the invented result instead of the activity's real, unfinished work.
        if debugCompletedKinds.contains(activity.kind) {
            return
        }
        #endif
        let result = FingerExerciseResult(
            kind: activity.kind, completedSets: activity.completedSets,
            repetitions: activity.totalRepetitions, activeSeconds: activity.activeSeconds,
            observedGain: activity.observedGain,
            completed: activity.completedSets >= summary.routine.sets
        )
        summary.results.removeAll { $0.kind == activity.kind }
        summary.results.append(result)
    }
}
