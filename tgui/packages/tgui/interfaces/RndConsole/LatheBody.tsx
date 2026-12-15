import { useState } from 'react';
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

import { Tile } from './nav';
import { formatMaterials } from './types';

type Entry = {
  id: string;
  name: string;
  category: string;
  time: number;
  cost: Record<string, number>;
  affordable: boolean;
};

export type LatheData = {
  name: string;
  anchored: boolean;
  link_problem: string | null;
  host: string | null;
  available: Entry[];
  materials: { id: string; amount: number; sheets: number }[];
  stored: number;
  max_storage: number;
  sheet_units: number;
  queue: string[];
  max_queue: number;
  printing: string | null;
};

type Act = (action: string, params?: Record<string, unknown>) => void;

const CATEGORY_ICONS: Record<string, string> = {
  'Stock Parts': 'cogs',
  'Circuit Boards': 'microchip',
  Tools: 'wrench',
  Power: 'battery-full',
  Medical: 'medkit',
  Xenobiology: 'bug',
  Optics: 'glasses',
  Weapons: 'crosshairs',
  'Exosuit Parts': 'robot',
  Prototypes: 'star',
  Cybernetics: 'user-cog',
  Data: 'save',
};

/**
 * A lathe's controls, split into pages: a landing page of tiles (materials, queue, one per design
 * category), then a page for each. `sub` is the open page (undefined for the landing page) and
 * `open` goes to one. Used by the lathe's own window and by the R&D console (`remote`).
 */
export const LatheBody = (props: {
  data: LatheData;
  act: Act;
  sub?: string;
  open: (id: string, label: string) => void;
  remote?: boolean;
}) => {
  const { data, act, sub, open, remote } = props;
  const units = data.sheet_units;
  const canPrint = !data.link_problem && data.anchored;

  if (sub === 'materials') {
    return (
      <Section fill scrollable title="Materials">
        <ProgressBar value={data.stored} maxValue={data.max_storage} mb={1}>
          {Math.floor(data.stored / units)} /{' '}
          {Math.floor(data.max_storage / units)} sheets
        </ProgressBar>
        <Table>
          {data.materials.map((material) => (
            <Table.Row key={material.id}>
              <Table.Cell color={material.amount ? undefined : 'label'}>
                {material.id}
              </Table.Cell>
              <Table.Cell color={material.amount ? undefined : 'label'}>
                {+(material.amount / units).toFixed(2)} sheets
              </Table.Cell>
              <Table.Cell collapsing>
                {material.sheets > 0 && (
                  <>
                    <Button
                      compact
                      onClick={() =>
                        act('eject', { material: material.id, sheets: 1 })
                      }
                    >
                      Eject 1
                    </Button>
                    <Button
                      compact
                      onClick={() =>
                        act('eject', { material: material.id, sheets: 'all' })
                      }
                    >
                      All
                    </Button>
                  </>
                )}
              </Table.Cell>
            </Table.Row>
          ))}
        </Table>
        <Box color="label" mt={1}>
          Load sheets by hitting the machine with them.
        </Box>
      </Section>
    );
  }

  if (sub === 'queue') {
    return (
      <Section
        fill
        scrollable
        title={`Queue ${data.queue.length}/${data.max_queue}`}
        buttons={
          <Button
            compact
            icon="trash"
            disabled={!data.queue.length}
            onClick={() => act('clear_queue')}
          >
            Clear
          </Button>
        }
      >
        {data.printing && (
          <Box color="good" mb={0.5}>
            <Icon name="cog" spin mr={0.5} />
            {data.printing}
          </Box>
        )}
        {!data.printing && !data.queue.length && (
          <Box color="label">Nothing queued.</Box>
        )}
        {data.queue.map((name, index) => (
          <Box key={index}>
            <Button
              compact
              icon="times"
              onClick={() => act('remove_queued', { index: index + 1 })}
            />{' '}
            {name}
          </Box>
        ))}
      </Section>
    );
  }

  if (sub?.startsWith('cat:')) {
    const category = sub.slice(4);
    return (
      <DesignList
        title={category}
        entries={data.available.filter((entry) => entry.category === category)}
        units={units}
        canPrint={canPrint}
        act={act}
      />
    );
  }

  return (
    <LatheLanding
      data={data}
      act={act}
      open={open}
      remote={remote}
      canPrint={canPrint}
    />
  );
};

