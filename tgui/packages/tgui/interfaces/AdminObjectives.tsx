import { useState } from 'react';
import {
  Box,
  Button,
  Dropdown,
  Input,
  LabeledList,
  NoticeBox,
  NumberInput,
  Section,
  Stack,
  TextArea,
} from 'tgui-core/components';
import type { BooleanLike } from 'tgui-core/react';

import { useBackend } from '../backend';
import { Window } from '../layouts';

type Objective = {
  ref: string;
  faction: string;
  title: string;
  text: string;
  count: string;
  done: BooleanLike;
  custom: BooleanLike;
};

type Data = {
  factions: string[];
  kinds: string[];
  objectives: Objective[];
};

const OWN = 'Write my own';

export const AdminObjectives = () => {
  const { data } = useBackend<Data>();
  const { objectives } = data;
  const factions = Array.from(
    new Set(objectives.map((objective) => objective.faction)),
  );
  return (
    <Window width={560} height={680} theme="admin">
      <Window.Content scrollable>
        <NewObjective />
        {!factions.length && <NoticeBox info>No objectives yet.</NoticeBox>}
        {factions.map((faction) => (
          <Section key={faction} title={faction}>
            {objectives
              .filter((objective) => objective.faction === faction)
              .map((objective) => (
                <Row key={objective.ref} objective={objective} />
              ))}
          </Section>
        ))}
      </Window.Content>
    </Window>
  );
};

const NewObjective = () => {
  const { act, data } = useBackend<Data>();
  const { factions, kinds } = data;
  const [faction, setFaction] = useState(factions[0]);
  const [kind, setKind] = useState(OWN);
  const [enemy, setEnemy] = useState(factions[1]);
  const [amount, setAmount] = useState(1);
  const [title, setTitle] = useState('');
  const [text, setText] = useState('');
  const own = kind === OWN;

  return (
    <Section title="New objective">
      <LabeledList>
        <LabeledList.Item label="For">
          <Dropdown
            width="100%"
            options={factions}
            selected={faction}
            onSelected={setFaction}
          />
        </LabeledList.Item>
        <LabeledList.Item label="Kind">
          <Dropdown
            width="100%"
            options={[OWN, ...kinds]}
            selected={kind}
            onSelected={setKind}
          />
        </LabeledList.Item>
        {own ? (
          <>
            <LabeledList.Item label="Title">
              <Input fluid maxLength={80} value={title} onChange={setTitle} />
            </LabeledList.Item>
            <LabeledList.Item label="Description">
              <TextArea
                fluid
                height="60px"
                maxLength={600}
                value={text}
                onChange={setText}
              />
            </LabeledList.Item>
          </>
        ) : (
          <LabeledList.Item label="Target">
            <Dropdown
              width="100%"
              options={factions}
              selected={enemy}
              onSelected={setEnemy}
            />
          </LabeledList.Item>
        )}
        <LabeledList.Item label="How many">
          <NumberInput
            minValue={1}
            maxValue={50}
            step={1}
            value={amount}
            onChange={setAmount}
          />
        </LabeledList.Item>
      </LabeledList>
      <Button
        mt={1}
        icon="bullhorn"
        color="good"
        disabled={own && (!title.trim() || !text.trim())}
        onClick={() => {
          act('add', { faction, kind, enemy, amount, title, text });
          setTitle('');
          setText('');
        }}
      >
        Give it to them
      </Button>
    </Section>
  );
};

const Row = (props: { objective: Objective }) => {
  const { act } = useBackend<Data>();
  const { ref, title, text, count, done, custom } = props.objective;
  return (
    <Box mb={1}>
      <Stack align="center">
        <Stack.Item grow bold color={done ? 'good' : undefined}>
          {title} ({done ? 'done' : count})
        </Stack.Item>
        {!!custom && (
          <Stack.Item>
            <Button
              icon="minus"
              tooltip="Take away progress"
              onClick={() => act('progress', { ref, by: -1 })}
            />
            <Button
              icon="plus"
              tooltip="Add progress"
              onClick={() => act('progress', { ref, by: 1 })}
            />
          </Stack.Item>
        )}
        <Stack.Item>
          <Button
            icon="bullhorn"
            tooltip="Tell them again"
            onClick={() => act('announce', { ref })}
          />
          <Button.Confirm
            icon="trash"
            color="bad"
            tooltip="Call it off"
            onClick={() => act('remove', { ref })}
          />
        </Stack.Item>
      </Stack>
      <Box color="label">{text}</Box>
    </Box>
  );
};
