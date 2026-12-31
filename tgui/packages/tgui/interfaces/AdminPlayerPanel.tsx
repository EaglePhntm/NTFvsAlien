import { useState } from 'react';
import {
  Box,
  Button,
  Input,
  LabeledList,
  NoticeBox,
  ProgressBar,
  Section,
  Stack,
  Table,
  Tabs,
} from 'tgui-core/components';

import { useBackend, useSharedState } from '../backend';
import { Window } from '../layouts';
import { BodyDetails, BodyRecordDetails } from './AdminBodyHistory';
import {
  AdminWindowControls,
  AdminWindowData,
  BanMode,
  Connection,
  DANGER,
  duration,
  MUTED,
  Place,
  PlaceButton,
  plain,
  stateColor,
} from './AdminTools/common';

type Player = {
  ckey: string;
  key: string;
  connected: boolean;
  disconnected_ago?: number;
  connected_ago?: number;
  times_connected: number;
  round_seconds: number;
  idle?: number;
  rank?: string;
  ip?: string;
  cid?: string;
  byond_version?: string;
  first_seen?: string;
  account_date?: string;
  matches?: {
    cid: string;
    ip: string;
    round_cid: boolean;
    round_ip: boolean;
  };
  names: string[];
  muted?: number;
  last_name?: string;
  last_role?: string;
  last_place?: Place;
};

type Mob = {
  target_id: string;
  occupant?: string;
  name: string;
  real_name: string;
  type: string;
  role: string;
  faction?: string;
  state?: string;
  kind: string;
  living: boolean;
  place: Place;
  asleep: boolean;
  frozen: boolean;
  played: boolean;
  body_id?: string;
  health?: number;
  max_health?: number;
  damage?: Record<string, number>;
};

type Body = {
  keys: string[];
  removed_ago?: number;
  id: string;
  name: string;
  role: string;
  status: string;
  died_ago?: number;
  created_ago?: number;
  exists: boolean;
  shown: boolean;
  playing: boolean;
  latest?: boolean;
};

type TraitInfo = { id: string; name: string; about: string };

type Data = AdminWindowData & {
  database_issue?: string | null;
  player?: Player;
  mob?: Mob;
  moved_to?: { name: string; role: string };
  bodies?: Body[];
  review?: BodyDetails;
  inspected?: Body;
  traits?: { id: string; sources: string[]; admin_added: boolean }[];
  all_traits: TraitInfo[];
  transformations: Record<string, Record<string, string>>;
  mutes: { name: string; flag: number }[];
  ban_database: boolean;
  exp_tracking: boolean;
};

const TABS: [string, string][] = [
  ['Actions', 'bolt'],
  ['Account', 'id-card'],
  ['Transform', 'shuffle'],
  ['Traits', 'dna'],
  ['Bodies', 'skull'],
];

