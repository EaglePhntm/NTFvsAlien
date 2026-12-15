import { useEffect, useState } from 'react';
import {
  Box,
  Button,
  Icon,
  Input,
  NoticeBox,
  ProgressBar,
  Section,
  Table,
} from 'tgui-core/components';

import { useBackend } from '../../backend';
import { AnalyzerBody, AnalyzerData } from './AnalyzerBody';
import { LatheBody, LatheData } from './LatheBody';
import { Tile } from './nav';
import { useTree } from './ResearchPage';
import { Orientation } from './TechTree';
import {
  Design,
  formatMaterials,
  LinkedMachine,
  MACHINE_KINDS,
  MachineKind,
  RndStaticData,
  RndWebData,
} from './types';

type Data = RndStaticData & RndWebData;
type Open = (id: string, label: string) => void;

export const kindInfo = (kind: MachineKind) =>
  MACHINE_KINDS.find((entry) => entry.kind === kind) || MACHINE_KINDS[0];

/** A linked machine's page entry on the home screen: the kind's label, numbered if there are several. */
export const machineEntries = (machines: LinkedMachine[]) => {
  const entries: {
    id: string;
    label: string;
    icon: string;
    machine?: LinkedMachine;
  }[] = [];
  for (const info of MACHINE_KINDS) {
    const linked = machines.filter((machine) => machine.kind === info.kind);
    if (!linked.length) {
      entries.push({
        id: `kind:${info.kind}`,
        label: info.label,
        icon: info.icon,
      });
    }
    linked.forEach((machine, index) =>
      entries.push({
        id: `machine:${machine.ref}`,
        label: linked.length > 1 ? `${info.label} ${index + 1}` : info.label,
        icon: info.icon,
        machine,
      }),
    );
  }
  return entries;
};

const Heading = (props: { children: string }) => (
  <Box color="label" fontSize="0.85em" mt={1} mb={0.5}>
    {props.children.toUpperCase()}
  </Box>
);

/** The console's main screen: one tile per page, each with a line of status. */
export const HomePage = (props: { open: Open }) => {
  const { data } = useBackend<Data>();
  const { open } = props;
  const { nodes, states, ready } = useTree(data);
  const researched = nodes.filter((node) => states[node.id] === 'researched');
  const running = data.servers.filter((server) => server.generating).length;
  const lastLog = data.log?.[0]?.replace(/^\d+:\d+: /, '');

  return (
    <Section fill scrollable>
      <Heading>Research</Heading>
      <Tile
        icon="sitemap"
        title="Research"
        detail={`${researched.length}/${nodes.length} done, ${ready.size} ready`}
        detailColor={ready.size ? 'good' : undefined}
        onClick={() => open('research', 'Research')}
      />
      <Tile
        icon="list"
        title="Designs"
        detail={`${data.known_designs?.length || 0} known`}
        onClick={() => open('designs', 'Designs')}
      />
      <Heading>Machines</Heading>
      {machineEntries(data.machines).map((entry) => (
        <Tile
          key={entry.id}
          icon={entry.icon}
          title={entry.label}
          detail={
            entry.machine
              ? entry.machine.problem || entry.machine.status
              : 'not linked'
          }
          detailColor={entry.machine?.problem ? 'bad' : undefined}
          dim={!entry.machine}
          onClick={() => open(entry.id, entry.label)}
        />
      ))}
      <Heading>Network</Heading>
      <Tile
        icon="server"
        title="Servers"
        detail={
          data.servers.length
            ? `${running}/${data.servers.length} running`
            : 'none'
        }
        detailColor={running ? 'good' : 'bad'}
        onClick={() => open('servers', 'Servers')}
      />
      <Tile
        icon="cog"
        title="Settings"
        detail={`${data.machines.length} machines linked`}
        onClick={() => open('settings', 'Settings')}
      />
      <Tile
        icon="scroll"
        title="Log"
        detail={lastLog || 'nothing yet'}
        onClick={() => open('log', 'Log')}
      />
    </Section>
  );
};

/**
 * A linked machine's pages. While open, the console sends that machine's live data for this
 * viewer only, and actions go to the machine.
 */
export const MachinePage = (props: {
  kind: MachineKind;
  machine?: LinkedMachine;
  sub?: string;
  open: Open;
  onSettings: () => void;
}) => {
  const { act, data } = useBackend<Data>();
  const { kind, machine, sub, open, onSettings } = props;
  const ref = machine?.ref;
  useEffect(() => {
    act('view_machine', { ref: ref || null });
    return () => act('view_machine', { ref: null });
  }, [ref]);
  const info = kindInfo(kind);
  if (!machine) {
    return (
      <Section fill>
        <Box color="label" mb={1}>
          No {info.label.toLowerCase()} is linked to this console.
        </Box>
        <Button icon="link" onClick={onSettings}>
          Link machines
        </Button>
      </Section>
    );
  }
  const page = data.page_machine;
  if (!page || page.ref !== machine.ref) {
    return (
      <Section fill>
        <Icon name="spinner" spin mr={1} />
        Connecting...
      </Section>
    );
  }
  const remoteAct = (op: string, params: Record<string, unknown> = {}) =>
    act('machine_act', { ...params, ref: machine.ref, op });
  if (kind === 'analyzer') {
    return (
      <AnalyzerBody
        data={page as unknown as AnalyzerData}
        experiments={data.experiments}
        act={remoteAct}
        sub={sub}
        open={open}
      />
    );
  }
  return (
    <LatheBody
      data={page as unknown as LatheData}
      act={remoteAct}
      sub={sub}
      open={open}
      remote
    />
  );
};

