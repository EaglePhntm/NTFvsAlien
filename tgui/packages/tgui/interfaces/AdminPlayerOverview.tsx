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
  Tabs,
} from 'tgui-core/components';

import { useBackend } from '../backend';
import { Window } from '../layouts';
import {
  AdminWindowData,
  Connection,
  MUTED,
  Place,
  PlaceButton,
  plain,
  stateColor,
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
  ['Humans', (player) => player.kind === 'human'],
  ['Xenomorphs', (player) => player.kind === 'xeno'],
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
    <Window title="Player Panel" width={1180} height={680}>
      <Window.Content className="AdminWindow">
        <Stack vertical fill>
          <Stack.Item>
            <Section fitted p={1}>
              <Stack align="center">
                <Stack.Item grow>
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
                <Stack.Item>
                  <Button
                    disabled={!rights.logs}
                    icon="skull"
                    onClick={() => act('body_history')}
                  >
                    Body History
                  </Button>
                  <Button
                    disabled={!rights.logs}
                    icon="crosshairs"
                    onClick={() => act('combat')}
                  >
                    Combat Overview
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
                    Kick idle in lobby
                  </Button>
                </Stack.Item>
              </Stack>
              <Tabs mt={1} mb={0}>
                {FILTERS.map(([name, test], index) => (
                  <Tabs.Tab
                    key={name}
                    selected={filter === index}
                    onClick={() => setFilter(index)}
                  >
                    {name} ({players.filter(test).length})
                  </Tabs.Tab>
                ))}
              </Tabs>
            </Section>
          </Stack.Item>
          <Stack.Item grow>
            <Section fill scrollable>
              <Table>
                <Table.Row header>
                  {COLUMNS.filter(
                    ([id]) => rights.ban || (id !== 'ip' && id !== 'cid'),
                  ).map(([id, name]) => (
                    <Table.Cell key={id} header pb={1}>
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
                  <Table.Cell header collapsing />
                </Table.Row>
                {shown.map((player) => (
                  <Fragment key={player.ckey}>
                    <Row
                      player={player}
                      rights={rights}
                      open={player.ckey === selected}
                    />
                    {player.ckey === selected && <Details player={player} />}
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
  rights: Data['rights'];
  open?: boolean;
};

const Row = (props: RowProps) => {
  const { act, data } = useBackend<Data>();
  const { player, rights, open } = props;
  const { ckey } = player;
  const gone = player.kind === 'gone';
  const name = plain(player.name);
  const realName = plain(player.real_name);
  return (
    <Table.Row
      className="candystripe"
      style={{ cursor: 'pointer' }}
      color={player.connected ? undefined : MUTED}
      backgroundColor={open ? 'rgba(255, 255, 255, 0.12)' : undefined}
      onClick={() => act('select', { ckey })}
    >
      <Table.Cell collapsing py={0.5} pr={2}>
        <Icon name={open ? 'chevron-down' : 'chevron-right'} mr={1} />
        <Connection {...player} />
      </Table.Cell>
      <Table.Cell pr={2} bold>
        {player.key}
        {player.rank && (
          <Box inline ml={1} color="#7fb2ff">
            {player.rank}
          </Box>
        )}
      </Table.Cell>
      <Table.Cell pr={2}>
        {name}
        {realName !== name && (
          <Box inline ml={1} color={MUTED}>
            really {realName}
          </Box>
        )}
      </Table.Cell>
      <Table.Cell pr={2}>
        {player.role}
        {player.state && (
          <Box inline ml={1} color={stateColor(player.state)}>
            {player.state}
          </Box>
        )}
      </Table.Cell>
      {!!rights.ban && (
        <>
          <Table.Cell collapsing pr={2}>
            {player.cid || '—'}
          </Table.Cell>
          <Table.Cell collapsing pr={2}>
            {player.ip || '—'}
          </Table.Cell>
        </>
      )}
      <Table.Cell collapsing textAlign="right">
        <Box onClick={(event) => event.stopPropagation()}>
          <Button icon="user" onClick={() => act('open_player', { ckey })}>
            Player Panel
          </Button>
          <Button
            icon="location-dot"
            disabled={gone || player.kind === 'lobby'}
            tooltip="Go there as a ghost"
            onClick={() => act('jump', { ckey })}
          >
            Jump
          </Button>
          <Button
            icon="eye"
            disabled={gone || player.kind === 'lobby'}
            tooltip="Follow them as a ghost"
            onClick={() => act('follow', { ckey })}
          >
            Follow
          </Button>
          <Button
            icon="scroll"
            disabled={!rights.logs}
            onClick={() => act('open_player_logs', { ckey })}
          >
            Logs
          </Button>
          <Button
            icon="note-sticky"
            disabled={!rights.ban || !!data.database_issue}
            tooltip={data.database_issue || undefined}
            onClick={() => act('notes', { ckey })}
          >
            Notes
          </Button>
        </Box>
      </Table.Cell>
    </Table.Row>
  );
};

const Details = (props: { player: PlayerRow }) => {
  const { act, data } = useBackend<Data>();
  const { player } = props;
  const { ckey } = player;
  const gone = player.kind === 'gone';
  return (
    <Table.Row backgroundColor="rgba(255, 255, 255, 0.06)">
      <Table.Cell colSpan={data.rights.ban ? 7 : 5} p={1}>
        <Stack align="center" wrap>
          <Stack.Item>
            {player.connected ? 'At' : 'Last at'} <PlaceButton place={player} />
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
