import {
  Box,
  Button,
  LabeledList,
  ProgressBar,
  Section,
} from 'tgui-core/components';

import { useBackend } from '../backend';
import { Window } from '../layouts';
import { LinkedMachine } from './RndConsole/types';

type Data = {
  name: string;
  faction: string | null;
  anchored: boolean;
  research_enabled: boolean;
  generating: boolean;
  mains_power: boolean;
  battery: number;
  emp_seconds: number;
  multiplier: number;
  web: {
    points: number;
    rate: number;
    online: boolean;
    servers: number;
    researched: number;
    designs: number;
    log: string[];
  } | null;
  disk: {
    name: string;
    nodes: number;
    designs: number;
    source: string | null;
  } | null;
  machines: LinkedMachine[];
};

const status = (data: Data): [string, string] => {
  if (!data.faction) {
    return ['Unclaimed', 'average'];
  }
  if (!data.anchored) {
    return ['Not bolted down', 'average'];
  }
  if (data.emp_seconds > 0) {
    return [`Rebooting (${data.emp_seconds}s)`, 'bad'];
  }
  if (!data.mains_power && data.battery <= 0) {
    return ['No power', 'bad'];
  }
  if (!data.research_enabled) {
    return ['Stopped', 'average'];
  }
  return data.mains_power ? ['Running', 'good'] : ['On battery', 'average'];
};

export const RndServer = () => {
  const { act, data } = useBackend<Data>();
  const { web, disk } = data;
  const [text, color] = status(data);

  return (
    <Window width={400} height={430} title={data.name}>
      <Window.Content scrollable>
        <Section
          title="Server"
          buttons={
            <Button
              compact
              icon={data.research_enabled ? 'stop' : 'play'}
              selected={data.research_enabled}
              onClick={() => act('toggle_research')}
            >
              {data.research_enabled ? 'Stop' : 'Start'}
            </Button>
          }
        >
          <LabeledList>
            <LabeledList.Item label="State">
              <Box bold color={color}>
                {text}
              </Box>
            </LabeledList.Item>
            <LabeledList.Item label="Battery">
              <ProgressBar
                value={data.battery}
                maxValue={100}
                ranges={{ good: [60, 100], average: [20, 60], bad: [0, 20] }}
              >
                {data.battery}%{data.mains_power ? '' : ' (no mains)'}
              </ProgressBar>
            </LabeledList.Item>
            {web && (
              <LabeledList.Item label="Network">
                {web.points.toLocaleString()} pts, +{web.rate}/min,{' '}
                {web.servers} server{web.servers === 1 ? '' : 's'}
              </LabeledList.Item>
            )}
            {web && (
              <LabeledList.Item label="Known">
                {web.researched} nodes, {web.designs} designs
              </LabeledList.Item>
            )}
          </LabeledList>
        </Section>
        <Section
          title="Disk"
          buttons={
            disk && (
              <Button compact icon="eject" onClick={() => act('eject_disk')} />
            )
          }
        >
          {!disk ? (
            <Box color="label">Insert an R&D data disk.</Box>
          ) : (
            <>
              <Box mb={0.5}>
                {disk.nodes || disk.designs
                  ? `${disk.nodes} nodes, ${disk.designs} designs${disk.source ? ` (${disk.source})` : ''}`
                  : 'Blank'}
              </Box>
              <Button
                icon="download"
                disabled={!data.generating}
                onClick={() => act('copy_to_disk')}
                tooltip="Overwrites the disk."
              >
                Save to disk
              </Button>
              <Button
                icon="upload"
                disabled={!data.generating || !(disk.nodes || disk.designs)}
                onClick={() => act('load_from_disk')}
              >
                Load disk
              </Button>
            </>
          )}
        </Section>
        <Section
          title={`Linked machines (${data.machines.length})`}
          buttons={
            <Button compact icon="link" onClick={() => act('link_nearby')}>
              Link nearby
            </Button>
          }
        >
          {data.machines.map((machine) => (
            <Box key={machine.ref}>
              <Button
                compact
                icon="unlink"
                onClick={() => act('unlink', { ref: machine.ref })}
              />{' '}
              {machine.name}{' '}
              <Box inline color={machine.problem ? 'bad' : 'label'}>
                {machine.problem || 'ready'}
              </Box>
            </Box>
          ))}
        </Section>
        {!!web?.log.length && (
          <Section title="Log">
            {web.log.slice(0, 5).map((entry, index) => (
              <Box key={index} color="label">
                {entry}
              </Box>
            ))}
          </Section>
        )}
      </Window.Content>
    </Window>
  );
};
