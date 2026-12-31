import { MouseEvent, useEffect, useMemo, useRef, useState } from 'react';
import {
  Box,
  Button,
  Icon,
  Input,
  NoticeBox,
  Section,
  Stack,
  Table,
  Tooltip,
} from 'tgui-core/components';

import { useBackend } from '../backend';
import { Window } from '../layouts';
import {
  activity,
  AttackSample,
  busiestLevel,
  currentPeriod,
  drawHeat,
  FightMinute,
  MapPicture,
  matchesFight,
  minuteBars,
  MinuteRange,
  minuteSummary,
  Period,
  pixel,
} from './AdminTools/combat';
import {
  AdminWindowControls,
  AdminWindowData,
  clockTime,
  DANGER,
  duration,
  MUTED,
  Place,
  PlaceButton,
  plain,
  useAdminSize,
  WARNING,
} from './AdminTools/common';

type Fight = Place & {
  id: number;
  started_ago: number;
  ended_ago: number;
  ongoing: boolean;
  attacks: number;
  own_side_attacks: number;
  deaths: number;
  has_players: boolean;
  sides: Record<string, number>;
  search: string;
  accounts: string[];
  activity: FightMinute[];
  sliced?: boolean;
};

type Fighter = {
  id: string;
  name: string;
  ckey?: string;
  key?: string;
  role: string;
  faction?: string;
  dealt: number;
  taken: number;
  health_first?: number;
  health_last?: number;
  fate?: string;
  body_id?: string;
};

type FightDetails = Fight & {
  fighters: Fighter[];
  lines: {
    from: string;
    to: string;
    weapon?: string;
    verb: string;
    hits: number;
    misses: number;
    own_side: boolean;
    first_ago: number;
    last_ago: number;
  }[];
  moments: (Place & { ago: number; kind: string; text: string })[];
  areas: Record<string, number>;
};

type Data = AdminWindowData & {
  search_text?: string;
  search_revision: number;
  now: number;
  show_heat: boolean;
  samples?: AttackSample[];
  oldest_sample?: number;
  maps?: MapPicture[];
  fights: Fight[];
  selected?: FightDetails;
  players_only: boolean;
  round_seconds?: number;
  explosions: (Place & { ago: number; text: string })[];
};

/** One hue for how much fighting there was. */
const FIGHT_COLOR = '#ff9d2e';

const PERIODS: [string, number][] = [
  ['Last 5 minutes', 300],
  ['15 minutes', 900],
  ['30 minutes', 1800],
  ['Whole round', Infinity],
];

const RANK_COLORS = ['#ffe38c', '#ffab61', '#ff8467'];

const count = (amount: number, one: string, many = `${one}s`) =>
  `${amount} ${amount === 1 ? one : many}`;

const describeSides = (sides: Record<string, number>) =>
  Object.entries(sides)
    .sort((a, b) => b[1] - a[1])
    .map(([side, amount]) => `${amount} ${plain(side)}`)
    .join(' vs ');

