extension Script {
    static let causes: [(name: String, without: (Script) -> Script)] = [
        ("a byte-order mark at the start", { script in
            script.changed { $0.starts(with: [0xEF, 0xBB, 0xBF]) ? Array($0.dropFirst(3)) : $0 }
        }),
        ("a character joined to the one before it", { script in
            script.changed { Array(String(String.UnicodeScalarView(String(decoding: $0, as: UTF8.self).unicodeScalars.filter { !joins($0) })).utf8) }
        }),
    ]

    static func joins(_ scalar: Unicode.Scalar) -> Bool {
        scalar.properties.isGraphemeExtend || scalar == "\u{200D}"
    }
}
