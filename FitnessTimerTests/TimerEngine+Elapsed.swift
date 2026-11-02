@testable import FitnessTimer

extension TimerEngine {
    /// Tests name cue boundaries by elapsed time; the app compares stored snapshots.
    func cue(from previous: Duration?, to elapsed: Duration) -> TimerCue? {
        cue(from: previous.map { snapshot(at: $0) }, to: snapshot(at: elapsed))
    }
}