export const AdminPlayerPanel = () => {
  const { act, data } = useBackend<Data>();
  const { player, mob, moved_to } = data;
  const [selectedTab, setTab] = useSharedState(
    'tab',
    !mob && player ? 'Account' : 'Actions',
  );
  const tab =
    data.review && data.rights.logs
      ? 'Bodies'
      : selectedTab === 'Bodies' && !data.rights.logs
        ? 'Actions'
        : selectedTab;
  const showHistory = (id: string) => {
    act('review_body', { id });
    setTab('Bodies');
  };
  const tabs = TABS.filter(([name]) => name !== 'Bodies' || data.rights.logs);
  const title = [
    player?.key,
    plain(mob?.real_name || data.inspected?.name || player?.last_name),
  ]
    .filter(Boolean)
    .join(' as ');

  return (
    <Window
      buttons={<AdminWindowControls />}
      title={`Player Panel: ${title}`}
      width={685}
      height={610}
    >
      <Window.Content className="AdminWindow">
        <Stack vertical fill>
          <Stack.Item>
            <Header showHistory={showHistory} />
            {!!mob?.occupant && mob.occupant !== player?.key && (
              <NoticeBox danger>
                {mob.occupant} controls this body. Account actions still apply
                to {player?.key || 'nobody'}.
              </NoticeBox>
            )}
            {!!moved_to && (
              <NoticeBox>
                {player?.key} has left this body and is now{' '}
                {plain(moved_to.name)} ({moved_to.role}).{' '}
                <Button onClick={() => act('go_to_player')}>
                  Switch to that one
                </Button>
              </NoticeBox>
            )}
            {!mob && (data.inspected || !data.bodies?.length) && (
              <NoticeBox>
                {data.inspected ? (
                  <>
                    {' '}
                    {plain(data.inspected.name)} · {data.inspected.status}
                  </>
                ) : (
                  'This body is no longer available.'
                )}
                {!!data.bodies?.length && (
                  <Button ml={1} onClick={() => setTab('Bodies')}>
                    View bodies
                  </Button>
                )}
              </NoticeBox>
            )}
          </Stack.Item>
          <Stack.Item>
            <Tabs mb={0}>
              {tabs.map(([name, icon]) => (
                <Tabs.Tab
                  key={name}
                  icon={icon}
                  selected={tab === name}
                  onClick={() => {
                    if (data.review) act('review_body', {});
                    setTab(name);
                  }}
                >
                  {name === 'Traits' ? 'Add/Remove Traits' : name}
                  {name === 'Bodies' &&
                    !!data.bodies?.length &&
                    ' (' + data.bodies.length + ')'}
                </Tabs.Tab>
              ))}
            </Tabs>
          </Stack.Item>
          <Stack.Item grow>
            {tab === 'Bodies' && data.review ? (
              <Stack vertical fill>
                <Stack.Item>
                  <Button
                    icon="arrow-left"
                    onClick={() => {
                      act('review_body', {});
                      setTab('Bodies');
                    }}
                  >
                    Back to {player?.key ? player.key + "'s bodies" : 'bodies'}
                  </Button>
                </Stack.Item>
                <Stack.Item grow basis={0}>
                  <BodyRecordDetails
                    key={data.review.id}
                    body={{
                      ...data.review,
                      name:
                        data.bodies?.find((body) => body.id === data.review?.id)
                          ?.name || data.review.name,
                    }}
                  />
                </Stack.Item>
              </Stack>
            ) : (
              <Section key={tab} fill scrollable>
                {tab === 'Actions' && <Actions />}
                {tab === 'Account' && <Account />}
                {tab === 'Transform' && <Transform />}
                {tab === 'Traits' && <Traits />}
                {tab === 'Bodies' && <Bodies />}
              </Section>
            )}
          </Stack.Item>
        </Stack>
      </Window.Content>
    </Window>
  );
};

