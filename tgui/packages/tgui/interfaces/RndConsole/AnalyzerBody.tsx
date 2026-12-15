import { Box, Button, Icon, NoticeBox, Section } from 'tgui-core/components';

import { Tile } from './nav';
import { Experiment } from './types';

export type AnalyzerData = {
  problem: string | null;
  busy: boolean;
  item: {
    name: string;
    points: number;
    new: boolean;
    artifact: string | null;
  } | null;
  last_target: string | null;
  last_results: string[];
  /** Experiments unresearched techs still need. */
  needed: Record<string, boolean>;
  progress: Record<string, number>;
  completed: string[];
};

type Act = (action: string, params?: Record<string, unknown>) => void;

/**
 * The destructive analyzer's controls: the loaded item first, experiments on their own page
 * (`sub` "experiments"). Used by its own window and by the R&D console.
 */
export const AnalyzerBody = (props: {
  data: AnalyzerData;
  experiments: Record<string, Experiment>;
  act: Act;
  sub?: string;
  open: (id: string, label: string) => void;
}) => {
  const { data, experiments, act, sub, open } = props;
  const { item } = data;
  const completed = new Set(data.completed);
  const open_ids = Object.keys(experiments)
    .filter((id) => !completed.has(id))
    .sort(
      (a, b) =>
        Number(!data.needed[a]) - Number(!data.needed[b]) ||
        experiments[a].name.localeCompare(experiments[b].name),
    );

  if (sub === 'experiments') {
    return (
      <Section fill scrollable title="Experiments">
        {open_ids.map((id) => (
          <Box key={id} mb={0.5} color={data.needed[id] ? undefined : 'label'}>
            <b>{experiments[id].name}</b>{' '}
            <Box inline color="label">
              {data.progress[id] || 0}/{experiments[id].required}
            </Box>
            <Box fontSize="0.9em" color="label">
              {experiments[id].desc}
            </Box>
          </Box>
        ))}
        {completed.size > 0 && (
          <Box color="good" mt={1}>
            <Icon name="check" mr={0.5} />
            {completed.size} done
          </Box>
        )}
      </Section>
    );
  }

  return (
    <Section fill scrollable>
      {data.problem && (
        <NoticeBox danger mb={1}>
          {data.problem}
        </NoticeBox>
      )}
      <Box bold fontSize="1.1em" mb={0.5}>
        {item ? item.name : 'Empty'}
      </Box>
      {!item && (
        <Box color="label" mb={1}>
          Insert an item at the machine. Bodies: drag them on, or use a grab.
        </Box>
      )}
      {item && (
        <Box mb={1}>
          <Box color="label" mb={0.5}>
            {item.points
              ? `Worth ${item.points} pts${item.new ? '' : ' (already studied)'}`
              : 'No research value'}
            {item.artifact && (
              <Box inline color="average" ml={1}>
                <Icon name="star" mr={0.5} />
                {item.artifact}
              </Box>
            )}
          </Box>
          <Button
            icon="search"
            disabled={data.busy || !!data.problem}
            onClick={() => act('scan')}
            tooltip="Counts for experiments; the item is kept."
          >
            Scan
          </Button>
          <Button
            icon="hammer"
            color="bad"
            disabled={data.busy || !!data.problem || !item.points}
            onClick={() => act('deconstruct')}
            tooltip="Destroys the item for its research value."
          >
            Deconstruct
          </Button>
          <Button
            icon="eject"
            disabled={data.busy}
            onClick={() => act('eject')}
          >
            Eject
          </Button>
        </Box>
      )}
      {!!data.busy && (
        <Box color="average" mb={1}>
          <Icon name="spinner" spin mr={0.5} />
          Working...
        </Box>
      )}
      {data.last_target && (
        <Box mb={1}>
          <Box color="label">Last: {data.last_target}</Box>
          {data.last_results.map((line, index) => (
            <Box key={index}>{line}</Box>
          ))}
        </Box>
      )}
      <Tile
        icon="flask"
        title="Experiments"
        detail={`${open_ids.filter((id) => data.needed[id]).length} needed, ${completed.size} done`}
        onClick={() => open('experiments', 'Experiments')}
      />
    </Section>
  );
};
