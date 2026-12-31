import CoreGraphics

struct SubmissionSwipe {
    static let threshold: CGFloat = 72
    let translation: CGSize

    var progress: CGFloat {
        let rise = -translation.height
        guard rise > abs(translation.width) * 1.5 else { return 0 }
        return min(rise / Self.threshold, 1)
    }

    var isReady: Bool { progress == 1 }
}
