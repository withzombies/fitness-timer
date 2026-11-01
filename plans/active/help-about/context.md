# Context

## Sources studied
1. Apple Support, "Mirror your iPhone or iPad to Apple TV or a Mac" (https://support.apple.com/en-us/102661): same
   Wi-Fi, open Control Center, tap Screen Mirroring, choose the TV, enter the AirPlay passcode if one shows; stop with
   Stop Mirroring. The localized pages (de-de, es-es, fr-fr, it-it, ja-jp, ko-kr, pt-br, ru-ru, zh-cn, zh-tw) gave the
   control names used in the catalog: Kontrollzentrum / Bildschirmsynchronisierung, Centro de Control / Duplicar
   Pantalla, centre de contrôle / Recopie de l’écran, Centro di Controllo / Duplica schermo, コントロールセンター /
   画面ミラーリング, 제어 센터 / 화면 미러링, Central de Controle / Espelhamento de Tela, Пункт управления / Повтор
   экрана, 控制中心 / 屏幕镜像 (AirPlay is 隔空播放), 控制中心 / 螢幕鏡像輸出.
2. Apple Developer Forums thread 650324 (Apple Frameworks Engineer): on watchOS, `Link` opens universal links and
   `tel:`; web pages do not open in a browser. `mailto:` is not listed, so the watch build has no feedback link.
3. RFC 6068 (mailto URI scheme): spaces SHOULD be `%20`; `? = & #` inside a value must be escaped.
   `FeedbackEmail` escapes them, and `+` too, because some clients read `+` as a space.
4. Developer reports (nutrient.io, "Choosing the best way to send emails in an iOS app"; Stack Overflow):
   `canOpenURL("mailto:")` can be true with no mail account. So no `canOpenURL` gate: the address is shown, with Copy.
5. PreferenceKit (github.com/0xWDG/PreferenceKit): a settings package whose Feedback row adds app and diagnostic
   details when `supportEmail` is set. Same idea here, without a dependency.

## Decisions
- The email subject stays English ("FIT TMR Feedback"); it goes to the owner, not the user.
- The TV text says "control it from here", not "your iPhone", so it is correct on iPad.
- The copy fallback is a context menu with "Copy Email Address", not `.textSelection`, so the action has a clear,
  localized name and VoiceOver lists it as an action.
- Catalog translations follow the existing tone: du (de), tú (es), tu (it), vous (fr), você (pt-BR), вы (ru), and the
  catalog's own mode words (Erholung, repos, recupero, 休憩, 间歇/間歇).

## Evidence
- `swift test --filter FeedbackEmailTests` failed to compile before `FeedbackEmail` existed, then passed (3 tests).
- `WatchHelpLinksTests` failed when the About text pushed the lazily created links below the screen. The test now
  scrolls until each link exists and is hittable, then passes on a watchOS 27.2 Series 12 46mm simulator.
- Local run on a new iPhone 13 mini (iOS 27.2) simulator: HelpLinksTests (3), SetupLayoutTests, SpanishLocalizationTests,
  LongTextLayoutTests, LanguageLayoutTests and PresetTests pass. The first Presets check failed because the setup
  button stays in the tree under the sheet; it now looks only in navigation bars, where the old button lived.
- `swift test` (124 tests), `swiftformat --lint`, `swiftlint lint --strict` and the 95 script tests pass.
