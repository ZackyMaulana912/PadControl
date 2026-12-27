/// The top right corner of the trackpad. It overlaps the volume edge.
enum CornerZone {
    static func contains(x: Float, y: Float) -> Bool {
        x > GestureTuning.cornerLeft && y > GestureTuning.cornerBottom
    }
}
