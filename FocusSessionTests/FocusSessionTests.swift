import DeviceActivity
import FamilyControls
import Foundation
import XCTest
@testable import MyApp

final class FocusSessionTests: XCTestCase {
    @MainActor
    func testRestoresOriginalDeadlineAndExpiresAfterRelaunch() throws {
        let suite = "FocusSessionTests." + UUID().uuidString
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let start = Date()
        var now = start
        func load() -> FocusSessionStore { FocusSessionStore(defaults: defaults, now: { now }) }

        let session = FocusSession(goal: " \n ", startTime: start, duration: 300)
        let original = load()
        try original.startSession(session)
        XCTAssertThrowsError(try original.startSession(session))
        now = start.addingTimeInterval(120)
        let restored = load()
        XCTAssertEqual(restored.currentSession?.id, session.id)
        XCTAssertNil(restored.currentSession?.goal)
        XCTAssertEqual(restored.currentSession?.endTime, start.addingTimeInterval(300))

        now = session.endTime
        XCTAssertNil(load().currentSession)
        // Winding the clock back must not revive a completed session.
        now = start
        XCTAssertNil(load().currentSession)
    }

    @MainActor
    func testOldEndActionCannotFinishANewerSession() throws {
        let suite = "FocusSessionTests." + UUID().uuidString
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let store = FocusSessionStore(defaults: defaults)
        let first = FocusSession(goal: "Read", duration: 300)
        let second = FocusSession(goal: "Write", duration: 600)
        try store.startSession(first)
        store.endSession(first.id)
        try store.startSession(second)
        store.endSession(first.id)
        XCTAssertEqual(store.currentSession?.id, second.id)
        store.endSession(second.id)
        XCTAssertNil(FocusSessionStore(defaults: defaults).currentSession)
    }

    @MainActor
    func testFailedBlockingRollsBackAndInterruptedEndOnlyClearsItsOwnStore() throws {
        let suite = "FocusSessionTests." + UUID().uuidString
        let defaults = try XCTUnwrap(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let shields = RecordingShields()
        let store = FocusSessionStore(defaults: defaults, shields: shields)
        var session = FocusSession(goal: "Study", duration: 300, activitySelection: FamilyActivitySelection())

        shields.failInstallation = true
        XCTAssertThrowsError(try store.startSession(session))
        XCTAssertNil(store.currentSession)
        XCTAssertNil(FocusSessionStore(defaults: defaults, shields: shields).currentSession)
        XCTAssertEqual(shields.cleared, [session.id])

        shields.failInstallation = false
        try store.startSession(session)
        let installationCount = shields.applied.count
        session.status = .ending
        defaults.set(try JSONEncoder().encode(session), forKey: "activeFocusSession")
        XCTAssertNil(FocusSessionStore(defaults: defaults, shields: shields).currentSession)
        XCTAssertEqual(shields.applied.count, installationCount)
        XCTAssertEqual(shields.cleared, [session.id, session.id])
    }

    @MainActor
    func testMonitorKeepsRequestedDeadlineForEveryDuration() throws {
        let start = Date(timeIntervalSince1970: floor(Date().timeIntervalSince1970))
        for minutes in stride(from: 5, through: 120, by: 5) {
            let session = FocusSession(goal: "Read", startTime: start, duration: Double(minutes * 60))
            let schedule = ScreenTimeBlocking.schedule(for: session)
            let interval = try XCTUnwrap(schedule.nextInterval, "Missing interval for \(minutes) minutes")
            XCTAssertLessThanOrEqual(interval.start, start)
            XCTAssertEqual(interval.end, session.endTime)
            XCTAssertGreaterThanOrEqual(interval.duration, 15 * 60)
            XCTAssertFalse(schedule.repeats)
        }
    }
}

@MainActor
private final class RecordingShields: SessionShielding {
    var failInstallation = false
    var applied: [UUID] = []
    var cleared: [UUID] = []

    func apply(to session: FocusSession, selection: FamilyActivitySelection) throws {
        applied.append(session.id)
        if failInstallation { throw FocusSessionError.permissionRequired }
    }

    func clear(for id: UUID) { cleared.append(id) }
}
