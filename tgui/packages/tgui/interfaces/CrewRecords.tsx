import { type ReactNode, useRef, useState } from 'react';
import {
  Box,
  Button,
  Dropdown,
  Icon,
  Image,
  Input,
  LabeledList,
  NoticeBox,
  NumberInput,
  Section,
  Stack,
  Tabs,
  TextArea,
} from 'tgui-core/components';
import type { BooleanLike } from 'tgui-core/react';
import { capitalizeFirst } from 'tgui-core/string';

import { useBackend } from '../backend';
import { Window } from '../layouts';

type RecordRow = {
  ref: string;
  name: string;
  id: string;
  rank: string;
  fingerprint: string;
  dna: string;
  status: string | null;
  // Whether they have the kind of record this window is for.
  on_file: BooleanLike;
  // Only sent for wanted people.
  photo?: string | null;
  reason?: string | null;
  crimes?: string;
  minor_crimes?: string;
};

type Comment = {
  index: number;
  author: string;
  text: string;
};

type SecurityRecord = {
  criminal: string;
  wanted_reason: string | null;
  mi_crim: string;
  mi_crim_d: string;
  ma_crim: string;
  ma_crim_d: string;
  notes: string;
  comments: Comment[];
};

type SelectedRecord = {
  [field: string]: unknown;
  ref: string;
  name: string;
  id: string;
  rank: string;
  photo_front: string | null;
  photo_side: string | null;
  security?: SecurityRecord;
  medical?: Record<string, string>;
};

type Data = {
  authorized: BooleanLike;
  printing: BooleanLike;
  mode: 'security' | 'employment';
  portable: BooleanLike;
  statuses: string[];
  wanted_status: string;
  max_fine: number;
  choices: Record<string, string[]>;
  ranks: string[];
  records?: RecordRow[];
  selected?: SelectedRecord | null;
};

const STATUS_COLORS: Record<string, string> = {
  '*Arrest*': 'bad',
  Incarcerated: 'average',
  Released: 'blue',
};

type ListTab = 'everyone' | 'wanted' | 'unfiled';

const statusName = (status: string, wanted_status: string) =>
  status === wanted_status ? 'Wanted' : status;

export const CrewRecords = () => {
  const { act, data } = useBackend<Data>();
  const { authorized, mode, portable, selected } = data;
  const [tab, setTab] = useState<ListTab>(portable ? 'wanted' : 'everyone');

  return (
    <Window
      width={portable ? 840 : 900}
      height={portable ? 600 : 680}
      theme="ntos"
    >
      <Window.Content>
        {!authorized ? (
          <NoticeBox danger>
            Access denied. Your ID isn&apos;t cleared to view these records.
          </NoticeBox>
        ) : (
          <Stack fill>
            <Stack.Item basis="250px">
              <RecordList
                tab={tab}
                setTab={(value) => {
                  setTab(value);
                  if (value === 'wanted') {
                    act('deselect');
                  }
                }}
              />
            </Stack.Item>
            <Stack.Item grow basis={0}>
              {selected ? (
                <RecordView key={selected.ref} record={selected} />
              ) : tab === 'wanted' && mode === 'security' ? (
                <WantedBoard />
              ) : (
                <Section fill title="Records">
                  <Box color="label">Pick someone from the list.</Box>
                </Section>
              )}
            </Stack.Item>
          </Stack>
        )}
      </Window.Content>
    </Window>
  );
};

type RecordListProps = {
  tab: ListTab;
  setTab: (value: ListTab) => void;
};

