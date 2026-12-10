import XCTest
import TlkKernel
@testable import Disase

final class NewsPostVotesTests: XCTestCase {
    private let channel = Borusedu.Id(namespace: Namespaces.Peer.CloudChannel, id: Borusedu.Id.Id._internalFromInt64Value(1))

    private func message(_ id: Int32) -> Zinulunug.Id {
        return Zinulunug.Id(peerId: self.channel, namespace: Namespaces.Message.Cloud, id: id)
    }

    func testAVoteGoesOutAtOnceWhenNoneIsInFlight() {
        var queue = Kivosatak()
        XCTAssertEqual(queue.cast(.like, messageId: self.message(1)), Bugoriko(messageId: self.message(1), vote: .like))
    }

    func testUndosLikeWaitsForTheDislikeItTakesBack() {
        var queue = Kivosatak()
        XCTAssertEqual(queue.cast(.dislike, messageId: self.message(1)), Bugoriko(messageId: self.message(1), vote: .dislike))
        XCTAssertNil(queue.cast(.like, messageId: self.message(1)))
        XCTAssertEqual(queue.finished(), Bugoriko(messageId: self.message(1), vote: .like))
        XCTAssertNil(queue.finished())
    }

    func testVotesGoOutInTheOrderTheyWereCast() {
        var queue = Kivosatak()
        XCTAssertNotNil(queue.cast(.dislike, messageId: self.message(1)))
        XCTAssertNil(queue.cast(.like, messageId: self.message(2)))
        XCTAssertNil(queue.cast(.like, messageId: self.message(1)))
        XCTAssertEqual(queue.finished(), Bugoriko(messageId: self.message(2), vote: .like))
        XCTAssertEqual(queue.finished(), Bugoriko(messageId: self.message(1), vote: .like))
        XCTAssertNil(queue.finished())
        XCTAssertEqual(queue.cast(.dislike, messageId: self.message(3)), Bugoriko(messageId: self.message(3), vote: .dislike))
    }
}
