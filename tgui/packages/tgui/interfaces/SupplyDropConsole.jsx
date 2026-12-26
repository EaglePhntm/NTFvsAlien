import {
  Button,
  Divider,
  LabeledList,
  NumberInput,
  ProgressBar,
  Section,
} from 'tgui-core/components';

import { useBackend } from '../backend';
import { Window } from '../layouts';

export const SupplyDropConsole = (_props) => {
  const { act, data } = useBackend();

  const timeLeft = data.next_fire;
  const timeLeftPct = timeLeft / data.launch_cooldown;

  const beacon = data.current_beacon;
  const ready = data.supplies_count > 0 && timeLeft === 0;
  const canFireBeacon = ready && beacon.name;
  const clampOffset = (value) =>
    Math.max(-data.max_offset, Math.min(data.max_offset, value || 0));
  const beaconX = beacon.x_coords + clampOffset(data.x_offset);
  const beaconY = beacon.y_coords + clampOffset(data.y_offset);

  return (
    <Window width={350} height={480}>
      <Window.Content>
        <Section title="Supply drop">
          <LabeledList>
            <LabeledList.Item label={'Current beacon'}>
              <Button onClick={() => act('select_beacon')}>
                {beacon.name ? beacon.name : 'No beacon selected'}
              </Button>
            </LabeledList.Item>
            <Divider />
            <LabeledList.Item label="X Offset">
              <NumberInput
                expensive
                minValue={-data.max_offset}
                maxValue={data.max_offset}
                value={data.x_offset}
                onChange={(value) => act('set_x', { set_x: `${value}` })}
              />
            </LabeledList.Item>
            <LabeledList.Item label="Y Offset">
              <NumberInput
                expensive
                minValue={-data.max_offset}
                maxValue={data.max_offset}
                value={data.y_offset}
                onChange={(value) => act('set_y', { set_y: `${value}` })}
              />
            </LabeledList.Item>
          </LabeledList>
          <Divider />
          <Button
            disabled={!canFireBeacon}
            color="good"
            content="Launch at Beacon"
            onClick={() => act('send_beacon')}
          />
        </Section>
        <Section title="Direct coordinates">
          <LabeledList>
            <LabeledList.Item label="X Coordinate">
              <NumberInput
                expensive
                minValue={1}
                maxValue={data.max_x}
                value={data.drop_x}
                onChange={(value) =>
                  act('set_drop_x', { set_drop_x: `${value}` })
                }
              />
            </LabeledList.Item>
            <LabeledList.Item label="Y Coordinate">
              <NumberInput
                expensive
                minValue={1}
                maxValue={data.max_y}
                value={data.drop_y}
                onChange={(value) =>
                  act('set_drop_y', { set_drop_y: `${value}` })
                }
              />
            </LabeledList.Item>
            {data.ground_z_levels.length > 1 && (
              <LabeledList.Item label="Z Level">
                {data.ground_z_levels.map((level) => (
                  <Button
                    key={level}
                    selected={data.drop_z === level}
                    content={level}
                    onClick={() =>
                      act('set_drop_z', { set_drop_z: `${level}` })
                    }
                  />
                ))}
              </LabeledList.Item>
            )}
          </LabeledList>
          <Divider />
          <Button
            disabled={!ready}
            color="good"
            content="Launch at Coordinates"
            onClick={() => act('send_coords')}
          />
        </Section>
        <Section
          title="Supply pad status"
          buttons={
            <Button
              icon="refresh"
              content="Update"
              onClick={() => act('refresh_pad')}
            />
          }
        >
          {data.supplies_count} item(s) found on the supply pad.
          <Divider />
          {beacon.name
            ? `Active beacon found at (${beacon.x_coords}, ${beacon.y_coords}); drop at (${beaconX}, ${beaconY})`
            : 'No beacon detected'}
          <Divider />
          <ProgressBar
            width="100%"
            value={timeLeftPct}
            ranges={{
              good: [-Infinity, 0.33],
              average: [0.33, 0.67],
              bad: [0.67, Infinity],
            }}
          >
            {Math.ceil(timeLeft / 10)} sec(s)
          </ProgressBar>
        </Section>
      </Window.Content>
    </Window>
  );
};