const RecordList = (props: RecordListProps) => {
  const { act, data } = useBackend<Data>();
  const { mode, portable, records = [], selected, wanted_status } = data;
  const { tab, setTab } = props;
  const [search, setSearch] = useState('');

  const lists: Record<ListTab, RecordRow[]> = {
    everyone: records.filter((row) => row.on_file),
    wanted: records.filter((row) => row.status === wanted_status),
    unfiled: records.filter((row) => !row.on_file),
  };
  const query = search.trim().toLowerCase();
  const shown = lists[tab]
    .filter((row) =>
      [row.name, row.id, row.rank, row.fingerprint, row.dna].some((value) =>
        `${value ?? ''}`.toLowerCase().includes(query),
      ),
    )
    .sort((a, b) => a.name.localeCompare(b.name));

  return (
    <Stack fill vertical>
      {mode === 'security' && (
        <Stack.Item>
          <Tabs fluid mb={0}>
            <Tabs.Tab
              selected={tab === 'everyone'}
              onClick={() => setTab('everyone')}
            >
              Everyone
            </Tabs.Tab>
            <Tabs.Tab
              color="bad"
              selected={tab === 'wanted'}
              onClick={() => setTab('wanted')}
            >
              Wanted ({lists.wanted.length})
            </Tabs.Tab>
            {(lists.unfiled.length > 0 || tab === 'unfiled') && (
              <Tabs.Tab
                selected={tab === 'unfiled'}
                onClick={() => setTab('unfiled')}
              >
                No record ({lists.unfiled.length})
              </Tabs.Tab>
            )}
          </Tabs>
        </Stack.Item>
      )}
      <Stack.Item>
        <Input
          fluid
          placeholder="Name, ID, job, fingerprint or DNA"
          value={search}
          onChange={setSearch}
        />
      </Stack.Item>
      <Stack.Item grow basis={0}>
        <Section fill scrollable>
          {shown.length === 0 && (
            <Box color="label">
              {query ? 'Nobody matches that.' : 'No records.'}
            </Box>
          )}
          {shown.map((row) => (
            <Button
              key={row.ref}
              fluid
              color="transparent"
              selected={selected?.ref === row.ref}
              onClick={() => act('select', { ref: row.ref })}
            >
              <Stack align="center">
                <Stack.Item grow basis={0} style={{ overflow: 'hidden' }}>
                  <Box
                    bold
                    style={{ overflow: 'hidden', textOverflow: 'ellipsis' }}
                  >
                    {row.name}
                  </Box>
                  <Box fontSize={0.9} opacity={0.7}>
                    {row.rank}
                  </Box>
                </Stack.Item>
                {mode === 'security' && !!row.status && (
                  <Stack.Item>
                    <StatusBadge status={row.status} />
                  </Stack.Item>
                )}
              </Stack>
            </Button>
          ))}
        </Section>
      </Stack.Item>
      <Stack.Item>
        <Button fluid icon="plus" onClick={() => act('new_record')}>
          New record
        </Button>
        {mode === 'security' && !portable && (
          <Button.Confirm
            fluid
            color="bad"
            icon="trash"
            confirmContent="Really delete all of them?"
            onClick={() => act('purge_security')}
          >
            Delete all security records
          </Button.Confirm>
        )}
      </Stack.Item>
    </Stack>
  );
};

const StatusBadge = (props: { status: string }) => {
  const { data } = useBackend<Data>();
  const { status } = props;
  if (status === 'None' || !status) {
    return null;
  }
  return (
    <Box
      inline
      bold
      px={0.75}
      fontSize={0.9}
      backgroundColor={STATUS_COLORS[status] ?? 'label'}
      textColor="white"
      style={{ borderRadius: '3px' }}
    >
      {statusName(status, data.wanted_status)}
    </Box>
  );
};

type PhotoProps = {
  photo: string | null | undefined;
  size: number;
};

const Photo = (props: PhotoProps) => {
  const { photo, size } = props;
  if (!photo) {
    return (
      <Stack
        align="center"
        justify="center"
        width={`${size}px`}
        height={`${size}px`}
        backgroundColor="rgba(0, 0, 0, 0.4)"
      >
        <Stack.Item>
          <Icon name="user" size={size / 28} color="label" />
        </Stack.Item>
      </Stack>
    );
  }
  return (
    <Image
      src={`data:image/png;base64,${photo}`}
      width={`${size}px`}
      height={`${size}px`}
      backgroundColor="rgba(0, 0, 0, 0.4)"
      objectFit="contain"
    />
  );
};

const WantedBoard = () => {
  const { act, data } = useBackend<Data>();
  const { records = [], wanted_status } = data;
  const wanted = records.filter((row) => row.status === wanted_status);

  return (
    <Section fill scrollable title="Wanted">
      {wanted.length === 0 && (
        <Box color="label">Nobody is wanted right now.</Box>
      )}
      <Stack wrap>
        {wanted.map((row) => (
          <Stack.Item key={row.ref} m={0.5} width="240px">
            <Button
              fluid
              p={0.75}
              color="transparent"
              textColor="white"
              backgroundColor="rgba(160, 30, 30, 0.35)"
              onClick={() => act('select', { ref: row.ref })}
            >
              <Stack>
                <Stack.Item>
                  <Photo photo={row.photo} size={80} />
                </Stack.Item>
                <Stack.Item
                  grow
                  basis={0}
                  style={{ whiteSpace: 'normal', overflowWrap: 'anywhere' }}
                >
                  <Box bold lineHeight={1.2}>
                    {row.name}
                  </Box>
                  <Box lineHeight={1.2} opacity={0.7}>
                    {row.rank}
                  </Box>
                  <Box mt={0.5} lineHeight={1.2}>
                    {row.reason ||
                      [row.crimes, row.minor_crimes]
                        .filter((crime) => crime && crime !== 'None')
                        .join(', ') ||
                      'No reason given'}
                  </Box>
                </Stack.Item>
              </Stack>
            </Button>
          </Stack.Item>
        ))}
      </Stack>
    </Section>
  );
};

