import { useState } from 'react';
import {
  Box,
  Button,
  Icon,
  Input,
  NoticeBox,
  Section,
  Stack,
} from 'tgui-core/components';
import type { BooleanLike } from 'tgui-core/react';

import { useBackend } from '../backend';
import { Window } from '../layouts';

type Role = {
  id: string;
  title: string;
  department: string;
  faction: string;
  supervisors: string;
  text: string;
  leader: BooleanLike;
  wanted: number;
  wage: number;
};

type Places = {
  problem: string | null;
  /** How many people have the role. Null if that's a secret. */
  taken: number | null;
  /** How many places are left. Null if there's no limit. */
  open: number | null;
};

type Data = {
  roles: Role[];
  faction_texts: Record<string, string>;
  map: string | null;
  places: Record<string, Places>;
  time: string;
  closed: BooleanLike;
  character: string;
  species: string;
};

const FACTION_STYLES: Record<
  string,
  { name?: string; icon: string; color: string }
> = {
  'Ninetails Corporation': { icon: 'shield-halved', color: '#ff0000' },
  'Sons of Mars': { icon: 'fire', color: '#c7794c' },
  'Colonial Militia': { icon: 'star', color: '#0077ff' },
  'Colonial Liberation Force': { icon: 'fist-raised', color: '#067200' },
  'Kurogane Neuro-Kinetics': { icon: 'microchip', color: '#ffc800' },
  Archercorp: { icon: 'fa-solar-panel', color: 'rgb(0, 115, 255)' },
  Neutral: { name: 'Factionless', icon: 'fa-question', color: '#868686' },
  'Cult of Evolution': { icon: 'eye', color: '#6e0099' },
  Alien: { name: 'Xenomorphs', icon: 'spider', color: '#6e0099' },
  'Normal Hive': { name: 'Xenomorphs', icon: 'spider', color: '#6e0099' },
};

const styleOf = (faction: string) => {
  const style = FACTION_STYLES[faction];
  return {
    name: style?.name ?? faction,
    icon: style?.icon ?? 'users',
    color: style?.color ?? '#7d8790',
  };
};

export const JoinGame = () => {
  const { act, data } = useBackend<Data>();
  const { roles, places, faction_texts, map, time, closed } = data;
  const [search, setSearch] = useState('');
  const [showFull, setShowFull] = useState(true);
  const [pickedFaction, setPickedFaction] = useState('');
  const [pickedRole, setPickedRole] = useState('');

  const factions = Array.from(new Set(roles.map((role) => role.faction)));
  const faction = factions.includes(pickedFaction)
    ? pickedFaction
    : (roles.find((role) => role.wanted > 0 && !places[role.id]?.problem)
        ?.faction ?? factions[0]);

  const words = search.trim().toLowerCase();
  const shown = roles.filter(
    (role) =>
      (words
        ? role.title.toLowerCase().includes(words) ||
          role.department.toLowerCase().includes(words)
        : role.faction === faction) &&
      (showFull || !places[role.id]?.problem),
  );
  const departments = Array.from(new Set(shown.map((role) => role.department)));
  const role = shown.find((option) => option.id === pickedRole);

  return (
    <Window width={960} height={660} theme="ntos">
      <Window.Content>
        <Stack fill vertical>
          <Stack.Item>
            <Stack align="center">
              <Stack.Item grow>
                <Box inline color="label" mr={0.5}>
                  You&apos;ll join as
                </Box>
                <Box inline bold>
                  {data.character}
                </Box>
                <Box inline color="label">
                  , {data.species}
                </Box>
                <Button ml={1} icon="user-pen" onClick={() => act('character')}>
                  Change
                </Button>
              </Stack.Item>
              <Stack.Item color="label">
                {!!map && (
                  <>
                    <Icon name="map-location-dot" mr={0.5} />
                    {map}
                  </>
                )}
                <Icon name="clock" ml={2} mr={0.5} />
                {time}
              </Stack.Item>
            </Stack>
          </Stack.Item>
          {!!closed && (
            <Stack.Item>
              <NoticeBox danger>You may no longer join the round.</NoticeBox>
            </Stack.Item>
          )}
          <Stack.Item grow basis={0}>
            <Stack fill>
              <Stack.Item width="215px">
                <Section fill scrollable title="Sides">
                  {factions.map((name) => (
                    <FactionButton
                      key={name}
                      faction={name}
                      picked={!words && name === faction}
                      onPick={() => {
                        setSearch('');
                        setPickedFaction(name);
                        setPickedRole('');
                      }}
                    />
                  ))}
                </Section>
              </Stack.Item>
              <Stack.Item grow basis={0}>
                <Section
                  fill
                  scrollable
                  title={words ? 'Every side' : styleOf(faction).name}
                  buttons={
                    <>
                      <Button.Checkbox
                        checked={showFull}
                        onClick={() => setShowFull(!showFull)}
                      >
                        Show unavailable
                      </Button.Checkbox>
                      <Input
                        width="140px"
                        placeholder="Find a role"
                        value={search}
                        onChange={setSearch}
                      />
                    </>
                  }
                >
                  {!words && !!faction_texts[faction] && (
                    <Box color="label" italic mb={1}>
                      {faction_texts[faction]}
                    </Box>
                  )}
                  {!shown.length && (
                    <NoticeBox info>No role fits that.</NoticeBox>
                  )}
                  {departments.map((department) => (
                    <Box key={department} mb={1.5}>
                      <Box bold color="label" mb={0.5}>
                        {department}
                      </Box>
                      <Box
                        style={{
                          display: 'grid',
                          gridTemplateColumns: '1fr 1fr',
                          gap: '4px',
                        }}
                      >
                        {shown
                          .filter((option) => option.department === department)
                          .map((option) => (
                            <RoleCard
                              key={option.id}
                              role={option}
                              picked={option.id === pickedRole}
                              onPick={() => setPickedRole(option.id)}
                            />
                          ))}
                      </Box>
                    </Box>
                  ))}
                </Section>
              </Stack.Item>
              <Stack.Item width="275px">
                <RoleDetails role={role} />
              </Stack.Item>
            </Stack>
          </Stack.Item>
        </Stack>
      </Window.Content>
    </Window>
  );
};