export const AdminCombatOverview = () => {
  const { width, height } = useAdminSize();
  const small = width < 780;
  const [showMap, setShowMap] = useState(true);
  const mapSize = Math.max(
    240,
    Math.min(
      500,
      height - 305,
      small ? width - 58 : Math.floor(width * 0.46) - 32,
    ),
  );

  const { act, data } = useBackend<Data>();
  const {
    fights = [],
    selected,
    explosions = [],
    maps = [],
    samples = [],
    now,
  } = data;
  const elapsed = data.round_seconds ?? 0;
  const [slice, setSlice] = useState<MinuteRange | null>(null);
  const [range, setPeriod] = useState<Period>({
    from: data.search_text ? Infinity : 300,
    to: 0,
  });
  const period = slice
    ? {
        from: elapsed - slice.first * 60,
        to: Math.max(0, elapsed - slice.end * 60),
      }
    : currentPeriod(range, elapsed);
  const [search, setSearch] = useState(data.search_text ?? '');
  const [deadly, setDeadly] = useState(false);
  const [ownSide, setOwnSide] = useState(false);
  const [live, setLive] = useState(false);
  const [sortBySize, setSortBySize] = useState(false);
  const heat = !!data.show_heat;
  const setHeat = (enabled: boolean) => act('set_heat', { enabled });
  const [showBlasts, setShowBlasts] = useState(true);
  const [level, setLevel] = useState<number | null>(null);
  const [hover, setHover] = useState<number | null>(null);
  const candidates = useMemo(() => {
    const words = search.toLowerCase().split(/\s+/).filter(Boolean);
    return fights.filter(
      (fight) =>
        (!live || fight.ongoing) &&
        (!deadly || fight.deaths) &&
        (!ownSide || fight.own_side_attacks) &&
        (!words.length ||
          matchesFight(
            fight,
            plain(
              '#' +
                fight.id +
                ' ' +
                fight.search +
                ' ' +
                fight.area +
                ' ' +
                Object.keys(fight.sides).join(' '),
            ).toLowerCase(),
            words,
          )),
    );
  }, [fights, search, live, deadly, ownSide]);
  // The bars and the list use the same fight filters, even after heat samples expire.
  const minutes = useMemo(() => {
    const totals: [number, number][] = [];
    for (const fight of candidates) {
      if (level !== null && level !== fight.z) continue;
      for (const [minute, attacks, deaths] of fight.activity) {
        const entry = (totals[minute] ??= [0, 0]);
        entry[0] += attacks;
        entry[1] += deaths;
      }
    }
    return totals;
  }, [candidates, level]);
  const shown = useMemo(
    () =>
      candidates
        .flatMap((fight) => {
          if (!slice) {
            return fight.ended_ago <= period.from &&
              fight.started_ago >= period.to
              ? [fight]
              : [];
          }
          const stats = minuteSummary(fight.activity, slice);
          return stats ? [{ ...fight, ...stats, sliced: true }] : [];
        })
        .sort(
          (a, b) =>
            (sortBySize ? b.attacks - a.attacks : 0) ||
            a.ended_ago - b.ended_ago,
        ),
    [candidates, slice, sortBySize, period.from, period.to],
  );
  const levels = new Map<number, number>();
  for (const f of shown) {
    if (f.z) levels.set(f.z, (levels.get(f.z) || 0) + 1);
  }
  const busiest = useMemo(
    () => busiestLevel(maps, shown, samples, now, period),
    [maps, shown, samples, now, period.from, period.to],
  );
  const map = selected
    ? maps.find((m) => m.z === selected.z)
    : maps.find((m) => m.z === level) || busiest;
  const local = useMemo(
    () => (selected ? [selected] : shown.filter((f) => f.z === map?.z)),
    [selected, shown, map?.z],
  );
  const listed = level === null ? shown : local;
  const frame = useMemo(
    () =>
      activity(
        samples,
        new Set(local.map((f) => f.id)),
        now,
        selected ? { from: Infinity, to: 0 } : period,
      ),
    [samples, local, now, period.from, period.to, selected],
  );
  const elsewhere =
    frame.total - frame.peaks.reduce((sum, p) => sum + p.nearby, 0);
  const partial =
    typeof data.oldest_sample === 'number' &&
    (selected ? selected.started_ago : period.from) >= data.oldest_sample;
  const select = (id: number | null) => {
    setHover(null);
    act('select', { id });
  };
  const resetView = (query: string) => {
    setSearch(query);
    setHover(null);
    setSlice(null);
    setDeadly(false);
    setOwnSide(false);
    setLive(false);
    setLevel(null);
    setPeriod({ from: Infinity, to: 0 });
  };

  const revision = useRef(data.search_revision);
  useEffect(() => {
    if (revision.current === data.search_revision) return;
    revision.current = data.search_revision;
    resetView(data.search_text ?? '');
  }, [data.search_revision, data.search_text]);
  const clearFilters = () => {
    resetView('');
    act('clear_filters');
  };

  return (
    <Window
      buttons={
        <>
          <Button
            icon="times"
            tooltip="Clear all filters and show every fight this round"
            onClick={clearFilters}
          >
            Clear
          </Button>
          {small && (
            <Button
              icon={showMap ? 'list' : 'map'}
              onClick={() => setShowMap(!showMap)}
            >
              {showMap ? 'Details' : 'Map'}
            </Button>
          )}
          <AdminWindowControls />
        </>
      }
      title={
        search.trim() ? 'Combat Overview · ' + search.trim() : 'Combat Overview'
      }
      width={1050}
      height={700}
    >
      <Window.Content className="AdminWindow">
        <Stack fill>
          <Stack.Item
            style={{
              display: small && !showMap ? 'none' : undefined,
              overflowY: 'auto',
              overflowX: 'hidden',
            }}
            width={`${small ? width - 20 : mapSize + 28}px`}
          >
            <Stack vertical fill>
              <Stack.Item>
                <Section
                  title={map ? plain(map.name) + ' · Z' + map.z : 'Map'}
                  buttons={
                    <>
                      <Button selected={!heat} onClick={() => setHeat(false)}>
                        Fights
                      </Button>
                      <Button selected={heat} onClick={() => setHeat(true)}>
                        Heat
                      </Button>
                      <Button
                        selected={showBlasts}
                        onClick={() => setShowBlasts(!showBlasts)}
                      >
                        Blasts
                      </Button>
                    </>
                  }
                >
                  <Box
                    mb={0.5}
                    style={{
                      display: 'flex',
                      flexWrap: 'wrap',
                      gap: '3px',
                      maxHeight: 46,
                      overflowY: 'auto',
                    }}
                  >
                    <Button
                      selected={!selected && level === null}
                      tooltip="Follow the busiest map and list fights on all levels"
                      onClick={() => {
                        if (selected) select(null);
                        setLevel(null);
                      }}
                    >
                      Auto
                    </Button>
                    {maps.map((m) => (
                      <Button
                        key={m.z}
                        tooltip={
                          'Z' +
                          m.z +
                          ' · ' +
                          count(levels.get(m.z) || 0, 'matching fight')
                        }
                        selected={selected ? selected.z === m.z : level === m.z}
                        onClick={() => {
                          if (selected) select(null);
                          setLevel(m.z);
                        }}
                      >
                        {plain(m.name)} · Z{m.z} ({levels.get(m.z) || 0})
                      </Button>
                    ))}
                  </Box>
                  {map && (
                    <Box mb={0.5} color="#ccd4dd">
                      {heat && frame.total ? (
                        <>
                          Low{' '}
                          <Box
                            inline
                            mx={0.4}
                            style={{
                              height: 9,
                              width: 80,
                              background:
                                'linear-gradient(90deg,#762c38,#ff5338,#ffac16,#ffffac)',
                            }}
                          />{' '}
                          High
                        </>
                      ) : (
                        'Orange circles count attacks · † death only'
                      )}
                    </Box>
                  )}
                  {map ? (
                    <FightMap
                      size={mapSize}
                      key={[
                        map.z,
                        slice?.first,
                        slice?.end,
                        data.search_revision,
                        range.from,
                        search,
                      ].join(':')}
                      map={map}
                      fights={local}
                      frame={frame}
                      heat={heat}
                      selected={selected}
                      hover={hover}
                      onSelect={(id) => {
                        select(id);
                        if (small) setShowMap(false);
                      }}
                      explosions={
                        showBlasts
                          ? explosions.filter(
                              (blast) =>
                                blast.z === map.z &&
                                (selected
                                  ? blast.ago <= selected.started_ago &&
                                    blast.ago >= selected.ended_ago
                                  : blast.ago <= period.from &&
                                    (period.to === 0 || blast.ago > period.to)),
                            )
                          : []
                      }
                    />
                  ) : (
                    <NoticeBox>
                      No minimap for this level. Use the jump buttons to inspect
                      a location.
                    </NoticeBox>
                  )}
                </Section>
              </Stack.Item>
              <Stack.Item grow style={{ minHeight: 125 }}>
                <Timeline
                  period={range}
                  minutes={minutes}
                  slice={slice}
                  setPeriod={(next) => {
                    setPeriod(next);
                    setSlice(null);
                    setHover(null);
                    if (selected) select(null);
                  }}
                  onSlice={(next) => {
                    setSlice(next);
                    setHover(null);
                    if (selected) select(null);
                  }}
                />
              </Stack.Item>
            </Stack>
          </Stack.Item>
          <Stack.Item
            grow
            basis={0}
            style={{ display: small && showMap ? 'none' : undefined }}
          >
            <Stack vertical fill>
              {map && heat && local.length > 0 && (
                <Stack.Item>
                  <Section
                    title={
                      selected
                        ? 'Hotspots · full fight #' + selected.id
                        : 'Hotspots'
                    }
                    buttons={
                      <Box color="#b8c1cc">
                        {count(frame.total, 'mapped attack')} · within 6 tiles
                      </Box>
                    }
                  >
                    {!frame.total && (
                      <Box color={MUTED}>
                        No target tiles recorded for this view. Circles show
                        attack counts at recorded locations.
                      </Box>
                    )}
                    {frame.peaks.map((p, i) => (
                      <Box
                        key={i}
                        mb={0.4}
                        p={0.55}
                        backgroundColor={hover === p.id ? '#394650' : '#24292e'}
                        style={{
                          borderLeft: '3px solid ' + RANK_COLORS[i],
                          cursor: selected ? 'default' : 'pointer',
                        }}
                        onMouseMove={() => setHover(p.id)}
                        onMouseLeave={() => setHover(null)}
                      >
                        <Stack align="center">
                          <Stack.Item
                            grow
                            basis={0}
                            onClick={() => !selected && select(p.id)}
                          >
                            <Stack align="center">
                              <Stack.Item
                                width="22px"
                                textAlign="center"
                                bold
                                color={RANK_COLORS[i]}
                                fontSize={1.2}
                              >
                                {'ABC'[i]}
                              </Stack.Item>
                              <Stack.Item grow basis={0}>
                                <Box bold>{plain(p.area)}</Box>
                                <Box color="#aebbc7">
                                  ({p.x}, {p.y}, {map.z}) · #{p.id} · last
                                  activity {duration(p.latest)} ago
                                </Box>
                              </Stack.Item>
                              <Stack.Item width="105px">
                                <Box bold>{count(p.nearby, 'attack')}</Box>
                                <Box
                                  mt={0.4}
                                  height="4px"
                                  backgroundColor="#111619"
                                >
                                  <Box
                                    height="4px"
                                    width={`${(100 * p.nearby) / frame.peaks[0].nearby}%`}
                                    backgroundColor={RANK_COLORS[i]}
                                  />
                                </Box>
                              </Stack.Item>
                            </Stack>
                          </Stack.Item>
                          <Stack.Item ml={1}>
                            <PlaceButton place={{ ...p, z: map.z }} short />
                          </Stack.Item>
                        </Stack>
                      </Box>
                    ))}
                    {elsewhere > 0 && (
                      <Box>
                        {count(elsewhere, 'attack')} outside these hotspots
                      </Box>
                    )}
                    {selected && selected.attacks > frame.total && (
                      <Box color={WARNING}>
                        {count(selected.attacks - frame.total, 'attack')}{' '}
                        without retained tile data
                      </Box>
                    )}
                    {!selected && partial && (
                      <Box color={WARNING}>
                        Tile history limited to the last{' '}
                        {duration(data.oldest_sample!)}. Fight totals are
                        unchanged.
                      </Box>
                    )}
                  </Section>
                </Stack.Item>
              )}
              <Stack.Item grow basis={0}>
                {selected ? (
                  <Details
                    key={selected.id}
                    fight={selected}
                    onBack={() => select(null)}
                  />
                ) : (
                  <Section
                    fill
                    scrollable
                    title={
                      count(listed.length, 'fight') +
                      (level === null && maps.length > 1 ? ' · all maps' : '')
                    }
                    buttons={
                      <>
                        <Button.Checkbox
                          checked={live}
                          onClick={() => setLive(!live)}
                        >
                          Active
                        </Button.Checkbox>
                        <Button.Checkbox
                          checked={deadly}
                          onClick={() => setDeadly(!deadly)}
                        >
                          Deaths
                        </Button.Checkbox>
                        <Button.Checkbox
                          checked={ownSide}
                          onClick={() => setOwnSide(!ownSide)}
                        >
                          Friendly fire
                        </Button.Checkbox>
                        <Button.Checkbox
                          checked={!data.players_only}
                          onClick={() => act('toggle_players_only')}
                        >
                          Include NPC-only
                        </Button.Checkbox>
                      </>
                    }
                  >
                    <Stack mb={0.6}>
                      <Stack.Item grow>
                        <Input
                          fluid
                          value={search}
                          onChange={setSearch}
                          placeholder="Player, @ckey, area, faction or #fight"
                        />
                      </Stack.Item>
                      <Stack.Item>
                        <Button
                          selected={!sortBySize}
                          onClick={() => setSortBySize(false)}
                        >
                          Recent
                        </Button>
                        <Button
                          selected={sortBySize}
                          onClick={() => setSortBySize(true)}
                        >
                          Most attacks
                        </Button>
                      </Stack.Item>
                    </Stack>
                    {slice && (
                      <Box mb={0.6} color="#a7dbff">
                        {clockTime(data.clock, period.from)} –{' '}
                        {clockTime(data.clock, period.to)} ·{' '}
                        {count(
                          listed.reduce(
                            (total, fight) => total + fight.attacks,
                            0,
                          ),
                          'attack',
                        )}
                        <Button
                          ml={1}
                          icon="undo"
                          onClick={() => setSlice(null)}
                        >
                          Back
                        </Button>
                      </Box>
                    )}
                    {!listed.length && (
                      <NoticeBox>
                        {fights.length
                          ? slice
                            ? 'No matching fights during this interval.'
                            : 'No fights match these filters.'
                          : 'No fights to show.'}{' '}
                        <Button onClick={clearFilters}>Whole round</Button>
                      </NoticeBox>
                    )}
                    {listed.map((fight) => (
                      <FightCard
                        key={fight.id}
                        fight={fight}
                        onSelect={select}
                        hover={hover === fight.id}
                        setHover={setHover}
                      />
                    ))}
                  </Section>
                )}
              </Stack.Item>
            </Stack>
          </Stack.Item>
        </Stack>
      </Window.Content>
    </Window>
  );
};

