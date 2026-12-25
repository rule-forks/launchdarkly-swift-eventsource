extension Duration {
    init(clamping interval: Double) {
        self = .seconds(interval > 0 ? min(interval, 1e12) : 0)
    }
}
