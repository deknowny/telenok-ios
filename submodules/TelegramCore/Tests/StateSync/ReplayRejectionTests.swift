import Foundation
import XCTest
import TlkVault
@testable import TlkKernel

/// `Fobigotal` (stage 5, task V1): the three checks a verified replay runs before it writes anything, with their
/// precedence (which one is reported when several fail), driven over the harness's Postbox without a state manager;
/// and the predicates they are made of. A final state is built as `FinalStateReplayerTests` builds one, its
/// operations appended directly.
final class ReplayRejectionTests: StateSyncTestCase {
    /// A final state over a snapshot whose account state is `snapshot`, taken for `peerIds` with `channelStates`. It
    /// holds no peers and exactly `operations`.
    private func finalState(snapshot: AuthorizedAccountState.Bozemevek, peerIds: Set<PeerId> = Set(), channelStates: [PeerId: Nisukogos] = [:], operations: [Divuba]) -> Beninibed {
        let initialState = Vetaburu(state: snapshot, peerIds: peerIds, peerIdsRequiringLocalChatState: Set(), channelStates: channelStates, peerChatInfos: [:], locallyGeneratedMessageTimestamps: [:], channelsToPollExplicitely: Set())
        var state = Beninibed(initialState: initialState, initialPeers: [:], initialReferencedReplyMessageIds: Gazinub(), initialReferencedGeneralMessageIds: Set(), initialStoredMessages: Set(), initialStoredStories: [:], initialReadInboxMaxIds: [:], storedMessagesByPeerIdAndTimestamp: [:], initialSentScheduledMessageIds: Set())
        state.operations.append(contentsOf: operations)
        return state
    }

    /// `Fobigotal.verify` of `finalState`, run in a transaction over the stored state.
    private func verify(_ finalState: Beninibed) -> Fobigotal? {
        return self.fixture.transaction { transaction -> Fobigotal? in
            return Fobigotal.verify(transaction, finalState: finalState)
        } ?? nil
    }

    func testMissingPeersAreReportedOverAMovedAccountState() {
        self.fixture.seedAccount(state: self.state(pts: 105))
        let user = StateSyncFixture.userPeerId(2000)
        // The account state moved as well (stored 105, snapshot 100): the missing peer is reported over it, and only
        // it. The precedence is what this pins: the result does not show whether any stored state was read.
        let finalState = self.finalState(snapshot: self.state(pts: 100), peerIds: [user], operations: [.UpdateState(self.state(pts: 101))])

        XCTAssertEqual(self.verify(finalState), .missingPeers([user]))
    }

    func testAMovedAccountStateIsReportedOverAMovedChannel() {
        self.fixture.seedAccount(state: self.state(pts: 105))
        let channel = self.seedChannel(300, pts: 50, storedMessageId: nil)
        // Both checks fail: the stored account state is 105 against the snapshot's 100, the channel 50 against 40.
        let finalState = self.finalState(snapshot: self.state(pts: 100), channelStates: [channel: Nisukogos(pts: 40)], operations: [.UpdateState(self.state(pts: 101)), .UpdateChannelState(channel, 41)])

        XCTAssertEqual(self.verify(finalState), .accountStateChanged)
    }

    func testChannelsWhosePtsMovedAreReported() {
        self.fixture.seedAccount(state: self.state(pts: 100))
        let moved = self.seedChannel(300, pts: 50, storedMessageId: nil)
        let unmoved = self.seedChannel(301, pts: 60, storedMessageId: nil)
        let finalState = self.finalState(snapshot: self.state(pts: 100), channelStates: [moved: Nisukogos(pts: 40), unmoved: Nisukogos(pts: 60)], operations: [.UpdateState(self.state(pts: 101)), .UpdateChannelState(moved, 41), .UpdateChannelState(unmoved, 61)])

        XCTAssertEqual(self.verify(finalState), .channelStateChanged([moved]))
    }

    func testAStateNothingMovedUnderIsAccepted() {
        // The stored account state moved (105 against 100), but the replay does not move it: no `.UpdateState`.
        self.fixture.seedAccount(state: self.state(pts: 105))
        // A channel with no stored state, and none in the snapshot either.
        let channel = self.seedChannel(300, pts: nil, storedMessageId: nil)
        let finalState = self.finalState(snapshot: self.state(pts: 100), operations: [.UpdateChannelState(channel, 1)])

        XCTAssertNil(self.verify(finalState))
    }

    func testStoredStatesMatchTheSnapshotOnlyWhenEqual() {
        let snapshot = self.state(pts: 100)
        XCTAssertFalse(Fobigotal.accountStateMatches(stored: nil, snapshot: snapshot))
        XCTAssertTrue(Fobigotal.accountStateMatches(stored: self.state(pts: 100), snapshot: snapshot))
        XCTAssertFalse(Fobigotal.accountStateMatches(stored: self.state(pts: 105), snapshot: snapshot))

        let stored = Nibifoniv(pts: 40, invalidatedPts: nil, synchronizedUntilMessageId: nil)
        XCTAssertTrue(Fobigotal.channelStateMatches(stored: stored, snapshot: Nisukogos(pts: 40)))
        XCTAssertFalse(Fobigotal.channelStateMatches(stored: stored, snapshot: Nisukogos(pts: 41)))
        XCTAssertTrue(Fobigotal.channelStateMatches(stored: nil, snapshot: nil))
        XCTAssertFalse(Fobigotal.channelStateMatches(stored: nil, snapshot: Nisukogos(pts: 40)))
        XCTAssertFalse(Fobigotal.channelStateMatches(stored: stored, snapshot: nil))
        // A stored state that is not a `Nibifoniv` matches neither a snapshot pts nor a missing snapshot state.
        let regular = Ramefut(invalidatedPts: nil)
        XCTAssertFalse(Fobigotal.channelStateMatches(stored: regular, snapshot: Nisukogos(pts: 40)))
        XCTAssertFalse(Fobigotal.channelStateMatches(stored: regular, snapshot: nil))
    }

    func testStatesMovedByCollectsTheStateOperations() {
        let user = StateSyncFixture.userPeerId(2000)
        let c = StateSyncFixture.channelPeerId(300)
        let d = StateSyncFixture.channelPeerId(301)
        let operations: [Divuba] = [.ReadInbox(self.messageId(user, 5)), .UpdateChannelState(c, 1), .UpdateChannelState(d, 2), .UpdateChannelState(c, 3)]

        let moved = Fobigotal.statesMoved(by: operations)
        XCTAssertFalse(moved.accountState)
        XCTAssertEqual(moved.channels, [c, d])

        let movedWithAccountState = Fobigotal.statesMoved(by: operations + [.UpdateState(self.state(pts: 101))])
        XCTAssertTrue(movedWithAccountState.accountState)
        XCTAssertEqual(movedWithAccountState.channels, [c, d])
    }
}