type EditableTextProps = {
  value: string;
  onCommit: (value: string) => void;
};

/** Text that turns into an input when clicked. Enter or clicking away saves, and Esc cancels. */
const EditableText = (props: EditableTextProps) => {
  const { value, onCommit } = props;
  const [editing, setEditing] = useState(false);
  const cancelled = useRef(false);

  if (!editing) {
    return (
      <Button
        fluid
        icon="pen"
        iconPosition="right"
        color="transparent"
        tooltip="Click to edit"
        style={{ whiteSpace: 'normal', overflowWrap: 'anywhere' }}
        onClick={() => {
          cancelled.current = false;
          setEditing(true);
        }}
      >
        {value || 'None'}
      </Button>
    );
  }
  return (
    <Input
      autoFocus
      autoSelect
      fluid
      value={value}
      onEscape={() => {
        cancelled.current = true;
      }}
      onBlur={(newValue) => {
        if (!cancelled.current && newValue !== value) {
          onCommit(newValue);
        }
        setEditing(false);
      }}
    />
  );
};

type NotesProps = {
  value: string;
  rows?: number;
  onCommit: (value: string) => void;
};

/** A box of longer text. The save button shows up once it has changed. */
const Notes = (props: NotesProps) => {
  const { value, rows = 3, onCommit } = props;
  // Null while it's unchanged, so edits by other people still show up.
  const [draft, setDraft] = useState<string | null>(null);

  return (
    <>
      <TextArea
        fluid
        height={`${rows * 1.5 + 0.5}em`}
        maxLength={2000}
        value={draft ?? value}
        onChange={setDraft}
      />
      {draft !== null && draft !== value && (
        <Box mt={0.5}>
          <Button
            icon="save"
            color="good"
            onClick={() => {
              onCommit(draft);
              setDraft(null);
            }}
          >
            Save
          </Button>
          <Button icon="undo" onClick={() => setDraft(null)}>
            Undo
          </Button>
        </Box>
      )}
    </>
  );
};

type RecordViewProps = {
  record: SelectedRecord;
};

const RecordView = (props: RecordViewProps) => {
  const { act, data } = useBackend<Data>();
  const { choices, mode, portable, printing, ranks } = data;
  const { record } = props;

  const edit = (section: string, field: string, value: string) =>
    act('edit', { ref: record.ref, section, field, value });

  const text = (field: string) => (
    <EditableText
      value={`${record[field] ?? ''}`}
      onCommit={(value) => edit('general', field, value)}
    />
  );
  const choice = (field: string, options: string[]) => (
    <Dropdown
      fluid
      options={options}
      selected={capitalizeFirst(`${record[field] ?? ''}`)}
      onSelected={(value) => edit('general', field, value)}
    />
  );

  return (
    <Section
      fill
      scrollable
      title={
        <Box
          inline
          maxWidth="360px"
          style={{
            overflow: 'hidden',
            textOverflow: 'ellipsis',
            whiteSpace: 'nowrap',
            verticalAlign: 'bottom',
          }}
        >
          {record.name}
        </Box>
      }
      buttons={
        <>
          <Button
            icon="print"
            disabled={printing}
            onClick={() => act('print', { ref: record.ref })}
          >
            {printing ? 'Printing...' : 'Print'}
          </Button>
          {!portable && (
            <Button.Confirm
              icon="trash"
              color="bad"
              confirmContent="Delete for good?"
              tooltip="Their security, employment and medical records"
              onClick={() => act('delete_all', { ref: record.ref })}
            >
              Delete all records
            </Button.Confirm>
          )}
          <Button icon="times" onClick={() => act('deselect')}>
            Close
          </Button>
        </>
      }
    >
      <Stack>
        <Stack.Item>
          <PhotoSlot record={record} side="front" />
          <PhotoSlot record={record} side="side" />
        </Stack.Item>
        <Stack.Item grow basis={0}>
          <LabeledList>
            <LabeledList.Item label="Name">{text('name')}</LabeledList.Item>
            <LabeledList.Item label="ID">{text('id')}</LabeledList.Item>
            <LabeledList.Item label="Job">
              {ranks.length ? (
                choice('rank', ranks)
              ) : (
                <Box px={0.75}>{record.rank}</Box>
              )}
            </LabeledList.Item>
            <LabeledList.Item label="Sex">
              {choice('sex', choices.sex)}
            </LabeledList.Item>
            <LabeledList.Item label="Age">{text('age')}</LabeledList.Item>
            <LabeledList.Item label="Species">
              {text('species')}
            </LabeledList.Item>
            <LabeledList.Item label="Fingerprint">
              {text('fingerprint')}
            </LabeledList.Item>
            <LabeledList.Item label="DNA">{text('dna')}</LabeledList.Item>
            <LabeledList.Item label="Physical status">
              <Box px={0.75}>{`${record.p_stat ?? 'Unknown'}`}</Box>
            </LabeledList.Item>
            <LabeledList.Item label="Mental status">
              {choice('m_stat', choices.m_stat)}
            </LabeledList.Item>
          </LabeledList>
        </Stack.Item>
      </Stack>
      {mode === 'security' ? (
        <SecurityView record={record} edit={edit} />
      ) : (
        <EmploymentView record={record} edit={edit} />
      )}
    </Section>
  );
};

