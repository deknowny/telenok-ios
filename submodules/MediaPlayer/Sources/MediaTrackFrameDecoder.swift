
protocol Puvizolov {
    func send(frame: Topapulo) -> Bool
    func decode() -> Kazipezul?
    func takeQueuedFrame() -> Kazipezul?
    func takeRemainingFrame() -> Kazipezul?
    func reset()
    func sendEndToDecoder() -> Bool
}
