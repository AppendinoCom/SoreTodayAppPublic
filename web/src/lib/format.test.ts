import { describe, expect, it } from 'vitest';
import {
  addDays,
  dayString,
  formatDuration,
  formatMinutes,
  formatNumber,
  formatPastDay,
  fromLocalInput,
  minutesLabel,
  parseDay,
  startOfWeek,
  toLocalInput,
  weekDays,
} from './format';

describe('a number', () => {
  it('has no sign when it rounds to nothing', () => {
    expect(formatNumber(-0.04)).toBe('0');
    expect(formatNumber(-0.4, 0)).toBe('0');
    expect(formatNumber(-0.06)).toBe('-0.1');
  });
});

describe('calendar days', () => {
  it('parses a day as local midnight and formats it back unchanged', () => {
    const day = parseDay('2026-12-18');
    expect(day.getFullYear()).toBe(2026);
    expect(day.getMonth()).toBe(11);
    expect(day.getDate()).toBe(18);
    expect(dayString(day)).toBe('2026-12-18');
  });

  it('says the year of a day of another one only', () => {
    expect(formatPastDay('2026-01-02', '2026-12-23')).toBe('Fri, Jan 2');
    expect(formatPastDay('2025-12-31', '2026-01-01')).toBe('Wed, Dec 31, 2025');
  });

  it('moves across month boundaries and finds the Monday of a week', () => {
    expect(addDays('2026-12-31', 1)).toBe('2027-01-01');
    expect(addDays('2026-03-01', -1)).toBe('2026-02-28');
    expect(startOfWeek('2026-12-18')).toBe('2026-12-14');
    expect(startOfWeek('2026-12-14')).toBe('2026-12-14');
    expect(startOfWeek('2026-12-20')).toBe('2026-12-14');
    expect(weekDays('2026-12-14')).toEqual([
      '2026-12-14',
      '2026-12-15',
      '2026-12-16',
      '2026-12-17',
      '2026-12-18',
      '2026-12-19',
      '2026-12-20',
    ]);
  });
});

describe('durations and instants', () => {
  it('formats workout length and session minutes', () => {
    expect(formatDuration('2026-12-18T10:00:00Z', null)).toBe('in progress');
    expect(formatDuration('2026-12-18T10:00:00Z', '2026-12-18T10:45:00Z')).toBe('45 min');
    expect(formatDuration('2026-12-18T10:00:00Z', '2026-12-18T12:00:00Z')).toBe('2 h');
    expect(formatDuration('2026-12-18T10:00:00Z', '2026-12-18T11:30:00Z')).toBe('1 h 30 min');
    expect(formatMinutes(45)).toBe('45 min');
    expect(formatMinutes(90)).toBe('1 h 30 min');
    expect(formatMinutes(120)).toBe('2 h');
  });

  it('shows a workout in whole minutes, a shorter one as one minute', () => {
    expect([55, 60, 119, 3599, 3900].map(minutesLabel)).toEqual([
      ...['1 min', '1 min', '1 min', '59 min', '1 h 05 min'],
    ]);
    expect(minutesLabel(null)).toBeNull();
  });

  it('round-trips an instant through a datetime-local input', () => {
    const instant = '2026-12-18T10:15:00.000Z';
    expect(fromLocalInput(toLocalInput(instant))).toBe(instant);
    expect(toLocalInput(null)).toBe('');
  });
});
