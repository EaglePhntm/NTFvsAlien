import { useMemo, useState } from 'react';
import {
  Box,
  Button,
  Dropdown,
  Icon,
  Input,
  ProgressBar,
  Section,
  Stack,
} from 'tgui-core/components';

import { useBackend } from '../../backend';
import { Orientation, TechTree } from './TechTree';
import {
  Design,
  formatMaterials,
  nodeBlockers,
  NodeState,
  nodeState,
  PROTOTYPE_COLOR,
  RndStaticData,
  RndWebData,
  STATE_COLORS,
  TechNode,
} from './types';

type Data = RndStaticData & RndWebData;

const STATE_LABELS: Record<NodeState, string> = {
  researched: 'Researched',
  available: 'Available',
  locked: 'Locked',
  unknown: 'Unknown',
};

const ALL_GROUPS = 'All groups';

/** The tree with revealed techs filled in, node states, and what can be researched now. */
export const useTree = (data: Data) => {
  const revealed = data.revealed || {};
  const revealedKey = Object.keys(revealed).join();
  const researchedKey = (data.researched || []).join();
  const completedKey = (data.completed_experiments || []).join();
  const nodes = useMemo(
    () => data.nodes.map((node) => revealed[node.id] || node),
    [data.nodes, revealedKey],
  );
  const { states, completed } = useMemo(() => {
    const researched = new Set(data.researched || []);
    const states: Record<string, NodeState> = {};
    for (const node of nodes) {
      states[node.id] = nodeState(node, researched, revealed);
    }
    return { states, completed: new Set(data.completed_experiments || []) };
  }, [nodes, researchedKey, completedKey]);
  const ready = new Set<string>();
  for (const node of nodes) {
    if (
      states[node.id] === 'available' &&
      data.online &&
      data.points >= node.cost &&
      node.experiments.every((id) => completed.has(id))
    ) {
      ready.add(node.id);
    }
  }
  return { nodes, states, completed, ready };
};

/** The display name of a node, "Unknown" for hidden ones not revealed. */
const nameFor = (
  nodes: TechNode[],
  states: Record<string, NodeState>,
  id: string,
) => {
  const node = nodes.find((entry) => entry.id === id);
  return !node || states[id] === 'unknown' ? 'Unknown' : node.name;
};

/** The tech tree, filling the page. Clicking a tech opens its own page. */
export const ResearchPage = (props: {
  orientation: Orientation;
  panStore: { x: number; y: number; orientation?: Orientation };
  onOpenNode: (id: string, label: string) => void;
}) => {
  const { data } = useBackend<Data>();
  const { orientation, panStore, onOpenNode } = props;
  const { nodes, states, completed, ready } = useTree(data);
  const [search, setSearch] = useState('');
  const [group, setGroup] = useState(ALL_GROUPS);

  const query = search.trim().toLowerCase();
  const allDesigns = { ...data.designs, ...data.extra_designs };
  const dimmed = new Set<string>();
  for (const node of nodes) {
    const groupMiss = group !== ALL_GROUPS && node.group !== group;
    const searchMiss =
      !!query &&
      !node.name.toLowerCase().includes(query) &&
      !node.designs.some((id) =>
        allDesigns[id]?.name.toLowerCase().includes(query),
      );
    if (groupMiss || searchMiss) {
      dimmed.add(node.id);
    }
  }

  return (
    <Stack vertical fill>
      <Stack.Item>
        <Stack align="center">
          <Stack.Item>
            <Input
              placeholder="Search..."
              width="160px"
              value={search}
              onChange={setSearch}
            />
          </Stack.Item>
          <Stack.Item>
            <Dropdown
              width="150px"
              options={[ALL_GROUPS, ...Object.keys(data.groups)]}
              selected={group}
              onSelected={(value: string) => setGroup(value)}
            />
          </Stack.Item>
          <Stack.Item grow color="label" textAlign="right">
            {ready.size} ready &middot; drag to move
          </Stack.Item>
        </Stack>
      </Stack.Item>
      <Stack.Item grow basis={0} style={{ minHeight: 0 }}>
        <TechTree
          nodes={nodes}
          states={states}
          groups={data.groups}
          ready={ready}
          insight={data.insight || {}}
          completed={completed}
          orientation={orientation}
          selected={null}
          onSelect={(id) => onOpenNode(id, nameFor(nodes, states, id))}
          dimmed={dimmed}
          panStore={panStore}
        />
      </Stack.Item>
    </Stack>
  );
};

