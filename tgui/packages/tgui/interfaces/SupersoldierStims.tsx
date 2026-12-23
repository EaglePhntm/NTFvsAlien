import { useEffect, useState } from 'react';
import {
  Box,
  Button,
  Input,
  NoticeBox,
  Section,
  Stack,
} from 'tgui-core/components';

import { useBackend } from '../backend';
import { Window } from '../layouts';

type Stim = {
  name: string;
  desc: string;
  uid: string;
  duration: number;
  allow_dupe: boolean;
};

type ActiveBuffs = {
  active_uid: string;
  decisecondsleft: number;
};

type SupersoldierStimsData = {
  stims: Stim[];
  active_stims: ActiveBuffs[];
  active_stimsets: { [key: string]: string[] };
  max_stims: number;
};

export const SupersoldierStims = (_props) => {
  const { act, data } = useBackend<SupersoldierStimsData>();
  const sequences = data.active_stimsets || {};
  const [activeStimSet, setActiveStimsSet] = useState(
    Object.keys(sequences)[0] || '',
  );
  const selected_stimset = sequences[activeStimSet] || [];

  useEffect(() => {
    if (!(data.active_stimsets || {})[activeStimSet]) {
      setActiveStimsSet(Object.keys(data.active_stimsets || {})[0] || '');
    }
  }, [activeStimSet, data.active_stimsets]);

  // Function to find a stim ref by its UID in data.stims
  const findStimByUID = (stim_uid) => {
    return data.stims.find((stim) => stim.uid === stim_uid);
  };

  return (
    <Window width={950} height={600} title={'Supersoldier Stimulants'}>
      <Window.Content scrollable>
        <NoticeBox info mb={1}>
          Select or create a cocktail, add stimulants to it, then inject. Click
          Info on a stimulant to read its description.
        </NoticeBox>
        <Button
          fluid
          content="Inject Cocktail"
          color="purple"
          align="center"
          fontSize={2}
          icon="syringe"
          disabled={!activeStimSet || selected_stimset.length === 0}
          onClick={() => act('cast_sequence', { sequence: activeStimSet })}
        />
        {!activeStimSet && (
          <Box italic color="label" mt={1}>
            Create or select a cocktail below to build a stimulant sequence.
          </Box>
        )}
        {activeStimSet && selected_stimset.length === 0 && (
          <Box italic color="label" mt={1}>
            This cocktail has no stimulants yet.
          </Box>
        )}
        {selected_stimset.length > 0 && (
          <Stack>
            {selected_stimset.map((stim_uid, index) => {
              const stim = findStimByUID(stim_uid);
              const pos = index + 1;

              return (
                <Stack.Item
                  key={`${stim_uid}-${index}`}
                  width={`${100 / data.max_stims}%`}
                >
                  <Section
                    width="100%"
                    title={`${pos}. ${stim ? stim.name : 'Unknown stimulant'}`}
                    textAlign="center"
                  >
                    <Stack fill justify="space-between">
                      <Stack.Item>
                        <Button
                          icon="arrow-left"
                          onClick={() =>
                            act('change_pos', {
                              sequence: activeStimSet,
                              new_pos: pos - 1,
                              old_pos: pos,
                            })
                          }
                        />
                      </Stack.Item>
                      <Stack.Item grow>
                        <Button
                          fluid
                          content="Remove"
                          color="red"
                          onClick={() =>
                            act('remove_from_sequence', {
                              sequence: activeStimSet,
                              old_pos: pos,
                            })
                          }
                        />
                      </Stack.Item>
                      <Stack.Item>
                        <Button
                          icon="arrow-right"
                          onClick={() =>
                            act('change_pos', {
                              sequence: activeStimSet,
                              new_pos: pos + 1,
                              old_pos: pos,
                            })
                          }
                        />
                      </Stack.Item>
                    </Stack>
                  </Section>
                </Stack.Item>
              );
            })}
          </Stack>
        )}
        <Box mt={1}>
          <Stack>
            <Stack.Item width="25%">
              <Section title="Cocktails">
                <SequenceSelection
                  activeStimSet={activeStimSet}
                  setActiveStimsSet={setActiveStimsSet}
                  sequences={sequences}
                />
              </Section>
            </Stack.Item>
            <Stack.Item width="75%">
              <Section title="Stimulants">
                <StimList activeStimSet={activeStimSet} />
              </Section>
            </Stack.Item>
          </Stack>
        </Box>
      </Window.Content>
    </Window>
  );
};