type FactionButtonProps = {
  faction: string;
  picked: boolean;
  onPick: () => void;
};

const FactionButton = (props: FactionButtonProps) => {
  const { faction, picked, onPick } = props;
  const { data } = useBackend<Data>();
  const { name, icon, color } = styleOf(faction);
  const available = data.roles.filter(
    (role) => role.faction === faction && !data.places[role.id]?.problem,
  ).length;
  return (
    <Box
      mb={0.75}
      p={1}
      onClick={onPick}
      style={{
        cursor: 'pointer',
        borderLeft: `4px solid ${color}`,
        borderRadius: '3px',
        background: picked ? `${color}55` : 'rgba(255, 255, 255, 0.05)',
      }}
    >
      <Stack align="center">
        <Stack.Item width="24px" textAlign="center">
          <Icon name={icon} style={{ color }} size={1.3} />
        </Stack.Item>
        <Stack.Item grow>
          <Box bold>{name}</Box>
          <Box color={available ? 'label' : 'average'} fontSize={0.9}>
            {available === 1 ? '1 role open' : `${available} roles open`}
          </Box>
        </Stack.Item>
      </Stack>
    </Box>
  );
};

type RoleCardProps = {
  role: Role;
  picked: boolean;
  onPick: () => void;
};

const RoleCard = (props: RoleCardProps) => {
  const { role, picked, onPick } = props;
  const { act, data } = useBackend<Data>();
  const places = data.places[role.id];
  const { color } = styleOf(role.faction);
  const available = !!places && !places.problem;
  return (
    <Box
      px={1}
      py={0.5}
      onClick={onPick}
      onDoubleClick={() => available && act('join', { role: role.id })}
      style={{
        cursor: 'pointer',
        borderRadius: '3px',
        border: `1px solid ${picked ? color : 'transparent'}`,
        background: picked ? `${color}44` : 'rgba(255, 255, 255, 0.06)',
        opacity: available ? 1 : 0.45,
      }}
    >
      <Box bold={!!role.leader}>
        {!!role.leader && <Icon name="chevron-up" mr={0.5} />}
        {role.title}
        {role.wanted > 0 && (
          <Icon name="star" color="yellow" ml={0.5} size={0.8} />
        )}
      </Box>
      <Box color="label" fontSize={0.9}>
        {places?.problem ?? describePlaces(places)}
      </Box>
    </Box>
  );
};

const describePlaces = (places?: Places) => {
  if (!places) {
    return '';
  }
  const parts: string[] = [];
  if (places.open !== null) {
    parts.push(`${places.open} open`);
  }
  if (places.taken !== null) {
    parts.push(`${places.taken} playing`);
  }
  return parts.join(', ') || 'Open';
};

const RoleDetails = (props: { role?: Role }) => {
  const { role } = props;
  const { act, data } = useBackend<Data>();
  if (!role) {
    return (
      <Section fill title="Role">
        <Box color="label">
          Pick a role to read about it. A star marks the ones you set in your
          character&apos;s job preferences.
        </Box>
      </Section>
    );
  }
  const places = data.places[role.id];
  const { color, name } = styleOf(role.faction);
  return (
    <Stack fill vertical>
      <Stack.Item grow basis={0}>
        <Section fill scrollable title={role.title}>
          <Box bold style={{ color }}>
            {name === role.department ? name : `${name}, ${role.department}`}
          </Box>
          <Box color="label" mb={1}>
            {describePlaces(places)}
          </Box>
          {!!role.supervisors && (
            <Box>
              <Box inline color="label" mr={0.5}>
                You answer to
              </Box>
              {role.supervisors}
            </Box>
          )}
          {role.wage > 0 && (
            <Box>
              <Box inline color="label" mr={0.5}>
                Daily pay:
              </Box>
              {role.wage}c
            </Box>
          )}
          <Box mt={1} preserveWhitespace>
            {role.text || 'Nobody has written anything about this role yet.'}
          </Box>
        </Section>
      </Stack.Item>
      <Stack.Item>
        <Button
          fluid
          bold
          fontSize={1.3}
          py={0.75}
          textAlign="center"
          icon="right-to-bracket"
          color="good"
          disabled={!places || !!places.problem || !!data.closed}
          tooltip={places?.problem}
          onClick={() => act('join', { role: role.id })}
        >
          {places?.problem ?? 'Join'}
        </Button>
      </Stack.Item>
    </Stack>
  );
};
