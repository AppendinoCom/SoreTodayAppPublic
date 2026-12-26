import 'package:flutter_test/flutter_test.dart';
import 'package:soretoday/domain/gym/equipment_items.dart';
import 'package:soretoday/domain/gym/gym.dart';
import 'package:soretoday/domain/gym/gym_band_edit.dart';

void main() {
  const bands = [
    GymBand(color: '#D94141', name: 'Light', minKg: 7, maxKg: 16),
    GymBand(color: '#2B2B2B', minKg: 20, maxKg: 20, count: 2),
    GymBand(color: '#3E9B4F'),
  ];

  test('bands go to JSON and back, lightest first', () {
    const weights = GymWeights(bands: bands);
    final json = weights.toJson();
    expect(json['bands'], [
      {'color': '#D94141', 'name': 'Light', 'minKg': 7.0, 'maxKg': 16.0},
      {'color': '#2B2B2B', 'minKg': 20.0, 'maxKg': 20.0, 'count': 2},
      {'color': '#3E9B4F'},
    ]);
    expect(GymWeights.fromJson(json), weights);
    final gym = Gym(id: 'g', name: 'Home', weights: weights);
    expect(Gym.fromJson(gym.toJson()).weights.bandList, bands);
  });

  test('a gym with bands ticked but none listed has bands unknown', () {
    final gym = Gym.fromJson({
      'id': 'g',
      'name': 'Home',
      'equipment': [GymItem.pullUpBands],
    });
    expect(gym.has(GymItem.pullUpBands), isTrue);
    expect(gym.weights.bands, isNull);
    expect(gym.weights.bandList, isEmpty);
    expect(gym.weights.isUnsaid, isTrue);
    // An emptied list is the same as none listed.
    expect(withBands(GymWeights.unsaid, const []).isUnsaid, isTrue);
  });

  test('a stored band without a colour is left out; a range keeps order', () {
    final read = bandsFromJson([
      {'name': 'no colour'},
      {'color': '#3c6fd1', 'minKg': 30, 'maxKg': 10, 'count': 99},
      {'color': '#D94141', 'maxKg': 12},
    ])!;
    expect(read, hasLength(2));
    expect(read.first.color, '#3C6FD1');
    expect(read.first.count, maxBandCount);
    expect(read.last.minKg, 12);
    expect(read.last.maxKg, 12);
    final swapped = read.first.copyWith(minKg: () => 30, maxKg: () => 10);
    expect((swapped.minKg, swapped.maxKg), (10, 30));
  });

  test('a band reads by its name, else its colour; twins are numbered', () {
    expect(bands.first.label, 'Light');
    expect(bands[2].label, 'Green');
    expect(
      bandLabels(const [GymBand(color: '#D94141'), GymBand(color: '#D94141')]),
      ['Red', 'Red 2'],
    );
  });

  test('edits: add, move, remove and sort by resistance', () {
    final added = addedBand(bands);
    expect(added.last.color, isNot(anyOf('#D94141', '#2B2B2B', '#3E9B4F')));
    expect(movedBand(bands, 0, 2).map((b) => b.color).toList(), [
      '#2B2B2B',
      '#3E9B4F',
      '#D94141',
    ]);
    expect(removedBand(bands, 1), hasLength(2));
    final sorted = sortedByStrength([bands[2], bands[1], bands[0]]);
    expect(sorted.map((b) => b.label).toList(), ['Light', 'Black', 'Green']);
  });

  test('band items carry band weights in the catalogue', () {
    expect(bandStarter(BandStarter.powerBands).first.minKg, 2);
    expect(
      bandStarter(BandStarter.miniBands).every((b) => !b.hasStrength),
      isTrue,
    );
  });
}
