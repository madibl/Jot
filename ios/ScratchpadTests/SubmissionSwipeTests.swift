import CoreGraphics
import Testing
@testable import JotCore

@Test(arguments: [
    CGSize.zero,
    CGSize(width: 0, height: 100),
    CGSize(width: 100, height: 0),
    CGSize(width: -90, height: -90),
    CGSize(width: 100, height: -90),
    CGSize(width: 0, height: -71),
])
func incompleteOrOffAxisSwipeDoesNotSubmit(_ translation: CGSize) {
    #expect(!SubmissionSwipe(translation: translation).isReady)
}

@Test func upwardSwipeTracksDistanceAndCapsProgress() {
    #expect(SubmissionSwipe(translation: CGSize(width: 0, height: -36)).progress == 0.5)
    #expect(SubmissionSwipe(translation: CGSize(width: 0, height: -72)).isReady)
    #expect(SubmissionSwipe(translation: CGSize(width: -20, height: -150)).progress == 1)
}

@Test func pullingBackBeforeReleaseCancelsSubmission() {
    let drag = [-80, -45].map { SubmissionSwipe(translation: CGSize(width: 0, height: $0)) }
    #expect(drag[0].isReady)
    #expect(!drag[1].isReady)
}