const Header = ({ showHistory }: { showHistory: (id: string) => void }) => {
  const { act, data } = useBackend<Data>();
  const { player, mob, rights } = data;
  const ckey = player?.ckey;
  const place = mob ? mob.place : player?.last_place;
  const latest =
    data.bodies?.find((body) => body.latest) ||
    data.bodies?.[data.bodies.length - 1];
  const previous = data.inspected?.keys || [];
  return (
    <Section>
      <Stack>
        <Stack.Item grow basis={0}>
          <LabeledList>
            <LabeledList.Item label="Player">
              {player ? (
                <>
                  <Box inline bold mr={1}>
                    {player.key}
                  </Box>
                  <Connection {...player} />
                </>
              ) : (
                <Box color={MUTED}>
                  {previous.length
                    ? 'Previously controlled by ' + previous.join(', ')
                    : 'No linked account'}
                </Box>
              )}
            </LabeledList.Item>
            <LabeledList.Item label={mob ? 'Character' : 'Was'}>
              {plain(
                mob?.real_name || data.inspected?.name || player?.last_name,
              ) || '—'}
              {!!mob && plain(mob.name) !== plain(mob.real_name) && (
                <Box inline ml={1} color={MUTED}>
                  looks like {plain(mob.name)}
                </Box>
              )}
            </LabeledList.Item>
            <LabeledList.Item label="Role">
              {mob?.role || data.inspected?.role || player?.last_role || '—'}
              {!!mob?.faction && (
                <Box inline ml={1} color={MUTED}>
                  {plain(mob.faction)}
                </Box>
              )}
            </LabeledList.Item>
            {mob?.kind === 'ghost' && !latest && rights.logs && (
              <LabeledList.Item label="Previous body">
                No linked body recorded
              </LabeledList.Item>
            )}
            <LabeledList.Item
              label={
                mob?.kind === 'ghost'
                  ? 'Ghost at'
                  : mob
                    ? 'Place'
                    : 'Last place'
              }
            >
              <PlaceButton place={place} />
            </LabeledList.Item>
          </LabeledList>
        </Stack.Item>
        <Stack.Item width="37%">
          {!!mob?.living && (
            <>
              <Box mb={0.5}>
                <Box inline bold color={stateColor(mob.state)}>
                  {mob.state}
                </Box>
                {!!mob.asleep && ', kept asleep by an admin'}
                {!!mob.frozen && ', frozen by an admin'}
              </Box>
              <ProgressBar
                value={(mob.health || 0) / (mob.max_health || 100)}
                ranges={{
                  good: [0.7, Infinity],
                  average: [0.3, 0.7],
                  bad: [-Infinity, 0.3],
                }}
              >
                {mob.health} / {mob.max_health} health
              </ProgressBar>
              <Box mt={0.5} color={MUTED}>
                {Object.entries(mob.damage || {})
                  .filter(([, amount]) => amount)
                  .map(([type, amount]) => `${type} ${amount}`)
                  .join(', ') || 'Unhurt'}
              </Box>
            </>
          )}
        </Stack.Item>
      </Stack>
      {!!latest &&
        (mob?.kind === 'lobby' ||
          mob?.kind === 'ghost' ||
          (!mob && !data.inspected)) && (
          <Box mt={0.6} p={0.6} backgroundColor="#232c34">
            <Box bold inline mr={1}>
              Previous body
            </Box>
            {plain(latest.name)} · {latest.role} ·{' '}
            <Box inline color={stateColor(latest.status)}>
              {latest.status}
            </Box>{' '}
            <Button
              icon="location-dot"
              tooltip="Jump to the body or its last recorded location"
              onClick={() => act('jump_body', { id: latest.id })}
            >
              Jump to body
            </Button>
            {data.review?.id !== latest.id && (
              <Button
                icon="clock-rotate-left"
                onClick={() => showHistory(latest.id)}
              >
                View history
              </Button>
            )}
          </Box>
        )}
      <Box mt={1}>
        <Button
          icon="envelope"
          disabled={!player?.connected}
          onClick={() => act('private_message', { ckey })}
        >
          Private Message
        </Button>
        <Button
          icon="brain"
          disabled={!mob || !rights.subtle}
          tooltip="A voice in their head"
          onClick={() => act('subtle_message', { target_id: mob?.target_id })}
        >
          Subtle Message
        </Button>
        <Button
          icon="scroll"
          disabled={!rights.logs}
          onClick={() => act('logs')}
        >
          Logs
        </Button>
        <Button
          icon="note-sticky"
          disabled={!rights.ban || !player || !!data.database_issue}
          tooltip={data.database_issue || undefined}
          onClick={() => act('notes', { ckey })}
        >
          Notes
        </Button>
        <Button
          icon="eye"
          disabled={!mob || mob.kind === 'lobby'}
          tooltip="Follow them as a ghost"
          onClick={() => act('follow', { target_id: mob?.target_id })}
        >
          Follow
        </Button>
        <Button
          icon="table-list"
          disabled={!mob || !rights.varedit}
          onClick={() => act('view_variables', { target_id: mob?.target_id })}
        >
          View Variables
        </Button>
      </Box>
    </Section>
  );
};

type ActionProps = {
  action: string;
  icon: string;
  children: string;
  color?: string;
  tooltip?: string;
  /** Shown but not clickable, with the reason as tooltip. */
  blocked?: string | false;
};

const ActionButton = (props: ActionProps) => {
  const { act, data } = useBackend<Data>();
  const { action, icon, children, color, tooltip, blocked } = props;
  return (
    <Button
      m={0.2}
      minWidth="124px"
      icon={icon}
      color={color}
      disabled={!!blocked}
      tooltip={blocked || tooltip}
      onClick={() => act(action, { target_id: data.mob?.target_id })}
    >
      {children}
    </Button>
  );
};

const NO_FUN = 'You need fun rights for this';