const FightFacts = (props: { fight: Fight }) => {
  const { fight } = props;
  return (
    <Box>
      {count(fight.attacks, 'attack')}
      {!!fight.deaths && (
        <Box inline ml={2} color={DANGER} bold>
          <Icon name="skull" /> {count(fight.deaths, 'death')}
        </Box>
      )}
      {!!fight.own_side_attacks && (
        <Box inline ml={2} color={WARNING}>
          <Icon name="triangle-exclamation" /> {fight.own_side_attacks} friendly
          fire
        </Box>
      )}
    </Box>
  );
};

const whenText = (fight: Fight) =>
  fight.sliced
    ? 'In selection'
    : `${fight.ongoing ? 'Active' : `Ended ${duration(fight.ended_ago)} ago`} · ${duration(
        fight.started_ago - fight.ended_ago,
      )} total`;

type CardProps = {
  hover: boolean;
  setHover: (id: number | null) => void;
  fight: Fight;
  onSelect: (id: number) => void;
};

const FightCard = (props: CardProps) => {
  const { fight, onSelect } = props;
  return (
    <Box
      mb={1}
      p={1}
      className="candystripe"
      onMouseMove={() => props.setHover(fight.id)}
      onMouseLeave={() => props.setHover(null)}
      style={{
        background: props.hover ? '#374551' : undefined,
        cursor: 'pointer',
        borderLeft: `4px solid ${fight.deaths ? DANGER : FIGHT_COLOR}`,
      }}
      onClick={() => onSelect(fight.id)}
    >
      <Stack>
        <Stack.Item grow bold fontSize={1.15}>
          #{fight.id} {plain(fight.area)}{' '}
          <Box inline color={MUTED} fontSize={0.9}>
            Z{fight.z} · {fight.x}, {fight.y}
          </Box>
        </Stack.Item>
        <Stack.Item color={fight.ongoing ? WARNING : MUTED}>
          {whenText(fight)}
        </Stack.Item>
      </Stack>
      <Box my={0.5}>{describeSides(fight.sides)}</Box>
      <Stack align="center">
        <Stack.Item grow>
          <FightFacts fight={fight} />
        </Stack.Item>
        <Stack.Item onClick={(e) => e.stopPropagation()}>
          <PlaceButton place={fight} short />
        </Stack.Item>
      </Stack>
    </Box>
  );
};

