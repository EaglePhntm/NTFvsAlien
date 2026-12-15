import { Stack } from 'tgui-core/components';

import { useBackend } from '../backend';
import { Window } from '../layouts';
import { AnalyzerBody, AnalyzerData } from './RndConsole/AnalyzerBody';
import { PageHeader, usePageStack } from './RndConsole/nav';
import { Experiment } from './RndConsole/types';

export const RndAnalyzer = () => {
  const { act, data } = useBackend<
    AnalyzerData & { experiments: Record<string, Experiment> }
  >();
  const nav = usePageStack({ id: 'analyzer', label: 'Destructive Analyzer' });
  return (
    <Window width={420} height={420} title="Destructive Analyzer">
      <Window.Content>
        <Stack vertical fill>
          <Stack.Item>
            <PageHeader nav={nav} />
          </Stack.Item>
          <Stack.Item grow basis={0} style={{ minHeight: 0 }}>
            <AnalyzerBody
              data={data}
              experiments={data.experiments}
              act={act}
              sub={nav.stack[1]?.id}
              open={nav.open}
            />
          </Stack.Item>
        </Stack>
      </Window.Content>
    </Window>
  );
};