const Actions = () => {
  const { data } = useBackend<Data>();
  const { mob, rights } = data;
  if (!mob) {
    return <NoticeBox>There is no mob to act on.</NoticeBox>;
  }
  const lobby = mob.kind === 'lobby';
  const notLiving = !mob.living && 'Only for living mobs';
  const notHuman = mob.kind !== 'human' && 'Only for humans';
  return (
    <>
      <Section title="Care">
        <ActionButton
          action="heal"
          icon="heart"
          color="good"
          blocked={notLiving}
        >
          Heal
        </ActionButton>
        <ActionButton
          action="freeze"
          icon="snowflake"
          color={mob.frozen ? 'average' : undefined}
          blocked={notLiving}
          tooltip="Stop movement and actions without putting this body to sleep"
        >
          {mob.frozen ? 'Unfreeze' : 'Freeze'}
        </ActionButton>
        <ActionButton
          action="sleep"
          icon="moon"
          blocked={notLiving}
          tooltip="They can't do anything until you wake them"
        >
          {mob.asleep ? 'Wake Up' : 'Put to Sleep'}
        </ActionButton>
        <ActionButton
          action="cookie"
          icon="cookie"
          blocked={!rights.fun && NO_FUN}
        >
          Give Cookie
        </ActionButton>
        <ActionButton
          action="fortune_cookie"
          icon="cookie-bite"
          blocked={!rights.fun && NO_FUN}
          tooltip="Xenomorphs get a tip instead"
        >
          Give Fortune Cookie
        </ActionButton>
      </Section>
      <Section title="Move">
        <ActionButton
          action="jump_as_ghost"
          blocked={lobby && 'In the lobby'}
          icon="ghost"
          tooltip="Leaves your body behind"
        >
          Jump as Ghost
        </ActionButton>
        <ActionButton
          action="jump_to"
          icon="person-walking"
          tooltip="Teleports the mob you're in to them"
        >
          Jump To
        </ActionButton>
        <ActionButton
          action="get_mob"
          icon="hand"
          tooltip="Teleports them to you"
        >
          Get Mob
        </ActionButton>
        <ActionButton action="send_mob" icon="share">
          Send Mob
        </ActionButton>
        <ActionButton
          action="thunderdome"
          icon="trophy"
          blocked={lobby && 'In the lobby'}
        >
          Thunderdome
        </ActionButton>
        <ActionButton
          action="lobby"
          icon="door-open"
          blocked={!mob.occupant && 'Nobody is controlling this body'}
        >
          Send to Lobby
        </ActionButton>
        <ActionButton action="cryo" icon="snowflake" blocked={notLiving}>
          Cryo
        </ActionButton>
      </Section>
      <Section title="Administration">
        <Box mb={0.5} color={MUTED} style={{ overflowWrap: 'anywhere' }}>
          Mob type: {mob.type}
        </Box>
        <ActionButton action="objectives" icon="list-check">
          Objectives
        </ActionButton>
        <ActionButton action="fingerprints" icon="fingerprint">
          Fingerprints
        </ActionButton>
        <ActionButton
          action="mark"
          icon="bookmark"
          blocked={!rights.debug && 'Requires debug rights'}
        >
          Mark object
        </ActionButton>
        <ActionButton
          action="narrate"
          icon="comment"
          blocked={!rights.fun && 'Requires fun rights'}
        >
          Direct narrate
        </ActionButton>
        <ActionButton action="smite" icon="bolt" blocked={notLiving}>
          Smite
        </ActionButton>
        {(mob.kind === 'human' || mob.kind === 'ghost') && (
          <ActionButton
            action="equipment"
            icon="shirt"
            blocked={!rights.fun && 'Requires fun rights'}
          >
            Equipment
          </ActionButton>
        )}
        {mob.kind === 'xeno' && (
          <ActionButton
            action="xeno_panel"
            icon="spider"
            blocked={!rights.fun && 'Requires fun rights'}
          >
            Xeno panel
          </ActionButton>
        )}
      </Section>
      <Section title="Change">
        <ActionButton
          action="rank_and_equipment"
          icon="shirt"
          blocked={notHuman || (!rights.fun && NO_FUN)}
        >
          Rank and Equipment
        </ActionButton>
        <ActionButton
          action="edit_appearance"
          icon="palette"
          blocked={notHuman || (!rights.fun && NO_FUN)}
        >
          Edit Appearance
        </ActionButton>
        <ActionButton
          action="randomize_name"
          icon="signature"
          blocked={notHuman || (!rights.fun && NO_FUN)}
        >
          Randomize Name
        </ActionButton>
        <ActionButton
          action="rouny"
          icon="paw"
          blocked={
            (mob.kind !== 'xeno' && 'Only for xenomorphs') ||
            (!rights.fun && NO_FUN)
          }
        >
          Toggle Rouny Sprites
        </ActionButton>
        <ActionButton
          action="check_contents"
          icon="box-open"
          blocked={notLiving || (!rights.debug && 'You need debug rights')}
        >
          Check Contents
        </ActionButton>
        <ActionButton
          action="offer"
          icon="users"
          blocked={notLiving}
          tooltip="Lets ghosts take this mob"
        >
          Offer Mob
        </ActionButton>
        <ActionButton
          action="give"
          icon="user-plus"
          blocked={notLiving || (!!mob.occupant && 'This body is occupied')}
          tooltip="Gives this mob to a player you pick"
        >
          Give Mob
        </ActionButton>
        <ActionButton action="gib" icon="bomb" color="bad" blocked={notLiving}>
          Gib
        </ActionButton>
      </Section>
    </>
  );
};

