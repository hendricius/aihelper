import XCTest
@testable import AIHelper

/// The Hyper Key goes silent while another app has Secure Input on, with everything else
/// about it healthy. These tests pin down when the app says so, and for how long after.
final class SecureInputMonitorTests: XCTestCase {

    private let start = Date(timeIntervalSince1970: 1_800_000_000)

    func testClearUntilSecureInputTurnsOn() {
        var tracker = SecureInputTracker()
        tracker.observe(enabled: false, app: nil, now: start)
        XCTAssertEqual(tracker.status(now: start), .clear)
    }

    func testBlockingNamesTheHolder() {
        var tracker = SecureInputTracker()
        tracker.observe(enabled: true, app: "Brave Browser", now: start)
        XCTAssertEqual(tracker.status(now: start), .blocking(app: "Brave Browser"))
    }

    /// macOS sometimes stops naming the holder mid-block; the name already known stays.
    func testHolderNameSurvivesAReadingWithoutOne() {
        var tracker = SecureInputTracker()
        tracker.observe(enabled: true, app: "Brave Browser", now: start)
        tracker.observe(enabled: true, app: nil, now: start.addingTimeInterval(1))
        XCTAssertEqual(tracker.status(now: start.addingTimeInterval(1)), .blocking(app: "Brave Browser"))
    }

    /// A new block must not inherit the name of the one before it.
    func testNewBlockDoesNotInheritTheOldHolder() {
        var tracker = SecureInputTracker()
        tracker.observe(enabled: true, app: "Brave Browser", now: start)
        tracker.observe(enabled: false, app: nil, now: start.addingTimeInterval(5))
        tracker.observe(enabled: true, app: nil, now: start.addingTimeInterval(10))
        XCTAssertEqual(tracker.status(now: start.addingTimeInterval(10)), .blocking(app: nil))
    }

    func testFinishedBlockIsExplainedForAWhileThenForgotten() {
        var tracker = SecureInputTracker()
        tracker.observe(enabled: true, app: "Brave Browser", now: start)
        let ended = start.addingTimeInterval(20)
        tracker.observe(enabled: false, app: nil, now: ended)

        let inside = ended.addingTimeInterval(SecureInputTracker.recentWindow - 1)
        XCTAssertEqual(tracker.status(now: inside), .recentlyBlocked(app: "Brave Browser", endedAt: ended))

        let outside = ended.addingTimeInterval(SecureInputTracker.recentWindow + 1)
        XCTAssertEqual(tracker.status(now: outside), .clear,
                       "an old block must not be reported, even before the next reading clears it")
        tracker.observe(enabled: false, app: nil, now: outside)
        XCTAssertEqual(tracker.status(now: outside), .clear)
        XCTAssertNil(tracker.app)
    }

    /// Locking the Mac turns Secure Input on every time; that needs no explanation afterwards.
    func testLockScreenBlockIsNotRememberedOnceOver() {
        var tracker = SecureInputTracker()
        tracker.observe(enabled: true, app: "the login window", remember: false, now: start)
        XCTAssertEqual(tracker.status(now: start), .blocking(app: "the login window"),
                       "while it lasts it is still the reason, e.g. when loginwindow gets stuck")
        tracker.observe(enabled: false, app: nil, now: start.addingTimeInterval(30))
        XCTAssertEqual(tracker.status(now: start.addingTimeInterval(30)), .clear)
    }

    /// Relaunching AIHelper is the first thing anyone tries; the explanation has to survive it.
    func testLastBlockIsRestoredAfterARelaunch() {
        let ended = start
        let tracker = SecureInputTracker(lastApp: "Brave Browser", lastEndedAt: ended)
        XCTAssertEqual(tracker.status(now: ended.addingTimeInterval(30)),
                       .recentlyBlocked(app: "Brave Browser", endedAt: ended))
        XCTAssertEqual(tracker.status(now: ended.addingTimeInterval(SecureInputTracker.recentWindow + 30)), .clear)
    }

    func testWordingNamesTheAppAndFallsBackWithoutOne() throws {
        XCTAssertNil(SecureInputStatus.clear.title)
        XCTAssertNil(SecureInputStatus.clear.explanation)

        let live = SecureInputStatus.blocking(app: "Brave Browser")
        XCTAssertEqual(live.title, "Hyper Key paused")
        XCTAssertTrue(try XCTUnwrap(live.explanation)
            .hasPrefix("Secure Input is on — usually a focused password field in Brave Browser."))

        // macOS does not always name an app; the sentence must still read as one.
        let unnamed = SecureInputStatus.blocking(app: nil)
        XCTAssertTrue(try XCTUnwrap(unnamed.explanation)
            .hasPrefix("Secure Input is on — usually a focused password field. "))

        let past = SecureInputStatus.recentlyBlocked(app: "Brave Browser", endedAt: start)
        XCTAssertEqual(past.title, "Hyper Key was paused a moment ago")
        let pastText = try XCTUnwrap(past.explanation)
        XCTAssertTrue(pastText.contains("in Brave Browser"))
        XCTAssertTrue(pastText.contains("work again now"))
    }

    // THROWAWAY: proves the CI job turns red on a failing test. Removed in the next commit.
    func testThrowawayFailureToProveCITurnsRed() {
        XCTFail("deliberate failure: CI must turn red")
    }

    /// The live probe is checked for shape only: whether Secure Input is on depends on what
    /// has focus on this Mac while the tests run.
    func testLiveProbeIsConsistent() {
        let reading = SecureInputMonitor.readSystem()
        if !reading.enabled {
            XCTAssertNil(reading.app)
        }
    }
}
