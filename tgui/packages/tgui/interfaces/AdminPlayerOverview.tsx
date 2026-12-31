import { storage } from 'common/storage';
import { Fragment, useEffect, useLayoutEffect, useRef, useState } from 'react';
import {
  Box,
  Button,
  Icon,
  Input,
  NoticeBox,
  Section,
  Stack,
  Table,
} from 'tgui-core/components';

import { useBackend } from '../backend';
import { Window } from '../layouts';
import {
  AdminWindowControls,
  AdminWindowData,
  BanMode,
  Connection,
  duration,
  MUTED,
  Place,
  PlaceButton,
  plain,
  stateColor,
  useAdminSize,
} from './AdminTools/common';

type PlayerRow = Place & {
  ckey: string;
  key: string;
  name: string;
  real_name: string;
  role: string;
  faction?: string;
  kind: 'human' | 'xeno' | 'ghost' | 'lobby' | 'other' | 'gone';
  state?: string;
  previous_kind?: 'human' | 'xeno' | 'other';
  previous_role?: string;
  previous_id?: string;
  connected: boolean;
  disconnected_ago?: number;
  idle?: number;
  rank?: string;
  ip?: string;
  cid?: string;
  names: string[];
};

type Data = AdminWindowData & {
  database_issue?: string | null;
  players: PlayerRow[];
  selected?: string;
  round_started: boolean;
};

const FILTERS: [string, (player: PlayerRow) => boolean][] = [
  ['Everyone', () => true],
  ['Connected', (player) => player.connected],
  ['Disconnected', (player) => !player.connected],
  [
    'Humans',
    (player) =>
      player.kind === 'human' ||
      (player.kind === 'ghost' && player.previous_kind === 'human'),
  ],
  [
    'Xenomorphs',
    (player) =>
      player.kind === 'xeno' ||
      (player.kind === 'ghost' && player.previous_kind === 'xeno'),
  ],
  ['Ghosts', (player) => player.kind === 'ghost'],
  ['Lobby', (player) => player.kind === 'lobby'],
];

type SortKey = 'status' | 'key' | 'name' | 'role' | 'cid' | 'ip';

const COLUMNS: [SortKey, string][] = [
  ['status', 'Status'],
  ['key', 'Player'],
  ['name', 'Character'],
  ['role', 'Role'],
  ['cid', 'Computer ID'],
  ['ip', 'IP address'],
];

const sortValue = (player: PlayerRow, by: SortKey) => {
  if (by === 'status') {
    return player.connected
      ? '0'
      : `1${String(player.disconnected_ago || 0).padStart(8, '0')}`;
  }
  return String(player[by] || '~').toLowerCase();
};

const searchText = (player: PlayerRow) =>
  [
    player.key,
    player.name,
    player.real_name,
    player.role,
    player.previous_role,
    player.previous_kind,
    player.faction,
    player.cid,
    player.ip,
    player.area,
    ...(player.names || []),
  ]
    .map(plain)
    .join(' ')
    .toLowerCase();

const VIEW_KEY = 'admin-player-overview-expanded';

