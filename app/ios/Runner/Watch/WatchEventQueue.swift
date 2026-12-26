import Foundation

/// The watch's events waiting for the Flutter side, in a small JSON file
/// in Application Support, so that events which arrive while the Flutter
/// engine is not running survive until the next start (docs/WATCH_APP.md
/// §5). Repeats of an event (same id) are dropped: the watch sends each
/// event over two channels (docs/watch/protocol.md, "Events"), and the
/// second copy may come after the app was started again, so the ids seen
/// are kept in a file of their own.
final class WatchEventQueue {
  private let file: URL
  private let idsFile: URL
  private let lock = NSLock()
  private var seenIds: [String]
  private static let seenLimit = 500

  init(file: URL? = nil) {
    self.file = file ?? Self.defaultFile()
    idsFile = self.file.deletingPathExtension().appendingPathExtension("ids.json")
    seenIds =
      (try? Data(contentsOf: idsFile)).flatMap { try? JSONDecoder().decode([String].self, from: $0) }
      ?? []
  }

  private static func defaultFile() -> URL {
    let folder = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
    try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    return folder.appendingPathComponent("watch_events.json")
  }

  /// Adds an event (its JSON text); false for a repeat.
  @discardableResult
  func append(_ eventJSON: String) -> Bool {
    lock.lock()
    defer { lock.unlock() }
    if let id = Self.idOf(eventJSON) {
      if seenIds.contains(id) { return false }
      seenIds.append(id)
      if seenIds.count > Self.seenLimit { seenIds.removeFirst() }
      if let data = try? JSONEncoder().encode(seenIds) { try? data.write(to: idsFile, options: .atomic) }
    }
    var events = read()
    events.append(eventJSON)
    write(events)
    return true
  }

  /// Every waiting event, oldest first; the queue is empty afterwards.
  func takeAll() -> [String] {
    lock.lock()
    defer { lock.unlock() }
    let events = read()
    if !events.isEmpty { write([]) }
    return events
  }

  var isEmpty: Bool {
    lock.lock()
    defer { lock.unlock() }
    return read().isEmpty
  }

  private func read() -> [String] {
    guard let data = try? Data(contentsOf: file),
      let events = try? JSONDecoder().decode([String].self, from: data)
    else { return [] }
    return events
  }

  private func write(_ events: [String]) {
    guard let data = try? JSONEncoder().encode(events) else { return }
    try? data.write(to: file, options: .atomic)
  }

  private static func idOf(_ json: String) -> String? {
    guard let object = try? JSONSerialization.jsonObject(with: Data(json.utf8)) as? [String: Any]
    else { return nil }
    return object["id"] as? String
  }
}
