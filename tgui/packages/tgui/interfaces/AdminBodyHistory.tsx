import { useState } from 'react';
import {
  Box,
  Button,
  Icon,
  Input,
  LabeledList,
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
  clockTime,
  DANGER,
  duration,
  GOOD,
  MUTED,
  Place,
  PlaceButton,
  plain,
  stateColor,
  useAdminSize,
  WARNING,
} from './AdminTools/common';

type Body = {
  id: string;
  name: string;
  role: string;
  keys: string[];
  status: string;
  died_ago?: number;
  removed_ago?: number;
  created_ago: number;
  distance?: number;
};

export type BodyDetails = Body & {
  faction?: string;
  type: string;
  players: {
    ckey: string;
    key: string;
    first_ago?: number;
    last_ago?: number;
    here: boolean;
    disconnected: boolean;
    connected: boolean;
  }[];
  events: (Place & { ago: number; kind: string; text: string })[];
  trail: (Place & { ago: number })[];
  attackers: {
    ago: number;
    name: string;
    key?: string;
    weapon?: string;
    verb: string;
    own_side: boolean;
    hits: number;
  }[];
  pieces: (Place & { name: string; inside?: string })[];
  death_place?: Place;
  removal_place?: Place;
};

type Data = AdminWindowData & {
  bodies: Body[];
  selected?: BodyDetails;
  focused?: boolean;
  center?: Place;
  range: number;
  players_only: boolean;
};

const EVENT_LOOKS: Record<string, [string, string]> = {
  join: ['right-to-bracket', GOOD],
  leave: ['right-from-bracket', WARNING],
  move: ['brain', '#c9a6ff'],
  death: ['skull', DANGER],
  destroyed: ['bomb', DANGER],
  sleep: ['moon', WARNING],
  wake: ['sun', GOOD],
  gone: ['circle-xmark', MUTED],
};

