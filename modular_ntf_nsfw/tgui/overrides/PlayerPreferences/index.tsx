import { Button, Flex, Section, Tabs } from 'tgui-core/components';

import { useBackend } from '../../backend';
import { Window } from '../../layouts';
import { SexPrefsContent } from '../SexPrefs';
import { AntagPreferences } from './AntagPreferences';
import { BackgroundInformation } from './BackgroundInformation';
import { CharacterCustomization } from './CharacterCustomization';
import { DrawOrder } from './DrawOrder';
import { SelectFieldPreference } from './FieldPreferences';
import { FlavorCustomization } from './FlavorCustomization';
import { GameSettings } from './GameSettings';
import { GearCustomization } from './GearCustomisation';
import { JobPreferences } from './JobPreferences';
import { KeybindSettings } from './KeybindSettings';

export const PlayerPreferences = (props) => {
  const { act, data } = useBackend<PlayerPreferencesData>();

  const { slot, slot_number, tabIndex } = data;

  let affectsSave = false;
  let CurrentTab = CharacterCustomization;
  switch (tabIndex) {
    case 1:
      CurrentTab = CharacterCustomization;
      affectsSave = true;
      break;
    case 2:
      CurrentTab = BackgroundInformation;
      affectsSave = true;
      break;
    case 3:
      CurrentTab = GearCustomization;
      affectsSave = true;
      break;
    case 4:
      CurrentTab = FlavorCustomization;
      affectsSave = true;
      break;
    case 5:
      CurrentTab = JobPreferences;
      affectsSave = true;
      break;
    case 6:
      CurrentTab = GameSettings;
      break;
    case 7:
      CurrentTab = KeybindSettings;
      break;
    case 8:
      CurrentTab = DrawOrder;
      break;
    case 9:
      CurrentTab = SexPrefsContent;
      break;
    case 10:
      CurrentTab = AntagPreferences;
      affectsSave = true;
      break;
    default:
  }

  return (
    <Window width={1240} height={700}>
      <Window.Content scrollable>
        <Flex>
          <Flex.Item>
            <NavigationSelector tabIndex={tabIndex} />
          </Flex.Item>
          <Flex.Item grow={1} basis={0}>
            {affectsSave ? (
              <Section>
                <SelectFieldPreference
                  label={'Save slot'}
                  value={'slot'}
                  action={'changeslot'}
                  extra={
                    <Button
                      color="bad"
                      disabled={slot_number <= 1}
                      icon="trash"
                      tooltip={
                        slot_number <= 1
                          ? 'Save slot 1 cannot be deleted'
                          : 'Delete this saved character'
                      }
                      onClick={() => act('delete_character_slot')}
                    />
                  }
                />
                <CurrentTab />
              </Section>
            ) : (
              <CurrentTab />
            )}
          </Flex.Item>
        </Flex>
      </Window.Content>
    </Window>
  );
};

const NavigationSelector = (props) => {
  const { tabIndex } = props;
  const { act } = useBackend();
  return (
    <Tabs vertical>
      <Tabs.Tab
        selected={tabIndex === 1}
        onClick={() => act('tab_change', { tabIndex: 1 })}
      >
        Character Customization
      </Tabs.Tab>
      <Tabs.Tab
        selected={tabIndex === 2}
        onClick={() => act('tab_change', { tabIndex: 2 })}
      >
        Character Directory
      </Tabs.Tab>
      <Tabs.Tab
        selected={tabIndex === 3}
        onClick={() => act('tab_change', { tabIndex: 3 })}
      >
        Gear Customization
      </Tabs.Tab>
      <Tabs.Tab
        selected={tabIndex === 4}
        onClick={() => act('tab_change', { tabIndex: 4 })}
      >
        Flavor Customization
      </Tabs.Tab>
      <Tabs.Tab
        selected={tabIndex === 5}
        onClick={() => act('tab_change', { tabIndex: 5 })}
      >
        Job Preferences
      </Tabs.Tab>
      <Tabs.Tab
        selected={tabIndex === 10}
        onClick={() => act('tab_change', { tabIndex: 10 })}
      >
        Antagonists
      </Tabs.Tab>
      <Tabs.Tab
        selected={tabIndex === 6}
        onClick={() => act('tab_change', { tabIndex: 6 })}
      >
        Game Settings
      </Tabs.Tab>
      <Tabs.Tab
        selected={tabIndex === 7}
        onClick={() => act('tab_change', { tabIndex: 7 })}
      >
        Keybindings
      </Tabs.Tab>
      <Tabs.Tab
        selected={tabIndex === 8}
        onClick={() => act('tab_change', { tabIndex: 8 })}
      >
        Draw Order
      </Tabs.Tab>
      <Tabs.Tab
        selected={tabIndex === 9}
        onClick={() => act('tab_change', { tabIndex: 9 })}
      >
        Sex Preferences
      </Tabs.Tab>
    </Tabs>
  );
};
