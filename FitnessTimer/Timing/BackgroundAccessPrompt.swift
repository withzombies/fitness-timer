import Observation

/// Asks once, at launch, for the access that keeps a workout running while the phone is locked, so the system
/// prompt never interrupts the first workout. Declining does not block the timer: cues still play, and the Lock
/// Screen card keeps only what its system clocks can show.
@MainActor
@Observable
final class BackgroundAccessPrompt {
    var isPresented: Bool
    @ObservationIgnored private let access: any BackgroundAccess

    init(access: any BackgroundAccess) {
        self.access = access
        isPresented = access.isUndecided
    }

    func `continue`() async {
        await access.request()
        isPresented = false
    }
}

/// The system permission behind the background run (Health access for a workout session on iPhone).
@MainActor
protocol BackgroundAccess {
    var isUndecided: Bool { get }
    func request() async
}

/// UI tests and previews never ask.
struct NoBackgroundAccess: BackgroundAccess {
    var isUndecided: Bool {
        false
    }

    func request() async {}
}
