import { Stack } from 'tgui-core/components';

import { useBackend } from '../backend';
import { Window } from '../layouts';
import { LatheBody, LatheData } from './RndConsole/LatheBody';
import { PageHeader, usePageStack } from './RndConsole/nav';

export const RndLathe = () => {
  const { act, data } = useBackend<LatheData>();
  const title = data.name.charAt(0).toUpperCase() + data.name.slice(1);
  const nav = usePageStack({ id: 'lathe', label: title });
  return (
    <Window width={560} height={480} title={title}>
      <Window.Content>
        <Stack vertical fill>
          <Stack.Item>
            <PageHeader nav={nav} />
          </Stack.Item>
          <Stack.Item grow basis={0} style={{ minHeight: 0 }}>
            <LatheBody
              data={data}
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
