import UIKit

@MainActor
struct ScreenAwakeController: ScreenAwakeControlling {
    func setKeepAwake(_ enabled: Bool) {
        guard UIApplication.shared.isIdleTimerDisabled != enabled else { return }
        UIApplication.shared.isIdleTimerDisabled = enabled
    }
}
