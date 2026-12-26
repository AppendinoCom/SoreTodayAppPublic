import Flutter
import UIKit
import UniformTypeIdentifiers

/// The folder the automatic backup goes to (lib/data/auto_backup/
/// backup_folder_access.dart). The lifter picks it once in the Files picker
/// (iCloud Drive, On My iPhone, …); a security-scoped bookmark keeps the
/// access across launches, and each backup is written over one file there.
final class BackupFolder: NSObject, UIDocumentPickerDelegate {
  static let shared = BackupFolder()

  private var pending: FlutterResult?

  func attach(messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(
      name: "soretoday/backup_folder", binaryMessenger: messenger)
    channel.setMethodCallHandler { [weak self] call, result in
      switch call.method {
      case "pick":
        self?.pick(result)
      case "write":
        guard let args = call.arguments as? [String: Any],
          let token = args["token"] as? String,
          let name = args["name"] as? String,
          let bytes = args["bytes"] as? FlutterStandardTypedData
        else {
          result(FlutterError(code: "bad_args", message: nil, details: nil))
          return
        }
        DispatchQueue.global(qos: .utility).async {
          let outcome = BackupFolder.write(bytes.data, named: name, token: token)
          DispatchQueue.main.async { result(outcome) }
        }
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  private func pick(_ result: @escaping FlutterResult) {
    guard pending == nil, let presenter = BackupFolder.topController() else {
      result(FlutterError(code: "busy", message: nil, details: nil))
      return
    }
    pending = result
    let picker = UIDocumentPickerViewController(forOpeningContentTypes: [.folder])
    picker.delegate = self
    picker.allowsMultipleSelection = false
    presenter.present(picker, animated: true)
  }

  func documentPicker(
    _ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]
  ) {
    guard let result = pending else { return }
    pending = nil
    guard let folder = urls.first else {
      result(nil)
      return
    }
    let accessing = folder.startAccessingSecurityScopedResource()
    defer { if accessing { folder.stopAccessingSecurityScopedResource() } }
    do {
      let bookmark = try folder.bookmarkData(
        options: [], includingResourceValuesForKeys: nil, relativeTo: nil)
      result(["token": bookmark.base64EncodedString(), "name": BackupFolder.label(of: folder)])
    } catch {
      result(FlutterError(code: "no_access", message: error.localizedDescription, details: nil))
    }
  }

  func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
    pending?(nil)
    pending = nil
  }

  /// Writes [data] over [name] in the folder of [token]. Gives a renewed
  /// token when the bookmark had gone stale, `nil` when it is still good,
  /// or a FlutterError ("no_access" when the folder cannot be reached).
  private static func write(_ data: Data, named name: String, token: String) -> Any? {
    var stale = false
    guard let bookmark = Data(base64Encoded: token),
      let folder = try? URL(
        resolvingBookmarkData: bookmark, options: [], relativeTo: nil,
        bookmarkDataIsStale: &stale),
      folder.startAccessingSecurityScopedResource()
    else {
      return FlutterError(code: "no_access", message: nil, details: nil)
    }
    defer { folder.stopAccessingSecurityScopedResource() }

    // iCloud Drive syncs the file; the coordinator keeps that from
    // reading it half written.
    var coordinationError: NSError?
    var writeError: Error?
    NSFileCoordinator().coordinate(
      writingItemAt: folder.appendingPathComponent(name), options: .forReplacing,
      error: &coordinationError
    ) { target in
      do { try data.write(to: target, options: .atomic) } catch { writeError = error }
    }
    if let error = coordinationError ?? writeError {
      let gone = !FileManager.default.fileExists(atPath: folder.path)
      return FlutterError(
        code: gone ? "no_access" : "write_failed", message: error.localizedDescription,
        details: nil)
    }
    guard stale else { return nil }
    let renewed = try? folder.bookmarkData(
      options: [], includingResourceValuesForKeys: nil, relativeTo: nil)
    return renewed?.base64EncodedString()
  }

  /// What the Files app calls the folder.
  private static func label(of folder: URL) -> String {
    let values = try? folder.resourceValues(forKeys: [.localizedNameKey])
    return values?.localizedName ?? folder.lastPathComponent
  }

  private static func topController() -> UIViewController? {
    let window = UIApplication.shared.connectedScenes
      .compactMap { $0 as? UIWindowScene }
      .flatMap { $0.windows }
      .first { $0.isKeyWindow }
    var top = window?.rootViewController
    while let presented = top?.presentedViewController { top = presented }
    return top
  }
}
