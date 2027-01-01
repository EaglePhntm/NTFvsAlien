import { Fragment, useState } from 'react';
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

export const AdminPlayerOverview = () => {
  const { act, data } = useBackend<Data>();
  const { players = [], selected, rights } = data;
  const { width } = useAdminSize();
  const identifiers = !!rights.ban && width >= 1140;
  const compact = width < 990;
  const narrow = width < 680;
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
                <Stack.Item grow style={{ minWidth: '165px' }}>
                  <Input
                    fluid
                    autoFocus
                    value={search}
                    onChange={setSearch}
                    placeholder={
                      rights.ban
                        ? 'Search by player, character, old names, role, place, computer ID or IP'
                        : 'Search by player, character, old names, role or place'
                    }
                  />
                </Stack.Item>
                <Stack.Item style={{ whiteSpace: 'normal' }}>
                  <Button
                    disabled={!rights.logs}
                    icon="skull"
                    onClick={() => act('body_history')}
                  >
                    {compact ? 'Bodies' : 'Body History'}
                  </Button>
                  <Button
                    disabled={!rights.logs}
                    icon="crosshairs"
                    onClick={() => act('combat')}
                  >
                    {compact ? 'Combat' : 'Combat Overview'}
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
                    {compact ? 'Kick idle' : 'Kick idle in lobby'}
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
            <Section fill scrollable>
              <Table className="AdminRoster">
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
                            : '96px'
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
                    width={narrow ? '64px' : compact ? '153px' : '321px'}
                  />
                </Table.Row>
                {shown.map((player) => (
                  <Fragment key={player.ckey}>
                    <Row
                      player={player}
                      identifiers={identifiers}
                      compact={compact}
                      narrow={narrow}
                      open={player.ckey === selected}
                    />
                    {player.ckey === selected && (
                      <Details
                        player={player}
                        identifiers={identifiers}
                        narrow={narrow}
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
            </Section>
          </Stack.Item>
        </Stack>
      </Window.Content>
    </Window>
  );
};

type RowProps = {
  player: PlayerRow;
  open?: boolean;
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
      className="candystripe"
      style={{ cursor: 'pointer' }}
      color={player.connected ? undefined : MUTED}
      backgroundColor={open ? 'rgba(255, 255, 255, 0.12)' : undefined}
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
        {player.key}
        {player.rank && (
          <Box inline ml={1} color="#7fb2ff">
            {player.rank}
          </Box>
        )}
      </Table.Cell>
      <Table.Cell pr={0.5}>{player.kind === 'lobby' ? '—' : name}</Table.Cell>
      <Table.Cell pr={0.5}>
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
        {!compact && player.kind !== 'lobby' && player.state && (
          <Box inline ml={1} color={stateColor(player.state)}>
            {player.state}
          </Box>
        )}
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

const RowButtons = ({
  player,
  compact,
  narrow,
}: {
  player: PlayerRow;
  compact?: boolean;
  narrow?: boolean;
}) => {
  const { act, data } = useBackend<Data>();
  const { ckey } = player;
  const away = player.kind === 'gone' || player.kind === 'lobby';
  return (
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
                    onClick={() => act('open_body', { id: player.previous_id })}
                  >
                    Body History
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
          {!!data.rights.ban && !props.identifiers && (
            <>
              {' '}
              · CID {player.cid || '—'} · IP {player.ip || '—'}
            </>
          )}
          {props.narrow && (
            <Box mt={0.5}>
              <RowButtons player={player} />
            </Box>
          )}
        </Box>
        <Stack align="center" wrap>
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
          <Stack.Item grow color={MUTED}>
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