/** Known designs: categories first, then a category's designs. */
export const DesignsPage = (props: { sub?: string; open: Open }) => {
  const { data } = useBackend<Data>();
  const { sub, open } = props;
  const [search, setSearch] = useState('');
  const allDesigns = { ...data.designs, ...data.extra_designs };
  const known = (data.known_designs || [])
    .map((id) => allDesigns[id])
    .filter((design) => !!design);
  const table = (designs: Design[]) => (
    <Table>
      {[...designs]
        .sort((a, b) => a.name.localeCompare(b.name))
        .map((design) => (
          <Table.Row key={design.id} className="candystripe">
            <Table.Cell bold>{design.name}</Table.Cell>
            <Table.Cell color="label">{design.machines.join(', ')}</Table.Cell>
            <Table.Cell color="label">
              {formatMaterials(design.materials)}
            </Table.Cell>
          </Table.Row>
        ))}
    </Table>
  );
  if (sub?.startsWith('cat:')) {
    const category = sub.slice(4);
    return (
      <Section fill scrollable>
        {table(known.filter((design) => design.category === category))}
      </Section>
    );
  }
  const query = search.trim().toLowerCase();
  const counts: Record<string, number> = {};
  for (const design of known) {
    counts[design.category] = (counts[design.category] || 0) + 1;
  }
  return (
    <Section fill scrollable>
      <Input
        placeholder="Search designs..."
        value={search}
        onChange={setSearch}
        width="200px"
        mb={1}
      />
      {query
        ? table(
            known.filter((design) => design.name.toLowerCase().includes(query)),
          )
        : Object.keys(counts)
            .sort()
            .map((category) => (
              <Tile
                key={category}
                icon="folder"
                title={category}
                detail={`${counts[category]} known`}
                onClick={() => open(`cat:${category}`, category)}
              />
            ))}
    </Section>
  );
};

export const ServersPage = () => {
  const { data } = useBackend<Data>();
  return (
    <Section fill scrollable>
      {data.servers.length === 0 && (
        <NoticeBox danger>No servers. Research needs one running.</NoticeBox>
      )}
      {data.servers.map((server, index) => (
        <Box key={index} mb={1}>
          <Icon
            name="server"
            color={server.generating ? 'good' : 'bad'}
            mr={1}
          />
          <b>{server.name}</b>{' '}
          <Box inline color="label">
            {server.area} &middot;{' '}
            {server.generating
              ? server.mains
                ? 'running'
                : 'on battery'
              : 'offline'}
          </Box>
          <ProgressBar
            value={server.battery}
            maxValue={100}
            ranges={{ good: [60, 100], average: [20, 60], bad: [0, 20] }}
          >
            battery {server.battery}%
          </ProgressBar>
        </Box>
      ))}
    </Section>
  );
};

/** Settings: the tree's layout, and a page for managing linked machines. */
export const SettingsPage = (props: {
  sub?: string;
  open: Open;
  orientation: Orientation;
  onOrientation: (orientation: Orientation) => void;
}) => {
  const { act, data } = useBackend<Data>();
  const { sub, open, orientation, onOrientation } = props;
  if (sub === 'machines') {
    return (
      <Section
        fill
        scrollable
        buttons={
          <Button icon="link" onClick={() => act('link_nearby')}>
            Link nearby
          </Button>
        }
        title="Linked machines"
      >
        <Box color="label" mb={1}>
          Within 7 tiles, in clear sight, your side only.
        </Box>
        {data.machines.map((machine) => (
          <Box key={machine.ref} mb={0.5}>
            <Button
              compact
              icon="unlink"
              color="bad"
              onClick={() => act('unlink', { ref: machine.ref })}
            />{' '}
            <Icon name={kindInfo(machine.kind).icon} mr={0.5} />
            {machine.name}{' '}
            <Box inline color={machine.problem ? 'bad' : 'label'}>
              {machine.problem || machine.status}
            </Box>
          </Box>
        ))}
      </Section>
    );
  }
  return (
    <Section fill>
      <Box mb={1}>
        <Box inline color="label" mr={1}>
          Tree layout
        </Box>
        <Button
          compact
          icon="arrow-right"
          selected={orientation === 'horizontal'}
          onClick={() => onOrientation('horizontal')}
        >
          Left to right
        </Button>
        <Button
          compact
          icon="arrow-down"
          selected={orientation === 'vertical'}
          onClick={() => onOrientation('vertical')}
        >
          Top to bottom
        </Button>
      </Box>
      <Tile
        icon="link"
        title="Linked machines"
        detail={`${data.machines.length} linked`}
        onClick={() => open('machines', 'Linked machines')}
      />
    </Section>
  );
};

export const LogPage = () => {
  const { data } = useBackend<Data>();
  return (
    <Section fill scrollable>
      {!data.log?.length && <Box color="label">Nothing yet.</Box>}
      {(data.log || []).map((entry, index) => (
        <Box key={index}>{entry}</Box>
      ))}
    </Section>
  );
};