const SequenceSelection = (_props) => {
  const { act } = useBackend<SupersoldierStimsData>();
  const { activeStimSet, setActiveStimsSet, sequences } = _props;
  const [newSequenceName, setNewSequenceName] = useState('');
  const sequenceNames = Object.keys(sequences);
  const trimmedName = newSequenceName.trim();
  const nameTaken = Object.prototype.hasOwnProperty.call(
    sequences,
    trimmedName,
  );
  const canCreate = trimmedName.length > 0 && !nameTaken;

  const createSequence = () => {
    if (!canCreate) {
      return;
    }
    act('new_sequence', { new_name: trimmedName });
    setNewSequenceName('');
  };

  return (
    <Stack vertical>
      <Stack.Item>
        <Input
          fluid
          placeholder="New cocktail name"
          value={newSequenceName}
          onChange={(value) => setNewSequenceName(value)}
        />
      </Stack.Item>
      <Stack.Item>
        <Button
          fluid
          icon="plus"
          content="Create"
          disabled={!canCreate}
          onClick={createSequence}
        />
      </Stack.Item>
      {nameTaken && (
        <Stack.Item>
          <Box color="bad" fontSize={0.9}>
            That name is already in use.
          </Box>
        </Stack.Item>
      )}
      {sequenceNames.length === 0 && (
        <Stack.Item>
          <Box italic color="label">
            No cocktails yet.
          </Box>
        </Stack.Item>
      )}
      {sequenceNames.map((entryname) => (
        <Stack.Item key={entryname}>
          <Stack fill>
            <Stack.Item grow>
              <Button
                fluid
                fontSize={1.2}
                textAlign="center"
                content={entryname}
                selected={activeStimSet === entryname}
                onClick={() => setActiveStimsSet(entryname)}
              />
            </Stack.Item>
            <Stack.Item>
              <Button.Confirm
                icon="trash"
                color="red"
                height={'24px'}
                onClick={() =>
                  act('delete_sequence', {
                    sequence: entryname,
                  })
                }
              />
            </Stack.Item>
          </Stack>
        </Stack.Item>
      ))}
    </Stack>
  );
};

type StimSectionProps = {
  stim: Stim;
  duration: string | null;
  selectedCount: number;
  expanded: boolean;
  onToggleInfo: () => void;
  onAdd: () => void;
};

const StimSection = ({
  stim,
  duration,
  selectedCount,
  expanded,
  onToggleInfo,
  onAdd,
}: StimSectionProps) => {
  return (
    <Section
      title={`${stim.name} ${duration || ''}${
        selectedCount > 0 ? ` (${selectedCount})` : ''
      }`}
      buttons={
        <>
          <Button
            content={expanded ? 'Hide' : 'Info'}
            selected={expanded}
            onClick={onToggleInfo}
          />
          <Button
            content="Add to set"
            width="95px"
            selected={selectedCount > 0}
            disabled={selectedCount > 0 && !stim.allow_dupe}
            onClick={onAdd}
          />
        </>
      }
    >
      {expanded && (
        <Stack vertical>
          <Stack.Item>
            <Box italic color="label">
              {stim.desc}
            </Box>
          </Stack.Item>
          <Stack.Item>
            <Box color={stim.allow_dupe ? 'good' : 'label'} fontSize={0.9}>
              {stim.allow_dupe
                ? 'Can be added multiple times.'
                : 'Can only be added once.'}
            </Box>
          </Stack.Item>
        </Stack>
      )}
    </Section>
  );
};

const StimList = (_props) => {
  const { act, data } = useBackend<SupersoldierStimsData>();
  const { activeStimSet } = _props;
  const [expandedStim, setExpandedStim] = useState<string | null>(null);
  const activestims = (data.active_stimsets || {})[activeStimSet] || [];

  // Helper function to get the lowest duration remaining for a stim in MM:SS format
  const getStimDuration = (stim_uid) => {
    const durations = data.active_stims
      .filter((activeStim) => activeStim.active_uid === stim_uid)
      .map((activeStim) => activeStim.decisecondsleft);
    const minDuration = Math.min(...durations);

    if (minDuration < Infinity) {
      const minutes = Math.floor(minDuration / 600);
      const seconds = Math.floor((minDuration % 600) / 10);
      return `${minutes.toString().padStart(2, '0')}:${seconds
        .toString()
        .padStart(2, '0')}`;
    }
    return null;
  };

  const renderStimSection = (stim: Stim) => {
    const selectedCount = activestims.filter((uid) => uid === stim.uid).length;
    return (
      <StimSection
        key={stim.uid}
        stim={stim}
        duration={getStimDuration(stim.uid)}
        selectedCount={selectedCount}
        expanded={expandedStim === stim.uid}
        onToggleInfo={() =>
          setExpandedStim((selected) =>
            selected === stim.uid ? null : stim.uid,
          )
        }
        onAdd={() =>
          act('add_to_sequence', {
            stim: stim.uid,
            sequence: activeStimSet,
          })
        }
      />
    );
  };

  return (
    <Stack>
      <Stack.Item width={'50%'}>
        {data.stims
          .filter((_, index) => index % 2 === 0) // Only even indexes
          .map(renderStimSection)}
      </Stack.Item>
      <Stack.Item width={'50%'}>
        {data.stims
          .filter((_, index) => index % 2 !== 0) // Only odd indexes
          .map(renderStimSection)}
      </Stack.Item>
    </Stack>
  );
};