const Account = () => {
  const { act, data } = useBackend<Data>();
  const { player, rights, mutes, ban_database } = data;
  const [showCid, setShowCid] = useState(false);
  const [showIp, setShowIp] = useState(false);
  if (!player) {
    return (
      <NoticeBox>
        {data.inspected?.keys?.length
          ? 'Select a controller in Body History to review their account.'
          : 'No account is linked to this body.'}
      </NoticeBox>
    );
  }
  const offline = !player.connected && 'Not connected';
  const noBan = !rights.ban && 'You need ban rights for this';
  return (
    <>
      <Section title="Discipline" buttons={<BanMode />}>
        {data.database_issue && (
          <Box mb={1} color="average">
            {data.database_issue} Bans are saved on this server by account.
            Saved notes and historical playtime are unavailable.
          </Box>
        )}
        <ActionButton
          action="kick"
          icon="ban"
          color="average"
          blocked={offline || noBan}
        >
          Kick
        </ActionButton>
        <ActionButton
          action="ban"
          icon="gavel"
          color="bad"
          blocked={noBan}
          tooltip={
            data.database_issue
              ? 'Ban this account on this server, including after a restart'
              : 'Ban this player, even after a disconnect'
          }
        >
          {data.database_issue ? 'Local ban' : 'Ban'}
        </ActionButton>
        <ActionButton
          action="local_bans"
          icon="list"
          blocked={noBan}
          tooltip="Review and remove local server bans"
        >
          Review local bans
        </ActionButton>
        <ActionButton
          action="playtime"
          icon="clock"
          blocked={
            offline ||
            data.database_issue ||
            (!data.exp_tracking && 'Playtime tracking is disabled')
          }
        >
          Playtime
        </ActionButton>
        <ActionButton
          action="ban_database"
          icon="database"
          blocked={!ban_database && 'Turned off on this server'}
        >
          Other Servers&apos; Bans
        </ActionButton>
      </Section>
      <Section
        title="Mute"
        buttons={
          offline && (
            <Box inline color={MUTED}>
              Only while they&apos;re connected
            </Box>
          )
        }
      >
        {mutes.map((mute) => {
          const muted = !!((player.muted || 0) & mute.flag);
          return (
            <Button
              key={mute.name}
              m={0.2}
              icon={muted ? 'volume-xmark' : 'volume-high'}
              color={muted ? 'bad' : undefined}
              disabled={!!(offline || noBan)}
              onClick={() => act('mute', { flag: mute.flag })}
            >
              {mute.name}
              {muted && ': muted'}
            </Button>
          );
        })}
        <Button
          m={0.2}
          disabled={!!(offline || noBan)}
          onClick={() => act('mute', { everything: true })}
        >
          {player.muted ? 'Unmute everything' : 'Mute everything'}
        </Button>
      </Section>
      <Section title="Account">
        <LabeledList>
          <LabeledList.Item label="Rank">
            <Button
              disabled={!rights.permissions}
              tooltip="Edit their admin permissions"
              onClick={() => act('rank')}
            >
              {player.rank || 'Player'}
            </Button>
          </LabeledList.Item>
          <LabeledList.Item label="Connected">
            {player.connected
              ? `${duration(player.connected_ago || 0)} ago`
              : 'No'}
            {player.times_connected > 1 &&
              `, ${player.times_connected} times this round`}
          </LabeledList.Item>
          <LabeledList.Item label="Connected this round">
            {duration(player.round_seconds)}
          </LabeledList.Item>
          {!!rights.ban && (
            <>
              <LabeledList.Item label="Computer ID">
                {player.cid || '-'}{' '}
                {!!player.cid && player.matches && (
                  <>
                    <Button
                      selected={showCid}
                      onClick={() => setShowCid(!showCid)}
                    >
                      Accounts with this ID
                      {player.matches.round_cid ? ' this round' : ''}
                    </Button>
                    {showCid && <Box>{player.matches.cid || 'None'}</Box>}
                  </>
                )}
              </LabeledList.Item>
              <LabeledList.Item label="IP address">
                {player.ip || '-'}{' '}
                {!!player.ip && player.matches && (
                  <>
                    <Button
                      selected={showIp}
                      onClick={() => setShowIp(!showIp)}
                    >
                      Accounts with this IP
                      {player.matches.round_ip ? ' this round' : ''}
                    </Button>
                    {showIp && <Box>{player.matches.ip || 'None'}</Box>}
                  </>
                )}
              </LabeledList.Item>
              {!!(player.matches?.ip || player.matches?.cid) && (
                <LabeledList.Item label="Shared identifiers" color={DANGER}>
                  Another account used the same IP or computer ID.
                </LabeledList.Item>
              )}
            </>
          )}
          <LabeledList.Item label="First seen here">
            {player.first_seen || 'Unknown'}
          </LabeledList.Item>
          <LabeledList.Item label="BYOND account made">
            {player.account_date || 'Unknown'}
          </LabeledList.Item>
          <LabeledList.Item label="BYOND version">
            {player.byond_version || '—'}
          </LabeledList.Item>
          <LabeledList.Item label="Names this round">
            {player.names?.map(plain).join(', ') || '—'}
          </LabeledList.Item>
        </LabeledList>
      </Section>
    </>
  );
};

