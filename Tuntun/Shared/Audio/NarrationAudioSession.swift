//
//  NarrationAudioSession.swift
//  Tuntun
//
//  Created by Amelia Putri Aftiana on 05/11/2026.
//

import AVFoundation

/// The single owner of the shared audio session, so every narrator, voice-over clip, count and
/// music track plays through the same route at the same loudness.
///
/// The app uses one configuration everywhere: `.playAndRecord` with `.default` mode and
/// `.defaultToSpeaker`. Switching between `.playback` (both speakers, loud) and `.playAndRecord`
/// (microphone open) made narration jump between loud and quiet depending on the screen and on
/// whether voice commands were listening, so the category no longer depends on listening.
/// `.voiceChat` is avoided because it plays like a phone call (much quieter, on the call volume).
///
/// Until microphone permission is granted the session uses `.playback` with `.spokenAudio`:
/// activating a recording category would otherwise trigger the permission prompt on its own.
///
/// Bluetooth is output only (A2DP), and listening always prefers the built-in microphone. A
/// headset microphone (HFP) drops narration to call quality and feeds the on-device en-US
/// recognizer narrowband audio it has no model for: with AirPods connected the system spoke a
/// "download the language" prompt into the headphones instead of recognizing "stop" and "go".
enum NarrationAudioSession {
    /// Launch argument that restores `.voiceChat` while listening, to compare on a device.
    static let voiceChatComparisonArgument = "-TuntunVoiceChatAudioMode"

    /// Guards `isActive` and `activationRequests` only, so main-thread readers never wait for
    /// the audio hardware.
    private static let lock = NSLock()
    /// Serializes the blocking `AVAudioSession` calls between `sessionQueue` and
    /// `AudioInputWorker`'s queue. Never taken on the main thread.
    private static let hardwareLock = NSLock()
    private static var isActive = false
    /// Counts activation requests, so a deactivation scheduled earlier can tell that someone
    /// has needed the session since and must not switch it off under them.
    private static var activationRequests = 0

    // MARK: - Activation