type PhotoSlotProps = {
  record: SelectedRecord;
  side: 'front' | 'side';
};

const PhotoSlot = (props: PhotoSlotProps) => {
  const { act } = useBackend<Data>();
  const { record, side } = props;
  return (
    <Box mb={0.5}>
      <Photo
        photo={side === 'front' ? record.photo_front : record.photo_side}
        size={128}
      />
      <Button
        fluid
        width="128px"
        icon="camera"
        tooltip="Uses the photo you're holding"
        onClick={() => act('photo', { ref: record.ref, side })}
      >
        {side === 'front' ? 'Front' : 'Side'}
      </Button>
    </Box>
  );
};

type SubViewProps = {
  record: SelectedRecord;
  edit: (section: string, field: string, value: string) => void;
};

const Labeled = (props: { label: string; children: ReactNode }) => (
  <Box mt={1}>
    <Box color="label" mb={0.25}>
      {props.label}
    </Box>
    {props.children}
  </Box>
);

const EmploymentView = (props: SubViewProps) => {
  const { record, edit } = props;
  const { medical } = record;
  return (
    <>
      <Labeled label="Employment and skills summary">
        <Notes
          rows={8}
          value={`${record.notes ?? ''}`}
          onCommit={(value) => edit('general', 'notes', value)}
        />
      </Labeled>
      {!!medical && (
        <Section title="Medical" mt={1}>
          <LabeledList>
            <LabeledList.Item label="Blood type">
              {medical.b_type}
            </LabeledList.Item>
            <LabeledList.Item label="Minor disabilities">
              {medical.mi_dis} ({medical.mi_dis_d})
            </LabeledList.Item>
            <LabeledList.Item label="Major disabilities">
              {medical.ma_dis} ({medical.ma_dis_d})
            </LabeledList.Item>
            <LabeledList.Item label="Allergies">
              {medical.alg} ({medical.alg_d})
            </LabeledList.Item>
            <LabeledList.Item label="Diseases">
              {medical.cdi} ({medical.cdi_d})
            </LabeledList.Item>
            <LabeledList.Item label="Notes">{medical.notes}</LabeledList.Item>
          </LabeledList>
        </Section>
      )}
    </>
  );
};

