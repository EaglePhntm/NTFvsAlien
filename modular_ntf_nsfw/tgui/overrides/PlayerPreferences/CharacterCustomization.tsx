import {
  Box,
  Button,
  ColorBox,
  Dropdown,
  Flex,
  LabeledList,
  NumberInput,
  Section,
  Tabs,
} from 'tgui-core/components';

import { useBackend, useLocalState } from '../../backend';
import {
  SelectFieldPreference,
  TextFieldPreference,
  ToggleFieldPreference,
} from './FieldPreferences';
import { ProfilePicture } from './ProfilePicture';

export const CharacterCustomization = (props) => {
  const { act, data } = useBackend<CharacterCustomizationData>();
  const [activeCreatorPanel, setActiveCreatorPanel] = useLocalState(
    'characterCreatorPanel',
    'appearance',
  );
  const [lastPreviewRotate, setLastPreviewRotate] = useLocalState(
    'characterCreatorLastPreviewRotate',
    0,
  );
  const [lastRobotToggle, setLastRobotToggle] = useLocalState(
    'characterCreatorLastRobotToggle',
    0,
  );
  const [lastNameRandomize, setLastNameRandomize] = useLocalState(
    'characterCreatorLastNameRandomize',
    0,
  );
  const [collapsedFeatureGroups, setCollapsedFeatureGroups] = useLocalState<
    Record<string, boolean>
  >('characterCreatorCollapsedFeatureGroups', {});
  const {
    random_name,
    gender,
    physique,
    r_hair,
    g_hair,
    b_hair,
    r_grad,
    g_grad,
    b_grad,
    r_eyes,
    g_eyes,
    b_eyes,
    r_facial,
    g_facial,
    b_facial,
    blood_color,
  } = data;

  const rgbToHex = (red, green, blue) => {
    const convert = (comp) => {
      const hex = comp.toString(16);
      return hex.length === 1 ? `0${hex}` : hex;
    };
    return '#' + convert(red) + convert(green) + convert(blue);
  };
  const colorSwatchButton = (color, action, tooltip) => (
    <Button compact tooltip={tooltip} onClick={() => act(action)}>
      <ColorBox color={color} />
    </Button>
  );
  const emissiveButton = (checked, action, tooltip) => (
    <Button
      compact
      color={checked ? 'good' : undefined}
      disabled={!data.allow_emissives}
      icon="lightbulb"
      tooltip={tooltip}
      onClick={() => act(action)}
    />
  );
  const colorField = (label, color, action, extra: any = null) => (
    <LabeledList.Item label={label}>
      {colorSwatchButton(color, action, color)}
      {extra}
    </LabeledList.Item>
  );
  const compactDropdown = (
    selected,
    options,
    action,
    valueForLabel?,
    width = '70px',
  ) => (
    <Box as="span" style={{ minWidth: width }}>
      <Dropdown
        options={options}
        selected={selected}
        displayText={selected}
        onSelected={(choice) =>
          act(action, {
            newValue: valueForLabel ? valueForLabel[choice] : choice,
          })
        }
      />
    </Box>
  );
  const numberedSizeDropdown = (value, action, minValue, maxValue) => {
    const labels = Array.from(
      { length: maxValue - minValue + 1 },
      (_, index) => `${minValue + index}`,
    );
    const valuesByLabel = Object.fromEntries(
      labels.map((label) => [label, Number(label)]),
    );
    return compactDropdown(
      `${value ?? minValue}`,
      labels,
      action,
      valuesByLabel,
    );
  };
  const penisSizeLabels = Array.from(
    { length: 7 },
    (_, index) => `${index * 10}-${(index + 1) * 10}`,
  );
  const penisSizeValues = Object.fromEntries(
    penisSizeLabels.map((label, index) => [label, index + 1]),
  );
  const breastSizeLabels = [
    'Flat',
    'A',
    'B',
    'C',
    'D',
    'E',
    'F',
    'G',
    'H',
    'I',
    'J',
    'K',
    'L',
    'M',
    'N',
    'O',
    'P',
    'R',
    'S',
    'T',
  ];
  const stringList = (value) =>
    Array.isArray(value) ? value : Object.values(value || {});
  const previewModes = data.preference_preview_modes || {
    Job: 'job',
    Naked: 'naked',
    'Naked - Aroused': 'naked_aroused',
  };
  const previewModeLabels = Array.isArray(previewModes)
    ? previewModes
    : Object.keys(previewModes);
  const genitalColorActions = {
    genitalia_boobs: [
      'genitalia_boobs_color',
      'genitalia_boobs_color_secondary',
    ],
    genitalia_ass: ['genitalia_ass_color'],
    genitalia_cock: ['genitalia_cock_color', 'genitalia_cock_color_secondary'],
    genitalia_testicles: [
      'genitalia_testicles_color',
      'genitalia_testicles_color_secondary',
    ],
    genitalia_vagina: ['genitalia_vagina_color'],
    genitalia_belly: ['genitalia_belly_color'],
  };
  const rowFromData = (id): CharacterCreatorOptionRow => {
    const knownGenitalColors = genitalColorActions[id]?.length;
    return {
      id,
      label: data[`character_creator_${id}_label`],
      group: data[`character_creator_${id}_group`],
      value: data[`character_creator_${id}_value`],
      display: data[`character_creator_${id}_display`],
      option_labels: stringList(data[`character_creator_${id}_option_labels`]),
      option_values: stringList(data[`character_creator_${id}_option_values`]),
      size_id: data[`character_creator_${id}_size_id`],
      size_value: data[`character_creator_${id}_size_value`],
      size_kind: data[`character_creator_${id}_size_kind`],
      size_min: data[`character_creator_${id}_size_min`],
      size_max: data[`character_creator_${id}_size_max`],
      color_count:
        knownGenitalColors ?? data[`character_creator_${id}_color_count`] ?? 0,
    };
  };
  const genitalRowIds = stringList(data.character_creator_genital_row_ids);
  const genitalRows: CharacterCreatorOptionRow[] =
    genitalRowIds.map(rowFromData);
  const partRowIds = stringList(data.character_creator_part_row_ids);
  const partRows: CharacterCreatorOptionRow[] = partRowIds.map(rowFromData);
  const creatorFeatureGroups = [
    { id: 'body_frame', label: 'Body Frame' },
    { id: 'head_parts', label: 'Head Parts' },
    { id: 'back_tail', label: 'Back, Tail & Wings' },
    { id: 'soft_anatomy', label: 'Soft Anatomy' },
  ];
  const toggleFeatureGroup = (groupId: string) => {
    setCollapsedFeatureGroups({
      ...collapsedFeatureGroups,
      [groupId]: !collapsedFeatureGroups[groupId],
    });
  };
  const showCombatRobotParts = !!data.allow_mismatched_parts;
  const showSupersoldierParts = !!data.custom_supersoldier_parts;
  const isPrototypeSupersoldier = data.species === 'Prototype Supersoldier';
  const canUseHumanBodyStyle =
    data.species === 'Human' ||
    data.species === 'Vatborn' ||
    data.species === 'Prototype Supersoldier';
  const usesClassicHumanBody =
    canUseHumanBodyStyle &&
    data.human_body_style === 'TGMC' &&
    !(isPrototypeSupersoldier && showSupersoldierParts);
  const ethnicityOptions = stringList(data.ethnicities);
  const skinToneEntries = Object.entries(data.human_skin_tones || {});
  const speciesSkinToneEntries = Object.entries(data.species_skin_tones || {});
  const showSyntheticJobBody =
    data.species === 'Synthetic' ||
    data.species === 'Early Synthetic' ||
    data.species === 'Combat Robot';
  const creatorSizeControl = (row: CharacterCreatorOptionRow) => {
    if (!row.size_id) {
      return null;
    }
    if (row.size_kind === 'breast') {
      return compactDropdown(
        row.size_value ?? 'C',
        breastSizeLabels,
        row.size_id,
        undefined,
        '64px',
      );
    }
    if (row.size_kind === 'penis_range') {
      const selectedLabel =
        penisSizeLabels[((row.size_value as number) ?? 1) - 1] || '0-10';
      return compactDropdown(
        selectedLabel,
        penisSizeLabels,
        row.size_id,
        penisSizeValues,
        '86px',
      );
    }
    return numberedSizeDropdown(
      row.size_value,
      row.size_id,
      row.size_min ?? 0,
      row.size_max ?? 10,
    );
  };
  const creatorPartColorControls = (row: CharacterCreatorOptionRow) => {
    const colorCount = row.color_count ?? 0;
    if (!colorCount) {
      return null;
    }
    return (
      <Box as="span">
        <Button
          compact
          icon="fill-drip"
          tooltip="Match body color"
          onClick={() =>
            act('sync_character_creator_colors_to_body', {
              field: row.id,
            })
          }
        />
        {Array.from({ length: colorCount }, (_, index) => {
          const colorIndex = index + 1;
          const colorAction =
            data[`character_creator_${row.id}_color_action_${colorIndex}`] ??
            genitalColorActions[row.id]?.[index];
          const label =
            colorIndex === 1
              ? 'Primary'
              : colorIndex === 2
                ? 'Secondary'
                : 'Tertiary';
          const emissiveAction =
            data[`character_creator_${row.id}_emissive_action_${colorIndex}`];
          const emissiveEnabled =
            !!data[`character_creator_${row.id}_emissive_${colorIndex}`];
          const emissiveForced =
            !!data[`character_creator_${row.id}_emissive_forced_${colorIndex}`];
          return (
            <Box
              key={`${row.id}-color-${colorIndex}`}
              as="span"
              mr={0.25}
              style={{ whiteSpace: 'nowrap' }}
            >
              {colorSwatchButton(
                data[`character_creator_${row.id}_color_${colorIndex}`] ??
                  data[colorAction] ??
                  '#ffffff',
                colorAction,
                `${label} color`,
              )}
              {emissiveAction ? (
                <Button
                  compact
                  color={emissiveEnabled ? 'good' : undefined}
                  disabled={emissiveForced || !data.allow_emissives}
                  icon="lightbulb"
                  tooltip={
                    emissiveForced
                      ? `${label} emissive (always on for ${data.species})`
                      : `${label} emissive`
                  }
                  onClick={() =>
                    act(emissiveAction, {
                      field: row.id,
                      color_index: colorIndex,
                    })
                  }
                />
              ) : null}
            </Box>
          );
        })}
      </Box>
    );
  };
  const creatorColorLabel = (row: CharacterCreatorOptionRow) => {
    const genitalLabels = {
      genitalia_boobs: 'Breast Color',
      genitalia_ass: 'Butt Color',
      genitalia_cock: 'Penis Color',
      genitalia_testicles: 'Testicles Color',
      genitalia_vagina: 'Vagina Color',
      genitalia_belly: 'Belly Color',
    };
    return genitalLabels[row.id] ?? `${row.label} Color`;
  };
  const creatorRow = (
    row: CharacterCreatorOptionRow,
    action: string,
    fallbackValue = '',
    sizeContent: any = null,
    colorContent: any = null,
  ) => {
    const currentValue = row.display || fallbackValue;
    const mainRow = (
      <LabeledList.Item key={row.id} label={row.label}>
        <Box
          style={{
            maxWidth: '520px',
            width: '100%',
          }}
        >
          <Box
            style={{
              alignItems: 'center',
              columnGap: '4px',
              display: 'grid',
              gridTemplateColumns: sizeContent
                ? 'minmax(0, 430px) auto'
                : 'minmax(0, 1fr)',
            }}
          >
            <Dropdown
              options={
                row.option_labels?.length ? row.option_labels : [currentValue]
              }
              selected={currentValue}
              displayText={currentValue}
              onSelected={(choice) => {
                const selectedIndex = row.option_labels.indexOf(choice);
                act(action, {
                  field: row.id,
                  value: row.option_values[selectedIndex] ?? fallbackValue,
                });
              }}
            />
            {sizeContent}
          </Box>
        </Box>
      </LabeledList.Item>
    );

    if (!colorContent) {
      return mainRow;
    }

    return [
      mainRow,
      <LabeledList.Item key={`${row.id}-colors`} label={creatorColorLabel(row)}>
        {colorContent}
      </LabeledList.Item>,
    ];
  };
  const creatorGenitalRow = (row: CharacterCreatorOptionRow) =>
    creatorRow(
      row,
      'set_character_creator_value',
      '',
      creatorSizeControl(row),
      creatorPartColorControls(row),
    );
  const creatorPartRow = (row: CharacterCreatorOptionRow) =>
    creatorRow(
      row,
      'set_character_creator_part_value',
      row.display,
      null,
      creatorPartColorControls(row),
    );
  const quadEyeRows = () => [
    <LabeledList.Item key="quad-eyes" label="Quad Eyes">
      <Button.Checkbox
        checked={data.quad_eyes}
        onClick={() => act('toggle_quad_eyes')}
        tooltip="Gives the character four eyes. This may have oddities with custom eyes."
      >
        Enabled
      </Button.Checkbox>
    </LabeledList.Item>,
    data.quad_eyes ? (
      <LabeledList.Item key="quad-eyes-offset" label="Quad Eyes Offset">
        <NumberInput
          value={data.quad_eyes_offset ?? 0}
          minValue={-2}
          maxValue={2}
          step={1}
          width="64px"
          onChange={(value) => act('quad_eyes_offset', { newValue: value })}
        />
      </LabeledList.Item>
    ) : null,
    data.quad_eyes ? (
      <LabeledList.Item
        key="quad-eyes-offset-width"
        label="Quad Eyes Offset Width"
      >
        <NumberInput
          value={data.quad_eyes_offset_width ?? 1}
          minValue={-2}
          maxValue={2}
          step={1}
          width="64px"
          onChange={(value) =>
            act('quad_eyes_offset_width', { newValue: value })
          }
        />
      </LabeledList.Item>
    ) : null,
  ];
  const groupedFeatureSections = () =>
    creatorFeatureGroups.map((group) => {
      const rows =
        group.id === 'soft_anatomy'
          ? genitalRows
          : partRows.filter((row) => row.group === group.id);
      const renderer =
        group.id === 'soft_anatomy' ? creatorGenitalRow : creatorPartRow;
      if (!rows.length && group.id !== 'head_parts') {
        return null;
      }
      const collapsed = !!collapsedFeatureGroups[group.id];
      return (
        <Box key={group.id} mb={1}>
          <Button
            fluid
            icon={collapsed ? 'chevron-right' : 'chevron-down'}
            onClick={() => toggleFeatureGroup(group.id)}
            style={{ textAlign: 'left' }}
          >
            {group.label}
          </Button>
          {!collapsed ? (
            <Box mt={0.5}>
              <LabeledList>
                {group.id === 'head_parts' ? quadEyeRows() : null}
                {rows.map(renderer)}
              </LabeledList>
            </Box>
          ) : null}
        </Box>
      );
    });
  const markingZoneIds = stringList(data.character_creator_marking_zone_ids);
  const markingRow = (zone: string, rowId: string) => {
    const markingName = data[`character_creator_marking_${rowId}_name`];
    const markingChoices = stringList(
      data[`character_creator_marking_${zone}_choices`],
    );
    return (
      <Box
        key={rowId}
        mb={0.5}
        style={{
          alignItems: 'center',
          columnGap: '4px',
          display: 'grid',
          gridTemplateColumns: 'minmax(0, 1fr) auto auto auto',
          maxWidth: '520px',
        }}
      >
        <Dropdown
          options={markingChoices}
          selected={markingName}
          displayText={markingName}
          onSelected={(choice) =>
            act('set_character_creator_marking', {
              zone,
              row_id: rowId,
              marking_name: choice,
            })
          }
        />
        <Button
          compact
          tooltip="Marking color"
          onClick={() =>
            act('color_character_creator_marking', {
              zone,
              row_id: rowId,
            })
          }
        >
          <ColorBox
            color={
              data[`character_creator_marking_${rowId}_color`] ?? '#ffffff'
            }
          />
        </Button>
        <Button
          compact
          color={
            data[`character_creator_marking_${rowId}_emissive`]
              ? 'good'
              : undefined
          }
          disabled={!data.allow_emissives}
          icon="lightbulb"
          tooltip="Marking emissive"
          onClick={() =>
            act('toggle_character_creator_marking_emissive', {
              zone,
              row_id: rowId,
            })
          }
        />
        <Button
          compact
          color="bad"
          icon="minus"
          tooltip="Remove marking"
          onClick={() =>
            act('remove_character_creator_marking', {
              zone,
              row_id: rowId,
            })
          }
        />
      </Box>
    );
  };
  const markingZone = (zone: string) => {
    const rowIds = stringList(
      data[`character_creator_marking_${zone}_row_ids`],
    );
    const choices = stringList(
      data[`character_creator_marking_${zone}_choices`],
    );
    return (
      <LabeledList.Item
        key={zone}
        label={data[`character_creator_marking_${zone}_label`] ?? zone}
      >
        {rowIds.length ? rowIds.map((rowId) => markingRow(zone, rowId)) : null}
        <Button
          compact
          disabled={!choices.length || rowIds.length >= 3}
          icon="plus"
          onClick={() => act('add_character_creator_marking', { zone })}
        >
          Add
        </Button>
      </LabeledList.Item>
    );
  };
  const genders = ['male', 'female', 'plural', 'neuter'];
  const physiques = ['use_gender', 'male', 'female'];
  const genderToName = {
    male: 'Male',
    female: 'Female',
    neuter: 'Object',
    plural: 'Other',
    use_gender: 'Use Gender',
  };
  const nameToGender = Object.fromEntries(
    Object.entries(genderToName).map(([key, value]) => [value, key]),
  );
  const rotatePreview = (action: string) => {
    const now = Date.now();
    if (now - lastPreviewRotate < 120) {
      return;
    }
    setLastPreviewRotate(now);
    act(action);
  };
  const toggleCombatRobotParts = () => {
    const now = Date.now();
    if (now - lastRobotToggle < 200) {
      return;
    }
    setLastRobotToggle(now);
    act('toggle_mismatched_parts');
  };
  const toggleSupersoldierParts = () => {
    const now = Date.now();
    if (now - lastRobotToggle < 200) {
      return;
    }
    setLastRobotToggle(now);
    act('toggle_supersoldier_parts');
  };
  const randomizeName = () => {
    const now = Date.now();
    if (now - lastNameRandomize < 200) {
      return;
    }
    setLastNameRandomize(now);
    act('randomize_name');
  };
  const creatorPanels = {
    identity: 'Identity',
    appearance: 'Appearance',
    species: 'Species',
    features: 'Features',
    markings: 'Markings',
    voice: 'Voice',
  };
  const renderCreatorPanel = () => {
    switch (activeCreatorPanel) {
      case 'identity':
        return (
          <LabeledList>
            <TextFieldPreference
              label={'Full Name'}
              action={'name_real'}
              value={'real_name'}
              extra={
                <Box as="span">
                  <Button onClick={randomizeName}>Randomize</Button>
                  <Button.Checkbox
                    inline
                    content="Always Random"
                    checked={random_name === 1}
                    onClick={() => act('toggle_always_random')}
                  />
                </Box>
              }
            />
            <TextFieldPreference label={'Xenomorph'} value={'xeno_name'} />
            <TextFieldPreference
              label={'Synthetic Name'}
              value={'synthetic_name'}
            />
            <TextFieldPreference label={'AI Name'} value={'ai_name'} />
            <SelectFieldPreference
              label={'Blood Type'}
              value={'blood_type'}
              action={'blood_type'}
            />
          </LabeledList>
        );
      case 'appearance':
        return (
          <LabeledList>
            <LabeledList.Item label={'Gender'}>
              <Dropdown
                options={genders.map((thisgender) => genderToName[thisgender])}
                selected={genderToName[gender]}
                displayText={genderToName[gender]}
                onSelected={(selected) =>
                  act('toggle_gender', { newgender: nameToGender[selected] })
                }
              />
            </LabeledList.Item>
            <LabeledList.Item label={'Physique'}>
              <Dropdown
                options={physiques.map(
                  (thisphysique) => genderToName[thisphysique],
                )}
                selected={genderToName[physique]}
                displayText={genderToName[physique]}
                onSelected={(selected) =>
                  act('toggle_physique', {
                    newphysique: nameToGender[selected],
                  })
                }
              />
            </LabeledList.Item>
            <SelectFieldPreference
              label={'Hair style'}
              value={'h_style'}
              action={'hairstyle'}
              extra={
                <Box as="span">
                  {colorSwatchButton(
                    rgbToHex(r_hair, g_hair, b_hair),
                    'haircolor',
                    'Hair color',
                  )}
                  {emissiveButton(
                    data.hair_emissive,
                    'toggle_hair_emissive',
                    'Hair emissive',
                  )}
                </Box>
              }
            />
            <SelectFieldPreference
              label={'Hair gradient style'}
              value={'grad_style'}
              action={'grad_style'}
              extra={colorSwatchButton(
                rgbToHex(r_grad, g_grad, b_grad),
                'grad_color',
                'Gradient color',
              )}
            />
            {colorField(
              'Eye Color',
              rgbToHex(r_eyes, g_eyes, b_eyes),
              'eyecolor',
              emissiveButton(
                data.eye_emissive,
                'toggle_eye_emissive',
                'Eye emissive',
              ),
            )}
            <ToggleFieldPreference
              label={'Eye sight'}
              value={'good_eyesight'}
              leftLabel={'Good'}
              rightLabel={'Bad'}
              action={'toggle_eyesight'}
            />
            <SelectFieldPreference
              label={'Facial hair'}
              value={'f_style'}
              action={'facial_style'}
              extra={colorSwatchButton(
                rgbToHex(r_facial, g_facial, b_facial),
                'facialcolor',
                'Facial hair color',
              )}
            />
          </LabeledList>
        );
      case 'species':
        return (
          <LabeledList>
            <Button.Checkbox
              checked={showCombatRobotParts}
              onClick={toggleCombatRobotParts}
              tooltip="Shows separate body and head controls for custom robot appearances."
            >
              Custom robot parts
            </Button.Checkbox>
            {isPrototypeSupersoldier ? (
              <Button.Checkbox
                checked={showSupersoldierParts}
                onClick={toggleSupersoldierParts}
                tooltip="Shows separate body and head controls for prototype supersoldier appearance."
              >
                Custom supersoldier parts
              </Button.Checkbox>
            ) : null}
            <SelectFieldPreference
              label={'Species'}
              value={'species'}
              action={'species'}
              extra={
                !usesClassicHumanBody
                  ? colorSwatchButton(data.body_color, 'bodycolor', 'Body color')
                  : null
              }
            />
            {data.species_brief ? (
              <LabeledList.Item label="About">
                <Box
                  color="label"
                  style={{ whiteSpace: 'normal', lineHeight: 1.35 }}
                >
                  {data.species_brief}
                </Box>
              </LabeledList.Item>
            ) : null}
            {canUseHumanBodyStyle ? (
              <Button.Checkbox
                checked={usesClassicHumanBody}
                onClick={() => act('toggle_human_body_style')}
                tooltip="Uses the classic TGMC human body sprites for this character."
              >
                Classic TGMC body
              </Button.Checkbox>
            ) : null}
            {canUseHumanBodyStyle && usesClassicHumanBody ? (
              <LabeledList.Item label="Ethnicity">
                {compactDropdown(
                  data.ethnicity || 'Western',
                  ethnicityOptions,
                  'ethnicity',
                  undefined,
                  '160px',
                )}
              </LabeledList.Item>
            ) : null}
            {canUseHumanBodyStyle && !usesClassicHumanBody ? (
              <LabeledList.Item label="Skin tone">
                {skinToneEntries.map(([tone, color]) => (
                  <Button
                    key={tone}
                    compact
                    selected={
                      data.body_color?.toLowerCase() ===
                      String(color).toLowerCase()
                    }
                    tooltip={String(color)}
                    onClick={() => act('bodycolor_preset', { newValue: tone })}
                  >
                    <ColorBox color={String(color)} /> {tone}
                  </Button>
                ))}
              </LabeledList.Item>
            ) : null}
            {speciesSkinToneEntries.length > 0 ? (
              <LabeledList.Item label="Skin tone">
                {speciesSkinToneEntries.map(([tone, color]) => (
                  <Button
                    key={tone}
                    compact
                    selected={
                      data.body_color?.toLowerCase() ===
                      String(color).toLowerCase()
                    }
                    tooltip={String(color)}
                    onClick={() => act('bodycolor_preset', { newValue: tone })}
                  >
                    <ColorBox color={String(color)} /> {tone}
                  </Button>
                ))}
              </LabeledList.Item>
            ) : null}
            {showSyntheticJobBody ? (
              <SelectFieldPreference
                label={'Synthetic job body'}
                value={'synthetic_body_base'}
                action={'synthetic_body_base'}
                fallback={'Human'}
                tooltip={'Body base used by the Synthetic and Early Synthetic appearance paths.'}
              />
            ) : null}
            {showSyntheticJobBody ? (
              <SelectFieldPreference
                label={'Synth type'}
                value={'synthetic_type'}
                action={'synthetic_type'}
              />
            ) : null}
            {showCombatRobotParts ? (
              <>
                <SelectFieldPreference
                  label={'Combat robot body'}
                  value={'robot_body_base'}
                  action={'robot_body_base'}
                  fallback={'Combat Robot'}
                  tooltip={'Body sprite base used by custom robot appearances.'}
                />
                <SelectFieldPreference
                  label={'Combat robot head'}
                  value={'robot_head_base'}
                  action={'robot_head_base'}
                  fallback={'Combat Robot'}
                  tooltip={'Head sprite base used by custom robot appearances.'}
                />
              </>
            ) : null}
            {isPrototypeSupersoldier && showSupersoldierParts ? (
              <>
                <SelectFieldPreference
                  label={'Supersoldier body'}
                  value={'supersoldier_body_base'}
                  action={'supersoldier_body_base'}
                  fallback={'Human'}
                  tooltip={'Body sprite base used by custom prototype supersoldier appearances.'}
                />
                <SelectFieldPreference
                  label={'Supersoldier head'}
                  value={'supersoldier_head_base'}
                  action={'supersoldier_head_base'}
                  fallback={'Human'}
                  tooltip={'Head sprite base used by custom prototype supersoldier appearances.'}
                />
              </>
            ) : null}
            {colorField('Blood Color', blood_color, 'bloodcolor')}
          </LabeledList>
        );
      case 'features':
        return (
          <Box>
            <Button.Checkbox
              checked={data.allow_emissives}
              onClick={() => act('toggle_emissives')}
            >
              Allow emissives
            </Button.Checkbox>
            <Box mt={1}>{groupedFeatureSections()}</Box>
          </Box>
        );
      case 'markings':
        return (
          <LabeledList>
            {markingZoneIds.length ? (
              markingZoneIds.map(markingZone)
            ) : (
              <LabeledList.Item label={'Markings'}>
                No options available
              </LabeledList.Item>
            )}
          </LabeledList>
        );
      case 'voice':
        return (
          <LabeledList>
            <SelectFieldPreference
              label={'TTS voice'}
              value={'tts_voice'}
              action={'tts_voice'}
            />
            <TextFieldPreference label={'TTS pitch'} value={'tts_pitch'} />
          </LabeledList>
        );
      default:
        return null;
    }
  };
  return (
    <Flex align="stretch">
      <Flex.Item
        basis="245px"
        shrink={0}
        style={{ position: 'relative', zIndex: 0 }}
      >
        <Section title="Character">
          <Box textAlign="center" mb={1}>
            <Button
              icon="undo"
              fontSize="22px"
              tooltip="Rotate left"
              onClick={() => rotatePreview('preview_rotate_left')}
            />
            <Button
              icon="sync"
              fontSize="22px"
              tooltip="Face front"
              onClick={() => act('preview_face_front')}
            />
            <Button
              icon="redo"
              fontSize="22px"
              tooltip="Rotate right"
              onClick={() => rotatePreview('preview_rotate_right')}
            />
          </Box>
          <Box
            mb={1}
            textAlign="center"
            style={{
              backgroundColor: '#050505',
              border: '1px solid #2b4052',
              height: '260px',
              width: '225px',
              overflow: 'hidden',
            }}
          >
            <ProfilePicture width="225px" height="260px" />
          </Box>
          <Dropdown
            options={previewModeLabels}
            selected={data.preference_preview_mode || 'Job'}
            displayText={data.preference_preview_mode || 'Job'}
            onSelected={(choice) =>
              act('preference_preview_mode', {
                newValue: previewModes?.[choice] ?? choice,
              })
            }
          />
        </Section>
      </Flex.Item>
      <Flex.Item
        grow={1}
        basis={0}
        ml={1}
        style={{ position: 'relative', zIndex: 2 }}
      >
        <Section title={creatorPanels[activeCreatorPanel]}>
          <Tabs>
            {Object.entries(creatorPanels).map(([id, label]) => (
              <Tabs.Tab
                key={id}
                selected={activeCreatorPanel === id}
                onClick={() => setActiveCreatorPanel(id)}
              >
                {label}
              </Tabs.Tab>
            ))}
          </Tabs>
          <Box mt={1}>{renderCreatorPanel()}</Box>
        </Section>
      </Flex.Item>
    </Flex>
  );
};
