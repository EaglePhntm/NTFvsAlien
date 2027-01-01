import {
  Box,
  Button,
  Image,
  ProgressBar,
  Section,
  Stack,
} from 'tgui-core/components';
import type { BooleanLike } from 'tgui-core/react';

import { useBackend } from '../backend';
import { Window } from '../layouts';

type Entry = {
  action: string;
  type: string;
  group: string;
  name: string;
  desc: string | null;
  icon: string;
  cost: number;
};

type Data = {
  entries: Entry[];
  picked: Record<string, string | null>;
  plasma: number;
  plasma_max: number;
  marks: number;
  uses_marks: BooleanLike;
  builds_marks_nearby: BooleanLike;
  auto_weeding: BooleanLike | null;
};

const HINTS: Record<string, string> = {
  Plants: 'Grown on the spot with Sow.',
  'On the spot': 'Made right where we are.',
  'Helper nodes': 'Put these down first, and build on top of them.',
};

export const BuildingMenu = () => {
  const { act, data } = useBackend<Data>();
  const { entries, plasma, plasma_max, marks, uses_marks, auto_weeding } = data;
  const groups = Array.from(new Set(entries.map((entry) => entry.group)));

  return (
    <Window theme="xeno" width={500} height={640}>
      <Window.Content scrollable>
        <Section>
          <ProgressBar value={plasma} maxValue={plasma_max} color="purple">
            {plasma} / {plasma_max} plasma
          </ProgressBar>
          <Box mt={1}>
            {!!uses_marks && (
              <Button.Checkbox
                checked={!!data.builds_marks_nearby}
                tooltip="Whether we start on our own marks when we stand next to them"
                onClick={() => act('toggle_nearby')}
              >
                Build my marks when I&apos;m next to them ({marks} placed)
              </Button.Checkbox>
            )}
            {auto_weeding !== null && (
              <Button.Checkbox
                checked={!!auto_weeding}
                onClick={() => act('toggle_weeding')}
              >
                Plant weeds as I move
              </Button.Checkbox>
            )}
          </Box>
        </Section>
        {groups.map((group) => (
          <Section key={group} title={group}>
            {HINTS[group] && (
              <Box color="label" mb={1}>
                {HINTS[group]}
              </Box>
            )}
            <Stack wrap>
              {entries
                .filter((entry) => entry.group === group)
                .map((entry) => (
                  <Tile key={entry.type} entry={entry} />
                ))}
            </Stack>
          </Section>
        ))}
      </Window.Content>
    </Window>
  );
};

const Tile = (props: { entry: Entry }) => {
  const { act, data } = useBackend<Data>();
  const { entry } = props;
  return (
    <Stack.Item m={0.5}>
      <Button
        width="104px"
        height="118px"
        textAlign="center"
        selected={data.picked[entry.action] === entry.type}
        tooltip={entry.desc}
        onClick={() => act(entry.action, { type: entry.type })}
      >
        <Image
          src={`data:image/png;base64,${entry.icon}`}
          width="48px"
          height="48px"
          mt={0.5}
          style={{ objectFit: 'contain', imageRendering: 'pixelated' }}
        />
        <Box style={{ whiteSpace: 'normal' }} lineHeight={1.15}>
          {entry.name}
        </Box>
        <Box fontSize={0.9} color={entry.cost > data.plasma ? 'bad' : 'label'}>
          {Math.round(entry.cost)} plasma
        </Box>
      </Button>
    </Stack.Item>
  );
};
