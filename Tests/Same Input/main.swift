import LDSwiftEventSource

Same(
    make: { Script(&$0) },
    show: \.shown,
    causes: Script.causes,
    operations: [
        ("follow the connections", { Player.play($0) }),
        ("read each connection in one piece", { Player.play($0.whole) }),
        ("configure", { $0.configured }),
    ]
).run()
