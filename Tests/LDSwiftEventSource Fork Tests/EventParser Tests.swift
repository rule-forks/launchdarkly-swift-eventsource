import Foundation
import Testing

@testable import LDSwiftEventSource

@Suite struct `EventParser Tests` {
    @Test func `an event is the same wherever its bytes are cut`() {
        let bytes = Data("event: é✨\r\nid: 7\rdata: a\r\ndata: 👩‍👩‍👧\n:note\r\n\r\ndata\n\n".utf8)
        let whole = ["comment | note", "é✨ | a\n👩‍👩‍👧 | 7", "message |  | 7"]
        #expect(Recorder.heard([bytes]) == whole)
        for cut in 1..<bytes.count {
            #expect(Recorder.heard([bytes.prefix(cut), bytes.dropFirst(cut)]) == whole)
        }
    }

    @Test func `a byte-order mark at the start is no part of the first field`() {
        #expect(Recorder.heard([Data("\u{FEFF}data: a\n\n".utf8)]) == ["message | a | "])
    }

    @Test func `a mark that joins the colon belongs to the value`() {
        #expect(Recorder.heard([Data("data:\u{301}a\ndata: \u{301}b\n\n".utf8)]) == ["message | \u{301}a\n\u{301}b | "])
    }

    @Test func `bytes that are no UTF-8 become replacement characters`() {
        let bytes = Data("data: a".utf8) + [0xE2, 0x9C] + Data("b\n\n".utf8)
        #expect(Recorder.heard([bytes]) == ["message | a\u{FFFD}b | "])
    }

    @Test func `the first event ID holds until the stream gives one`() {
        let lines = Data("data: a\n\nid\ndata: b\n\n".utf8)
        #expect(Recorder.heard([lines], lastEventId: "first") == ["message | a | first", "message | b | "])
    }

    @Test func `an event ID without data is the last one for what follows`() {
        let recorder = Recorder()
        let parser = EventParser(handler: recorder, initialEventId: "", initialRetry: 1)
        parser.receive(Data("id: 1\n\nid: 2\n".utf8))
        #expect(parser.getLastEventId() == "1")
        #expect(parser.reset() == 1)
        parser.receive(Data("data: a\n\n".utf8))
        #expect(recorder.heard == ["message | a | 1"])
    }
}
