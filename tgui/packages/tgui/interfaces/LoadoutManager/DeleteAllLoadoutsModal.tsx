import {
  Box,
  Button,
  Flex,
  LabeledList,
  Modal,
  Section,
} from 'tgui-core/components';

import { useBackend } from '../../backend';
import { AllLoadoutData } from './Types';

type DeleteAllLoadoutsModalProps = {
  onBack: () => void;
};

export const DeleteAllLoadoutsModal = (props: DeleteAllLoadoutsModalProps) => {
  const { act, data } = useBackend<{ all_loadout_data: AllLoadoutData[] }>();
  const { all_loadout_data } = data;
  const { onBack } = props;

  return (
    <Modal width="700px">
      <Flex direction="column">
        <Flex.Item mb={1}>
          <Box bold fontSize="16px">
            Delete from all loadouts
          </Box>
          <Box color="label">
            All loadout data saved for your character, including broken and
            unlisted entries.
          </Box>
        </Flex.Item>
        <Flex.Item mb={1}>
          <Section height="55vh" scrollable>
            {all_loadout_data.length === 0 ? (
              <Box color="label">No loadout data found.</Box>
            ) : (
              <LabeledList>
                {all_loadout_data.map((entry) => (
                  <LabeledList.Item
                    key={
                      entry.unlisted
                        ? `unlisted-${entry.save_key}`
                        : `listed-${entry.index}`
                    }
                    label={
                      entry.unlisted
                        ? `${entry.name} (unlisted)`
                        : `${entry.job} - ${entry.name}`
                    }
                    labelColor={entry.unlisted ? 'bad' : 'white'}
                    buttons={
                      <Button.Confirm
                        color="bad"
                        onClick={() =>
                          act(
                            'deleteAllLoadoutsEntry',
                            entry.unlisted
                              ? { save_key: entry.save_key }
                              : { index: entry.index },
                          )
                        }
                      >
                        Delete
                      </Button.Confirm>
                    }
                  />
                ))}
              </LabeledList>
            )}
          </Section>
        </Flex.Item>
        <Flex.Item>
          <Button onClick={onBack}>Close</Button>
        </Flex.Item>
      </Flex>
    </Modal>
  );
};