const Transform = () => {
  const { act, data } = useBackend<Data>();
  const { mob, transformations } = data;
  if (!mob) {
    return <NoticeBox>There is no mob to transform.</NoticeBox>;
  }
  return (
    <>
      <Box color={MUTED} mb={1}>
        You are asked whether to delete the old mob and where to put the new one
        before anything happens.
      </Box>
      {Object.entries(transformations).map(([group, options]) => (
        <Section key={group} title={group}>
          {Object.entries(options).map(([into, name]) => (
            <Button
              key={into}
              m={0.2}
              minWidth="110px"
              onClick={() =>
                act('transform', { into, target_id: mob.target_id })
              }
            >
              {name}
            </Button>
          ))}
        </Section>
      ))}
    </>
  );
};

const Traits = () => {
  const { act, data } = useBackend<Data>();
  const { mob, traits = [], all_traits, rights } = data;
  const [search, setSearch] = useState('');
  const [technical, setTechnical] = useState(false);
  if (!mob) {
    return <NoticeBox>There is no mob to give traits to.</NoticeBox>;
  }
  const known = new Map(all_traits.map((trait) => [trait.id, trait]));
  const owned = new Set(traits.map((trait) => trait.id));
  const needle = search.toLowerCase();
  const matches = (...texts: (string | undefined)[]) =>
    texts.some((text) => text?.toLowerCase().includes(needle));
  const mine = traits.filter(({ id }) =>
    matches(id, known.get(id)?.name, known.get(id)?.about),
  );
  const hidden = mine.filter(({ id }) => !known.has(id));
  const shown = technical ? mine : mine.filter(({ id }) => known.has(id));
  const addable = all_traits.filter(
    ({ id, name, about }) => !owned.has(id) && matches(id, name, about),
  );
  return (
    <>
      <Input
        fluid
        mb={1}
        value={search}
        onChange={setSearch}
        placeholder="Search traits"
      />
      <Section
        title={`${plain(mob.name)} has`}
        buttons={
          !!hidden.length && (
            <Button.Checkbox
              checked={technical}
              tooltip="Bookkeeping that the game sets by itself. Removing one can break things."
              onClick={() => setTechnical(!technical)}
            >
              Show {hidden.length} technical
            </Button.Checkbox>
          )
        }
      >
        {!shown.length && <Box color={MUTED}>No traits.</Box>}
        <Table>
          {shown.map(({ id, sources, admin_added }) => (
            <Table.Row key={id} className="candystripe">
              <Table.Cell collapsing p={0.5}>
                <Button
                  icon="minus"
                  color="bad"
                  disabled={!rights.fun || (!admin_added && !rights.varedit)}
                  tooltip={
                    admin_added
                      ? 'Remove the admin grant only'
                      : 'Removing other sources requires Fun and Edit Variables rights'
                  }
                  onClick={() =>
                    act(admin_added ? 'remove_trait' : 'strip_trait', {
                      trait: id,
                      target_id: mob.target_id,
                    })
                  }
                >
                  {admin_added ? 'Undo grant' : 'Remove all'}
                </Button>
              </Table.Cell>
              <Table.Cell bold pr={2}>
                {known.get(id)?.name || id}
              </Table.Cell>
              <Table.Cell color={MUTED}>
                {known.get(id)?.about} From: {sources.join(', ')}
              </Table.Cell>
            </Table.Row>
          ))}
        </Table>
      </Section>
      <Section title="Can be added">
        <Table>
          {addable.map(({ id, name, about }) => (
            <Table.Row key={id} className="candystripe">
              <Table.Cell collapsing p={0.5}>
                <Button
                  icon="plus"
                  color="good"
                  disabled={!rights.fun}
                  onClick={() =>
                    act('add_trait', { trait: id, target_id: mob.target_id })
                  }
                >
                  Add
                </Button>
              </Table.Cell>
              <Table.Cell bold pr={2}>
                {name}
              </Table.Cell>
              <Table.Cell color={MUTED}>{about}</Table.Cell>
            </Table.Row>
          ))}
        </Table>
      </Section>
    </>
  );
};

