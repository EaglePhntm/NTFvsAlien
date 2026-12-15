import { useRef, useState } from 'react';
import { Box, Icon, NoticeBox, Stack } from 'tgui-core/components';

import { useBackend } from '../../backend';
import { Window } from '../../layouts';
import { PageHeader, usePageStack } from './nav';
import {
  DesignsPage,
  HomePage,
  LogPage,
  MachinePage,
  ServersPage,
  SettingsPage,
} from './pages';
import { NodePage, ResearchPage } from './ResearchPage';
import { Orientation } from './TechTree';
import { MachineKind, RndStaticData, RndWebData } from './types';

type Data = RndStaticData & RndWebData;

/**
 * The R&D console. Main shows only tiles; each opens a page, and pages open deeper pages (a lathe's
 * design category, a tech's details). Back and the breadcrumb at the top come back out.
 */
export const RndConsole = () => {
  const { data } = useBackend<Data>();
  const nav = usePageStack({ id: 'main', label: 'Main' });
  const [orientation, setOrientation] = useState<Orientation>('horizontal');
  const panStore = useRef<{ x: number; y: number; orientation?: Orientation }>({
    x: 0,
    y: 0,
  });
  const { points, rate, online, is_rival, faction } = data;
  const section = nav.stack[1]?.id;
  const sub = nav.stack[2]?.id;

  let content;
  if (section === 'research') {
    content = sub?.startsWith('node:') ? (
      <NodePage
        id={sub.slice(5)}
        onSwitch={(id, label) => nav.replace(`node:${id}`, label)}
      />
    ) : (
      <ResearchPage
        orientation={orientation}
        panStore={panStore.current}
        onOpenNode={(id, label) => nav.open(`node:${id}`, label)}
      />
    );
  } else if (section === 'designs') {
    content = <DesignsPage sub={sub} open={nav.open} />;
  } else if (section === 'servers') {
    content = <ServersPage />;
  } else if (section === 'settings') {
    content = (
      <SettingsPage
        sub={sub}
        open={nav.open}
        orientation={orientation}
        onOrientation={setOrientation}
      />
    );
  } else if (section === 'log') {
    content = <LogPage />;
  } else if (section?.startsWith('machine:') || section?.startsWith('kind:')) {
    const ref = section.startsWith('machine:') ? section.slice(8) : null;
    const machine = data.machines.find((entry) => entry.ref === ref);
    const kind = machine ? machine.kind : (section.slice(5) as MachineKind);
    content = (
      <MachinePage
        key={section}
        kind={kind}
        machine={machine}
        sub={sub}
        open={nav.open}
        onSettings={() =>
          nav.goto([
            { id: 'settings', label: 'Settings' },
            { id: 'machines', label: 'Linked machines' },
          ])
        }
      />
    );
  } else {
    content = <HomePage open={nav.open} />;
  }

  return (
    <Window width={900} height={600} title="R&D Console">
      <Window.Content>
        <Stack vertical fill>
          <Stack.Item>
            <PageHeader
              nav={nav}
              right={
                <Box>
                  <Box inline color="label" mr={1}>
                    {faction || 'Unclaimed'}
                  </Box>
                  <Box inline bold color="good">
                    {points.toLocaleString()} pts
                  </Box>
                  <Box inline color="label" ml={0.5}>
                    +{rate}/min
                  </Box>
                  <Icon
                    name={online ? 'server' : 'power-off'}
                    color={online ? 'good' : 'bad'}
                    ml={1}
                  />
                </Box>
              }
            />
          </Stack.Item>
          {(!online || !!is_rival) && (
            <Stack.Item>
              <NoticeBox danger={!online} mb={0}>
                {!online
                  ? 'No server running: research and printing paused.'
                  : `Read-only: this is ${faction}'s network.`}
              </NoticeBox>
            </Stack.Item>
          )}
          <Stack.Item grow basis={0} style={{ minHeight: 0 }}>
            {content}
          </Stack.Item>
        </Stack>
      </Window.Content>
    </Window>
  );
};
