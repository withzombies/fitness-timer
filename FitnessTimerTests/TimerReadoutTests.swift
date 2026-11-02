@testable import FitnessTimer
import Testing

struct TimerReadoutTests {
    @Test func restWorkCountsUpAndRecoveryAnnouncesWork() {
        let config = WorkoutConfiguration.defaults(for: .rest)
        let work = TimerEngine(configuration: config).snapshot(at: .seconds(5))
        let workReadout = TimerReadout(snapshot: work, configuration: config, status: .running, locale: english)
        #expect(workReadout.time == "0:02")
        #expect(workReadout.countdownPrompt == nil)
        let recovery = TimerEngine(configuration: config, restStartedAt: .seconds(5))
            .snapshot(at: .seconds(92))
        let readout = TimerReadout(snapshot: recovery, configuration: config, status: .running, locale: english)
        #expect(readout.time == "3")
        #expect(readout.countdownPrompt?.resolved(english) == "Work starts in")
    }

    @Test(arguments: [3, 2, 1])
    func emomShowsAndBeepsEachSecondBeforeNextRound(seconds: Int) throws {
        let configuration = try WorkoutConfiguration(mode: .emom, workSeconds: 60, rounds: 2)
        let engine = TimerEngine(configuration: configuration)
        let elapsed = Duration.seconds(63 - seconds)
        let readout = TimerReadout(snapshot: engine.snapshot(at: elapsed),
                                   configuration: configuration, status: .running)
        #expect(readout.time == String(seconds))
        #expect(readout.countdownPrompt?.resolved(english) == "Next round in")
        #expect(engine.cue(from: elapsed - .seconds(1), to: elapsed) == .countdown(seconds))
        #expect(engine.snapshot(at: .seconds(63)).round == 2)
        #expect(engine.cue(from: .seconds(62), to: .seconds(63)) == .transition)
    }

    @Test(arguments: [8, 13])
    func workAndRestBothHaveAudibleLeadIns(boundary: Int) throws {
        let configuration = try WorkoutConfiguration(mode: .intervals, workSeconds: 5, restSeconds: 5, rounds: 2)
        let engine = TimerEngine(configuration: configuration)
        for seconds in [3, 2, 1] {
            let elapsed = Duration.seconds(boundary - seconds)
            let readout = TimerReadout(snapshot: engine.snapshot(at: elapsed),
                                       configuration: configuration, status: .running)
            #expect(readout.time == String(seconds))
            #expect(readout.countdownPrompt?.resolved(english) == (boundary == 8 ? "Rest starts in" : "Work starts in"))
            #expect(engine.cue(from: elapsed - .seconds(1), to: elapsed) == .countdown(seconds))
        }
        #expect(engine.cue(from: .seconds(boundary - 1), to: .seconds(boundary)) == .transition)
    }

    @Test func pausedWarningDoesNotAnnounceANewInterval() {
        let configuration = WorkoutConfiguration.defaults(for: .emom)
        let snapshot = TimerEngine(configuration: configuration).snapshot(at: .seconds(60))
        let readout = TimerReadout(snapshot: snapshot, configuration: configuration, status: .paused, locale: english)
        #expect(readout.time == "0:03")
        #expect(readout.countdownPrompt == nil)
    }

    @Test func lastIntervalAnnouncesCompletionInsteadOfAnotherRound() throws {
        let configuration = try WorkoutConfiguration(mode: .intervals, workSeconds: 5, restSeconds: 5, rounds: 2)
        let snapshot = TimerEngine(configuration: configuration).snapshot(at: .seconds(15))
        let readout = TimerReadout(snapshot: snapshot, configuration: configuration, status: .running)
        #expect(readout.time == "3")
        #expect(readout.countdownPrompt?.resolved(english) == "Finishing in")
    }

    @Test func leadInShowsTheBareSecondWithoutProgress() {
        let configuration = WorkoutConfiguration.defaults(for: .emom)
        let snapshot = TimerEngine(configuration: configuration).snapshot(at: .seconds(1))
        let readout = TimerReadout(snapshot: snapshot, configuration: configuration, status: .running, locale: english)
        #expect(readout.time == "2")
        #expect(readout.spokenTime == "2 seconds")
        #expect(readout.countdownPrompt == nil)
        #expect(!readout.showsProgress)
    }

    @Test func openWorkCountsUpWithoutProgress() {
        let configuration = WorkoutConfiguration.defaults(for: .rest)
        let snapshot = TimerEngine(configuration: configuration).snapshot(at: .seconds(5))
        let readout = TimerReadout(snapshot: snapshot, configuration: configuration, status: .running, locale: english)
        #expect(readout.timeLabel.resolved(english) == "Work elapsed")
        #expect(!readout.showsProgress)
    }

    @Test func timedWorkShowsTimeRemainingAndProgress() {
        let configuration = WorkoutConfiguration.defaults(for: .emom)
        let snapshot = TimerEngine(configuration: configuration).snapshot(at: .seconds(10))
        let readout = TimerReadout(snapshot: snapshot, configuration: configuration, status: .running, locale: english)
        #expect(readout.timeLabel.resolved(english) == "Time remaining")
        #expect(readout.showsProgress)
    }
}
