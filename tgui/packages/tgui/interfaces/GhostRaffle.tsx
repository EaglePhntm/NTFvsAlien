import { Box, Button, NoticeBox, Section, Stack } from 'tgui-core/components';
import type { BooleanLike } from 'tgui-core/react';

import { useBackend } from '../backend';
import { Window } from '../layouts';

type Raffle = {
  ref: string;
  group: string;
  group_text: string | null;
  name: string;
  text: string | null;
  slots: number;
  entrants: number;
  entered: BooleanLike;
  seconds: number | null;
  can_look: BooleanLike;
};

type Data = {
  raffles: Raffle[];
};

export const GhostRaffle = () => {
  const { data } = useBackend<Data>();
  const { raffles } = data;
  const groups = Array.from(new Set(raffles.map((raffle) => raffle.group)));
  return (
    <Window width={480} height={560} theme="ntos">
      <Window.Content scrollable>
        <Box color="label" m={1}>
          Enter as many raffles as you like. The first ghost to enter starts the
          countdown, then a winner is drawn.
        </Box>
        {!raffles.length && (
          <NoticeBox info>There&apos;s nobody to play as right now.</NoticeBox>
        )}
        {groups.map((group) => {
          const options = raffles.filter((raffle) => raffle.group === group);
          return (
            <Section key={group} title={group}>
              {!!options[0].group_text && (
                <Box mb={1}>{options[0].group_text}</Box>
              )}
              <Stack vertical>
                {options.map((raffle) => (
                  <Stack.Item key={raffle.ref}>
                    <RaffleRow raffle={raffle} />
                  </Stack.Item>
                ))}
              </Stack>
            </Section>
          );
        })}
      </Window.Content>
    </Window>
  );
};

const RaffleRow = (props: { raffle: Raffle }) => {
  const { act } = useBackend<Data>();
  const { raffle } = props;
  return (
    <Stack align="center">
      <Stack.Item grow basis={0}>
        <Box bold>
          {raffle.name}
          {raffle.slots > 1 && ` (${raffle.slots} places)`}
        </Box>
        {!!raffle.text && <Box color="label">{raffle.text}</Box>}
      </Stack.Item>
      <Stack.Item textAlign="right" color={raffle.entrants ? '' : 'label'}>
        <Box>
          {raffle.entrants} {raffle.entrants === 1 ? 'ghost' : 'ghosts'}
        </Box>
        {raffle.seconds !== null && (
          <Box color="average">{raffle.seconds} s left</Box>
        )}
      </Stack.Item>
      <Stack.Item>
        <Button
          icon="eye"
          tooltip={raffle.can_look ? 'Go and have a look' : 'Not here yet'}
          disabled={!raffle.can_look}
          onClick={() => act('look', { ref: raffle.ref })}
        />
      </Stack.Item>
      <Stack.Item>
        <Button
          width="70px"
          textAlign="center"
          color={raffle.entered ? 'bad' : 'good'}
          onClick={() =>
            act(raffle.entered ? 'leave' : 'enter', { ref: raffle.ref })
          }
        >
          {raffle.entered ? 'Leave' : 'Enter'}
        </Button>
      </Stack.Item>
    </Stack>
  );
};
