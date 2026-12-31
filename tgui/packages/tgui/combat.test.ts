import { describe, it } from 'vitest';

import {
  activity,
  AttackSample,
  busiestLevel,
  currentPeriod,
  FightMinute,
  matchesFight,
  minuteBars,
  minuteSummary,
  pixel,
} from './interfaces/AdminTools/combat';

const map = {
  z: 2,
  name: 'Ground',
  image: '',
  width: 200,
  height: 300,
  x_offset: 6,
  y_offset: -4,
};
const recent = { from: 60, to: 0 };
const ids = new Set([1, 2]);

describe('Combat Overview', () => {
  it('combines exact accounts with regular words and fight IDs', ({
    expect,
  }) => {
    const fight = { id: 8, accounts: ['reed', 'jack'] };
    expect(matchesFight(fight, 'reeds hall', ['@reed', 'hall', '#8'])).toBe(
      true,
    );
    expect(matchesFight(fight, 'reeds hall', ['@reeds'])).toBe(false);
    expect(matchesFight(fight, 'reeds hall', ['@ree'])).toBe(false);
    expect(matchesFight(fight, 'reeds hall', [])).toBe(true);
  });

  it('moves pins and counts only events in clicked minutes, including death-only minutes', ({
    expect,
  }) => {
    const events: FightMinute[] = [
      [2, 5, 0, 1, 11, 3, 'Hall'],
      [4, 0, 1, 0, 22, 4, 'West'],
    ];
    expect(minuteSummary(events, { first: 2, end: 3 })).toMatchObject({
      attacks: 5,
      deaths: 0,
      own_side_attacks: 1,
      x: 11,
      area: 'Hall',
    });
    expect(minuteSummary(events, { first: 3, end: 4 })).toBeNull();
    expect(minuteSummary(events, { first: 4, end: 5 })).toMatchObject({
      attacks: 0,
      deaths: 1,
      x: 22,
      area: 'West',
    });
    expect(minuteSummary(events, { first: 2, end: 5 })).toMatchObject({
      attacks: 5,
      deaths: 1,
      x: 22,
    });
  });

  it('uses the newest fight at a tile and the newest time in its neighbourhood', ({
    expect,
  }) => {
    const rows: AttackSample[] = [
      [2, 10, 20, 900, 'Hall'],
      [1, 10, 20, 800, 'Hall'],
      [1, 16, 26, 990, 'East'],
      [1, 3, 20, 999, 'West'],
    ];
    const { peaks, total } = activity(rows, ids, 1000, recent);
    expect(total).toBe(4);
    expect(peaks[0]).toMatchObject({
      id: 2,
      x: 10,
      y: 20,
      hits: 2,
      nearby: 3,
      ago: 10,
      latest: 1,
    });
  });

  it('ranks at most three non-overlapping neighbourhoods', ({ expect }) => {
    const rows: AttackSample[] = [5, 5, 17, 30, 44, 44, 44, 60].map((x) => [
      1,
      x,
      8,
      900,
      'Hall',
    ]);
    expect(activity(rows, ids, 1000, recent).peaks.map((p) => p.x)).toEqual([
      44, 5, 30,
    ]);
  });

  it('excludes hidden fights and counts a minute boundary only once', ({
    expect,
  }) => {
    const rows: AttackSample[] = [
      [1, 1, 1, 400, 'A'],
      [2, 2, 2, 399, 'B'],
      [3, 1, 1, 500, 'A'],
      [1, 1, 1, 1000, 'A'],
    ];
    expect(activity(rows, ids, 1000, recent).total).toBe(2);
    expect(activity(rows, ids, 1000, { from: 120, to: 60 }).total).toBe(1);
  });

  it('keeps a selected minute fixed and lets recent presets roll forward', ({
    expect,
  }) => {
    expect(currentPeriod({ ...recent, anchor: 100 }, 110)).toEqual({
      from: 70,
      to: 10,
    });
    expect(currentPeriod(recent, 110)).toEqual(recent);
  });

  it('picks the busiest mapped level for this interval and falls back to summaries', ({
    expect,
  }) => {
    const maps = [map, { ...map, z: 3 }];
    const fights = [
      { id: 1, z: 2, attacks: 99 },
      { id: 2, z: 3, attacks: 1 },
    ];
    const rows: AttackSample[] = [
      [1, 1, 1, 399, 'A'],
      [2, 1, 1, 999, 'B'],
    ];
    expect(busiestLevel(maps, fights, rows, 1000, recent).z).toBe(3);
    expect(busiestLevel(maps, fights, [], 1000, recent).z).toBe(2);
  });

  it('limits round bars to the visible minutes, including empty minutes', ({
    expect,
  }) => {
    const minutes: [number, number][] = Array.from({ length: 25 }, (_, i) => [
      i,
      0,
    ]);
    const bars = minuteBars(minutes, 1530, { from: 300, to: 0 });
    expect(bars.map((b) => b.attacks)).toEqual([20, 21, 22, 23, 24, 0]);
    expect(
      minuteBars(minutes, 1540, { from: 160, to: 100 }).map((b) => b.attacks),
    ).toEqual([23]);
    expect(
      minuteBars([], 7200, { from: Infinity, to: 0 }).length,
    ).toBeLessThanOrEqual(60);
  });

  it('centres a tile on the minimap with offsets and inverted Y', ({
    expect,
  }) => {
    expect(pixel(map, 3, 9)).toEqual({ x: 11, y: 287 });
  });
});
