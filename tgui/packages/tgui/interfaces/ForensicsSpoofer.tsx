import { useState } from 'react';
import { Box, Button, Section, Stack, Tabs } from 'tgui-core/components';
import type { BooleanLike } from 'tgui-core/react';

import { useBackend } from '../backend';
import { Window } from '../layouts';

type Data = {
  silent: BooleanLike;
  scanmode: BooleanLike;
  fibers: string[];
  fingerprints: { id: string; name: string }[];
  chosen: string | null;
  max_storage: number;
};

export const ForensicsSpoofer = () => {
  const { act, data } = useBackend<Data>();
  const { silent, scanmode, fibers, fingerprints, chosen, max_storage } = data;
  const [tab, setTab] = useState<'prints' | 'fibers'>('prints');
  const rows =
    tab === 'prints'
      ? fingerprints
      : fibers.map((fiber) => ({ id: fiber, name: '' }));

  return (
    <Window
      title="Forensics Spoofing Device"
      width={460}
      height={340}
      theme="syndicate"
    >
      <Window.Content>
        <Stack vertical fill>
          <Stack.Item>
            <Section>
              <Stack>
                <Stack.Item grow basis={0}>
                  <Button
                    fluid
                    icon={silent ? 'eye-slash' : 'eye'}
                    tooltip="When it isn't silent, this looks and sounds like a real forensic scanner."
                    onClick={() => act('stealth')}
                  >
                    {silent ? 'Silent: On' : 'Silent: Off'}
                  </Button>
                </Stack.Item>
                <Stack.Item grow basis={0}>
                  <Button
                    fluid
                    icon={scanmode ? 'magnifying-glass' : 'share-from-square'}
                    color={scanmode ? 'blue' : 'red'}
                    onClick={() => act('scanmode')}
                  >
                    {scanmode ? 'Mode: Copy' : 'Mode: Plant'}
                  </Button>
                </Stack.Item>
              </Stack>
            </Section>
          </Stack.Item>
          <Stack.Item>
            <Tabs fluid>
              <Tabs.Tab
                icon="fingerprint"
                selected={tab === 'prints'}
                onClick={() => setTab('prints')}
              >
                Fingerprints {fingerprints.length}/{max_storage}
              </Tabs.Tab>
              <Tabs.Tab
                icon="shirt"
                selected={tab === 'fibers'}
                onClick={() => setTab('fibers')}
              >
                Fibres {fibers.length}/{max_storage}
              </Tabs.Tab>
            </Tabs>
          </Stack.Item>
          <Stack.Item grow basis={0}>
            <Section fill scrollable>
              {rows.length === 0 && (
                <Box color="label">
                  Nothing yet. Use this on something to copy what is on it.
                </Box>
              )}
              {rows.map((row) => (
                <Stack key={row.id} align="center" mb={0.5}>
                  <Stack.Item>
                    <Button.Checkbox
                      checked={chosen === row.id}
                      tooltip="Plant this one"
                      onClick={() => act('choose', { chosen: row.id })}
                    />
                  </Stack.Item>
                  <Stack.Item grow basis={0}>
                    {tab === 'prints' ? row.id.substring(0, 25) : row.id}
                  </Stack.Item>
                  <Stack.Item bold>{row.name}</Stack.Item>
                  <Stack.Item>
                    <Button
                      icon="trash"
                      color="bad"
                      onClick={() => act('delete', { chosen: row.id })}
                    />
                  </Stack.Item>
                </Stack>
              ))}
            </Section>
          </Stack.Item>
        </Stack>
      </Window.Content>
    </Window>
  );
};
