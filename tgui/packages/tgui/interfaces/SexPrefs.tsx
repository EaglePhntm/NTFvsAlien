import {
  Button,
  LabeledList,
  NoticeBox,
  Section,
  Stack,
} from 'tgui-core/components';
import { BooleanLike } from 'tgui-core/react';

import { useBackend } from '../backend';
import { Window } from '../layouts';

type SexPreference = {
  id: string;
  label: string;
  description: string;
  category: string;
  enabled: BooleanLike;
};

type SexPrefsData = {
  preferences: SexPreference[];
  RolehudIcon: string;
  RolehudIconOptions: string[];
  FreeusehudIcon: string;
  FreeusehudIconOptions: string[];
};

export const SexPrefs = () => {
  return (
    <Window title="Sex Preferences" width={500} height={620}>
      <Window.Content scrollable>
        <SexPrefsContent />
      </Window.Content>
    </Window>
  );
};

export const SexPrefsContent = () => {
  const { act, data } = useBackend<SexPrefsData>();
  const effects = data.preferences.filter(
    (preference) => preference.category === 'effects',
  );
  const quickSex = data.preferences.filter(
    (preference) => preference.category === 'quick_sex',
  );

  const renderPreference = (preference: SexPreference) => (
    <LabeledList.Item key={preference.id} label={preference.label}>
      <Button.Checkbox
        checked={!!preference.enabled}
        fluid
        onClick={() => act('togglePreference', { preference: preference.id })}
      >
        {preference.description}
      </Button.Checkbox>
    </LabeledList.Item>
  );

  return (
    <>
      <NoticeBox info>
        These settings are saved to your preferences. The selected HUD icon is
        visible to everyone.
      </NoticeBox>
      <Section title="Effects">
        <LabeledList>{effects.map(renderPreference)}</LabeledList>
      </Section>
      <Section title="Quick Sex">
        <LabeledList>{quickSex.map(renderPreference)}</LabeledList>
      </Section>
      <Section title="Sex Role HUD Icon">
        <Stack>
          {data.RolehudIconOptions.map((icon) => (
            <Stack.Item key={icon} grow>
              <Button
                fluid
                selected={data.RolehudIcon === icon}
                onClick={() => act('setRoleHudIcon', { icon })}
              >
                {icon}
              </Button>
            </Stack.Item>
          ))}
        </Stack>
      </Section>
      <Section title="Freeuse HUD Icon">
        <Stack>
          {data.FreeusehudIconOptions.map((icon) => (
            <Stack.Item key={icon} grow>
              <Button
                fluid
                selected={data.FreeusehudIcon === icon}
                onClick={() => act('setFreeuseHudIcon', { icon })}
              >
                {icon}
              </Button>
            </Stack.Item>
          ))}
        </Stack>
      </Section>
    </>
  );
};
