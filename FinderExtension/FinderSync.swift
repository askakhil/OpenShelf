import Cocoa
import FinderSync

@objc(FinderSync)
final class FinderSync: FIFinderSync {
    static let notificationName = Notification.Name("app.openshelf.newFile")

    private let kinds: [(title: String, ext: String)] = [
        ("Text File", "txt"),
        ("Markdown File", "md"),
        ("JSON File", "json"),
        ("HTML File", "html"),
    ]

    override init() {
        super.init()
        FIFinderSyncController.default().directoryURLs = [URL(fileURLWithPath: "/")]
    }

    override func menu(for menuKind: FIMenuKind) -> NSMenu? {
        guard menuKind == .contextualMenuForContainer else { return nil }
        let menu = NSMenu(title: "")
        let submenu = NSMenu(title: "New")
        for (index, kind) in kinds.enumerated() {
            let item = NSMenuItem(title: kind.title, action: #selector(createFile(_:)), keyEquivalent: "")
            item.tag = index
            item.target = self
            submenu.addItem(item)
        }
        submenu.addItem(.separator())
        let other = NSMenuItem(title: "Other…", action: #selector(createFile(_:)), keyEquivalent: "")
        other.tag = kinds.count
        other.target = self
        submenu.addItem(other)
        let parent = NSMenuItem(title: "New", action: nil, keyEquivalent: "")
        parent.submenu = submenu
        menu.addItem(parent)
        return menu
    }

    @objc private func createFile(_ sender: NSMenuItem) {
        guard let folder = FIFinderSyncController.default().targetedURL() else { return }
        let kind = kinds.indices.contains(sender.tag) ? kinds[sender.tag].ext : "*"
        let payload = "\(kind)\t\(folder.path)"
        DistributedNotificationCenter.default().postNotificationName(
            Self.notificationName, object: payload, userInfo: nil, deliverImmediately: true)
    }
}
