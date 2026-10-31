import Foundation

nonisolated enum SoundAsset: String, CaseIterable, Sendable {
    case beep
    case transition
    case completion

    var url: URL {
        get throws {
            #if SWIFT_PACKAGE
            let bundle = Bundle.module
            #else
            let bundle = Bundle.main
            #endif
            guard let url = bundle.url(forResource: rawValue, withExtension: "wav") else {
                throw CocoaError(.fileNoSuchFile)
            }
            return url
        }
    }

    init(cue: TimerCue) {
        switch cue {
        case .countdown: self = .beep
        case .transition: self = .transition
        case .completion: self = .completion
        }
    }
}