export const AdminPlayerOverview = () => {
  const { act, data } = useBackend<Data>();
  const { players = [], selected, rights } = data;
  const { width } = useAdminSize();
  const [view, setView] = useState<boolean>();
  const expanded = !!view;
  const narrow = width < 650;
  const identifiers = expanded && !!rights.ban && width >= 1160;
  const shortLabels = width < 1090;
  const list = useRef<HTMLDivElement>(null);
  const anchor = useRef<{ row: Element; offset: number } | undefined>(
    undefined,
  );
  useEffect(() => {
    // A late preference read must never undo a click.
    storage
      .get(VIEW_KEY)
      .then((saved) => setView((current) => current ?? saved === true));
  }, []);
  const changeView = (next: boolean) => {
    if (expanded === next) return;
    const viewport = list.current;
    if (viewport) {
      const top = viewport.getBoundingClientRect().top;
      const row = Array.from(
        viewport.querySelectorAll('.AdminRoster__player'),
      ).find((item) => item.getBoundingClientRect().bottom > top);
      if (row) {
        anchor.current = { row, offset: row.getBoundingClientRect().top - top };
      }
    }
    setView(next);
    storage.set(VIEW_KEY, next);
  };
  useLayoutEffect(() => {
    const viewport = list.current;
    const previous = anchor.current;
    if (viewport && previous && viewport.contains(previous.row)) {
      viewport.scrollTop +=
        previous.row.getBoundingClientRect().top -
        viewport.getBoundingClientRect().top -
        previous.offset;
    }
    anchor.current = undefined;
  }, [expanded]);
  const [search, setSearch] = useState('');
  const [filter, setFilter] = useState(0);
  const [sort, setSort] = useState<SortKey>('key');
  const [reversed, setReversed] = useState(false);

  const words = search.toLowerCase().split(/\s+/).filter(Boolean);
  const shown = players
    .filter(FILTERS[filter][1])
    .filter((player) => {
      const text = searchText(player);
      return words.every((word) => text.includes(word));
    })
    .sort(
      (a, b) =>
        sortValue(a, sort).localeCompare(sortValue(b, sort)) *
        (reversed ? -1 : 1),
    );

  return (
    <Window
      buttons={<AdminWindowControls />}
      title="Player Panel"
      width={880}
      height={560}
    >
      <Window.Content className="AdminWindow">
        <Stack vertical fill>
          <Stack.Item>
            <Section fitted p={1}>
              <Stack align="center" wrap>
                <Stack.Item grow style={{ minWidth: '130px' }}>
                  <Input
                    fluid
                    autoFocus
                    value={search}
                    onChange={setSearch}
                    placeholder={
                      narrow
                        ? 'Search players…'
                        : 'Search player, name, role or area…'
                    }
                  />
                </Stack.Item>
                <Stack.Item>
                  <Button
                    selected={!expanded}
                    icon="bars"
                    tooltip="One line per player"
                    onClick={() => changeView(false)}
                  >
                    Compact
                  </Button>
                  <Button
                    selected={expanded}
                    icon="list"
                    tooltip="Show status, area, faction and available identifiers"
                    onClick={() => changeView(true)}
                  >
                    Expanded
                  </Button>
                </Stack.Item>
                <Stack.Item style={{ whiteSpace: 'normal' }}>
                  <Button
                    disabled={!rights.logs}
                    icon="skull"
                    onClick={() => act('body_history')}
                  >
                    All bodies
                  </Button>
                  <Button
                    disabled={!rights.logs}
                    icon="crosshairs"
                    onClick={() => act('combat')}
                  >
                    {shortLabels ? 'Combat' : 'Combat Overview'}
                  </Button>
                  <Button
                    icon="door-open"
                    disabled={!rights.ban || !data.round_started}
                    tooltip="Kick everyone who is still in the lobby"
                    onClick={() => act('kick_lobby', { afk_only: false })}
                  >
                    Kick lobby
                  </Button>
                  <Button
                    icon="bed"
                    disabled={!rights.ban || !data.round_started}
                    tooltip="Kick only the idle ones"
                    onClick={() => act('kick_lobby', { afk_only: true })}
                  >
                    {shortLabels ? 'Kick idle' : 'Kick idle in lobby'}
                  </Button>
                  <BanMode />
                </Stack.Item>
              </Stack>
              <Box
                mt={0.5}
                style={{ display: 'flex', flexWrap: 'wrap', gap: 2 }}
              >
                {FILTERS.map(([name, test], index) => (
                  <Button
                    key={name}
                    tooltip={
                      name === 'Humans' || name === 'Xenomorphs'
                        ? 'Includes ghosts whose last body was in this group'
                        : undefined
                    }
                    selected={filter === index}
                    onClick={() => setFilter(index)}
                  >
                    {name} ({players.filter(test).length})
                  </Button>
                ))}
              </Box>
            </Section>
          </Stack.Item>
          <Stack.Item grow>
            <div className="AdminRosterScroll" ref={list}>
              <Table
                className={
                  expanded ? 'AdminRoster AdminRoster--expanded' : 'AdminRoster'
                }
              >
                <Table.Row header>
                  {COLUMNS.filter(
                    ([id]) => identifiers || (id !== 'ip' && id !== 'cid'),
                  ).map(([id, name]) => (
                    <Table.Cell
                      key={id}
                      header
                      pb={0.5}
                      width={
                        id === 'status'
                          ? narrow
                            ? '58px'
                            : '82px'
                          : id === 'ip'
                            ? '119px'
                            : id === 'cid'
                              ? '94px'
                              : undefined
                      }
                    >
                      <Box
                        inline
                        style={{ cursor: 'pointer' }}
                        onClick={() => {
                          setReversed(sort === id && !reversed);
                          setSort(id);
                        }}
                      >
                        {name}{' '}
                        {sort === id && (
                          <Icon name={reversed ? 'caret-up' : 'caret-down'} />
                        )}
                      </Box>
                    </Table.Cell>
                  ))}
                  <Table.Cell
                    header
                    width={
                      narrow
                        ? '64px'
                        : !expanded || width < 1020
                          ? '153px'
                          : '321px'
                    }
                  />
                </Table.Row>
                {shown.map((player, index) => (
                  <Fragment key={player.ckey}>
                    <Row
                      player={player}
                      identifiers={identifiers}
                      compact={!expanded || width < 1020}
                      narrow={narrow}
                      open={player.ckey === selected}
                      striped={index % 2 === 1}
                    />
                    {expanded && (
                      <Summary
                        player={player}
                        identifiers={identifiers}
                        narrow={narrow}
                        striped={index % 2 === 1}
                      />
                    )}
                    {player.ckey === selected && (
                      <Details
                        player={player}
                        identifiers={identifiers}
                        narrow={narrow}
                        expanded={expanded}
                      />
                    )}
                  </Fragment>
                ))}
              </Table>
              {!shown.length && (
                <NoticeBox mt={1}>
                  {players.length
                    ? 'Nobody matches this search.'
                    : 'Nobody has connected yet.'}
                </NoticeBox>
              )}
            </div>
          </Stack.Item>
        </Stack>
      </Window.Content>
    </Window>
  );
};

