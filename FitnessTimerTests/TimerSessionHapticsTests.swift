@testable import FitnessTimer
import Testing

/// Sound and haptics are independent channels for the same timer cues.
@MainActor
struct TimerSessionHapticsTests {
    @Test func hapticsSettingIsStoredAndRestored() {
        let store = InMemoryWorkoutStore()
        let fixture = SessionFixture(store: store)
        #expect(fixture.session.isHapticsEnabled)
        fixture.session.isHapticsEnabled = false
        #expect(!store.isHapticsEnabled)
        let relaunched = SessionFixture(store: store)
        #expect(!relaunched.session.isHapticsEnabled)
    }

    @Test func mutingSoundKeepsHaptics() {
        let fixture = SessionFixture()
        fixture.session.isSoundEnabled = false
        fixture.session.start(.defaults(for: .emom))
        fixture.clock.now = .seconds(3)
        fixture.session.refresh()
        #expect(fixture.audio.played.isEmpty)
        #expect(fixture.haptics.played == [.lightImpact, .heavyImpact])
        fixture.session.reset()
    }

    @Test func disablingHapticsKeepsSound() {
        let fixture = SessionFixture()
        fixture.session.isHapticsEnabled = false
        fixture.session.start(.defaults(for: .emom))
        fixture.clock.now = .seconds(3)
        fixture.session.refresh()
        #expect(fixture.audio.played == [.countdown(3), .transition])
        #expect(fixture.haptics.played.isEmpty)
        #expect(fixture.audio.stopCount > 0)
        fixture.session.reset()
    }

    @Test func hapticsFollowEveryForegroundCueAndSkipBackgroundTime() {
        let fixture = SessionFixture()
        fixture.session.start(.defaults(for: .amrap))
        for second in 1 ... 3 {
            fixture.clock.now = .seconds(second)
            fixture.session.refresh()
        }
        fixture.session.pause()
        fixture.clock.now = .seconds(500)
        fixture.session.refresh()
        fixture.session.resume()
        fixture.session.setForeground(false)
        fixture.clock.now = .seconds(1200)
        fixture.session.refresh()
        #expect(fixture.haptics.played == [.lightImpact, .lightImpact, .lightImpact, .heavyImpact])
        fixture.session.setForeground(true)
        #expect(fixture.session.status == .completed)
        #expect(fixture.haptics.played.count == 4)
    }

    @Test func completionPlaysTheSuccessHaptic() {
        let fixture = SessionFixture()
        fixture.session.start(.defaults(for: .amrap))
        fixture.clock.now = .seconds(603)
        fixture.session.refresh()
        #expect(fixture.haptics.played.last == .success)
    }

    @Test func hapticsArePreparedOneSecondBeforeEachCountdown() {
        let fixture = SessionFixture()
        fixture.session.start(.defaults(for: .emom))
        fixture.clock.now = .seconds(3)
        fixture.session.refresh()
        #expect(fixture.haptics.events == [.play(.lightImpact), .play(.heavyImpact)])
        fixture.clock.now = .seconds(58)
        fixture.session.refresh()
        #expect(fixture.haptics.events.count == 2)
        fixture.clock.now = .seconds(59)
        fixture.session.refresh()
        fixture.clock.now = .milliseconds(59500)
        fixture.session.refresh()
        fixture.clock.now = .seconds(60)
        fixture.session.refresh()
        #expect(fixture.haptics.events.suffix(3) == [.play(.heavyImpact), .prepare, .play(.lightImpact)])
        fixture.session.reset()
    }

    @Test func disabledHapticsAreNotPrepared() {
        let fixture = SessionFixture()
        fixture.session.isHapticsEnabled = false
        fixture.session.start(.defaults(for: .emom))
        fixture.clock.now = .seconds(59)
        fixture.session.refresh()
        #expect(fixture.haptics.events.isEmpty)
        fixture.session.reset()
    }

    @Test func reportsWhetherTheHardwareCanPlayHaptics() {
        let fixture = SessionFixture()
        #expect(fixture.session.supportsHaptics)
        fixture.haptics.isAvailable = false
        #expect(!fixture.session.supportsHaptics)
    }
}
