import CoreGraphics

/// Widths for a row of segments, such as the mode picker, that share one width. Each segment first gets its ideal
/// width and the spare space is shared equally, so a longer label never gets less room than a shorter one. When the
/// ideal widths do not fit, every segment shrinks by the same factor.
nonisolated enum SegmentWidths {
    static func fitting(_ ideals: [CGFloat], in available: CGFloat) -> [CGFloat] {
        guard !ideals.isEmpty else { return [] }
        let space = max(available, 0)
        let total = ideals.reduce(0, +)
        guard total > 0 else { return ideals.map { _ in space / CGFloat(ideals.count) } }
        if space >= total {
            let extra = (space - total) / CGFloat(ideals.count)
            return ideals.map { $0 + extra }
        }
        return ideals.map { $0 * space / total }
    }
}
