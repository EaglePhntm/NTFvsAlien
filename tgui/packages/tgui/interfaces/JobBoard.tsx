import { useState } from 'react';
import {
  Box,
  Button,
  Icon,
  NoticeBox,
  Section,
  Stack,
  Tabs,
} from 'tgui-core/components';
import type { BooleanLike } from 'tgui-core/react';

import { useBackend } from '../backend';
import { Window } from '../layouts';

type Job = {
  id: string;
  title: string;
  category: string;
  details: string;
  pay: number;
  half_pay: BooleanLike;
  aboard: BooleanLike;
  place: string;
  level: string | null;
  x: number;
  y: number;
  distance: number | null;
  direction: string | null;
  minutes_left: number | null;
};

type Data = {
  jobs: Job[];
  aboard: BooleanLike;
  is_tablet: BooleanLike;
  muted?: BooleanLike;
  took_tablet?: BooleanLike;
};

const CATEGORIES: Record<string, { name: string; icon: string }> = {
  job_repair: { name: 'Repairs', icon: 'wrench' },
  job_chore: { name: 'Chores', icon: 'broom' },
  job_order: { name: 'Orders', icon: 'box' },
  job_patient: { name: 'Patients', icon: 'briefcase-medical' },
  job_salvage: { name: 'Salvage', icon: 'dolly' },
};

const ORANGE = '#e07a2c';

const whereabouts = (job: Job) => {
  const spot = `${job.place} (${job.x}, ${job.y})`;
  if (job.distance === null) {
    return job.level ? `${spot}, ${job.level}` : `${spot}, on another level`;
  }
  return job.direction
    ? `${spot}, ${job.distance} m ${job.direction}`
    : `${spot}, right here`;
};

export const JobBoard = () => {
  const { act, data } = useBackend<Data>();
  const { jobs, aboard, is_tablet, muted, took_tablet } = data;
  const [shipTab, setShipTab] = useState(!!aboard);
  const [category, setCategory] = useState<string | null>(null);

  const local = jobs.filter((job) => !!job.aboard === shipTab);
  const shown = local
    .filter((job) => !category || job.category === category)
    .sort((a, b) => (a.distance ?? 9999) - (b.distance ?? 9999));
  const count = (ship: boolean) =>
    jobs.filter((job) => !!job.aboard === ship).length;

  return (
    <Window width={480} height={560} theme="ntos">
      <Window.Content>
        <Stack vertical fill>
          <Stack.Item>
            <Stack align="center">
              <Stack.Item grow>
                <Tabs>
                  <Tabs.Tab
                    icon="city"
                    selected={!shipTab}
                    onClick={() => setShipTab(false)}
                  >
                    Colony ({count(false)})
                  </Tabs.Tab>
                  <Tabs.Tab
                    icon="rocket"
                    selected={shipTab}
                    onClick={() => setShipTab(true)}
                  >
                    Ship ({count(true)})
                  </Tabs.Tab>
                </Tabs>
              </Stack.Item>
              <Stack.Item>
                {is_tablet ? (
                  <Button
                    icon={muted ? 'volume-xmark' : 'volume-high'}
                    color={muted ? 'bad' : 'good'}
                    tooltip="Whether this tablet reads out new jobs"
                    onClick={() => act('mute')}
                  >
                    {muted ? 'Muted' : 'Sound on'}
                  </Button>
                ) : (
                  <Button
                    icon="tablet-screen-button"
                    disabled={!!took_tablet}
                    tooltip={
                      took_tablet
                        ? 'You already took one'
                        : 'Lists these jobs, and reads out new ones'
                    }
                    onClick={() => act('take_tablet')}
                  >
                    Take a tablet
                  </Button>
                )}
              </Stack.Item>
            </Stack>
          </Stack.Item>
          <Stack.Item>
            <Button
              selected={category === null}
              onClick={() => setCategory(null)}
            >
              All
            </Button>
            {Object.entries(CATEGORIES).map(([key, { name, icon }]) => (
              <Button
                key={key}
                icon={icon}
                selected={category === key}
                onClick={() => setCategory(key)}
              >
                {name} ({local.filter((job) => job.category === key).length})
              </Button>
            ))}
          </Stack.Item>
          <Stack.Item grow>
            <Section fill scrollable>
              {!shown.length && (
                <NoticeBox info>No work of this kind right now.</NoticeBox>
              )}
              {shown.map((job) => (
                <JobEntry key={job.id} job={job} />
              ))}
            </Section>
          </Stack.Item>
        </Stack>
      </Window.Content>
    </Window>
  );
};

const JobEntry = (props: { job: Job }) => {
  const { job } = props;
  return (
    <Box
      mb={1}
      p={1}
      backgroundColor="rgba(0, 0, 0, 0.3)"
      style={{ borderLeft: `4px solid ${ORANGE}` }}
    >
      <Stack align="center">
        <Stack.Item>
          <Icon
            name={CATEGORIES[job.category]?.icon || 'briefcase'}
            color={ORANGE}
            size={1.4}
            width="24px"
            textAlign="center"
          />
        </Stack.Item>
        <Stack.Item grow bold fontSize={1.15}>
          {job.title}
        </Stack.Item>
        <Stack.Item bold color={job.pay ? 'good' : 'label'}>
          {job.pay ? `${job.pay}c` : 'Share of the sale'}
        </Stack.Item>
      </Stack>
      <Box mt={0.5}>{job.details}</Box>
      <Box mt={0.5} color="label">
        <Icon name="location-dot" mr={0.5} />
        {whereabouts(job)}
        {job.minutes_left !== null && `. Leaves in ${job.minutes_left} min`}
      </Box>
      {!!job.half_pay && (
        <Box mt={0.5} color="average">
          Half pay, as you have no engineering or construction training.
        </Box>
      )}
    </Box>
  );
};
