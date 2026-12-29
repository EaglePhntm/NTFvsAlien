import { type ReactNode, useState } from 'react';
import {
  Box,
  Button,
  Icon,
  LabeledList,
  Section,
  Stack,
} from 'tgui-core/components';
import type { BooleanLike } from 'tgui-core/react';

import { useBackend } from '../backend';
import { Window } from '../layouts';

type Print = {
  hash: string;
  match: string | null;
};

type Blood = Print & {
  type: string;
};

type Scan = {
  id: string;
  name: string;
  area: string;
  time: string;
  is_person: BooleanLike;
  own_print: string | null;
  own_print_match: string | null;
  own_dna: string | null;
  own_dna_match: string | null;
  prints: Print[];
  fibers: string[];
  blood: Blood[];
  reagents: Record<string, number>;
  access: string[];
  serial: string | null;
  serial_owner: string | null;
};

type Data = {
  scans: Scan[];
};

export const ForensicScanner = () => {
  const { act, data } = useBackend<Data>();
  const { scans } = data;
  const [selectedId, setSelectedId] = useState<string | null>(null);
  const [newestId, setNewestId] = useState(scans[0]?.id);

  // Jump to a new scan when it comes in.
  if (newestId !== scans[0]?.id) {
    setNewestId(scans[0]?.id);
    setSelectedId(null);
  }
  const selected = scans.find((scan) => scan.id === selectedId) ?? scans[0];

  return (
    <Window width={680} height={480} theme="ntos">
      <Window.Content>
        <Stack fill>
          <Stack.Item basis="210px">
            <Section
              fill
              scrollable
              title="Scans"
              buttons={
                <>
                  <Button
                    icon="print"
                    disabled={!scans.length}
                    tooltip="Print every scan in one report"
                    onClick={() => act('print_all')}
                  >
                    All
                  </Button>
                  <Button.Confirm
                    icon="trash"
                    disabled={!scans.length}
                    onClick={() => act('clear')}
                  >
                    Clear
                  </Button.Confirm>
                </>
              }
            >
              {scans.map((scan) => (
                <Button
                  key={scan.id}
                  fluid
                  color="transparent"
                  selected={scan === selected}
                  onClick={() => setSelectedId(scan.id)}
                >
                  <Box bold style={{ textOverflow: 'ellipsis' }}>
                    {scan.name}
                  </Box>
                  <Box fontSize={0.9} opacity={0.7}>
                    {scan.time}, {scan.area}
                  </Box>
                </Button>
              ))}
            </Section>
          </Stack.Item>
          <Stack.Item grow basis={0}>
            {selected ? (
              <ScanView scan={selected} />
            ) : (
              <Section fill title="Forensic scanner">
                <Box color="label">
                  Use the scanner on something to look for fingerprints, fibers
                  and blood.
                </Box>
              </Section>
            )}
          </Stack.Item>
        </Stack>
      </Window.Content>
    </Window>
  );
};

const ScanView = (props: { scan: Scan }) => {
  const { act } = useBackend<Data>();
  const { scan } = props;
  return (
    <Section
      fill
      scrollable
      title={scan.name}
      buttons={
        <>
          <Button icon="print" onClick={() => act('print', { id: scan.id })}>
            Print report
          </Button>
          <Button.Confirm
            icon="trash"
            onClick={() => act('delete', { id: scan.id })}
          >
            Delete
          </Button.Confirm>
        </>
      }
    >
      <LabeledList>
        <LabeledList.Item label="Location">{scan.area}</LabeledList.Item>
        <LabeledList.Item label="Time">{scan.time}</LabeledList.Item>
        {!!scan.is_person && (
          <LabeledList.Item label="Their fingerprint">
            {scan.own_print ? (
              <Evidence hash={scan.own_print} match={scan.own_print_match} />
            ) : (
              <Box color="average">
                Could not be read. They may wear gloves.
              </Box>
            )}
          </LabeledList.Item>
        )}
        {!!scan.is_person && (
          <LabeledList.Item label="Their DNA">
            {scan.own_dna ? (
              <Evidence hash={scan.own_dna} match={scan.own_dna_match} />
            ) : (
              'None'
            )}
          </LabeledList.Item>
        )}
      </LabeledList>
      <Findings title="Fingerprints" icon="fingerprint" empty="No fingerprints">
        {scan.prints.map((print) => (
          <Evidence key={print.hash} hash={print.hash} match={print.match} />
        ))}
      </Findings>
      <Findings title="Blood" icon="droplet" empty="No blood">
        {scan.blood.map((blood) => (
          <Evidence
            key={blood.hash}
            hash={blood.hash}
            match={blood.match}
            extra={`Type ${blood.type}`}
          />
        ))}
      </Findings>
      <Findings title="Fibers" icon="shirt" empty="No fibers">
        {scan.fibers.map((fiber) => (
          <Box key={fiber}>{fiber}</Box>
        ))}
      </Findings>
      {!!scan.serial && (
        <Findings title="Serial number" icon="barcode" empty="None">
          {[
            <Box key="serial">
              <Box bold>{scan.serial}</Box>
              <Box color={scan.serial_owner ? 'good' : 'average'}>
                {scan.serial_owner
                  ? `Bought by ${scan.serial_owner}`
                  : 'Not on file'}
              </Box>
            </Box>,
          ]}
        </Findings>
      )}
      {Object.keys(scan.reagents).length > 0 && (
        <Findings title="Contents" icon="flask" empty="Nothing">
          {Object.entries(scan.reagents).map(([name, volume]) => (
            <Box key={name}>
              {name}: {volume} units
            </Box>
          ))}
        </Findings>
      )}
      {scan.access.length > 0 && (
        <Findings title="ID access" icon="id-card" empty="None">
          {[<Box key="access">{scan.access.join(', ')}</Box>]}
        </Findings>
      )}
    </Section>
  );
};

type FindingsProps = {
  title: string;
  icon: string;
  empty: string;
  children: ReactNode[];
};

const Findings = (props: FindingsProps) => (
  <Section
    mt={1}
    title={
      <>
        <Icon name={props.icon} mr={1} />
        {props.title}
      </>
    }
  >
    {props.children.length ? (
      props.children
    ) : (
      <Box color="label">{props.empty}</Box>
    )}
  </Section>
);

type EvidenceProps = Print & {
  extra?: string;
};

const Evidence = (props: EvidenceProps) => (
  <Box mb={0.5}>
    <Box style={{ fontFamily: 'monospace', overflowWrap: 'anywhere' }}>
      {props.hash}
    </Box>
    <Box color={props.match ? 'good' : 'label'}>
      {props.match ? `Matches ${props.match}` : 'No match in the records'}
      {!!props.extra && ` - ${props.extra}`}
    </Box>
  </Box>
);
