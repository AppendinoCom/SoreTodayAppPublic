Map<String, Object?> _exercise(String name, {List<String> alts = const []}) => {
  'exercise name': name,
  'muscle_group': 'Chest',
  'warm-up-sets': [
    {'reps': '8-10', 'intensity': 'light', 'rest-seconds': 15},
  ],
  'working-sets': [
    {'rep-range': '6-8', 'rir': 1, 'rest-seconds': 120},
  ],
  'last-intensity-technique': null,
  'last-intensity-sets': <Object?>[],
  'notes': '',
  'alternatives': [
    for (final alt in alts) {'name': alt, 'youtube url': 'https://v/$alt'},
  ],
};

Map<String, Object?> _set(
  String date, {
  String? session,
  int cycle = 1,
  String week = 'Week 1',
  String day = 'Day 1: A',
  String type = 'working',
  int index = 0,
  Object? weight = 50,
  Map<String, Object?> more = const {},
}) => {
  'date': date,
  'sessionId': ?session,
  'cycle': cycle,
  'week': week,
  'day': day,
  'setType': type,
  'setIndex': index,
  'weight': weight,
  'reps': 8,
  ...more,
};

/// A v2 export the way the cloud returns it: weeks and days out of order.
final Map<String, Object?> legacyExportFixture = {
  'programId': 'p',
  'cycleCount': 2,
  'program': {
    'program_name': 'P',
    'program_id': 'p',
    'weeks': {
      for (final week in ['Week 2', 'Week 1'])
        week: {
          'Day 2: B': [_exercise('Row')],
          'subtitle': 'Block',
          'Day 1: A': [
            _exercise('Press', alts: ['Dip']),
            _exercise('Curl'),
          ],
        },
    },
  },
  'logs': {
    'Press': [
      _set('2026-01-05T10:02:00Z', session: 's1', more: {'rir': 1}),
      _set('2026-01-05T10:00:00Z', session: 's1', type: 'warmup', weight: 20),
    ],
    'Curl': [
      _set('2026-01-05T10:30:00Z', weight: 'Z'),
      _set('2026-01-05T10:40:00Z', session: 's1b', index: 1, weight: 12),
      _set('2026-01-07T18:00:00Z', session: 's1c', index: 1, weight: 14),
    ],
    'Dip': [
      _set(
        '2026-01-05T10:05:00Z',
        session: 's2',
        cycle: 2,
        more: {
          'modifiedAt': '2026-03-02T09:00:00Z',
          'progressReferenceResetAt': '2026-03-01T00:00:00Z',
        },
      ),
    ],
    'Hammer': [
      _set('2026-03-09T09:00:00Z', session: 's3', cycle: 2, week: 'Week 2'),
    ],
  },
  'globalExerciseHistory': {
    'Press': [_set('2026-01-05T10:02:00Z', session: 's1')],
    'Row': [_set('2025-12-20T08:00:00Z', week: 'Week 2', day: 'Day 2: B')],
  },
  'completedDays': {
    'Week 1_Day 1: A': {
      'sessionId': 's1',
      'completedAt': '2026-01-05T11:00:00Z',
    },
    'Cycle 2_Week 1_Day 1: A': {
      'sessionId': 's2',
      'completedAt': '2026-03-02T10:00:00Z',
    },
  },
  'exerciseNotes': {
    'Press': [
      {
        'text': 'L3, ski handle',
        'date': '2026-01-05T10:10:00Z',
        'week': 'Week 1',
        'day': 'Day 1: A',
        'cycle': 1,
      },
    ],
  },
  'exerciseAlternatives': {
    'Press': {
      'changes': [
        {
          'alternative': {'name': 'Dip', 'youtube url': 'https://v/Dip'},
          'appliedFromCycle': 2,
          'appliedFromWeek': 'Week 1',
          'appliedFromDay': 'Day 1: A',
        },
      ],
    },
    'Curl': {
      'changes': [
        {
          'alternative': {
            'name': 'Hammer',
            'isCustom': true,
            'customExercise': {
              'exercise name': 'Hammer',
              'muscle_group': 'Biceps',
              'warm-up-sets': <Object?>[],
              'working-sets': [
                {'rep-range': '10-12', 'rir': 0, 'rest-seconds': 60},
              ],
              'last-intensity-sets': <Object?>[],
              'rest': '1 min',
            },
          },
          'appliedFromCycle': 2,
          'appliedFromWeek': 'Week 2',
          'appliedFromDay': 'Day 1: A',
        },
        {
          'alternative': null,
          'appliedFromCycle': 3,
          'appliedFromWeek': 'Week 1',
          'appliedFromDay': 'Day 1: A',
        },
      ],
    },
  },
};