export const AdminBodyHistory = () => {
  const { width } = useAdminSize();
  const { act, data } = useBackend<Data>();
  const { bodies = [], selected, center, range, players_only } = data;
  const [search, setSearch] = useState('');
  const needle = search.toLowerCase();
  const shown = bodies
    .filter((body) =>
      [body.name, body.role, ...body.keys]
        .map(plain)
        .join(' ')
        .toLowerCase()
        .includes(needle),
    )
    .sort((a, b) =>
      center
        ? (a.distance || 0) - (b.distance || 0)
        : (a.died_ago ?? 1e9 + a.created_ago) -
          (b.died_ago ?? 1e9 + b.created_ago),
    )
    .slice(0, 300);

  return (
    <Window
      buttons={<AdminWindowControls />}
      title="Body History"
      width={900}
      height={610}
    >
      <Window.Content className="AdminWindow">
        <Stack fill>
          {!data.focused && (
            <Stack.Item width={Math.min(330, Math.floor(width * 0.34)) + 'px'}>
              <Section
                fill
                scrollable
                title={center ? 'Nearby' : 'This round'}
                buttons={
                  <Button icon="rotate" onClick={() => act('refresh')}>
                    Refresh
                  </Button>
                }
              >
                <Box mb={1}>
                  <Button
                    icon="location-dot"
                    selected={!!center}
                    tooltip={`Bodies, pieces and deaths within ${range} tiles of where you are`}
                    onClick={() => act('show_nearby')}
                  >
                    Near me
                  </Button>
                  <Button selected={!center} onClick={() => act('show_all')}>
                    Everyone
                  </Button>
                  {!center && (
                    <Button.Checkbox
                      checked={!players_only}
                      onClick={() => act('toggle_players_only')}
                    >
                      With NPCs
                    </Button.Checkbox>
                  )}
                </Box>
                <Input
                  fluid
                  mb={1}
                  value={search}
                  onChange={setSearch}
                  placeholder="Search by player or character"
                />
                {!shown.length && (
                  <NoticeBox>
                    {center
                      ? `No bodies within ${range} tiles.`
                      : 'No bodies yet.'}
                  </NoticeBox>
                )}
                {shown.map((body) => (
                  <Button
                    key={body.id}
                    fluid
                    mb={0.5}
                    py={0.3}
                    color="transparent"
                    selected={selected?.id === body.id}
                    onClick={() => act('select', { id: body.id })}
                  >
                    <Box bold>{plain(body.name)}</Box>
                    <Box>
                      {body.keys.join(', ') || 'Never played'}, {body.role}
                    </Box>
                    <Box color={stateColor(body.status)}>
                      {body.status}
                      {typeof body.died_ago === 'number' &&
                        ` ${duration(body.died_ago)} ago`}
                      {typeof body.distance === 'number' &&
                        ` · ${body.distance ? `${body.distance} tiles away` : 'right here'}`}
                    </Box>
                  </Button>
                ))}
              </Section>
            </Stack.Item>
          )}
          <Stack.Item grow basis={0}>
            <Stack vertical fill>
              {data.focused && (
                <Stack.Item>
                  <Button
                    icon="list"
                    onClick={() => {
                      setSearch('');
                      act('show_all');
                    }}
                  >
                    Browse all bodies
                  </Button>
                  <Button icon="rotate" onClick={() => act('refresh')}>
                    Refresh
                  </Button>
                </Stack.Item>
              )}
              <Stack.Item grow basis={0}>
                {selected ? (
                  <BodyRecordDetails key={selected.id} body={selected} />
                ) : (
                  <Section fill>
                    <NoticeBox>
                      {data.focused
                        ? 'This record is unavailable.'
                        : 'Pick a body on the left to see its history.'}
                    </NoticeBox>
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

export const BodyRecordDetails = (props: { body: BodyDetails }) => {
  const { act, data } = useBackend<Data>();
  const { body } = props;
  const time = (ago: number) => (
    <>
      <Box inline color={MUTED} width="62px">
        {clockTime(data.clock, ago)}
      </Box>
      <Box inline color={MUTED} width="80px">
        {duration(ago)} ago
      </Box>
    </>
  );
  return (
    <Section
      fill
      scrollable
      title={plain(body.name)}
      buttons={
        <>
          <Button
            icon="location-dot"
            tooltip="Jump to this body or its last recorded location"
            onClick={() => act('jump_body', { id: body.id })}
          >
            Jump to
          </Button>
          <Button
            icon="scroll"
            disabled={!data.rights.logs}
            tooltip="Works after the body is gone too"
            onClick={() => act('body_logs', { id: body.id })}
          >
            Logs
          </Button>
        </>
      }
    >
      <LabeledList>
        <LabeledList.Item label="State" color={stateColor(body.status)}>
          {body.status}
          {typeof body.died_ago === 'number' &&
            `, died ${duration(body.died_ago)} ago`}
        </LabeledList.Item>
        <LabeledList.Item label="Role">
          {body.role}
          {!!body.faction && `, ${plain(body.faction)}`}
        </LabeledList.Item>
        {!!body.removal_place?.z && (
          <LabeledList.Item label="Removed at">
            <PlaceButton place={body.removal_place} />{' '}
            {typeof body.removed_ago === 'number' &&
              duration(body.removed_ago) + ' ago'}
          </LabeledList.Item>
        )}
        {!!body.death_place && (
          <LabeledList.Item label="Died at">
            <PlaceButton place={body.death_place} />
          </LabeledList.Item>
        )}
      </LabeledList>

      <Section title="Who played it" mt={1}>
        {!body.players.length && (
          <Box color={MUTED}>No controllers recorded.</Box>
        )}
        <Table>
          {body.players.map((player) => (
            <Table.Row key={player.ckey} className="candystripe">
              <Table.Cell p={0.5} bold>
                {player.key}
              </Table.Cell>
              <Table.Cell>
                {typeof player.first_ago === 'number' ? (
                  <>
                    from {clockTime(data.clock, player.first_ago)}{' '}
                    {typeof player.last_ago === 'number'
                      ? `to ${clockTime(data.clock, player.last_ago)}`
                      : player.here
                        ? 'until now'
                        : ''}
                  </>
                ) : (
                  'Time unknown'
                )}
              </Table.Cell>
              <Table.Cell color={MUTED}>
                {player.here
                  ? 'In it now'
                  : player.disconnected
                    ? 'Disconnected from it'
                    : typeof player.first_ago === 'number'
                      ? 'Left it'
                      : 'Past controller'}
                {!player.connected && ', not connected now'}
              </Table.Cell>
              <Table.Cell collapsing>
                <Button
                  icon="user"
                  onClick={() => act('open_player', { ckey: player.ckey })}
                >
                  Player Panel
                </Button>
                <Button
                  icon="scroll"
                  disabled={!data.rights.logs}
                  onClick={() => act('open_player_logs', { ckey: player.ckey })}
                >
                  Logs
                </Button>
              </Table.Cell>
            </Table.Row>
          ))}
        </Table>
      </Section>

      <Section title="What happened to it">
        {body.events
          .slice()
          .reverse()
          .map((event, index) => {
            const [icon, color] = EVENT_LOOKS[event.kind] || ['circle', MUTED];
            return (
              <Stack key={index} className="candystripe" p={0.3} align="center">
                <Stack.Item>{time(event.ago)}</Stack.Item>
                <Stack.Item width="20px">
                  <Icon name={icon} color={color} />
                </Stack.Item>
                <Stack.Item grow basis={0}>
                  {plain(event.text)}
                </Stack.Item>
                <Stack.Item>
                  <PlaceButton place={event} />
                </Stack.Item>
              </Stack>
            );
          })}
      </Section>

      <Section title="Last hit by">
        {!body.attackers.length && (
          <Box color={MUTED}>Nobody hit it, as far as the logs know.</Box>
        )}
        {body.attackers
          .slice()
          .reverse()
          .map((attack, index) => (
            <Box key={index} className="candystripe" p={0.3}>
              {time(attack.ago)}
              <Box inline bold>
                {plain(attack.name)}
              </Box>
              {!!attack.key && ` (${attack.key})`} {attack.verb} it
              {!!attack.weapon && ` with ${plain(attack.weapon)}`}
              {attack.hits > 1 && ` ${attack.hits} times`}
              {!!attack.own_side && (
                <Box inline ml={1} color={WARNING}>
                  <Icon name="triangle-exclamation" /> own side
                </Box>
              )}
            </Box>
          ))}
      </Section>

      <Section title="Where it is now">
        {!body.pieces.length && <Box color={MUTED}>Nothing of it is left.</Box>}
        {body.pieces.map((piece, index) => (
          <Box key={index} inline mr={2} mb={0.5}>
            {plain(piece.name)}
            {!!piece.inside && ` in ${plain(piece.inside)}`}{' '}
            <PlaceButton place={piece} />
          </Box>
        ))}
      </Section>

      <Section title="Where it has been">
        {body.trail
          .slice()
          .reverse()
          .map((step, index) => (
            <Box key={index} className="candystripe" p={0.3}>
              {time(step.ago)}
              <PlaceButton place={step} />
            </Box>
          ))}
      </Section>
    </Section>
  );
};