type RowProps = {
  player: PlayerRow;
  open?: boolean;
  striped: boolean;
  compact: boolean;
  narrow: boolean;
  identifiers: boolean;
};

const Row = (props: RowProps) => {
  const { act } = useBackend<Data>();
  const { player, open, compact, narrow, identifiers } = props;
  const { ckey } = player;
  const name = plain(player.name);

  return (
    <Table.Row
      className="AdminRoster__player"
      style={{ cursor: 'pointer' }}
      color={player.connected ? undefined : MUTED}
      backgroundColor={
        open
          ? 'rgba(255, 255, 255, 0.12)'
          : props.striped
            ? 'rgba(255,255,255,0.045)'
            : undefined
      }
      onClick={() => act('select', { ckey })}
    >
      <Table.Cell py={0.25}>
        <Icon name={open ? 'chevron-down' : 'chevron-right'} mr={1} />
        <Box
          inline
          color={
            !player.connected ? '#ff807a' : player.idle ? '#ffbf5b' : '#66cf79'
          }
        >
          {!player.connected
            ? narrow
              ? 'Off'
              : 'Offline'
            : player.idle
              ? 'Idle'
              : narrow
                ? 'On'
                : 'Online'}
        </Box>
      </Table.Cell>
      <Table.Cell pr={0.5} bold>
        <span title={player.key}>{player.key}</span>
        {player.rank && (
          <Box inline ml={1} color="#7fb2ff">
            {player.rank}
          </Box>
        )}
      </Table.Cell>
      <Table.Cell pr={0.5}>{player.kind === 'lobby' ? '—' : name}</Table.Cell>
      <Table.Cell pr={0.5}>
        <span title={player.previous_role || player.role}>
          {player.kind === 'ghost' && player.previous_role ? (
            <>
              <Box inline color="#aabfff" bold>
                Ghost
              </Box>{' '}
              · {player.previous_role}
            </>
          ) : (
            player.role
          )}
        </span>
      </Table.Cell>
      {identifiers && (
        <>
          <Table.Cell pr={0.5}>{player.cid || '—'}</Table.Cell>
          <Table.Cell pr={0.5}>{player.ip || '—'}</Table.Cell>
        </>
      )}
      <Table.Cell textAlign="right">
        <Box onClick={(event) => event.stopPropagation()}>
          <RowButtons player={player} compact={compact} narrow={narrow} />
        </Box>
      </Table.Cell>
    </Table.Row>
  );
};