type MapProps = {
  size: number;
  map: MapPicture;
  fights: Fight[];
  selected?: Fight;
  frame: ReturnType<typeof activity>;
  heat: boolean;
  hover: number | null;
  explosions: Data['explosions'];
  onSelect: (id: number) => void;
};

const FightMap = (props: MapProps) => {
  const mapSize = props.size;
  const { map, fights, frame, heat, hover, selected, explosions, onSelect } =
    props;
  const canvas = useRef<HTMLCanvasElement>(null);
  useEffect(() => {
    if (canvas.current && heat) drawHeat(canvas.current, map, frame.points);
  }, [map, frame.points, heat]);
  const spot = (p: Place) => pixel(map, p.x!, p.y!);
  const whole = { x: map.width / 2, y: map.height / 2, zoom: 1 };
  const base = mapSize / Math.max(map.width, map.height);
  const fit = useMemo(() => {
    const coords = [
      ...(heat ? frame.points : []),
      ...fights,
      ...explosions,
    ].map(spot);
    if (!coords.length) return whole;
    const xs = coords.map((p) => p.x),
      ys = coords.map((p) => p.y);
    const x0 = Math.min(...xs),
      x1 = Math.max(...xs),
      y0 = Math.min(...ys),
      y1 = Math.max(...ys);
    const zoom = Math.min(
      5,
      (mapSize - 88) / Math.max(1, (x1 - x0) * base, (y1 - y0) * base),
    );
    return zoom <= 1 ? whole : { x: (x0 + x1) / 2, y: (y0 + y1) / 2, zoom };
  }, [frame, fights, explosions, heat, map, mapSize]);
  const [manual, setManual] = useState<typeof whole | null>(null);
  useEffect(() => setManual(null), [selected?.id]);
  const view = manual || fit;
  const scale = base * view.zoom;
  const left = (x: number) => mapSize / 2 + (x - view.x) * scale;
  const top = (y: number) => mapSize / 2 + (y - view.y) * scale;
  const zoomBy = (factor: number, dx = 0, dy = 0) => {
    const zoom = Math.min(10, Math.max(1, view.zoom * factor));
    const drift = (1 - view.zoom / zoom) / scale;
    setManual(
      zoom === 1
        ? whole
        : { x: view.x + dx * drift, y: view.y + dy * drift, zoom },
    );
  };
  const drag = useRef<{ x: number; y: number } | null>(null);
  const [pointed, setPointed] = useState<(typeof frame.points)[number] | null>(
    null,
  );
  const click = useRef<{ x: number; y: number } | null>(null);
  const nearest = (e: MouseEvent) => {
    const rect = e.currentTarget.getBoundingClientRect();
    const x = view.x + (e.clientX - rect.left - mapSize / 2) / scale;
    const y = view.y + (e.clientY - rect.top - mapSize / 2) / scale;
    let best = Math.max(2, 10 / scale) ** 2;
    let pick: (typeof frame.points)[number] | null = null;
    for (const point of frame.points) {
      const p = spot(point);
      const d = (p.x - x) ** 2 + (p.y - y) ** 2;
      if (d < best) {
        pick = point;
        best = d;
      }
    }
    return pick;
  };
  useEffect(() => setPointed(null), [frame, heat]);
  const onDrag = (e: MouseEvent) => {
    if (!drag.current || !e.buttons) {
      if (heat) setPointed(nearest(e));
      drag.current = null;
      return;
    }
    setPointed(null);
    const { x, y } = drag.current;
    drag.current = { x: e.clientX, y: e.clientY };
    setManual({
      ...view,
      x: Math.max(0, Math.min(map.width, view.x - (e.clientX - x) / scale)),
      y: Math.max(0, Math.min(map.height, view.y - (e.clientY - y) / scale)),
    });
  };
  const imageStyle = {
    position: 'absolute' as const,
    left: left(0),
    top: top(0),
    width: map.width * scale,
    height: map.height * scale,
    maxWidth: 'none',
    pointerEvents: 'none' as const,
  };
  const markers =
    heat && frame.total
      ? frame.peaks.map((peak, i) => ({
          ...peak,
          label: 'ABC'[i],
          color: RANK_COLORS[i],
          info: `${count(peak.nearby, 'attack')} within 6 tiles`,
        }))
      : fights
          .slice()
          .sort((a, b) => b.attacks - a.attacks)
          .map((f) => ({
            ...f,
            label: f.attacks ? String(f.attacks) : '†',
            color: f.ongoing ? '#ffae40' : '#e89346',
            info: `${count(f.attacks, 'attack')} · ${count(f.deaths, 'death')} · ${whenText(f)}`,
          }));
  const focus = fights.find((f) => f.id === hover);
  return (
    <Box
      position="relative"
      mx="auto"
      width={`${mapSize}px`}
      height={`${mapSize}px`}
      backgroundColor="#10151a"
      overflow="hidden"
      style={{ userSelect: 'none', cursor: pointed ? 'crosshair' : 'grab' }}
      onMouseDown={(e) => {
        if (e.button === 0) {
          drag.current = { x: e.clientX, y: e.clientY };
          click.current = drag.current;
        }
      }}
      onMouseUp={(e) => {
        const start = click.current;
        drag.current = null;
        click.current = null;
        if (
          !heat ||
          !start ||
          Math.hypot(e.clientX - start.x, e.clientY - start.y) > 4
        ) {
          return;
        }
        const p = nearest(e);
        if (p && !selected) onSelect(p.id);
      }}
      onMouseMove={onDrag}
      onMouseLeave={() => {
        setPointed(null);
        click.current = null;
        drag.current = null;
      }}
      onWheel={(e) => {
        const rect = e.currentTarget.getBoundingClientRect();
        zoomBy(
          e.deltaY < 0 ? 1.4 : 1 / 1.4,
          e.clientX - rect.left - mapSize / 2,
          e.clientY - rect.top - mapSize / 2,
        );
      }}
    >
      <img
        alt={plain(map.name)}
        draggable={false}
        src={`data:image/png;base64,${map.image}`}
        style={{ ...imageStyle, imageRendering: 'pixelated' }}
      />
      {heat && (
        <canvas
          ref={canvas}
          width={map.width}
          height={map.height}
          style={imageStyle}
        />
      )}
      {explosions.map((blast, index) => {
        const p = spot(blast);
        return (
          <Tooltip
            key={index}
            content={`${plain(blast.text)}, ${duration(blast.ago)} ago`}
          >
            <Box
              position="absolute"
              left={`${left(p.x) - 10}px`}
              top={`${top(p.y) - 10}px`}
              width="20px"
              style={{
                fontSize: 17,
                lineHeight: '20px',
                textShadow: '0 0 2px black, 0 1px 3px black',
                borderRadius: '50%',
                background: '#211c19',
              }}
              textAlign="center"
              color="#ffe08a"
            >
              <Icon name="burst" />
            </Box>
          </Tooltip>
        );
      })}
      {markers.map((marker, i) => {
        const p = spot(marker);
        const pinned = heat && !!frame.total;
        const active = hover === marker.id;
        const size =
          'attacks' in marker
            ? Math.min(46, 24 + Math.round(Math.sqrt(marker.attacks) * 2))
            : 23;
        return (
          <Tooltip
            key={i}
            content={
              <>
                <b>
                  #{marker.id} {plain(marker.area)}
                </b>{' '}
                ({marker.x}, {marker.y}, {map.z})<br />
                {marker.info}
              </>
            }
          >
            <Box
              position="absolute"
              bold
              textAlign="center"
              color={pinned ? marker.color : '#141618'}
              style={{
                left: left(p.x),
                top: top(p.y),
                transform: pinned
                  ? 'translate(-50%,-145%)'
                  : 'translate(-50%,-50%)',
                minWidth: size,
                height: size,
                padding: '0 4px',
                lineHeight: size - 4 + 'px',
                borderRadius: size,
                background: pinned ? '#131920' : marker.color,
                border: `2px solid ${active ? 'white' : pinned ? marker.color : '#241607'}`,
                boxShadow: active ? '0 0 0 2px #fff' : '0 1px 4px #000',
                cursor: 'pointer',
                zIndex: active ? 2 : 1,
              }}
              onMouseDown={(e) => e.stopPropagation()}
              onClick={() => onSelect(marker.id)}
            >
              {marker.label}
              {pinned && (
                <Box
                  style={{
                    position: 'absolute',
                    left: '50%',
                    top: 20,
                    width: 2,
                    marginLeft: -1,
                    height: 11,
                    background: marker.color,
                    boxShadow: '0 0 2px #121212',
                  }}
                >
                  <Box
                    style={{
                      position: 'absolute',
                      left: -3,
                      top: 8,
                      width: 8,
                      height: 8,
                      borderRadius: '50%',
                      background: 'white',
                      border: '2px solid #111',
                    }}
                  />
                </Box>
              )}
              {'deaths' in marker && !!marker.deaths && (
                <Box
                  position="absolute"
                  right="-8px"
                  top="-10px"
                  color="#fff"
                  style={{
                    fontSize: 10,
                    padding: '0 3px',
                    background: '#b42f38',
                    lineHeight: '14px',
                    borderRadius: 6,
                  }}
                >
                  <Icon name="skull" /> {marker.deaths}
                </Box>
              )}
            </Box>
          </Tooltip>
        );
      })}
      {pointed && (
        <>
          <Box
            position="absolute"
            top="6px"
            left="6px"
            p={0.5}
            backgroundColor="rgba(10,16,22,.95)"
            style={{ pointerEvents: 'none', zIndex: 4 }}
          >
            #{pointed.id} · {plain(pointed.area)} ({pointed.x}, {pointed.y},{' '}
            {map.z}) · {count(pointed.hits, 'attack')}
          </Box>
          <Box
            style={{
              position: 'absolute',
              left: left(spot(pointed).x),
              top: top(spot(pointed).y),
              width: Math.max(6, 2 * scale),
              height: Math.max(6, 2 * scale),
              border: '1px solid white',
              transform: 'translate(-50%,-50%)',
              boxShadow: '0 0 0 1px #000',
              pointerEvents: 'none',
            }}
          />
        </>
      )}
      {focus && (
        <Box
          style={{
            position: 'absolute',
            left: left(spot(focus).x),
            top: top(spot(focus).y),
            width: 27,
            height: 27,
            border: '2px solid white',
            borderRadius: '50%',
            transform: 'translate(-50%,-50%)',
            pointerEvents: 'none',
            boxShadow: '0 0 0 2px #111',
          }}
        />
      )}
      <Box
        position="absolute"
        left="6px"
        bottom="6px"
        style={{ zIndex: 3 }}
        onMouseDown={(e) => e.stopPropagation()}
      >
        <Button icon="plus" tooltip="Zoom in" onClick={() => zoomBy(1.6)} />
        <Button
          icon="minus"
          tooltip="Zoom out"
          onClick={() => zoomBy(1 / 1.6)}
        />
        <Button selected={!manual} onClick={() => setManual(null)}>
          Fit action
        </Button>
        <Button onClick={() => setManual(whole)}>Whole map</Button>
      </Box>
    </Box>
  );
};

