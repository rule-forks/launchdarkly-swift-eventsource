enum Lines {
    static let texts = [
        "", " ", "  ", "a", " a", "  a", "a ", "message", "put", "{\"path\":\"/\",\"data\":{}}", ":", ": a", "a:b", "\u{0}", "a\u{0}b", "\t", "é", "日本", "👩‍👩‍👧", "🇺🇸",
        "\u{85}", "\u{2028}", "\u{FEFF}", "👍🏽", "e\u{301}",
    ]

    static let joined = ["\u{301}", " \u{301}x", "\u{200D}", "\u{FE0F}a"]

    static let times = ["0", "1", "007", " 2", "", "-1", "+1", "1.5", "1a", "9223372036854775807", "9223372036854775808", "99999999999999999999", "٣", "1\u{301}"]

    static let broken: [[UInt8]] = [
        [0xFF], [0xC3], [0xE2, 0x9C], [0xF0, 0x9F, 0x98], [0x80], [0xC0, 0xAF], [0xED, 0xA0, 0x80], [0xF4, 0x90, 0x80, 0x80], [0xE2, 0x9C, 0xE2],
    ]

    static func bytes(_ random: inout Random) -> [UInt8] {
        var bytes: [UInt8] = random.chance(5) ? [0xEF, 0xBB, 0xBF] : []
        let ending = random.pick(["\n", "\r", "\r\n", nil])
        for _ in 0..<random.number(0...14) {
            var line = Array(self.line(&random).utf8)
            if random.chance(6) {
                line.insert(contentsOf: random.pick(broken), at: random.number(0...line.count))
            }
            bytes += line
            bytes += Array((ending ?? random.pick(["\n", "\r", "\r\n", "\n\r"])).utf8)
        }
        if random.chance(20) { bytes += Array(line(&random).utf8) }
        return bytes
    }

    static func line(_ random: inout Random) -> String {
        let space = random.pick(["", " ", " ", " "])
        let text = random.chance(2) ? random.pick(joined) : random.pick(texts)
        switch random.number(0...19) {
        case 0...5: return "data:" + space + text
        case 6...10: return ""
        case 11, 12: return "id:" + space + text
        case 13, 14: return "event:" + space + text
        case 15: return "retry:" + space + random.pick(times)
        case 16: return ":" + text
        case 17: return random.pick(["data", "id", "event", "retry"])
        case 18: return random.pick(["Data: a", " data: a", "data : a", "x: y", "x", "dat", "data\u{301}: a", "\u{FEFF}data: a"])
        default: return random.pick(texts)
        }
    }
}
