import Foundation

struct Script {
    struct Answer {
        var status: Int
        var pieces: [[UInt8]]
        var failure: Int?
    }

    var answers: [Answer]
    var lastEventId: String
    var headers: [String: String]
    var method: String
    var body: String?
    var transform: Int
    var patience: Int
    var idleTimeout: Double

    init(_ random: inout Random) {
        lastEventId = random.pick(["", "", "7", "été", "a b"])
        headers = random.pick([[:], ["X-A": "1"], ["Accept": "text/plain", "x-b": ""], ["Last-Event-Id": "mine"], ["last-event-id": "mine"]])
        method = random.pick(["GET", "GET", "POST", "REPORT"])
        body = random.pick([nil, nil, "", "{\"a\":1}"])
        transform = random.number(0...3)
        patience = random.pick([1, 2, 3, 100, 100, 100])
        idleTimeout = random.pick([300, 60, 12.5])
        var answers: [Answer] = []
        for _ in 0..<random.number(1...3) {
            let status = random.pick([200, 200, 200, 200, 201, 206, 299, 204, 400, 503])
            let bytes = (200..<300).contains(status) && status != 204 ? Lines.bytes(&random) : []
            answers.append(Answer(status: status, pieces: Self.cut(bytes, &random), failure: random.pick([nil, nil, -1001, -1005, -999, 7])))
        }
        self.answers = answers
    }

    static func cut(_ bytes: [UInt8], _ random: inout Random) -> [[UInt8]] {
        var pieces: [[UInt8]] = []
        var start = 0
        let longest = random.pick([1, 3, 20, 1000])
        while start < bytes.count {
            let end = min(bytes.count, start + random.number(1...longest))
            pieces.append(Array(bytes[start..<end]))
            start = end
        }
        return pieces
    }

    var whole: Script {
        changed { bytes in bytes }
    }

    func changed(_ change: ([UInt8]) -> [UInt8]) -> Script {
        var script = self
        for index in script.answers.indices {
            script.answers[index].pieces = [change(answers[index].pieces.flatMap { $0 })].filter { !$0.isEmpty }
        }
        return script
    }

    var shown: String {
        let connections = answers.map { answer in
            "\(answer.status) \(answer.pieces.map { String(decoding: $0, as: UTF8.self).debugDescription }) \(answer.failure.map(String.init) ?? "end")"
        }
        return "\(method) \(body ?? "-") \(headers) id \(lastEventId.debugDescription) transform \(transform) patience \(patience)\n"
            + connections.joined(separator: "\n")
    }
}