const Summary = ({
  player,
  identifiers,
  narrow,
  striped,
}: Omit<RowProps, 'compact' | 'open'>) => {
  const { data } = useBackend<Data>();
  const ago = player.connected ? player.idle : player.disconnected_ago;
  return (
    <Table.Row
      backgroundColor={striped ? 'rgba(255,255,255,0.045)' : undefined}
    >
      <Table.Cell colSpan={identifiers ? 7 : 5}>
        <div className="AdminRoster__summary">
          {typeof ago === 'number' && (
            <Box color={player.connected ? '#ffbf5b' : '#ff807a'}>
              {player.connected ? 'Idle' : 'Left'} {duration(ago)}
              {!player.connected && ' ago'}
            </Box>
          )}
          {player.state && (
            <Box color={stateColor(player.state)}>{player.state}</Box>
          )}
          {!!player.z && (
            <Box>
              {player.kind === 'ghost' && player.connected
                ? 'Ghost at '
                : !player.connected
                  ? 'Last at '
                  : ''}
              <PlaceButton place={player} />
            </Box>
          )}
          {!!player.faction && <span>{plain(player.faction)}</span>}
          {!!data.rights.ban && !identifiers && (
            <>
              {!!player.cid && <span>CID {player.cid}</span>}
              {!!player.ip && <span>IP {player.ip}</span>}
            </>
          )}
          {narrow && (
            <Box ml="auto">
              <RowButtons player={player} compact moreOnly />
            </Box>
          )}
        </div>
      </Table.Cell>
    </Table.Row>
  );
};

const RowButtons = ({
  player,
  compact,
  narrow,
  moreOnly,
}: {
  player: PlayerRow;
  moreOnly?: boolean;
  compact?: boolean;
  narrow?: boolean;
}) => {
  const { act, data } = useBackend<Data>();
  const { ckey } = player;
  const away = player.kind === 'gone' || player.kind === 'lobby';
  return (
    <>
      {!moreOnly && (
        <>
          <Button
            icon="user"
            tooltip="Player Panel"
            onClick={() => act('open_player', { ckey })}
          >
            {!compact && 'Panel'}
          </Button>
          <Button
            icon="location-dot"
            tooltip={
              player.kind === 'ghost' ? 'Jump to the ghost' : 'Jump as a ghost'
            }
            disabled={away}
            onClick={() => act('jump', { ckey })}
          >
            {!compact && 'Jump'}
          </Button>
        </>
      )}
      {!narrow && (
        <>
          <Button
            icon="eye"
            tooltip={
              player.kind === 'ghost' ? 'Follow the ghost' : 'Follow as a ghost'
            }
            disabled={away}
            onClick={() => act('follow', { ckey })}
          >
            {!compact && 'Follow'}
          </Button>
          <Button
            icon="scroll"
            tooltip="Logs"
            disabled={!data.rights.logs}
            onClick={() => act('open_player_logs', { ckey })}
          >
            {!compact && 'Logs'}
          </Button>
          <Button
            icon="note-sticky"
            tooltip={data.database_issue || 'Notes'}
            disabled={!data.rights.ban || !!data.database_issue}
            onClick={() => act('notes', { ckey })}
          >
            {!compact && 'Notes'}
          </Button>
        </>
      )}
    </>
  );
};

