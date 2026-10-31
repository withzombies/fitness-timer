import SwiftUI

struct WorkoutView: View {
    let mode: WorkoutMode
    @Bindable var session: TimerSession
    let library: WorkoutLibrary
    let selectMode: (WorkoutMode) -> Void
    @State private var draft: WorkoutDraft
    @State private var hasDivision = false
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    init(mode: WorkoutMode, session: TimerSession, library: WorkoutLibrary, select: @escaping (WorkoutMode) -> Void) {
        self.mode = mode
        self.session = session
        self.library = library
        selectMode = select
        _draft = State(initialValue: WorkoutDraft(configuration: library.configuration(for: mode)))
    }

    private var background: Color {
        guard mode == .intervals, session.isLocked, session.snapshot.phase != .preparing else {
            return TimerTheme.background
        }
        return session.snapshot.phase == .rest ? TimerTheme.blue : TimerTheme.orange
    }

    var body: some View {
        Group {
            if #available(iOS 27.1, *), hasDivision {
                ArrangementView {
                    standardContent
                } secondary: {
                    FoldedSessionSummary(mode: mode, session: session, draft: draft)
                }
                .arrangementViewStyle(.split)
            } else {
                standardContent
            }
        }
        .onGeometryChange(for: Bool.self) { geometry in
            if #available(iOS 27.1, *) {
                return geometry.reservedRegions(kind: .division).contains { $0.isActive }
            }
            return false
        } action: { hasDivision = $0 }
        .onChange(of: draft) { _, draft in
            if let configuration = try? draft.configuration() {
                library.remember(configuration)
            }
        }
        .background(background.ignoresSafeArea())
        .font(TimerTheme.body())
        .foregroundStyle(TimerTheme.chalk)
        .tint(TimerTheme.orange)
    }

    private var standardContent: some View {
        GeometryReader { geometry in
            let inset: CGFloat = geometry.size.height < 600 ? 8 : 16
            ScrollView {
                content(size: CGSize(width: max(0, geometry.size.width - 40),
                                     height: max(0, geometry.size.height - inset * 2)))
                    .padding(.horizontal, 20)
                    .padding(.vertical, inset)
            }
            .scrollDismissesKeyboard(.interactively)
            .scrollBounceBehavior(.basedOnSize)
            .background(background.ignoresSafeArea())
        }
    }

    @ViewBuilder
    private func content(size: CGSize) -> some View {
        switch session.status {
        case .ready:
            WorkoutSetupView(draft: $draft, session: session, library: library, selectMode: selectMode,
                             availableSize: size)
                .frame(minHeight: size.height)
        case .completed:
            completion(size: size).frame(minHeight: size.height)
        case .running, .paused:
            if session.snapshot.phase == .preparing {
                preparation(size: size).frame(minHeight: size.height)
            } else {
                RunningWorkoutView(session: session, availableSize: size,
                                   isWide: size.width >= 540 && size.width > size.height
                                       && !dynamicTypeSize.isAccessibilitySize)
            }
        }
    }

    private func preparation(size: CGSize) -> some View {
        let compact = size.height < 650
        return VStack(spacing: compact ? 8 : 24) {
            caption(sessionCaption)
            Spacer(minLength: compact ? 0 : 16)
            Text(session.status == .paused ? "Paused" : "Get ready")
                .font(TimerTheme.body(22, strong: true))
                .textCase(.uppercase)
                .tracking(4)
                .accessibilityIdentifier("timer.phase")
                .accessibilityValue(session.status == .paused ? "Paused" : "Get ready")
            Text(String(session.snapshot.remainingSeconds ?? 0))
                .font(TimerTheme.digits(min(300, max(44, (size.height - 180) * 0.7)), bold: true))
                .foregroundStyle(TimerTheme.orange)
                .lineLimit(1)
                .minimumScaleFactor(0.4)
                .accessibilityLabel("Time remaining")
                .accessibilityValue(ClockText.compact(seconds: session.snapshot.remainingSeconds ?? 0))
                .accessibilityIdentifier("timer.remaining")
            HStack(spacing: 10) {
                ForEach(0 ..< 3) { index in
                    Circle()
                        .fill(3 - (session.snapshot.remainingSeconds ?? 0) == index
                            ? TimerTheme.orange : TimerTheme.outline)
                        .frame(width: 14, height: 14)
                }
            }
            .accessibilityHidden(true)
            Spacer(minLength: compact ? 0 : 16)
            HStack(spacing: 12) {
                Button("Cancel", action: session.reset)
                    .accessibilityIdentifier("timer.reset")
                if session.status == .paused {
                    Button("Resume", action: session.resume).accessibilityIdentifier("timer.resume")
                } else {
                    Button("Pause", action: session.pause).accessibilityIdentifier("timer.pause")
                }
            }
            .buttonStyle(WorkoutButtonStyle(ink: TimerTheme.chalk, outlined: true, compact: compact))
        }
    }

    private func completion(size: CGSize) -> some View {
        let compact = size.height < 650
        return VStack(spacing: compact ? 10 : 20) {
            Spacer(minLength: compact ? 0 : 20)
            caption(sessionCaption)
            Text("Done")
                .textCase(.uppercase)
                .font(TimerTheme.digits(compact ? 64 : 96, bold: true))
                .foregroundStyle(TimerTheme.orange)
                .accessibilityIdentifier("timer.phase")
                .accessibilityValue("Complete")
            Text(mode == .amrap ? "\(session.countedRounds) rounds in \(totalTime)" : "\(totalTime) complete")
                .font(TimerTheme.body(20, strong: true))
            if let error = session.audioError {
                Text(error).accessibilityIdentifier("sound.error")
            }
            Spacer(minLength: compact ? 0 : 20)
            Button("GO AGAIN") { session.start(session.configuration) }
                .buttonStyle(WorkoutButtonStyle(fill: TimerTheme.orange, compact: compact))
                .accessibilityIdentifier("timer.start")
            Button("Edit workout", action: session.reset)
                .buttonStyle(WorkoutButtonStyle(ink: TimerTheme.chalk, outlined: true, compact: compact))
                .accessibilityIdentifier("timer.reset")
        }
        .multilineTextAlignment(.center)
    }

    private var sessionCaption: String {
        let configuration = session.configuration
        return "\(configuration.mode.title) · \(configuration.summary)"
    }

    private var totalTime: String {
        ClockText.compact(seconds: session.configuration.totalSeconds ?? 0)
    }

    private func caption(_ text: String) -> some View {
        Text(text.uppercased())
            .font(TimerTheme.body(14, strong: true))
            .tracking(2)
            .foregroundStyle(TimerTheme.secondary)
    }
}