const LatheLanding = (props: {
  data: LatheData;
  act: Act;
  open: (id: string, label: string) => void;
  remote?: boolean;
  canPrint: boolean;
}) => {
  const { data, act, open, remote, canPrint } = props;
  const [search, setSearch] = useState('');
  const units = data.sheet_units;
  const counts: Record<string, number> = {};
  for (const entry of data.available) {
    counts[entry.category] = (counts[entry.category] || 0) + 1;
  }
  const query = search.trim().toLowerCase();
  let queueText = 'idle';
  if (data.printing) {
    queueText = `printing ${data.printing}`;
  } else if (data.queue.length) {
    queueText = `${data.queue.length} queued`;
  }

  return (
    <Section fill scrollable>
      {data.link_problem && (
        <NoticeBox danger mb={1}>
          {data.link_problem}
        </NoticeBox>
      )}
      {!data.anchored && <NoticeBox mb={1}>Bolt it down to print.</NoticeBox>}
      {!remote && (
        <Box mb={1}>
          {data.host ? (
            <>
              <Icon name="link" color="good" mr={0.5} />
              {data.host}{' '}
              <Button compact onClick={() => act('unlink')}>
                Unlink
              </Button>
            </>
          ) : (
            <Button compact icon="link" onClick={() => act('link_nearest')}>
              Link to a console or server
            </Button>
          )}
        </Box>
      )}
      <Box>
        <Tile
          icon="cubes"
          title="Materials"
          detail={`${Math.floor(data.stored / units)}/${Math.floor(data.max_storage / units)} sheets`}
          onClick={() => open('materials', 'Materials')}
        />
        <Tile
          icon="list-ol"
          title="Queue"
          detail={queueText}
          detailColor={data.printing ? 'good' : undefined}
          onClick={() => open('queue', 'Queue')}
        />
      </Box>
      <Box color="label" mt={1} mb={0.5}>
        Print
        <Input
          ml={1}
          placeholder="Search designs..."
          value={search}
          onChange={setSearch}
          width="180px"
        />
      </Box>
      {query ? (
        <DesignList
          entries={data.available.filter((entry) =>
            entry.name.toLowerCase().includes(query),
          )}
          units={units}
          canPrint={canPrint}
          act={act}
        />
      ) : (
        <Box>
          {Object.keys(counts)
            .sort()
            .map((category) => (
              <Tile
                key={category}
                icon={CATEGORY_ICONS[category] || 'folder'}
                title={category}
                detail={`${counts[category]} design${counts[category] === 1 ? '' : 's'}`}
                onClick={() => open(`cat:${category}`, category)}
              />
            ))}
          {!data.available.length && (
            <Box color="label">Nothing to print yet.</Box>
          )}
        </Box>
      )}
    </Section>
  );
};

const DesignList = (props: {
  title?: string;
  entries: Entry[];
  units: number;
  canPrint: boolean;
  act: Act;
}) => {
  const { title, entries, units, canPrint, act } = props;
  const table = (
    <Table>
      {[...entries]
        .sort((a, b) => a.name.localeCompare(b.name))
        .map((entry) => (
          <Table.Row key={entry.id} className="candystripe">
            <Table.Cell>
              <b>{entry.name}</b>{' '}
              <Box
                inline
                fontSize="0.85em"
                color={entry.affordable ? 'label' : 'bad'}
              >
                {formatMaterials(entry.cost, units)} &middot; {entry.time}s
              </Box>
            </Table.Cell>
            <Table.Cell collapsing>
              <Button
                compact
                disabled={!canPrint}
                color={entry.affordable ? 'good' : 'default'}
                onClick={() => act('print', { id: entry.id, count: 1 })}
              >
                Print
              </Button>
              <Button
                compact
                disabled={!canPrint}
                onClick={() => act('print', { id: entry.id, count: 5 })}
              >
                x5
              </Button>
            </Table.Cell>
          </Table.Row>
        ))}
    </Table>
  );
  if (!title) {
    return entries.length ? table : <Box color="label">No match.</Box>;
  }
  return (
    <Section fill scrollable title={title}>
      {table}
    </Section>
  );
};
