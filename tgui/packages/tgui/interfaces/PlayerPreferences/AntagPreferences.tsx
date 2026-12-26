import { Box, Button, NoticeBox, Section, Stack } from 'tgui-core/components';

import { useBackend } from '../../backend';

const WANTED_TEXT = [
  'Not wanted at first',
  'Wanted, but nobody knows it is you',
  'Wanted by name',
];

export const AntagPreferences = () => {
  const { act, data } = useBackend<AntagPreferencesData>();
  const { antagonists = [], antag_banned, antag_roles } = data;
  const chosen = Object.values(antag_roles ?? []);

  return (
    <Section
      title="Antagonists"
      buttons={
        <>
          <Button
            icon="check-double"
            disabled={!!antag_banned}
            onClick={() => act('antag_all', { enable: 1 })}
          >
            Allow all
          </Button>
          <Button
            icon="ban"
            color="bad"
            onClick={() => act('antag_all', { enable: 0 })}
          >
            Allow none
          </Button>
        </>
      }
    >
      {antag_banned ? (
        <NoticeBox danger>You are banned from all of these roles.</NoticeBox>
      ) : (
        <NoticeBox info>
          Some rounds secretly pick a few players to cause trouble. You are only
          picked for roles you allow here, on this character, and only if your
          job fits. You keep your job.
        </NoticeBox>
      )}
      <Stack vertical>
        {antagonists.map((role) => (
          <Stack.Item key={role.name}>
            <Section fill>
              <Stack align="center">
                <Stack.Item width="190px">
                  <Button.Checkbox
                    fluid
                    checked={chosen.includes(role.name)}
                    disabled={!!antag_banned || !!role.banned}
                    tooltip={
                      role.banned ? 'You are banned from this role' : undefined
                    }
                    onClick={() => act('antag_role', { role: role.name })}
                  >
                    {role.name}
                  </Button.Checkbox>
                </Stack.Item>
                <Stack.Item grow>
                  <Box>{role.description}</Box>
                  <Box color="label" mt={0.5}>
                    {role.who}. {WANTED_TEXT[role.wanted]}.
                  </Box>
                </Stack.Item>
              </Stack>
            </Section>
          </Stack.Item>
        ))}
      </Stack>
    </Section>
  );
};