const Details = (props: {
  player: PlayerRow;
  identifiers: boolean;
  narrow: boolean;
  expanded: boolean;
}) => {
  const { act, data } = useBackend<Data>();
  const { player } = props;
  const { ckey } = player;
  const gone = player.kind === 'gone';
  return (
    <Table.Row backgroundColor="rgba(255, 255, 255, 0.06)">
      <Table.Cell colSpan={props.identifiers ? 7 : 5} p={1}>
        <Box
          mb={0.5}
          style={{ whiteSpace: 'normal', overflowWrap: 'anywhere' }}
        >
          <Connection {...player} /> · {player.key} · {plain(player.name)}{' '}
          {player.role} {player.state}
          {player.kind === 'ghost' && player.previous_role && (
            <Box mt={0.5}>
              Last body · {player.previous_role}{' '}
              {!!player.previous_id && (
                <>
                  <Button
                    icon="location-dot"
                    onClick={() => act('jump_body', { id: player.previous_id })}
                  >
                    Jump to body
                  </Button>
                  <Button
                    icon="skull"
                    onClick={() =>
                      act('review_previous', { ckey, id: player.previous_id })
                    }
                  >
                    View history
                  </Button>
                </>
              )}
            </Box>
          )}
          {player.kind !== 'lobby' &&
            !!player.real_name &&
            plain(player.real_name) !== plain(player.name) && (
              <> · Real name: {plain(player.real_name)}</>
            )}
          {!!data.rights.ban && !props.expanded && (
            <>
              {' '}
              · CID {player.cid || '—'} · IP {player.ip || '—'}
            </>
          )}
          {props.narrow && !props.expanded && (
            <Box mt={0.5}>
              <RowButtons player={player} />
            </Box>
          )}
        </Box>
        <Stack align="center" wrap>
          {!props.expanded && (
            <>
              <Stack.Item>
                {player.kind === 'ghost'
                  ? 'Ghost at'
                  : player.connected
                    ? 'At'
                    : 'Last at'}{' '}
                <PlaceButton place={player} />
              </Stack.Item>
              {!!player.faction && (
                <Stack.Item color={MUTED}>{plain(player.faction)}</Stack.Item>
              )}
            </>
          )}
          <Stack.Item
            grow
            color={MUTED}
            style={{ overflowWrap: 'anywhere', minWidth: 0 }}
          >
            Names this round: {player.names?.map(plain).join(', ') || 'none'}
          </Stack.Item>
          <Stack.Item>
            <Button
              icon="envelope"
              disabled={!player.connected}
              onClick={() => act('private_message', { ckey })}
            >
              Private Message
            </Button>
            <Button
              icon="crosshairs"
              disabled={!data.rights.logs}
              tooltip="Map this player's fights across all bodies"
              onClick={() => act('player_combat', { ckey })}
            >
              Fights
            </Button>
            <Button
              icon="brain"
              disabled={gone || !data.rights.subtle}
              tooltip="A voice in their head"
              onClick={() => act('subtle_message', { ckey })}
            >
              Subtle Message
            </Button>
            <Button
              icon="table-list"
              disabled={gone || !data.rights.varedit}
              onClick={() => act('view_variables', { ckey })}
            >
              View Variables
            </Button>
          </Stack.Item>
        </Stack>
      </Table.Cell>
    </Table.Row>
  );
};