    /// Configures and activates the shared session on `sessionQueue`, for main-actor callers.
    ///
    /// `setCategory` and `setActive(true)` block until the hardware is reconfigured, so they never
    /// run on the main thread. The request is counted now, before the work is queued, so a
    /// deactivation requested earlier cannot switch the session off after it.
    static func activate() async throws {
        countActivationRequest()

        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            sessionQueue.async {
                do {
                    try configureAndActivate()
                    continuation.resume()
                } catch {
                    continuation.resume(throwing: error)
                }
            }
        }
    }

    /// Configures and activates the shared session on the calling thread, for callers that
    /// already run on their own audio queue (`AudioInputWorker`). Never call it on the main thread.
    static func activateBlocking() throws {
        assert(!Thread.isMainThread, "Activate the audio session with the async activate() on the main thread")

        countActivationRequest()
        try configureAndActivate()
    }

    private static func countActivationRequest() {
        lock.lock()
        defer { lock.unlock() }

        activationRequests += 1
    }

    /// Touches the session only when something actually differs.
    ///
    /// Changing the category or reactivating while audio plays reconfigures the route and sample
    /// rate, which clicks and glitches music and narration. Every caller therefore asks for the
    /// same configuration, and repeated calls are no-ops apart from the speaker check.
    private static func configureAndActivate() throws {
        hardwareLock.lock()
        defer { hardwareLock.unlock() }

        let session = AVAudioSession.sharedInstance()
        let changed = try configureCategory(of: session)

        guard changed || !isSessionActive else {
            enforceRoute(session)
            return
        }

        try session.setActive(true)
        setActiveState(true)
        enforceRoute(session)

        #if DEBUG
        LogManager.shared.info("Audio session configured category=\(session.category.rawValue)", category: .audio)
        #endif
    }

    /// Whether the shared session is active now, whoever activated or deactivated it.
    ///
    /// Main-actor players check this before playing: `AVAudioPlayer` activates an inactive
    /// session synchronously on the main thread, which stalls the UI.
    static var isSessionActive: Bool {
        lock.lock()
        defer { lock.unlock() }
        return isActive
    }

    /// The current activation count, captured when a deactivation is requested.
    static var activationToken: Int {
        lock.lock()
        defer { lock.unlock() }
        return activationRequests
    }

    /// Deactivates the shared session only if nothing activated it after `token` was taken.
    ///
    /// Deactivation that runs later on another queue (the listening worker) must not silence a
    /// narrator that started in between: the readiness check before a session stops listening
    /// just as the session's own audio starts, and a late deactivation left the whole session
    /// mute.
    ///
    /// The comparison and `setActive(false)` run under `hardwareLock`: an activation counted in
    /// between waits for the lock and then finds the session inactive, so it reactivates it.
    static func deactivate(ifUnchangedSince token: Int) {
        hardwareLock.lock()
        defer { hardwareLock.unlock() }

        guard activationToken == token else {
            #if DEBUG
            LogManager.shared.info("Audio session deactivation skipped: reactivated since it was requested", category: .audio)
            #endif
            return
        }

        #if DEBUG
        // Temporary: diagnosing stop/go recognition on device.
        LogManager.shared.info("Audio session deactivated (token \(token))", category: .audio)
        #endif

        deactivateSession()
    }

    /// Deactivates the shared session off the main thread, for an owner that is stopping all audio.
    ///
    /// `setActive(false)` blocks until the system has stopped audio I/O, which stalled the UI when
    /// a session ended. The token is taken now, so a session that starts before the deactivation
    /// runs keeps its audio.
    static func deactivateInBackground() {
        let token = activationToken

        sessionQueue.async {
            deactivate(ifUnchangedSince: token)
        }
    }

    /// Serial queue for the blocking session calls of main-actor callers, so activation and
    /// deactivation run in the order they were requested and never on the main thread.
    private static let sessionQueue = DispatchQueue(label: "Tuntun.audioSession", qos: .userInitiated)

    // MARK: - Route

    /// Call on every route change: when headphones or a Bluetooth device disconnect, a
    /// recording category can fall back to the quiet receiver instead of the loud speaker.
    ///
    /// Route changes are posted on the main queue while the session is being reconfigured, so the
    /// check and the speaker override run on `sessionQueue`.
    static func handleRouteChange() {
        sessionQueue.async {
            hardwareLock.lock()
            defer { hardwareLock.unlock() }

            guard isSessionActive else {
                return
            }

            enforceRoute(AVAudioSession.sharedInstance())
        }
    }

    // MARK: - Private

    /// Applies the app-wide category, returning true when it had to change.
    private static func configureCategory(of session: AVAudioSession) throws -> Bool {
        guard AVAudioApplication.shared.recordPermission == .granted else {
            let matches = session.category == .playback
                && session.mode == .spokenAudio

            if matches {
                return false
            }

            try session.setCategory(.playback, mode: .spokenAudio)
            return true
        }

        let options: AVAudioSession.CategoryOptions = [
            .defaultToSpeaker,
            .allowBluetoothA2DP,
        ]

        // A session left with `.allowBluetoothHFP` (an earlier build) must drop it.
        let matches = session.category == .playAndRecord
            && session.mode == playAndRecordMode
            && session.categoryOptions.isSuperset(of: options)
            && !session.categoryOptions.contains(.allowBluetoothHFP)

        if matches {
            return false
        }

        try session.setCategory(.playAndRecord, mode: playAndRecordMode, options: options)
        return true
    }

    /// The speaker and microphone checks run after every activation and route change.
    private static func enforceRoute(_ session: AVAudioSession) {
        enforceSpeakerIfNeeded(session)
        preferBuiltInMicrophone(session)
    }

    /// Keeps listening on the iPad's microphone when headphones with a microphone are connected,
    /// so on-device recognition hears the same input with or without them. Touches the session
    /// only when the preference differs, so repeated calls do not reconfigure the route.
    private static func preferBuiltInMicrophone(_ session: AVAudioSession) {
        guard session.category == .playAndRecord else {
            return
        }

        let builtIn = session.availableInputs?.first { input in
            input.portType == .builtInMic
        }

        guard let builtIn, session.preferredInput?.uid != builtIn.uid else {
            return
        }

        do {
            try session.setPreferredInput(builtIn)

            #if DEBUG
            LogManager.shared.info("Audio input set to the built-in microphone", category: .audio)
            #endif
        } catch {
            LogManager.shared.error("Audio built-in microphone preference failed", error: error, category: .audio)
        }
    }

    /// Moves output from the receiver to the built-in speaker. Headphones and Bluetooth
    /// outputs are left alone; `.defaultToSpeaker` alone does not cover every route change.
    private static func enforceSpeakerIfNeeded(_ session: AVAudioSession) {
        let onReceiver = session.currentRoute.outputs.contains { output in
            output.portType == .builtInReceiver
        }

        guard onReceiver, session.category == .playAndRecord else {
            return
        }

        do {
            try session.overrideOutputAudioPort(.speaker)

            #if DEBUG
            LogManager.shared.info("Audio output moved from receiver to speaker", category: .audio)
            #endif
        } catch {
            LogManager.shared.error("Audio speaker override failed", error: error, category: .audio)
        }
    }

    private static func setActiveState(_ value: Bool) {
        lock.lock()
        defer { lock.unlock() }

        isActive = value
    }

    /// Callers hold `hardwareLock`.
    private static func deactivateSession() {
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        setActiveState(false)
    }

    private static var playAndRecordMode: AVAudioSession.Mode {
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains(voiceChatComparisonArgument) {
            return .voiceChat
        }
        #endif

        return .default
    }
}
