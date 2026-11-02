import Foundation

/// What the Live Activity draws for a state. The card is on screen only while the app is not in front, so the
/// app cannot change its words at a boundary. The large clock is therefore the one the system keeps right by
/// itself (the workout's time remaining), and the phase name sits beside its own countdown, which reads 0:00
/// once that phase has ended. If the system redraws the card after its stale date, the card drops the phase.
nonisolated struct WorkoutActivityDisplay: Sendable {
    nonisolated enum Clock: Equatable, Sendable {
        case countdown(ClosedRange<Date>)
        case countUp(from: Date)
        /// Counts down to the date, then up from it: the time left in a phase, then the time in the next one.
        case downThenUp(Date)

        /// The whole seconds the clock shows at `date`: a countdown rounds up, as the app's clock does.
        func seconds(at date: Date) -> Int {
            switch self {
            case let .countdown(range):
                max(0, Int(range.upperBound.timeIntervalSince(date).rounded(.up)))
            case let .countUp(start):
                max(0, Int(date.timeIntervalSince(start).rounded(.down)))
            case let .downThenUp(moment):
                if date < moment {
                    Clock.countdown(date ... moment).seconds(at: date)
                } else {
                    Clock.countUp(from: moment).seconds(at: date)
                }
            }
        }
    }

    let mode: LocalizedStringResource
    /// The mode's SF Symbol, for the narrow Dynamic Island. It never goes out of date, unlike a phase colour.
    let symbol: String
    let headline: LocalizedStringResource
    var round: LocalizedStringResource?
    /// The large clock; nil when the workout is complete.
    var clock: Clock?
    /// The large clock shows the workout's time remaining, so it needs that label.
    var clockIsWorkoutTime = false
    /// The countdown beside the phase name, when it differs from the large clock.
    var phaseClock: Clock?
    /// Rest mode only: the work that follows, with a count-up that stays at 0:00 until it starts.
    var nextHeadline: LocalizedStringResource?
    var nextClock: Clock?
    /// Both clocks show their time at this moment instead of moving.
    var pausedAt: Date?
    var tint = PhaseTint.neutral
    /// The colour of the compact and minimal island clock. Intervals keep the colour of the phase the app last
    /// saw until the app runs again; that is the owner's choice until the app runs in the background.
    var compactTint = PhaseTint.neutral

    /// The compact and minimal island clock: the current phase when it has its own countdown, as athletes
    /// glance there for "how long in this interval". Like the colour, it stops at 0:00 at that phase's end.
    var compactClock: Clock? {
        phaseClock ?? clock
    }

    init(state: WorkoutActivityState, isStale: Bool) {
        let isStale = isStale && state.pausedAt == nil
        let workout = state.workoutEnd.map { Clock.countdown(state.workoutStart ... max(state.workoutStart, $0)) }
        if state.phase == .completed || isStale && state.endsWorkout {
            self.init(mode: state.mode, headline: TimerPhase.completed.title)
        } else if isStale, state.mode == .rest, let recoveryEnd = state.phaseEnd {
            // Rest mode work after a recovery has no end, so the card stays right until the athlete acts.
            self.init(mode: state.mode, headline: TimerPhase.work.title)
            clock = .countUp(from: recoveryEnd)
        } else if isStale {
            self.init(mode: state.mode, headline: Self.openApp)
            clock = workout
            clockIsWorkoutTime = workout != nil
        } else {
            self.init(mode: state.mode, headline: state.pausedAt == nil ? state.phase.title : Self.paused)
            if state.mode.hasRounds, state.phase != .preparing {
                round = LocalizedStringResource("Round \(state.round) of \(state.totalRounds)", bundle: .catalog,
                                                comment: "The current round and the number of rounds")
            }
            let phase = state.phaseEnd.map { Clock.countdown(state.phaseStart ... $0) }
                ?? .countUp(from: state.phaseStart)
            clock = workout ?? phase
            clockIsWorkoutTime = workout != nil
            phaseClock = workout == nil || state.endsWorkout ? nil : phase
            if state.mode == .rest, let end = state.phaseEnd {
                // Work always follows the lead-in or a recovery and has no end, so the card can show the
                // handover itself, with no app update at the boundary.
                // The large clock is the phase countdown here; a second one would round the other way.
                clock = .downThenUp(end)
                phaseClock = nil
                nextHeadline = TimerPhase.work.title
                nextClock = .countUp(from: end)
            }
            pausedAt = state.pausedAt
            tint = state.tint
            if state.mode != .rest, state.phase == .work || state.phase == .rest {
                compactTint = state.phase == .rest ? .rest : .work
            }
        }
    }

    private init(mode: WorkoutMode, headline: LocalizedStringResource) {
        self.mode = mode.title
        // The app's REST symbol is a pause circle, which on the island reads as a paused workout.
        symbol = mode == .rest ? "dumbbell.fill" : mode.symbol
        self.headline = headline
    }

    private static let paused = LocalizedStringResource("Paused", bundle: .catalog, comment: "The workout is paused")
    /// The app name is not translated.
    private static let openApp = LocalizedStringResource("Open FIT TMR to update", bundle: .catalog, comment:
        "Live Activity after a phase change in the background")
}