type TimelineProps = {
  minutes: [number, number][];
  slice: MinuteRange | null;
  onSlice: (slice: MinuteRange | null) => void;
  period: Period;
  setPeriod: (period: Period) => void;
};

const Timeline = (props: TimelineProps) => {
  const { data } = useBackend<Data>();
  const { round_seconds, clock } = data;
  const { period, setPeriod, minutes, slice, onSlice } = props;
  const elapsed = round_seconds ?? 0;
  const bars = minuteBars(minutes, round_seconds || 0, period);
  const most = Math.max(1, ...bars.map((bar) => bar.attacks));

  return (
    <Section
      fill
      title="Activity"
      buttons={PERIODS.map(([name, seconds]) => (
        <Button
          key={name}
          tooltip={name}
          selected={!slice && period.to === 0 && period.from === seconds}
          onClick={() => setPeriod({ from: seconds, to: 0 })}
        >
          {Number.isFinite(seconds) ? seconds / 60 + 'm' : 'Round'}
        </Button>
      ))}
    >
      {typeof round_seconds !== 'number' ? (
        <Box color={MUTED}>The round hasn&apos;t started.</Box>
      ) : (
        <>
          <Stack g={0} align="flex-end" height="61px">
            {bars.map((bar, index) => {
              const first = Math.round((elapsed - bar.from) / 60);
              const end =
                bar.to > 0
                  ? Math.round((elapsed - bar.to) / 60)
                  : Math.floor(elapsed / 60) + 1;
              const active =
                !!slice && first === slice.first && end === slice.end;
              return (
                <Stack.Item key={index} grow basis={0} ml={0}>
                  <Tooltip
                    content={`${clockTime(clock, bar.from)} to ${clockTime(
                      clock,
                      bar.to,
                    )}: ${count(bar.attacks, 'attack')}, ${count(bar.deaths, 'death')}. Click to show only this.`}
                  >
                    <Box
                      className="CombatMinute"
                      style={{
                        cursor: 'pointer',
                        backgroundColor: active ? '#334f69' : undefined,
                        boxShadow: active ? 'inset 0 -2px #9ed9ff' : undefined,
                        height: '61px',
                        display: 'flex',
                        flexDirection: 'column',
                        justifyContent: 'flex-end',
                        alignItems: 'center',
                        padding: '0 1px',
                      }}
                      onClick={() => onSlice(active ? null : { first, end })}
                    >
                      {!!bar.deaths && (
                        <Icon name="skull" color={DANGER} size={0.8} />
                      )}
                      <Box
                        width="100%"
                        maxWidth="24px"
                        backgroundColor={bar.attacks ? FIGHT_COLOR : '#4a4a4a'}
                        style={{
                          height: `${bar.attacks ? Math.max(3, (bar.attacks / most) * 44) : 1}px`,
                          borderRadius: '3px 3px 0 0',
                        }}
                      />
                    </Box>
                  </Tooltip>
                </Stack.Item>
              );
            })}
          </Stack>
          {slice ? (
            <Stack align="center" mt={0.3}>
              <Stack.Item grow color="#a7dbff" bold>
                {clockTime(clock, elapsed - slice.first * 60)} –{' '}
                {clockTime(clock, Math.max(0, elapsed - slice.end * 60))}
              </Stack.Item>
              <Stack.Item>
                <Button icon="undo" onClick={() => onSlice(null)}>
                  Back
                </Button>
              </Stack.Item>
            </Stack>
          ) : (
            <Stack color={MUTED} mt={0.5}>
              <Stack.Item grow>
                {clockTime(clock, bars[0].from)} · whole minutes
              </Stack.Item>
              <Stack.Item>
                {clockTime(clock, bars[bars.length - 1].to)}
              </Stack.Item>
            </Stack>
          )}
        </>
      )}
    </Section>
  );
};

