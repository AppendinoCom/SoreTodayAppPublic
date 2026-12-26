/// The pages of the Wellness guide (docs/WELLNESS.md §10.2), in order.
enum GuidePage {
  /// What you get: *Turn on Wellness* or *Not now*.
  whatYouGet,

  /// Connect Apple Health / Health Connect, or *Skip*.
  connect,

  /// Check in each morning: *Turn on* or *Skip*.
  checkIn,

  /// Wellness is on, with what was chosen, and where to change it.
  done,
}

/// Where the lifter is in the guide and what they chose. No Flutter, no
/// I/O: the screen does what each step asks.
class GuideFlow {
  const GuideFlow({
    required this.canConnect,
    this.page = GuidePage.whatYouGet,
    this.connected = false,
    this.checkIn = false,
  });

  /// Whether the phone has a health store to connect; without one the
  /// connect page is left out.
  final bool canConnect;
  final GuidePage page;

  /// The health store was connected (or already was) on the way.
  final bool connected;

  /// The daily check-in was turned on.
  final bool checkIn;

  List<GuidePage> get pages => [
    GuidePage.whatYouGet,
    if (canConnect) GuidePage.connect,
    GuidePage.checkIn,
    GuidePage.done,
  ];

  /// How far along, for the progress bar: 1 on the first page.
  int get position => pages.indexOf(page) + 1;
  int get count => pages.length;

  bool get isFirst => page == GuidePage.whatYouGet;
  bool get isDone => page == GuidePage.done;

  GuideFlow _at(GuidePage page) => GuideFlow(
    canConnect: canConnect,
    page: page,
    connected: connected,
    checkIn: checkIn,
  );

  /// The next page; the last stays.
  GuideFlow next() {
    final index = pages.indexOf(page);
    return index + 1 < pages.length ? _at(pages[index + 1]) : this;
  }

  /// The page before; the first stays.
  GuideFlow back() {
    final index = pages.indexOf(page);
    return index > 0 ? _at(pages[index - 1]) : this;
  }

  /// Moves on with the health store connected or not.
  GuideFlow afterConnect({required bool connected}) => GuideFlow(
    canConnect: canConnect,
    page: page,
    connected: connected,
    checkIn: checkIn,
  ).next();

  /// Moves on with the daily check-in on or not.
  GuideFlow afterCheckIn({required bool on}) => GuideFlow(
    canConnect: canConnect,
    page: page,
    connected: connected,
    checkIn: on,
  ).next();
}
