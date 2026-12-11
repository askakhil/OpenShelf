import AppKit

/// Creates empty files on behalf of the Finder right-click extension, which is
/// sandboxed and only reports the folder and the kind the user picked.
@MainActor
final class NewFileCreator {
    static let notificationName = Notification.Name("app.openshelf.newFile")
    private static let allowedExtensions: Set<String> = ["txt", "md", "json", "html"]
    private var observer: NSObjectProtocol?

    func start() {
        observer = DistributedNotificationCenter.default().addObserver(
            forName: Self.notificationName, object: nil, queue: .main
        ) { note in
            guard let payload = note.object as? String else { return }
            Task { @MainActor in Self.handle(payload) }
        }
    }

    private static func handle(_ payload: String) {
        let parts = payload.split(separator: "\t", maxSplits: 1).map(String.init)
        guard parts.count == 2, parts[0] == "*" || allowedExtensions.contains(parts[0]) else { return }
        let folder = URL(fileURLWithPath: parts[1], isDirectory: true)
        var isDirectory: ObjCBool = false
        guard FileManager.default.fileExists(atPath: folder.path, isDirectory: &isDirectory),
              isDirectory.boolValue else { return }
        do {
            let url: URL
            if parts[0] == "*" {
                guard let name = promptForName() else { return }
                url = try create(named: name, in: folder)
            } else {
                url = try create(extension: parts[0], in: folder)
            }
            NSWorkspace.shared.activateFileViewerSelecting([url])
        } catch {
            ToastController.shared.show(Toast(systemImage: "exclamationmark.triangle", title: "Couldn't create the file", subtitle: error.localizedDescription))
        }
    }

    private static let lastExtensionKey = "newFileLastExtension"

    /// Asks for the whole file name, so any extension (or none) can be typed.
    /// The extension last used is suggested, with the name part selected.
    private static func promptForName() -> String? {
        let lastExtension = UserDefaults.standard.string(forKey: lastExtensionKey) ?? "txt"
        let field = NSTextField(frame: NSRect(x: 0, y: 0, width: 280, height: 24))
        field.stringValue = lastExtension.isEmpty ? "untitled" : "untitled.\(lastExtension)"
        let alert = NSAlert()
        alert.messageText = "New File"
        alert.informativeText = "Type a name with any extension, or none (for example notes.py, Makefile)."
        alert.accessoryView = field
        alert.addButton(withTitle: "Create")
        alert.addButton(withTitle: "Cancel")
        alert.window.initialFirstResponder = field
        NSApp.activate()
        DispatchQueue.main.async {
            field.currentEditor()?.selectedRange = NSRange(location: 0, length: (field.stringValue as NSString).deletingPathExtension.count)
        }
        while alert.runModal() == .alertFirstButtonReturn {
            let name = field.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
            if isValid(name) {
                UserDefaults.standard.set((name as NSString).pathExtension, forKey: lastExtensionKey)
                return name
            }
            alert.informativeText = "That isn't a valid file name. Avoid empty names, / and :."
        }
        return nil
    }

    static func isValid(_ name: String) -> Bool {
        !name.isEmpty && name != "." && name != ".." && !name.contains("/") && !name.contains(":")
    }

    static func create(extension ext: String, in folder: URL) throws -> URL {
        try create(named: "untitled.\(ext)", in: folder)
    }

    /// Creates an empty file, numbering the name ("notes 2.py") if it exists.
    static func create(named name: String, in folder: URL) throws -> URL {
        guard isValid(name) else { throw CocoaError(.fileWriteInvalidFileName) }
        let fm = FileManager.default
        let stem = (name as NSString).deletingPathExtension
        let ext = (name as NSString).pathExtension
        var url = folder.appendingPathComponent(name)
        var number = 2
        while fm.fileExists(atPath: url.path) {
            url = folder.appendingPathComponent(ext.isEmpty ? "\(stem) \(number)" : "\(stem) \(number).\(ext)")
            number += 1
        }
        guard fm.createFile(atPath: url.path, contents: Data()) else {
            throw CocoaError(.fileWriteUnknown)
        }
        return url
    }
}
