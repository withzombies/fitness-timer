@testable import FitnessTimer
import Testing

/// At launch the app asks once for the access that keeps a workout running while the phone is locked.
@MainActor
struct BackgroundAccessPromptTests {
    @Test func undecidedAccessShowsThePromptAndContinueAsksTheSystem() async {
        let access = RecordingBackgroundAccess(isUndecided: true)
        let prompt = BackgroundAccessPrompt(access: access)
        #expect(prompt.isPresented)
        await prompt.continue()
        #expect(access.requestCount == 1)
        #expect(!prompt.isPresented)
    }

    @Test func decidedAccessNeverShowsThePrompt() {
        let prompt = BackgroundAccessPrompt(access: RecordingBackgroundAccess(isUndecided: false))
        #expect(!prompt.isPresented)
    }
}

@MainActor
final class RecordingBackgroundAccess: BackgroundAccess {
    let isUndecided: Bool
    private(set) var requestCount = 0

    init(isUndecided: Bool) {
        self.isUndecided = isUndecided
    }

    func request() async {
        requestCount += 1
    }
}
