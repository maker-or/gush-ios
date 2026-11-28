import CoreGraphics

/**
 * Making room on the sheet: when the sticker you're dragging covers enough of another (a third of
 * the smaller one), that one hops to the nearest free spot. The same rules as gush-android's
 * StickerCollision.kt. Sticker bounds are their rotated boxes, as half extents round the centre.
 */
enum StickerCollision {
    static func moveOverlapping(_ centers: inout [CGPoint], extents: [CGSize], held: Int, canvas: CGSize, gap: CGFloat) {
        let dragged = bounds(centers[held], extents[held])
        for index in centers.indices where index != held {
            let other = bounds(centers[index], extents[index])
            let overlap = dragged.intersection(other)
            let smaller = min(dragged.width * dragged.height, other.width * other.height)
            if overlap.isNull || overlap.width * overlap.height < smaller * 0.32 { continue }
            let obstacles = centers.indices.filter { $0 != index }.map { bounds(centers[$0], extents[$0]).insetBy(dx: -gap, dy: -gap) }
            if let free = nearestFree(centers[index], extents[index], canvas, obstacles) { centers[index] = free }
        }
    }

    static func constrain(_ center: CGPoint, _ extent: CGSize, _ canvas: CGSize) -> CGPoint {
        CGPoint(
            x: min(max(center.x, extent.width), max(extent.width, canvas.width - extent.width)),
            y: min(max(center.y, extent.height), max(extent.height, canvas.height - extent.height))
        )
    }

    private static func bounds(_ center: CGPoint, _ extent: CGSize) -> CGRect {
        CGRect(x: center.x - extent.width, y: center.y - extent.height, width: extent.width * 2, height: extent.height * 2)
    }

    private static func nearestFree(_ origin: CGPoint, _ extent: CGSize, _ canvas: CGSize, _ obstacles: [CGRect]) -> CGPoint? {
        // the nearest opening is at the original coordinate, an obstacle edge, or a canvas edge
        var xs = [origin.x, extent.width, canvas.width - extent.width]
        var ys = [origin.y, extent.height, canvas.height - extent.height]
        for o in obstacles {
            xs += [o.minX - extent.width - 1, o.maxX + extent.width + 1]
            ys += [o.minY - extent.height - 1, o.maxY + extent.height + 1]
        }
        var best: CGPoint?
        var bestDistance = CGFloat.infinity
        for x in xs where x >= extent.width && x <= canvas.width - extent.width {
            for y in ys where y >= extent.height && y <= canvas.height - extent.height {
                let distance = (x - origin.x) * (x - origin.x) + (y - origin.y) * (y - origin.y)
                if distance >= bestDistance { continue }
                let candidate = bounds(CGPoint(x: x, y: y), extent)
                if obstacles.contains(where: { $0.intersects(candidate) }) { continue }
                best = CGPoint(x: x, y: y)
                bestDistance = distance
            }
        }
        return best
    }
}
