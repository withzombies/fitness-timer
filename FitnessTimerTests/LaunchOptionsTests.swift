@testable import FitnessTimer
import Foundation
import Testing

/// UI tests and screenshot runs set the app up through launch arguments. The app reads them once, here.
@MainActor
struct LaunchOptionsTests {
    @Test func aNormalLaunchSetsNothing() {
        let options = LaunchOptions(arguments: ["app"])
        #expect(options == LaunchOptions())
        #expect(makeTimerClock(options) is ContinuousTimerClock)
        #expect(makeWorkoutStore(options) is UserDefaultsWorkoutStore)
    }

    @Test func readsEachFlag() {
        let options = LaunchOptions(arguments: ["app", "-inMemoryWorkoutStore", "-assumeHapticHardware",
                                                "-skipBackgroundAccessPrompt", "-muteCueAudio"])
        #expect(options.usesInMemoryStore)
        #expect(options.assumesHapticHardware)
        #expect(options.skipsBackgroundAccessPrompt)
        #expect(options.mutesCueAudio)
        #expect(makeWorkoutStore(options) is InMemoryWorkoutStore)
    }

    @Test func readsTheClockScale() {
        let options = LaunchOptions(arguments: ["app", "-uiTestClockScale", "10"])
        #expect(options.clockScale == 10)
        #expect((makeTimerClock(options) as? ScaledTimerClock)?.scale == 10)
    }

    @Test func ignoresAClockScaleThatIsMissingOrOutOfRange() {
        for value in [[], ["fast"], ["1"], ["51"]] {
            #expect(LaunchOptions(arguments: ["app", "-uiTestClockScale"] + value).clockScale == nil)
        }
    }

    @Test func readsTheFrozenElapsedTime() {
        let options = LaunchOptions(arguments: ["app", "-storeScreenshotElapsedSeconds", "201"])
        #expect(options.frozenElapsed == .seconds(201))
        #expect(makeTimerClock(options) is FrozenTimerClock)
    }

    @Test func ignoresAFrozenElapsedTimeThatIsMissingOrNegative() {
        for value in [[], ["soon"], ["-4"]] {
            #expect(LaunchOptions(arguments: ["app", "-storeScreenshotElapsedSeconds"] + value).frozenElapsed == nil)
        }
    }

    /// A store screenshot holds one designed moment, so the frozen clock wins over the fast one.
    @Test func theFrozenClockWinsOverTheFastClock() {
        let options = LaunchOptions(arguments: ["app", "-uiTestClockScale", "10",
                                                "-storeScreenshotElapsedSeconds", "201"])
        #expect(makeTimerClock(options) is FrozenTimerClock)
    }
}
