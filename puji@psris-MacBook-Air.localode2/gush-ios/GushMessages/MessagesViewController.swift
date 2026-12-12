@preconcurrency import Messages
import OSLog
import UIKit

/// A native Messages sticker browser handles inserting and dragging stickers into the conversation.
final class MessagesViewController: MSMessagesAppViewController, MSStickerBrowserViewDataSource {
    private let browser = MSStickerBrowserViewController(stickerSize: .regular)
    private let emptyState = UIStackView()
    private var stickers: [MSSticker] = []
    private let log = Logger(subsystem: "dev.pipper.gush", category: "MessagesStickers")

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        addChild(browser)
        browser.view.translatesAutoresizingMaskIntoConstraints = false
        browser.view.backgroundColor = .clear
        browser.stickerBrowserView.dataSource = self
        browser.stickerBrowserView.backgroundColor = .clear
        browser.stickerBrowserView.accessibilityIdentifier = "gushMessagesStickers"
        view.addSubview(browser.view)
        let safe = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            browser.view.topAnchor.constraint(equalTo: safe.topAnchor),
            browser.view.bottomAnchor.constraint(equalTo: safe.bottomAnchor),
            browser.view.leadingAnchor.constraint(equalTo: safe.leadingAnchor),
            browser.view.trailingAnchor.constraint(equalTo: safe.trailingAnchor),
        ])
        browser.didMove(toParent: self)
        addEmptyState()
        reloadStickers()
    }

    override func didBecomeActive(with conversation: MSConversation) {
        super.didBecomeActive(with: conversation)
        if isViewLoaded { reloadStickers() }
    }

    private func reloadStickers() {
        let files = MessagesStickerLibrary.directory.map(MessagesStickerLibrary.files(in:)) ?? []
        var dropped = 0
        stickers = files.compactMap { url in
            do { return try MSSticker(contentsOfFileURL: url, localizedDescription: "Gush sticker") }
            catch { dropped += 1; return nil }
        }
        if dropped > 0 { log.error("\(dropped) Messages sticker(s) couldn't be loaded") }
        emptyState.isHidden = !stickers.isEmpty
        browser.view.isHidden = stickers.isEmpty
        browser.stickerBrowserView.reloadData()
    }

    // UIKit calls these on the main thread; nonisolated witnesses hop via assumeIsolated,
    // which traps loudly if that ever stops being true
    nonisolated func numberOfStickers(in stickerBrowserView: MSStickerBrowserView) -> Int {
        MainActor.assumeIsolated { stickers.count }
    }

    nonisolated func stickerBrowserView(_ stickerBrowserView: MSStickerBrowserView, stickerAt index: Int) -> MSSticker {
        MainActor.assumeIsolated { stickers[index] }
    }

    private func addEmptyState() {
        let image = UIImageView(image: UIImage(systemName: "note.text"))
        image.tintColor = .secondaryLabel
        image.contentMode = .scaleAspectFit
        image.heightAnchor.constraint(equalToConstant: 28).isActive = true
        image.isAccessibilityElement = false
        let title = UILabel()
        title.text = "No stickers yet"
        title.font = .preferredFont(forTextStyle: .headline)
        title.adjustsFontForContentSizeCategory = true
        title.accessibilityTraits.insert(.header)
        let detail = UILabel()
        detail.text = "Reveal and place a sticker in Gush, and it’ll show up here."
        detail.font = .preferredFont(forTextStyle: .subheadline)
        detail.adjustsFontForContentSizeCategory = true
        detail.textColor = .secondaryLabel
        detail.textAlignment = .center
        detail.numberOfLines = 0

        emptyState.axis = .vertical
        emptyState.alignment = .center
        emptyState.spacing = 8
        emptyState.translatesAutoresizingMaskIntoConstraints = false
        emptyState.addArrangedSubview(image)
        emptyState.addArrangedSubview(title)
        emptyState.addArrangedSubview(detail)
        view.addSubview(emptyState)
        let safe = view.safeAreaLayoutGuide
        NSLayoutConstraint.activate([
            emptyState.centerXAnchor.constraint(equalTo: safe.centerXAnchor),
            emptyState.centerYAnchor.constraint(equalTo: safe.centerYAnchor),
            emptyState.leadingAnchor.constraint(greaterThanOrEqualTo: safe.leadingAnchor, constant: 24),
            emptyState.trailingAnchor.constraint(lessThanOrEqualTo: safe.trailingAnchor, constant: -24),
        ])
    }
}
