import Foundation
@testable import WatchCore

/// A state as the phone's `WatchState.toJson` writes it: incline press
/// with a warm-up and two working sets (RIR 2 on the second), then curls.
let phoneJSON = """
{"v":1,"type":"state","sentAt":"2026-12-09T17:00:00.000Z","today":null,
 "workout":{"id":"w1","name":"Push A","week":3,"startedAt":"2026-12-09T17:00:00.000Z",
  "finished":false,"unit":"kg","perKg":1.0,
  "current":{"exerciseKey":"d1.press/press","setType":"warmup","index":0},
  "exercises":[
   {"key":"d1.press/press","name":"Incline DB Press","skipped":false,
    "crownWeights":[0,10,20,30,32.5,35,40],
    "sets":[
     {"type":"warmup","index":0,"kind":"weight","suggested":{"weight":15,"reps":8},
      "last":null,"logged":null,"repsMin":8,"repsMax":8,"rest":30},
     {"type":"working","index":0,"kind":"weight","suggested":{"weight":32.5,"reps":8},
      "last":{"weight":30,"reps":9},"logged":null,"repsMin":6,"repsMax":8,"rest":120},
     {"type":"working","index":1,"kind":"weight","suggested":{"weight":32.5,"reps":7},
      "last":{"weight":30,"reps":7},"logged":null,"repsMin":6,"repsMax":8,"rir":2,"rest":120}]},
   {"key":"d1.curl/curl","name":"Curl","skipped":false,"crownWeights":[0,10,12,14],
    "sets":[
     {"type":"working","index":0,"kind":"weight","suggested":{"weight":12,"reps":10},
      "last":{"weight":12,"reps":10},"logged":null,"rest":0},
     {"type":"working","index":1,"kind":"weight","suggested":{"weight":12,"reps":9},
      "last":null,"logged":null,"rest":90}]}]}}
"""

func phoneView() -> WorkoutView { PhoneState.decode(phoneJSON)!.workout! }

let t0 = Date(timeIntervalSince1970: 1_797_000_000)

func ref(_ key: String, _ type: String, _ index: Int) -> SetRef {
  SetRef(exerciseKey: key, setType: type, index: index)
}

let press = "d1.press/press"
let curl = "d1.curl/curl"
