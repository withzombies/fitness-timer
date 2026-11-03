#if os(iOS)
@testable import FitnessTimer
import Testing
import UIKit

/// The Health launch sheet shows on iPhone and iPad, so its icon shows the device the user holds.
@MainActor
struct BackgroundAccessSheetTests {
    @Test func theIconShowsALockedIPadOnIPad() {
        #expect(BackgroundAccessSheet.lockSymbol(for: .pad) == "lock.ipad")
    }

    @Test(arguments: [UIUserInterfaceIdiom.phone, .unspecified])
    func theIconShowsALockedIPhoneElsewhere(idiom: UIUserInterfaceIdiom) {
        #expect(BackgroundAccessSheet.lockSymbol(for: idiom) == "lock.iphone")
    }

    @Test(arguments: [UIUserInterfaceIdiom.phone, .pad])
    func everyIconIsASystemSymbol(idiom: UIUserInterfaceIdiom) {
        #expect(UIImage(systemName: BackgroundAccessSheet.lockSymbol(for: idiom)) != nil)
    }
}
#endif
