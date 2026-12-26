import XCTest
@testable import WatchCore

final class GuidedTargetTests: XCTestCase {
  let zones = HeartZones(lowers: [118, 136, 154, 172])

  func guided(_ zone: Int, _ zoneTo: Int?, kind: String = "steady") -> CardioSegmentPlan {
    CardioSegmentPlan(
      ref: ref("bike", "working", 0), kind: kind, seconds: 600, zone: zone, zoneTo: zoneTo,
      guide: "endurance")
  }

  func testASegmentDecodesItsSpanAndGuideAndOldOnesStillDecode() throws {
    let json = #"{"kind":"steady","zone":2,"zoneTo":3,"guide":"endurance"}"#
    let view = try JSONDecoder().decode(SegmentView.self, from: Data(json.utf8))
    XCTAssertEqual(view.zoneTo, 3)
    XCTAssertEqual(view.guide, "endurance")
    let old = try JSONDecoder().decode(
      SegmentView.self, from: Data(#"{"kind":"work","zone":4,"future":true}"#.utf8))
    XCTAssertNil(old.zoneTo)
    XCTAssertNil(old.guide)
    XCTAssertEqual(old.zone, 4)
  }

  func testTheSpanNeverGoesBelowTheZoneOrAboveFive() {
    XCTAssertEqual(guided(2, 3).zoneSpan, 2...3)
    XCTAssertEqual(guided(3, 1).zoneSpan, 3...3)
    XCTAssertEqual(guided(4, 9).zoneSpan, 4...5)
    XCTAssertEqual(guided(2, nil).zoneSpan, 2...2)
  }

  func testTheLabelFollowsThePhoneRules() {
    XCTAssertEqual(GuidedTarget(span: 2...2, zones: zones).label, "118–135 bpm")
    XCTAssertEqual(GuidedTarget(span: 1...2, zones: zones).label, "Up to 135 bpm")
    XCTAssertEqual(GuidedTarget(span: 4...5, zones: zones).label, "154 bpm and up")
    XCTAssertEqual(GuidedTarget(span: 2...3, zones: zones).label, "118–153 bpm")
    XCTAssertEqual(GuidedTarget(span: 2...2, zones: nil).label, "You can speak in full sentences")
    XCTAssertEqual(GuidedTarget(span: 3...4, zones: nil).label, "Only a few words at a time")
  }

  func testThePositionAgainstTheRange() {
    let target = GuidedTarget(span: 2...3, zones: zones)
    XCTAssertEqual(target.position(of: 110), .below)
    XCTAssertEqual(target.position(of: 118), .inside)
    XCTAssertEqual(target.position(of: 153), .inside)
    XCTAssertEqual(target.position(of: 154), .above)
    XCTAssertNil(target.position(of: nil))
    XCTAssertNil(GuidedTarget(span: 2...3, zones: nil).position(of: 140))
  }

  func testOnlyGuidedSegmentsHaveATarget() {
    var plain = guided(2, 3)
    plain.guide = nil
    XCTAssertNil(GuidedTarget(segment: plain, zones: zones))
    XCTAssertEqual(GuidedTarget(segment: guided(2, 3), zones: zones)?.span, 2...3)
    let flow = CardioFlow(segments: [guided(2, 3)], zones: zones, now: t0)
    XCTAssertEqual(flow.guidedTarget?.label, "118–153 bpm")
  }

  func testTheAlertStaysQuietInsideTheSpanAndNamesTheNearEnd() {
    var flow = CardioFlow(segments: [guided(2, 3)], zones: zones, now: t0)
    XCTAssertEqual(flow.update(now: t0 + 70, heartRate: 150), [])
    XCTAssertEqual(flow.update(now: t0 + 95, heartRate: 150), [], "zone 3 is in the span")
    XCTAssertEqual(flow.update(now: t0 + 100, heartRate: 160), [])
    XCTAssertEqual(
      flow.update(now: t0 + 121, heartRate: 160), [.outOfZone(above: true, zone: 3)])
    var low = CardioFlow(segments: [guided(2, 3)], zones: zones, now: t0)
    _ = low.update(now: t0 + 70, heartRate: 100)
    XCTAssertEqual(low.update(now: t0 + 91, heartRate: 100), [.outOfZone(above: false, zone: 2)])
  }
}
