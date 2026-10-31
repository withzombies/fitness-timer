@testable import FitnessTimer
import Testing

struct TimerIsolationTests {
    @Test func pureCalculationsRemainCallableFromAnotherActor() async throws {
        let worker = TimerCalculationWorker()
        let result = try await worker.calculate()
        #expect(result.snapshot.phase == .rest)
        #expect(result.snapshot.remainingSeconds == 5)
        #expect(result.readout.time == "0:05")
        #expect(result.summary == "0:05 / 0:05")
        #expect(result.formatted == "0:05")
        #expect(result.cue == .transition)
    }
}

private struct TimerCalculation: Sendable {
    let snapshot: TimerSnapshot
    let readout: TimerReadout
    let summary: String
    let formatted: String
    let cue: TimerCue?
}

private actor TimerCalculationWorker {
    func calculate() throws -> TimerCalculation {
        var draft = WorkoutDraft(mode: .intervals)
        draft.setText("5", for: .work)
        draft.setText("5", for: .rest)
        draft.setText("2", for: .rounds)
        let configuration = try draft.configuration()
        let engine = TimerEngine(configuration: configuration)
        let snapshot = engine.snapshot(at: .seconds(8))
        let readout = TimerReadout(snapshot: snapshot, configuration: configuration, status: .running)
        return TimerCalculation(snapshot: snapshot, readout: readout, summary: configuration.summary(locale: english),
                                formatted: ClockText.compact(seconds: 5, locale: english),
                                cue: engine.cue(from: .seconds(7), to: .seconds(8)))
    }
}