/** One tech's page: what it needs, what it unlocks, and the research button. */
export const NodePage = (props: {
  id: string;
  /** Opens another tech's page in place of this one. */
  onSwitch: (id: string, label: string) => void;
}) => {
  const { act, data } = useBackend<Data>();
  const { id, onSwitch } = props;
  const { nodes, states, completed } = useTree(data);
  const node = nodes.find((entry) => entry.id === id);
  if (!node) {
    return <Section fill>That research doesn&apos;t exist.</Section>;
  }
  const state = states[id];
  const name = (other: string) => nameFor(nodes, states, other);
  const chip = (other: string) => (
    <Button
      compact
      key={other}
      color={states[other] === 'researched' ? 'good' : 'transparent'}
      onClick={() => onSwitch(other, name(other))}
    >
      {name(other)}
    </Button>
  );

  if (state === 'unknown') {
    const insight = data.insight?.[id];
    return (
      <Section fill title="Unknown technology">
        <Box color="label" mb={1}>
          A prototype nobody here understands yet. Deconstruct{' '}
          {insight?.sources.join(' or ') || 'artifacts'} in a destructive
          analyzer to reveal it.
        </Box>
        {insight && (
          <ProgressBar value={insight.have} maxValue={insight.need} mb={1}>
            {insight.have} / {insight.need} insight
          </ProgressBar>
        )}
        <Box>Needs: {node.prereqs.map(chip)}</Box>
      </Section>
    );
  }

  const blockers = nodeBlockers(node, state, data, name);
  const allDesigns: Record<string, Design> = {
    ...data.designs,
    ...data.extra_designs,
  };
  const groupColor = node.hidden
    ? PROTOTYPE_COLOR
    : data.groups[node.group] || PROTOTYPE_COLOR;

  return (
    <Section
      fill
      scrollable
      title={
        <Box>
          <Icon name="circle" color={groupColor} mr={0.5} />
          {node.name}
        </Box>
      }
    >
      <Box mb={1}>
        <Box inline bold color={STATE_COLORS[state]}>
          {STATE_LABELS[state]}
        </Box>
        <Box inline color="label" ml={1}>
          {node.group} &middot; {node.cost.toLocaleString()} pts
        </Box>
        <Box color="label">{node.desc}</Box>
      </Box>
      {state !== 'researched' && (
        <Box mb={1}>
          <Button
            icon="flask"
            color="good"
            disabled={blockers.length > 0 || data.is_rival}
            onClick={() => act('research', { id: node.id })}
          >
            Research ({node.cost.toLocaleString()} pts)
          </Button>
          {blockers.map((reason) => (
            <Box key={reason} color="bad" fontSize="0.9em">
              <Icon name="times" mr={0.5} />
              {reason}
            </Box>
          ))}
        </Box>
      )}
      {node.prereqs.length > 0 && (
        <Box mb={1}>Needs: {node.prereqs.map(chip)}</Box>
      )}
      {node.experiments.map((experimentId) => {
        const experiment = data.experiments[experimentId];
        if (!experiment) {
          return null;
        }
        const done = completed.has(experimentId)
          ? experiment.required
          : data.experiment_progress?.[experimentId] || 0;
        return (
          <Box key={experimentId} mb={0.5}>
            <Icon
              name={completed.has(experimentId) ? 'check' : 'flask'}
              color={completed.has(experimentId) ? 'good' : 'average'}
              mr={0.5}
            />
            {experiment.name}{' '}
            <Box inline color="label">
              {done}/{experiment.required} &middot; {experiment.desc}
            </Box>
          </Box>
        );
      })}
      <Box mt={1} color="label">
        Unlocks
      </Box>
      {node.designs.map((designId) => (
        <Box key={designId}>
          {allDesigns[designId]?.name || designId}{' '}
          {allDesigns[designId] && (
            <Box inline color="label" fontSize="0.85em">
              {allDesigns[designId].machines.join(', ')} &middot;{' '}
              {formatMaterials(allDesigns[designId].materials)}
            </Box>
          )}
        </Box>
      ))}
      {node.unlocks.length > 0 && (
        <Box mt={1}>Leads to: {node.unlocks.map(chip)}</Box>
      )}
    </Section>
  );
};
