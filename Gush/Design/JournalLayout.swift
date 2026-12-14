import SwiftUI

/// The two usable areas of a journal spread, in the container's own safe-area coordinates.
/// The system bars can be on either side, so the fold needn't bisect the available width.
nonisolated struct JournalPanes: Equatable {
    let axis: Axis
    let first: CGRect
    let second: CGRect

    init?(size: CGSize, regularWidth: Bool, division: CGRect?) {
        let bounds = CGRect(origin: .zero, size: size)
        guard !bounds.isEmpty else { return nil }
        // Lying flat, the fold keeps its place but can have no thickness.
        let divider = division.map { $0.intersection(bounds) }
            .flatMap { $0.isNull || $0.width == 0 && $0.height == 0 ? nil : $0 }
        if let divider {
            axis = divider.height > divider.width ? .horizontal : .vertical
        } else if size.width >= 540, size.width > size.height {
            // Two control groups need about 260 points each, including their margins.
            axis = .horizontal
        } else if regularWidth, size.width >= 540, size.height >= 600 {
            axis = .vertical
        } else {
            return nil
        }

        switch axis {
        case .horizontal:
            let end = divider?.minX ?? bounds.midX
            let start = divider?.maxX ?? bounds.midX
            // A divider at the edge of a window doesn't leave room for another set of controls.
            guard min(end, size.width - start) >= 240 else { return nil }
            first = CGRect(x: 0, y: 0, width: end, height: size.height)
            second = CGRect(x: start, y: 0, width: size.width - start, height: size.height)
        case .vertical:
            let end = divider?.minY ?? bounds.midY
            let start = divider?.maxY ?? bounds.midY
            // The upper page holds the artwork. The keyboard can shorten the lower one,
            // so each screen decides what fits there.
            guard end >= 240 else { return nil }
            first = CGRect(x: 0, y: 0, width: size.width, height: end)
            second = CGRect(x: 0, y: start, width: size.width, height: size.height - start)
        }
        // A narrow Split View window can graze a division at its edge.
        guard !first.isEmpty, !second.isEmpty else { return nil }
    }
}

extension GeometryProxy {
    /// Reserve the same gutter when the display lies flat so content stays put as it bends.
    var journalDivision: CGRect? {
        if #available(iOS 27.1, *) {
            return reservedRegions(kind: .division, options: .includeInactive).first?.frame
        }
        return nil
    }

    func journalPanes(_ widthClass: UserInterfaceSizeClass?) -> JournalPanes? {
        JournalPanes(size: size, regularWidth: widthClass == .regular, division: journalDivision)
    }
}

extension View {
    /// Position a child without replacing its view or restarting its tasks on a resize.
    func journalFrame(_ rect: CGRect) -> some View {
        frame(width: rect.width, height: rect.height)
            .position(x: rect.midX, y: rect.midY)
    }
}

extension EnvironmentValues {
    var hasVerticalToolbar: Bool {
        if #available(iOS 27.1, *) { return toolbarVerticalEdge != nil }
        return false
    }
}

/// Where two whole views can move as a unit, let the system arrange them around the fold.
/// The owner of the selection, recording or editing session stays outside this container.
struct JournalPages<Primary: View, Secondary: View, Compact: View>: View {
    @Environment(\.horizontalSizeClass) private var widthClass
    @Environment(\.verticalSizeClass) private var heightClass
    @ViewBuilder let primary: () -> Primary
    @ViewBuilder let secondary: () -> Secondary
    @ViewBuilder let compact: () -> Compact

    var body: some View {
        GeometryReader { geometry in
            if let panes = geometry.journalPanes(widthClass) {
                // A system split can collapse its secondary view in compact size classes.
                // In a short, wide window both halves still need to be reachable.
                if #available(iOS 27.1, *), widthClass == .regular, heightClass == .regular {
                    ArrangementView {
                        primary().frame(maxWidth: .infinity, maxHeight: .infinity)
                    } secondary: {
                        secondary().frame(maxWidth: .infinity, maxHeight: .infinity)
                    }
                    .arrangementViewStyle(.split)
                } else {
                    ZStack {
                        primary().journalFrame(panes.first)
                        secondary().journalFrame(panes.second)
                    }
                }
            } else {
                compact()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
    }
}

/// Center short content without losing the end of a long prompt or form when the keyboard appears.
struct JournalPage<Content: View>: View {
    @ViewBuilder let content: () -> Content

    var body: some View {
        GeometryReader { geometry in
            ScrollView {
                content()
                    .frame(maxWidth: 480)
                    .frame(maxWidth: .infinity, minHeight: geometry.size.height)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
    }
}
