import {
  Box,
  Icon,
  NoticeBox,
  ProgressBar,
  Section,
  Stack,
  Table,
} from 'tgui-core/components';
import type { BooleanLike } from 'tgui-core/react';

import { useBackend } from '../backend';
import { Window } from '../layouts';

type Task = {
  title: string;
  text: string;
  count: string;
  done: BooleanLike;
  share: number;
  details: string[];
};

type Enemy = {
  name: string;
  out: number;
  total: number;
  withdrawn: BooleanLike;
  finished: BooleanLike;
};

type Data = {
  faction: string;
  colony: string;
  government: string;
  closed_for: string | null;
  cleared: BooleanLike;
  goal?: string;
  enemies?: Enemy[];
  leaders?: string[];
  tasks: Task[];
};

export const FactionObjectives = () => {
  const { data } = useBackend<Data>();
  const { colony, government, closed_for, cleared, goal, tasks } = data;
  return (
    <Window width={520} height={600} theme="ntos">
      <Window.Content scrollable>
        <Section title={colony}>
          <Box mb={1}>Governed by {government}.</Box>
          {!!closed_for && !!cleared && (
            <NoticeBox info>
              {`The colony opens to outsiders in ${closed_for}. You can already go in.`}
            </NoticeBox>
          )}
          {!!closed_for && !cleared && (
            <NoticeBox danger>
              {`You can't enter the colony yet. It opens in ${closed_for}.`}
            </NoticeBox>
          )}
          {!closed_for && (
            <Box color="good">The colony is open to everyone.</Box>
          )}
        </Section>
        {!!goal && (
          <Section title="Main goal">
            {goal}
            <Enemies />
          </Section>
        )}
        {tasks.map((task) => (
          <TaskSection key={task.title} task={task} />
        ))}
        {!goal && !tasks.length && (
          <NoticeBox info>No orders have come in.</NoticeBox>
        )}
      </Window.Content>
    </Window>
  );
};

const TaskSection = (props: { task: Task }) => {
  const { task } = props;
  return (
    <Section
      title={
        <>
          <Icon
            name={task.done ? 'check-circle' : 'circle'}
            color={task.done ? 'good' : 'label'}
            mr={1}
          />
          {task.title}
        </>
      }
    >
      <Stack vertical>
        <Stack.Item>{task.text}</Stack.Item>
        <Stack.Item>
          <ProgressBar value={task.share} color={task.done ? 'good' : 'blue'}>
            {task.count}
          </ProgressBar>
        </Stack.Item>
        {task.details.map((line) => (
          <Stack.Item key={line} color="label">
            {line}
          </Stack.Item>
        ))}
      </Stack>
    </Section>
  );
};

const Enemies = () => {
  const { data } = useBackend<Data>();
  const { enemies, leaders } = data;
  if (!enemies?.length) {
    return null;
  }
  return (
    <Box mt={1}>
      <Table>
        <Table.Row header>
          <Table.Cell>Faction</Table.Cell>
          <Table.Cell>Dead, captured or turned</Table.Cell>
        </Table.Row>
        {enemies.map((enemy) => (
          <Table.Row key={enemy.name} color={enemy.finished ? 'good' : ''}>
            <Table.Cell>{enemy.name}</Table.Cell>
            <Table.Cell>
              {enemy.withdrawn ? 'Withdrew' : `${enemy.out} of ${enemy.total}`}
            </Table.Cell>
          </Table.Row>
        ))}
      </Table>
      {!!leaders?.length && (
        <Box mt={1} color="label">
          People in charge you killed: {leaders.join(', ')}
        </Box>
      )}
    </Box>
  );
};
