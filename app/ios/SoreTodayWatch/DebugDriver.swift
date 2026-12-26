#if DEBUG
  import Foundation

  /// Drives the watch app in the simulator, which takes no taps from the
  /// command line: launched with `SIMCTL_CHILD_WATCH_DRIVER=<host file>`,
  /// it reads one command per line from that file (done, skip, last,
  /// suggested, aside, phone, focus reps, focus weight, reps <n>, kg <kg>, load <label>,
  /// ok, back, rest, next, end, save, start, warmups, skipex, addset, effort <n>, timer, extend <s>,
  /// jump <exercise key>, swap <exercise id>, state <host file with a
  /// phone state>, strap <bpm>)
  /// and writes what is on screen to `<file>.status`. Debug builds only.
  @MainActor
  enum DebugDriver {
    private static var handled = 0

    static func startIfAsked(_ store: WatchStore) {
      guard let path = ProcessInfo.processInfo.environment["WATCH_DRIVER"] else { return }
      Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { _ in
        Task { @MainActor in poll(path, store) }
      }
    }

    private static func poll(_ path: String, _ store: WatchStore) {
      let text = (try? String(contentsOfFile: path, encoding: .utf8)) ?? ""
      let lines = text.split(separator: "\n").map(String.init)
      while handled < lines.count {
        run(lines[handled], store)
        handled += 1
      }
      try? status(store).write(toFile: path + ".status", atomically: true, encoding: .utf8)
    }

    private static func run(_ line: String, _ store: WatchStore) {
      let parts = line.split(separator: " ").map(String.init)
      let number = parts.count > 1 ? Int(parts[1]) ?? 0 : 0
      switch parts.first {
      case "done": store.done()
      case "page":
        let names: [String: WorkoutPage] = [
          "detail": .detail, "main": .main, "stats": .stats, "media": .media,
        ]
        store.page = names[parts.count > 1 ? String(parts[1]) : ""] ?? .main
      case "skip": store.skipSet()
      case "focus": store.focusWheel(parts.last == "weight" ? .weight : .reps)
      case "last": store.chooseStart(.last)
      case "suggested": store.chooseStart(.suggested)
      case "aside": store.setEnteredAside()
      case "phone": store.useEntered()
      case "ok": store.confirmFinish()
      case "back": store.cancelFinish()
      case "reps": store.pickReps(number)
      case "kg": store.pickWeight(Double(parts.count > 1 ? parts[1] : "") ?? 0)
      case "load": store.pickChoice(parts.dropFirst().joined(separator: " "))
      case "rest": store.endRest()
      case "warmups": store.warmupsDone()
      case "skipex": store.skipExercise()
      case "addset": store.addSet()
      case "effort": store.setEffort(number)
      case "timer": store.startTimer()
      case "extend": store.extendRest(by: number)
      case "jump": store.jump(to: parts.dropFirst().joined(separator: " "))
      case "swap": store.swap(to: parts.dropFirst().joined(separator: " "))
      case "next": store.startNextExercise()
      case "end": store.showSummary()
      case "save": store.save()
      case "start": store.requestStart()
      case "alone": if let preview = store.preview { store.startAlone(from: preview) }
      case "cstart": store.startCardio(location: parts.count > 1 ? String(parts[1]) : "indoor")
      case "cnext": store.nextSegment()
      case "cpause": store.pauseCardio()
      case "cresume": store.resumeCardio()
      case "cend": store.endCardio()
      case "cfeel": store.completeCardio(effort: number == 0 ? nil : number)
      case "cdone": store.closeCardioSummary()
      case "strap": store.strap = (number, "Test strap", Date())
      case "state":
        // A phone state from a host file, as if the phone had sent it.
        let file = parts.dropFirst().joined(separator: " ")
        if let json = try? String(contentsOfFile: file, encoding: .utf8) { store.receive(json) }
      default: break
      }
    }

    private static func status(_ store: WatchStore) -> String {
      guard let flow = store.finishedFlow ?? store.flow else {
        return "start today=\(store.today?.name ?? "-") phone=\(store.phoneSeen) reachable=\(store.phoneReachable) preview=\(store.preview?.exercises.count ?? 0)\n"
      }
      let shown = flow.shownValues.map { Display.short($0, perKg: flow.view.perKg) } ?? "-"
      return """
        workout=\(flow.view.id) phase=\(flow.phase) finished=\(store.finishedFlow != nil)
        exercise=\(flow.currentExercise?.name ?? "-") key=\(flow.cursor?.exerciseKey ?? "-") tag=\(flow.supersetTag ?? "-") subs=\(flow.currentExercise?.substitutes.map(\.id).joined(separator: ",") ?? "") set=\(flow.cursor.map { "\($0.setType)#\($0.index)" } ?? "-")
        shown=\(shown) focus=\(flow.focus) health=\(store.health.isRunning)
        start=\(flow.startChoice.map { "\($0.picked) both=\($0.offersBoth) same=\($0.isSame) entered=\($0.usesEntered) aside=\($0.enteredAside)" } ?? "-") wheels=\(flow.finishWheels.map { "reps:\($0.reps?.count ?? 0) kg:\($0.weights?.count ?? 0) load:\($0.choices?.count ?? 0)" } ?? "-")
        cardio=\(store.cardio.map { "\($0.index + 1)/\($0.segments.count) \($0.current?.title ?? "-") hr=\($0.heartRate ?? 0) zone=\($0.currentZone ?? 0) paused=\($0.isPaused)" } ?? "-") feel=\(store.asksCardioEffort) summary=\(store.cardioSummary != nil) cardioInfo=\(flow.currentExercise?.cardio.map { "\($0.activity)/\($0.location)" } ?? "-")
        alert=\(store.phaseAlert.map { "\($0.index) played=\($0.played)" } ?? "-") card=\(store.cardioCard ?? "-")
        page=\(store.page) stats=\(flow.statsLine.sets.map { "\($0.done)/\($0.total)" } ?? "-") vol=\(flow.statsLine.volumeKg ?? 0)
        local=\(store.localWorkoutId ?? "-") reachable=\(store.phoneReachable)
        keys=\(flow.view.exercises.map { "\($0.key):\($0.sets.count)" }.joined(separator: ","))

        """
    }
  }
#endif