const Bodies = () => {
  const { act, data } = useBackend<Data>();
  const { bodies = [] } = data;
  if (!bodies.length) {
    return (
      <NoticeBox>No body history recorded for this account yet.</NoticeBox>
    );
  }
  return (
    <Table>
      <Table.Row header>
        <Table.Cell header>Body</Table.Cell>
        <Table.Cell header>Role</Table.Cell>
        <Table.Cell header>State</Table.Cell>
        <Table.Cell header />
      </Table.Row>
      {bodies
        .slice()
        .reverse()
        .map((body) => (
          <Table.Row key={body.id} className="candystripe">
            <Table.Cell p={0.5} bold>
              {plain(body.name)}
              {!!body.latest && data.mob?.kind === 'ghost' && (
                <Box color="#9ed9ff">Previous body</Box>
              )}
            </Table.Cell>
            <Table.Cell>{body.role}</Table.Cell>
            <Table.Cell color={stateColor(body.status)}>
              {body.playing && body.status === 'Alive' ? 'Active' : body.status}
              {typeof body.removed_ago === 'number' && (
                <Box color={MUTED}>{duration(body.removed_ago)} ago</Box>
              )}
              {typeof body.died_ago === 'number' &&
                `, died ${duration(body.died_ago)} ago`}
            </Table.Cell>
            <Table.Cell>
              <Button
                icon="location-dot"
                tooltip="Jump to this body or its last recorded location"
                onClick={() => act('jump_body', { id: body.id })}
              >
                Jump to
              </Button>
              <Button
                icon="skull"
                disabled={!data.rights.logs}
                onClick={() => act('review_body', { id: body.id })}
              >
                View history
              </Button>
              {!!body.exists && (
                <Button
                  disabled={body.shown}
                  tooltip="Makes this panel's buttons act on that body"
                  onClick={() => act('go_to_body', { id: body.id })}
                >
                  {body.shown ? 'Shown here' : 'Act on this one'}
                </Button>
              )}
            </Table.Cell>
          </Table.Row>
        ))}
    </Table>
  );
};
