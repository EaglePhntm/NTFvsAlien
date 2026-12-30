import { ReactNode } from 'react';
import {
  Box,
  Button,
  Input,
  NoticeBox,
  Section,
  Stack,
} from 'tgui-core/components';

import { useBackend } from '../backend';
import { Window } from '../layouts';
import {
  AdminWindowControls,
  AdminWindowData,
  Connection,
  DANGER,
  MUTED,
  PlaceButton,
  plain,
  useAdminSize,
  WARNING,
} from './AdminTools/common';

type LogLine = { type: number; entry: string; message: string };

type Data = AdminWindowData & {
  lines: LogLine[];
  found: number;
  counts: Record<string, number>;
  shown_types: number;
  search: string;
  search_metadata: boolean;
  by_player: boolean;
  can_switch: boolean;
  key?: string;
  ckey?: string;
  connected?: boolean;
  disconnected_ago?: number;
  body_name?: string;
};

/** The LOG_* flags of code/__DEFINES/logging.dm, grouped. */
const GROUPS: { name: string; types: number; color: string }[] = [
  { name: 'Attacks', types: 1 << 0, color: DANGER },
  { name: 'Received', types: 1 << 20, color: WARNING },
  {
    name: 'Speech',
    types: (1 << 1) | (1 << 2) | (1 << 19),
    color: '#e8e8e8',
  },
  { name: 'Emotes', types: 1 << 3, color: '#c9a6ff' },
  { name: 'Surrenders', types: 1 << 22, color: '#ffd17a' },
  { name: 'Prayers', types: 1 << 5, color: '#e8e8e8' },
  { name: 'Radio', types: 1 << 7, color: '#7fd18c' },
  { name: 'Hivemind', types: 1 << 6, color: '#d58ce0' },
  { name: 'Deadchat', types: 1 << 4, color: '#a9a9d6' },
  {
    name: 'OOC',
    types: (1 << 8) | (1 << 9) | (1 << 10) | (1 << 11) | (1 << 12),
    color: '#7fb2ff',
  },
  { name: 'Mecha', types: 1 << 18, color: '#9ad0d0' },
  { name: 'Transport', types: 1 << 21, color: '#9ad0d0' },
  { name: 'Game', types: 1 << 14, color: '#9ad0d0' },
  {
    name: 'Admin',
    types: (1 << 13) | (1 << 15) | (1 << 16) | (1 << 17),
    color: '#ff9ecb',
  },
];
const EVERYTHING = GROUPS.reduce((all, group) => all | group.types, 0);

const named = (...names: string[]) =>
  GROUPS.filter((group) => names.includes(group.name)).reduce(
    (all, group) => all | group.types,
    0,
  );
const COMBAT = named('Attacks', 'Received', 'Surrenders', 'Mecha');
const ROLEPLAY = named(
  'Surrenders',
  'Prayers',
  'Speech',
  'Emotes',
  'Radio',
  'Hivemind',
  'Deadchat',
  'OOC',
);

const presets = [
  { name: 'Everything', types: EVERYTHING },
  { name: 'Combat & surrenders', types: COMBAT },
  { name: 'Communication & emotes', types: ROLEPLAY },
];

const stripTags = (text: string) =>
  plain(text.replace(/<br\s*\/?>/gi, ' ').replace(/<[^>]*>/g, ''));

/**
 * Entries look like
 * [2026-01-31 20:15:00] Key/(Name)(/mob/type)(NEWHP: 100)(Area (1, 2, 3)) (Event #5)
 */