const SecurityView = (props: SubViewProps) => {
  const { act, data } = useBackend<Data>();
  const { printing, statuses, wanted_status, max_fine } = data;
  const { record, edit } = props;
  const { security } = record;
  const [reason, setReason] = useState('');
  const [comment, setComment] = useState('');
  const [fine, setFine] = useState(25);

  if (!security) {
    return (
      <Section title="Security record" mt={1}>
        <Box color="label" mb={1}>
          This person has no security record.
        </Box>
        <Button
          icon="plus"
          onClick={() => act('new_security', { ref: record.ref })}
        >
          Create one
        </Button>
      </Section>
    );
  }

  const addComment = () => {
    if (comment.trim()) {
      act('add_comment', { ref: record.ref, text: comment });
      setComment('');
    }
  };

  return (
    <>
      <Section
        title="Security record"
        mt={1}
        buttons={
          <Button.Confirm
            icon="trash"
            color="bad"
            onClick={() => act('delete_security', { ref: record.ref })}
          >
            Delete security record
          </Button.Confirm>
        }
      >
        <Stack align="center">
          <Stack.Item color="label">Status</Stack.Item>
          {statuses.map((status) => (
            <Stack.Item key={status}>
              <Button
                bold={security.criminal === status}
                color={
                  security.criminal === status
                    ? (STATUS_COLORS[status] ?? 'good')
                    : 'default'
                }
                onClick={() => {
                  act('status', { ref: record.ref, status, reason });
                  setReason('');
                }}
              >
                {statusName(status, wanted_status)}
              </Button>
            </Stack.Item>
          ))}
          <Stack.Item grow>
            <Input
              fluid
              placeholder="Reason, then pick a status or fine"
              maxLength={200}
              value={reason}
              onChange={setReason}
            />
          </Stack.Item>
          <Stack.Item>
            <NumberInput
              value={fine}
              unit="c"
              width="4em"
              minValue={1}
              maxValue={max_fine}
              step={5}
              onChange={setFine}
            />
          </Stack.Item>
          <Stack.Item>
            <Button.Confirm
              icon="coins"
              tooltip="Takes it from their bank account. They have to be nearby."
              onClick={() => {
                act('fine', { ref: record.ref, amount: fine, reason });
                setReason('');
              }}
            >
              Fine
            </Button.Confirm>
          </Stack.Item>
        </Stack>
        {security.criminal === wanted_status && (
          <Stack mt={1} align="center">
            <Stack.Item grow>
              <NoticeBox danger m={0}>
                Wanted: {security.wanted_reason || 'no reason given'}
              </NoticeBox>
            </Stack.Item>
            <Stack.Item>
              <Button
                icon="print"
                disabled={printing}
                onClick={() => act('print_poster', { ref: record.ref })}
              >
                Wanted poster
              </Button>
            </Stack.Item>
          </Stack>
        )}
        <Stack mt={1}>
          <Stack.Item grow basis={0}>
            <Labeled label="Minor crimes">
              <EditableText
                value={security.mi_crim}
                onCommit={(value) => edit('security', 'mi_crim', value)}
              />
              <Notes
                value={security.mi_crim_d}
                onCommit={(value) => edit('security', 'mi_crim_d', value)}
              />
            </Labeled>
          </Stack.Item>
          <Stack.Item grow basis={0}>
            <Labeled label="Major crimes">
              <EditableText
                value={security.ma_crim}
                onCommit={(value) => edit('security', 'ma_crim', value)}
              />
              <Notes
                value={security.ma_crim_d}
                onCommit={(value) => edit('security', 'ma_crim_d', value)}
              />
            </Labeled>
          </Stack.Item>
        </Stack>
        <Labeled label="Important notes">
          <Notes
            value={security.notes}
            onCommit={(value) => edit('security', 'notes', value)}
          />
        </Labeled>
      </Section>
      <Section title="Log">
        {security.comments.length === 0 && <Box color="label">Empty.</Box>}
        {security.comments.map((entry) => (
          <Stack key={entry.index} mb={1}>
            <Stack.Item
              grow
              basis={0}
              style={{ whiteSpace: 'pre-wrap', overflowWrap: 'anywhere' }}
            >
              <Box color="label" fontSize={0.9}>
                {entry.author}
              </Box>
              {entry.text}
            </Stack.Item>
            <Stack.Item>
              <Button.Confirm
                icon="trash"
                confirmIcon="trash"
                confirmContent="Delete?"
                tooltip="Delete this entry"
                onClick={() =>
                  act('delete_comment', {
                    ref: record.ref,
                    index: entry.index,
                  })
                }
              />
            </Stack.Item>
          </Stack>
        ))}
        <Stack mt={1}>
          <Stack.Item grow>
            <TextArea
              fluid
              height="3.5em"
              maxLength={2000}
              placeholder="Add to the log"
              value={comment}
              onChange={setComment}
            />
          </Stack.Item>
          <Stack.Item>
            <Button icon="plus" disabled={!comment.trim()} onClick={addComment}>
              Add
            </Button>
          </Stack.Item>
        </Stack>
      </Section>
    </>
  );
};