type DetailsProps = { fight: FightDetails; onBack: () => void };

const Details = (props: DetailsProps) => {
  const { act, data } = useBackend<Data>();
  const { fight, onBack } = props;
  const [only, setOnly] = useState<string | null>(null);
  const names = new Map(
    fight.fighters.map((fighter) => [fighter.id, plain(fighter.name)]),
  );
  const fighters = fight.fighters
    .slice()
    .sort((a, b) => b.dealt + b.taken - a.dealt - a.taken);
  const hits = fighters.reduce((sum, f) => sum + f.dealt, 0);
  const listedAttacks = fight.lines.reduce(
    (sum, l) => sum + l.hits + l.misses,
    0,
  );
  const lines = fight.lines
    .filter((line) => !only || line.from === only || line.to === only)
    .sort((a, b) => b.hits + b.misses - a.hits - a.misses)
    .slice(0, 100);
  return (
    <Section
      fill
      scrollable
      title={
        <>
          <Button icon="arrow-left" mr={1} onClick={onBack}>
            All fights
          </Button>
          #{fight.id} {plain(fight.area)}
        </>
      }
      buttons={<PlaceButton place={fight} short />}
    >
      <Box color={fight.ongoing ? WARNING : undefined}>
        {whenText(fight)}, from {clockTime(data.clock, fight.started_ago)} to{' '}
        {clockTime(data.clock, fight.ended_ago)}
      </Box>
      <Box my={0.5} bold>
        {describeSides(fight.sides)}
      </Box>
      <FightFacts fight={fight} />
      <Box mt={0.5}>
        {count(hits, 'hit')} · {count(fight.attacks - hits, 'miss', 'misses')}
      </Box>
      <Box mt={0.5} color={MUTED}>
        {Object.entries(fight.areas)
          .sort((a, b) => b[1] - a[1])
          .map(([area, n]) => plain(area) + ' (' + n + ')')
          .join(' · ')}
      </Box>
      <Section title="What happened" mt={1}>
        {fight.moments.some((m) => m.kind === 'explosion') && (
          <Box color={MUTED} mb={0.5}>
            Blasts mark nearby events. Only logged attacks count toward hits and
            misses.
          </Box>
        )}
        {fight.moments.map((moment, index) => (
          <Stack key={index} className="candystripe" p={0.3} align="center">
            <Stack.Item width="95px">
              <PlaceButton
                place={moment}
                label={clockTime(data.clock, moment.ago)}
              />
            </Stack.Item>
            <Stack.Item width="20px">
              <Icon
                name={
                  moment.kind === 'death'
                    ? 'skull'
                    : moment.kind === 'explosion'
                      ? 'burst'
                      : 'flag'
                }
                color={
                  moment.kind === 'death'
                    ? DANGER
                    : moment.kind === 'explosion'
                      ? '#ffe08a'
                      : MUTED
                }
              />
            </Stack.Item>
            <Stack.Item grow basis={0}>
              {plain(moment.text)}
            </Stack.Item>
          </Stack>
        ))}
      </Section>

      <Section title="Who was in it">
        <Table>
          <Table.Row header>
            <Table.Cell header>Name</Table.Cell>
            <Table.Cell header>Role</Table.Cell>
            <Table.Cell header>Hits given</Table.Cell>
            <Table.Cell header>Hits taken</Table.Cell>
            <Table.Cell header>Health</Table.Cell>
            <Table.Cell header />
          </Table.Row>
          {fighters.map((fighter) => (
            <Table.Row key={fighter.id} className="candystripe">
              <Table.Cell p={0.5}>
                <b>{plain(fighter.name)}</b>{' '}
                <Box color={MUTED}>
                  {fighter.key ? '@' + fighter.key : 'NPC'}
                </Box>
              </Table.Cell>
              <Table.Cell>
                {fighter.role}
                {!!fighter.faction && (
                  <Box color={MUTED}>{plain(fighter.faction)}</Box>
                )}
              </Table.Cell>
              <Table.Cell>{fighter.dealt}</Table.Cell>
              <Table.Cell>{fighter.taken}</Table.Cell>
              <Table.Cell>
                {typeof fighter.health_last === 'number' &&
                  (typeof fighter.health_first === 'number'
                    ? `${fighter.health_first} → ${fighter.health_last}`
                    : fighter.health_last)}
                {!!fighter.fate && (
                  <Box color={DANGER} bold>
                    <Icon name="skull" /> {fighter.fate}
                  </Box>
                )}
              </Table.Cell>
              <Table.Cell collapsing>
                <Button
                  selected={only === fighter.id}
                  tooltip="Show only their hits below"
                  onClick={() =>
                    setOnly(only === fighter.id ? null : fighter.id)
                  }
                >
                  Hits
                </Button>
                {!!fighter.ckey && (
                  <Button
                    icon="user"
                    onClick={() => act('open_player', { ckey: fighter.ckey })}
                  >
                    Panel
                  </Button>
                )}
                {!!fighter.ckey && (
                  <Button
                    icon="scroll"
                    tooltip="Open this player's logs"
                    onClick={() =>
                      act('open_player_logs', { ckey: fighter.ckey })
                    }
                  >
                    Logs
                  </Button>
                )}
                {!!fighter.body_id && (
                  <Button
                    icon="skull"
                    onClick={() => act('open_body', { id: fighter.body_id })}
                  >
                    Body
                  </Button>
                )}
              </Table.Cell>
            </Table.Row>
          ))}
        </Table>
      </Section>

      <Section
        title={only ? `Hits by or on ${names.get(only)}` : 'Who hit whom'}
        buttons={
          !!only && <Button onClick={() => setOnly(null)}>Show all</Button>
        }
      >
        {listedAttacks < fight.attacks && (
          <Box color={WARNING}>
            {count(fight.attacks - listedAttacks, 'attack')} beyond the
            breakdown limit
          </Box>
        )}
        {lines.length === 100 && (
          <Box color={MUTED}>Showing up to 100 entries, busiest first.</Box>
        )}
        {!lines.length && <Box color={MUTED}>No hits.</Box>}
        <Table>
          {lines.map((line, index) => (
            <Table.Row key={index} className="candystripe">
              <Table.Cell p={0.5}>
                <b>{names.get(line.from)}</b> {line.verb}{' '}
                <b>{names.get(line.to)}</b>
                {!!line.weapon && ` with ${plain(line.weapon)}`}
                {!!line.own_side && (
                  <Box inline ml={1} color={WARNING}>
                    <Icon name="triangle-exclamation" /> friendly fire
                  </Box>
                )}
              </Table.Cell>
              <Table.Cell collapsing pr={2} bold>
                {count(line.hits, 'hit')}
                {!!line.misses && (
                  <Box inline ml={1} color={MUTED} bold={false}>
                    {count(line.misses, 'miss', 'misses')}
                  </Box>
                )}
              </Table.Cell>
              <Table.Cell collapsing color={MUTED}>
                {clockTime(data.clock, line.first_ago)}
                {line.first_ago !== line.last_ago &&
                  ` to ${clockTime(data.clock, line.last_ago)}`}
              </Table.Cell>
            </Table.Row>
          ))}
        </Table>
      </Section>
    </Section>
  );
};
