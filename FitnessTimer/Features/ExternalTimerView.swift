import SwiftUI

/// The timer on a TV or projector, through AirPlay or a cable. It reads the same session as the phone, which stays
/// the remote control, so it has no controls. Text scales with the screen height, and a 5% margin keeps it clear
/// of TV overscan.
struct ExternalTimerView: View {
    let session: TimerSession

    private var tint: PhaseTint {
        PhaseTint(mode: session.configuration.mode, status: session.status, phase: session.snapshot.phase)
    }

    private var subtitle: RoundSubtitle? {
        RoundSubtitle(configuration: session.configuration, snapshot: session.snapshot, status: session.status)
    }

    var body: some View {
        GeometryReader { geometry in
            let size = CGSize(width: geometry.size.width * 0.9, height: geometry.size.height * 0.9)
            content(size: size)
                .frame(width: size.width, height: size.height)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background(TimerTheme.background(tint).ignoresSafeArea())
        .foregroundStyle(TimerTheme.ink(tint))
        .multilineTextAlignment(.center)
        .preferredColorScheme(.dark)
        .allowsHitTesting(false)
    }

    @ViewBuilder
    private func content(size: CGSize) -> some View {
        let scale = size.height / 1000
        switch WorkoutStage(status: session.status, snapshot: session.snapshot) {
        case .ready: ready(scale: scale)
        case let .preparing(count): preparing(count: count, scale: scale)
        case .active: active(size: size, scale: scale)
        case .completed: completed(scale: scale)
        }
    }

    private func ready(scale: CGFloat) -> some View {
        VStack(spacing: 24 * scale) {
            Text(verbatim: "FIT TMR")
                .font(TimerTheme.digits(220 * scale, bold: true))
                .foregroundStyle(TimerTheme.orange)
            Text("Ready")
                .font(TimerTheme.body(56 * scale, strong: true))
                .textCase(.uppercase)
                .tracking(8 * scale)
                .foregroundStyle(TimerTheme.secondary)
        }
    }

    private func preparing(count: Int, scale: CGFloat) -> some View {
        VStack(spacing: 16 * scale) {
            caption(scale: scale)
            Spacer(minLength: 0)
            Text(session.status == .paused ? "Paused" : TimerPhase.preparing.title)
                .font(TimerTheme.body(56 * scale, strong: true))
                .textCase(.uppercase)
                .tracking(8 * scale)
            Text(ClockText.count(count))
                .font(TimerTheme.digits(600 * scale, bold: true))
                .foregroundStyle(TimerTheme.orange)
                .lineLimit(1)
                .minimumScaleFactor(0.3)
            Spacer(minLength: 0)
        }
    }

    private func active(size: CGSize, scale: CGFloat) -> some View {
        let amrap = session.configuration.mode == .amrap
        return VStack(spacing: 12 * scale) {
            caption(scale: scale)
            if let line = subtitle {
                Text(line.text)
                    .font(TimerTheme.body(80 * scale, strong: true))
            }
            TimerDisplay(snapshot: session.snapshot, configuration: session.configuration,
                         status: session.status, width: size.width,
                         height: size.height - (amrap ? 410 : 260) * scale, maxClock: .infinity,
                         textScale: 2.5 * scale, promptScale: 4 * scale)
            if amrap {
                Text("\(session.countedRounds) rounds", comment: "A number of workout rounds")
                    .font(TimerTheme.digits(120 * scale, bold: true))
                    .foregroundStyle(TimerTheme.orange)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
            }
        }
    }

    private func completed(scale: CGFloat) -> some View {
        VStack(spacing: 32 * scale) {
            caption(scale: scale)
            Spacer(minLength: 0)
            Text(LocalizedStringResource("finish.title", defaultValue: "Done",
                                         comment: "Big word shown when the whole workout has finished"))
                .textCase(.uppercase)
                .font(TimerTheme.digits(360 * scale, bold: true))
                .foregroundStyle(TimerTheme.orange)
                .lineLimit(1)
                .minimumScaleFactor(0.4)
            CompletionSummary(session: session)
                .font(TimerTheme.body(72 * scale, strong: true))
            Spacer(minLength: 0)
        }
    }

    private func caption(scale: CGFloat) -> some View {
        let configuration = session.configuration
        return Text(verbatim: "\(String(localized: configuration.mode.title)) · \(configuration.summary())"
            .uppercased())
            .font(TimerTheme.body(48 * scale, strong: true))
            .tracking(4 * scale)
            .opacity(0.7)
    }
}
