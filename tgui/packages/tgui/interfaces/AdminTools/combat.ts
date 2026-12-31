/** One logged attack attempt. Times in this wire format are BYOND deciseconds. */
export type AttackSample = [number, number, number, number, string];

export type TargetTile = {
  x: number;
  y: number;
  area: string;
  id: number;
  ago: number;
  hits: number;
  nearby: number;
  latest: number;
};

export type Period = { from: number; to: number; anchor?: number };

export const RADIUS = 6;

/** Keep a clicked minute fixed to the round clock as fresh data arrives. */
export function currentPeriod(period: Period, elapsed: number) {
  const shift = period.anchor === undefined ? 0 : elapsed - period.anchor;
  return { from: period.from + shift, to: period.to + shift };
}

/** Each bucket covers an entire round minute, even at the range edges. */
export function minuteBars(
  minutes: [number, number][],
  elapsed: number,
  period: Period,
) {
  const start = Math.max(0, Math.floor((elapsed - period.from) / 60));
  const end = Math.max(
    start + 1,
    period.to === 0
      ? Math.floor(elapsed / 60) + 1
      : Math.ceil((elapsed - period.to) / 60),
  );
  const step = Math.ceil((end - start) / 60);
  return Array.from({ length: Math.ceil((end - start) / step) }, (_, index) => {
    const first = start + index * step;
    const last = Math.min(first + step, end);
    const part = minutes.slice(first, last);
    return {
      from: elapsed - first * 60,
      to: Math.max(0, elapsed - last * 60),
      attacks: part.reduce((sum, minute) => sum + minute[0], 0),
      deaths: part.reduce((sum, minute) => sum + minute[1], 0),
    };
  });
}

function inPeriod(ago: number, period: Period) {
  return ago <= period.from && (period.to === 0 || ago > period.to);
}

/** Use summary totals only when the selected interval has no surviving samples. */
export function busiestLevel(
  maps: MapPicture[],
  fights: { id: number; z?: number; attacks: number }[],
  samples: AttackSample[],
  now: number,
  period: Period,
) {
  const levels = new Map(fights.map((f) => [f.id, f.z]));
  const counts = new Map<number, number>();
  for (const [id, , , time] of samples) {
    const z = levels.get(id);
    if (z && inPeriod((now - time) / 10, period)) {
      counts.set(z, (counts.get(z) || 0) + 1);
    }
  }
  if (!counts.size) {
    for (const { z, attacks } of fights) {
      if (z) counts.set(z, (counts.get(z) || 0) + attacks);
    }
  }
  return maps
    .slice()
    .sort((a, b) => (counts.get(b.z) || 0) - (counts.get(a.z) || 0))[0];
}

/** Filter to one level's visible fight IDs before grouping repeated attacks. */
export function activity(
  samples: AttackSample[],
  ids: Set<number>,
  now: number,
  period: Period,
) {
  const tiles = new Map<number, TargetTile>();
  let total = 0;
  for (const [id, x, y, time, area] of samples) {
    const ago = (now - time) / 10;
    if (!ids.has(id) || !inPeriod(ago, period)) {
      continue;
    }
    total++;
    const key = x * 65536 + y;
    const tile = tiles.get(key);
    if (!tile) {
      tiles.set(key, { id, x, y, area, ago, hits: 1, nearby: 0, latest: ago });
      continue;
    }
    tile.hits++;
    if (ago < tile.ago) {
      tile.id = id;
      tile.ago = ago;
      tile.area = area;
    }
  }
  // Only real target tiles are candidates. Count each 13x13 neighbourhood
  // once and suppress overlapping runners-up from the same firefight.
  const points = Array.from(tiles.values());
  for (const tile of points) {
    for (let x = tile.x - RADIUS; x <= tile.x + RADIUS; x++) {
      for (let y = tile.y - RADIUS; y <= tile.y + RADIUS; y++) {
        const adjacent = tiles.get(x * 65536 + y);
        if (adjacent) {
          tile.nearby += adjacent.hits;
          tile.latest = Math.min(tile.latest, adjacent.ago);
        }
      }
    }
  }
  points.sort(
    (a, b) => b.nearby - a.nearby || b.hits - a.hits || a.ago - b.ago,
  );
  const peaks: TargetTile[] = [];
  for (const point of points) {
    if (
      peaks.every(
        (p) =>
          Math.max(Math.abs(p.x - point.x), Math.abs(p.y - point.y)) >
          RADIUS * 2,
      )
    ) {
      peaks.push(point);
      if (peaks.length === 3) break;
    }
  }
  return { points, peaks, total };
}