const parseEntry = (entry: string) => {
  const time = /^\[[\d-]+ ([\d:]+)\]/.exec(entry)?.[1] || '';
  const place = /\(([^()]+) \((\d+), (\d+), (\d+)\)\) \(Event #\d+\)$/.exec(
    entry,
  );
  const name = /^\[[^\]]*\] [^(]*\/\((.*?)\)\(\/mob/.exec(entry)?.[1] || '';
  const health = /\(NEWHP: (-?[\d.]+)\)/.exec(entry)?.[1];
  return {
    time,
    name: plain(name),
    health,
    place: place && {
      area: place[1],
      x: Number(place[2]),
      y: Number(place[3]),
      z: Number(place[4]),
    },
  };
};

/** Shortens "Key/(Name)(/mob/living/...)(NEWHP: 90)(Area (1, 2, 3))" to what matters. */
const tidyMessage = (message: string) =>
  stripTags(message)
    .replace(/\((\/[a-z_]+)+\)/g, '')
    .replace(/\(NEWHP: (-?[\d.]+)\)/g, ' [health $1]')
    .replace(/\([^()]+ \(\d+, \d+, \d+\)\)/g, '')
    .replace(/\*no key\*\/\((.*?)\)/g, '$1')
    .replace(/\(DAMTYE: /g, '(DAMTYPE: ')
    .trim();

const highlight = (text: string, search: string): ReactNode => {
  if (!search) {
    return text;
  }
  const lower = text.toLowerCase();
  const needle = search.toLowerCase();
  const parts: ReactNode[] = [];
  let start = 0;
  for (
    let at = lower.indexOf(needle);
    at >= 0;
    at = lower.indexOf(needle, start)
  ) {
    parts.push(
      text.slice(start, at),
      <Box key={at} inline backgroundColor="#7a5c00">
        {text.slice(at, at + search.length)}
      </Box>,
    );
    start = at + search.length;
  }
  parts.push(text.slice(start));
  return parts;
};

export const AdminPlayerLogs = () => {
  const { width } = useAdminSize();
  const { act, data } = useBackend<Data>();
  const { lines = [], counts = {}, shown_types, search, ckey } = data;
  const countOf = (types: number) =>
    Object.keys(counts).reduce(
      (sum, type) => sum + (Number(type) & types ? counts[type] : 0),
      0,
    );
  const setTypes = (types: number) => act('set_types', { types });
  const selected = GROUPS.filter((g) => (shown_types & g.types) === g.types);
  const all = shown_types === EVERYTHING;
  const active =
    presets.find((preset) => preset.types === shown_types)?.name ||
    selected.map((group) => group.name).join(', ');
  const who =
    data.by_player && data.key ? data.key : plain(data.body_name) || 'Nobody';

  return (
    <Window
      buttons={<AdminWindowControls />}
      title={`Logs: ${who}`}
      width={820}
      height={600}
    >
      <Window.Content className="AdminWindow">
        <Stack vertical fill>
          <Stack.Item>
            <Section
              title={
                <>
                  {who}
                  {!!data.key && (
                    <Box inline ml={2} fontSize={1} bold={false}>
                      <Connection {...data} />
                    </Box>
                  )}
                </>
              }
              buttons={
                <>
                  {!!ckey && (
                    <Button
                      icon="crosshairs"
                      tooltip="Map fights involving this player across all bodies"
                      onClick={() => act('player_combat', { ckey })}
                    >
                      Fights
                    </Button>
                  )}
                  {!!ckey && (
                    <Button
                      icon="user"
                      onClick={() => act('open_player', { ckey })}
                    >
                      Player Panel
                    </Button>
                  )}
                  <Button icon="rotate" onClick={() => act('refresh')}>
                    Refresh
                  </Button>
                </>
              }
            >
              {!!data.can_switch && (
                <Box mb={1}>
                  <Box inline width="74px" color={MUTED}>
                    Source
                  </Box>
                  <Button
                    selected={data.by_player}
                    tooltip="Whichever mob they were in"
                    onClick={() => act('set_source', { by_player: true })}
                  >
                    Account · {data.key}
                  </Button>
                  <Button
                    selected={!data.by_player}
                    tooltip="Whoever was playing it"
                    onClick={() => act('set_source', { by_player: false })}
                  >
                    Body · {plain(data.body_name)}
                  </Button>
                </Box>
              )}
              <Box mb={1}>
                <Box inline width="74px" color={MUTED}>
                  Presets
                </Box>
                {presets.map((preset) => (
                  <Button
                    key={preset.name}
                    selected={shown_types === preset.types}
                    tooltip={GROUPS.filter((g) => g.types & preset.types)
                      .map((g) => g.name)
                      .join(', ')}
                    onClick={() => setTypes(preset.types)}
                  >
                    {preset.name} ({countOf(preset.types)})
                  </Button>
                ))}
              </Box>
              <Stack mb={1}>
                <Stack.Item width="70px" color={MUTED}>
                  Combine
                </Stack.Item>
                <Stack.Item
                  grow
                  basis={0}
                  style={{ display: 'flex', flexWrap: 'wrap', gap: '4px' }}
                >
                  {GROUPS.map((group) => {
                    const checked = !all && selected.includes(group);
                    return (
                      <Button
                        key={group.name}
                        selected={checked}
                        icon={checked ? 'check' : 'plus'}
                        tooltip={
                          all
                            ? 'Show just this type, then click others to combine'
                            : checked
                              ? selected.length === 1
                                ? 'Clear the last selection and show everything'
                                : 'Remove this type'
                              : 'Add this type'
                        }
                        onClick={() =>
                          act('toggle_types', { types: group.types })
                        }
                      >
                        {group.name} ({countOf(group.types)})
                      </Button>
                    );
                  })}
                </Stack.Item>
              </Stack>
              <Stack align="center">
                <Stack.Item grow>
                  <Input
                    fluid
                    expensive
                    value={search}
                    placeholder={
                      data.search_metadata
                        ? 'Search messages and entry details'
                        : 'Search message text'
                    }
                    onChange={(value) => act('search', { search: value })}
                  />
                </Stack.Item>
                <Stack.Item>
                  <Button
                    selected={!!data.search_metadata}
                    tooltip="Also search names, places and internal log details"
                    onClick={() => act('search_metadata')}
                  >
                    Include details
                  </Button>
                </Stack.Item>
              </Stack>
            </Section>
          </Stack.Item>
          <Stack.Item grow>
            <Section fill scrollable>
              {data.found > lines.length && (
                <Box color={MUTED} mb={1}>
                  Showing the newest {lines.length}. Search or narrow the
                  selection to see older ones.
                </Box>
              )}
              {!lines.length && (
                <NoticeBox>
                  {search ? 'No search matches' : 'No recorded entries'} for{' '}
                  {who} · {active}.
                </NoticeBox>
              )}
              {lines.map((line, index) => (
                <Line
                  key={`${line.entry}${line.type}${index}`}
                  line={line}
                  compact={width < 660}
                  metadata={!!data.search_metadata}
                  search={search}
                />
              ))}
            </Section>
          </Stack.Item>
        </Stack>
      </Window.Content>
    </Window>
  );
};

const Line = (props: {
  line: LogLine;
  search: string;
  compact: boolean;
  metadata: boolean;
}) => {
  const { line, search } = props;
  const { time, name, health, place } = parseEntry(line.entry);
  const group = GROUPS.find((each) => each.types & line.type);
  return (
    <Stack className="candystripe" px={0.5} py={0.3} align="baseline">
      <Stack.Item width="62px" color={MUTED}>
        {time}
      </Stack.Item>
      <Stack.Item width="87px" color={group?.color} bold>
        {group?.name}
      </Stack.Item>
      <Stack.Item grow basis={0} style={{ wordBreak: 'break-word' }}>
        <Box inline color={MUTED} mr={1}>
          {highlight(name, search)}
        </Box>
        {highlight(tidyMessage(line.message), search)}
        {props.metadata &&
          !!search &&
          line.entry.toLowerCase().includes(search.toLowerCase()) && (
            <Box color={MUTED}>{highlight(stripTags(line.entry), search)}</Box>
          )}
        {props.compact && !!place && <PlaceButton place={place} />}
        {line.type & COMBAT && health ? (
          <Box inline ml={1} color={MUTED}>
            (own health {health})
          </Box>
        ) : null}
      </Stack.Item>
      {!props.compact && (
        <Stack.Item>{!!place && <PlaceButton place={place} />}</Stack.Item>
      )}
    </Stack>
  );
};