export type MapPicture = {
  z: number;
  name: string;
  image: string;
  width: number;
  height: number;
  x_offset: number;
  y_offset: number;
};

/** BYOND minimaps have two pixels per tile, measured from bottom left. */
export const pixel = (map: MapPicture, x: number, y: number) => ({
  x: x * 2 - 1 + map.x_offset,
  y: map.height - (y * 2 - 1 + map.y_offset),
});

/** Paint at native map resolution so dragging and zooming only transform the canvas. */
export function drawHeat(
  canvas: HTMLCanvasElement,
  map: MapPicture,
  points: TargetTile[],
) {
  const ctx = canvas.getContext('2d');
  if (!ctx) return;
  const { width, height } = map;
  ctx.clearRect(0, 0, width, height);
  if (!points.length) return;
  const density = new Float32Array(width * height);
  const radius = 2 * RADIUS;
  let peak = 0;
  for (const tile of points) {
    const p = pixel(map, tile.x, tile.y);
    for (
      let y = Math.max(0, p.y - radius);
      y <= Math.min(height - 1, p.y + radius);
      y++
    ) {
      for (
        let x = Math.max(0, p.x - radius);
        x <= Math.min(width - 1, p.x + radius);
        x++
      ) {
        const falloff = 1 - ((x - p.x) ** 2 + (y - p.y) ** 2) / radius ** 2;
        if (falloff <= 0) continue;
        const i = y * width + x;
        density[i] += tile.hits * falloff ** 2;
        peak = Math.max(peak, density[i]);
      }
    }
  }
  const image = ctx.createImageData(width, height);
  const rgba = image.data;
  for (let i = 0; i < density.length; i++) {
    if (!density[i]) continue;
    const t = Math.sqrt(density[i] / peak);
    rgba[i * 4] = 240 + 55 * t;
    rgba[i * 4 + 1] = 36 + 305 * t ** 1.6;
    rgba[i * 4 + 2] = 56 * (1 - t) + 166 * t ** 6;
    rgba[i * 4 + 3] = Math.min(130, t * 305);
  }
  ctx.putImageData(image, 0, 0);
}

// Sparse round minutes. See /datum/fight/proc/record_minute.
export type FightMinute = [
  minute: number,
  attacks: number,
  deaths: number,
  friendly: number,
  x: number,
  y: number,
  area: string,
];

export function matchesFight(
  fight: { id: number; accounts: string[] },
  text: string,
  words: string[],
) {
  return words.every((word) => {
    if (word.startsWith('@')) return fight.accounts.includes(word.slice(1));
    if (/^#\d+$/.test(word)) return word === '#' + fight.id;
    return text.includes(word);
  });
}

export type MinuteRange = { first: number; end: number };

export function minuteSummary(activity: FightMinute[], range: MinuteRange) {
  let attacks = 0;
  let deaths = 0;
  let friendly = 0;
  let last: FightMinute | undefined;
  for (const entry of activity) {
    if (entry[0] < range.first || entry[0] >= range.end) continue;
    attacks += entry[1];
    deaths += entry[2];
    friendly += entry[3];
    last = entry;
  }
  if (!last) return null;
  return {
    attacks,
    deaths,
    own_side_attacks: friendly,
    x: last[4],
    y: last[5],
    area: last[6],
  };
}
