import { useState } from 'react';
import {
  Box,
  Button,
  Flex,
  Input,
  LabeledList,
  NoticeBox,
  Section,
  Stack,
} from 'tgui-core/components';

import { useBackend } from '../backend';
import { Window } from '../layouts';

const SCREEN = {
  DEFAULT: 1,
  EVACUATION: 2,
  EVACUATION_CANCEL: 3,
  DISTRESS: 4,
  MESSAGELIST: 5,
  VIEWMESSAGE: 6,
  DELMESSAGE: 7,
  STATUSDISPLAY: 8,
  ALERT_LEVEL: 9,
  CONFIRM_LEVEL: 10,
  RELATIONS: 11,
  LOANS: 12,
  ERT: 13,
  DISTRESS_CONFIRM: 14,
};

type RelationEntry = {
  faction: string;
  name: string;
  relation: string;
};

type MessageEntry = {
  id: number;
  title: string;
  body: string;
};

type AlertLevelEntry = {
  name: string;
};

type LoanEntry = {
  id: string;
  role: string;
  other: string;
  principal: number;
  balance: number;
  status: string;
  requester: string;
  decided_by: string;
  days_elapsed: number;
  daily_principal: number;
  interest_rate: number;
  can_accept: boolean;
};

type LoanTarget = {
  faction: string;
  name: string;
};

type ErtEntry = {
  id: string;
  name: string;
  desc: string;
  cost: number;
  teamSize: string;
  factionLocked: boolean;
};

type ErtData = {
  entries: ErtEntry[];
  commandBalance: number;
  securityBalance: number;
  beaconBusy: boolean;
  waiting: { name: string; interested: number; needed: number } | null;
};

type CommData = {
  authenticated: number;
  fullyAuthenticated: boolean;
  screen: number;
  faction: string;
  factionName: string;
  basicComms: boolean;
  alertLevel: string;
  shipName: string;
  evacStatus: number;
  evacuationInProgress: boolean;
  evacuationStandingBy: boolean;
  evacEta: string;
  selfDestructActive: boolean;
  stateOfEmergency: boolean;
  canChangeAlert: boolean;
  tmpAlertLevel: string;
  distressAllowed: boolean;
  highCommandOnline: boolean;
  canAward: boolean;
  onCooldown: boolean;
  centralCooldown: boolean;
  messages: MessageEntry[];
  currentMessage: number;
  messageTitle: string;
  messageBody: string;
  alertLevels: AlertLevelEntry[];
  statusMsg1: string;
  statusMsg2: string;
  relations: RelationEntry[];
  loanTargets: LoanTarget[];
  loans: LoanEntry[];
  commandBalance: number;
  withdrawal?: {
    allowed: boolean;
    active: boolean;
    finished: boolean;
    minutes_left: number;
  };
  loanTerms: {
    principal_percent: number;
    interest_percent: number;
  };
  erts?: ErtData;
};

type ActionFn = (action: string, params?: Record<string, unknown>) => void;

const MenuButton = (props: {
  action: string;
  children: React.ReactNode;
  act: ActionFn;
  color?: 'good' | 'bad' | 'average' | 'primary';
  disabled?: boolean;
  icon?: string;
}) => (
  <Box mb={0.5}>
    <Button
      fluid
      align="left"
      color={props.color}
      disabled={props.disabled}
      icon={props.icon}
      onClick={() => props.act(props.action)}
    >
      {props.children}
    </Button>
  </Box>
);

const MainMenu = ({ act, data }: { act: ActionFn; data: CommData }) => {
  if (!data.authenticated) {
    return (
      <Section title="Access">
        <NoticeBox info>Log in with your ID to access the console.</NoticeBox>
        <Button icon="sign-in" onClick={() => act('login')}>
          Log in
        </Button>
      </Section>
    );
  }

  return (
    <Section title="Communications">
      <Stack vertical>
        <Stack.Item>
          <MenuButton
            act={act}
            action="announce"
            icon="bullhorn"
            disabled={!data.fullyAuthenticated || data.onCooldown}
          >
            Make a public announcement
          </MenuButton>
          <MenuButton
            act={act}
            action="factionannounce"
            icon="bullhorn"
            disabled={!data.fullyAuthenticated || data.onCooldown}
          >
            Make a {data.factionName} announcement
          </MenuButton>
          <MenuButton
            act={act}
            action="relations"
            icon="shield-alt"
            disabled={!data.fullyAuthenticated}
          >
            Set faction IFF relations
          </MenuButton>
          <MenuButton
            act={act}
            action="loans"
            icon="hand-holding-usd"
            disabled={!data.fullyAuthenticated}
          >
            Inter-faction loans and transfers
          </MenuButton>
          <MenuButton
            act={act}
            action="distressmenu"
            icon="broadcast-tower"
            color="bad"
          >
            Send distress beacon
          </MenuButton>
          {!!data.withdrawal?.allowed && (
            <Box mb={0.5}>
              <Button.Confirm
                fluid
                align="left"
                color={data.withdrawal.active ? 'average' : 'bad'}
                icon={
                  data.withdrawal.active ? 'ban' : 'person-walking-arrow-right'
                }
                disabled={
                  !data.fullyAuthenticated || !!data.withdrawal.finished
                }
                onClick={() => act('withdrawal')}
              >
                {data.withdrawal.finished
                  ? `${data.factionName} has withdrawn`
                  : data.withdrawal.active
                    ? `Cancel withdrawal (${data.withdrawal.minutes_left} min left)`
                    : `Withdraw ${data.factionName} (15 minutes)`}
              </Button.Confirm>
            </Box>
          )}
          <MenuButton
            act={act}
            action="messageNTC"
            icon="envelope"
            disabled={
              !data.fullyAuthenticated ||
              !data.highCommandOnline ||
              data.centralCooldown
            }
          >
            {data.highCommandOnline
              ? `Send a message to ${data.factionName} high command`
              : `${data.factionName} communication offline`}
          </MenuButton>
        </Stack.Item>

        {!data.basicComms && (
          <Stack.Item>
            <Box mt={1} mb={0.5} bold>
              Ship operations
            </Box>
            <MenuButton
              act={act}
              action="changeseclevel"
              icon="exclamation-triangle"
            >
              Change alert level
            </MenuButton>
            <MenuButton act={act} action="status" icon="tv">
              Set status display
            </MenuButton>
            <MenuButton
              act={act}
              action="messagelist"
              icon="envelope-open-text"
            >
              Message list
            </MenuButton>
            {!!data.canAward && (
              <MenuButton act={act} action="award" icon="award">
                Award a medal
              </MenuButton>
            )}
            {!!data.evacuationStandingBy && (
              <MenuButton
                act={act}
                action="evacuation_start"
                icon="shield-alt"
                color="bad"
              >
                Initiate emergency evacuation
              </MenuButton>
            )}
            {!!data.evacuationInProgress && (
              <MenuButton act={act} action="delta_cancel" icon="ban">
                Cancel Delta Alert
              </MenuButton>
            )}
          </Stack.Item>
        )}

        <Stack.Item>
          <Box mt={1}>
            <Button icon="sign-out" onClick={() => act('logout')}>
              Log out
            </Button>
          </Box>
        </Stack.Item>
      </Stack>
    </Section>
  );
};

const Confirmation = (props: {
  title: string;
  text: string;
  action: string;
  act: ActionFn;
  color?: 'good' | 'bad' | 'average' | 'primary';
}) => (
  <Section title={props.title}>
    <Box mb={1}>{props.text}</Box>
    <Button
      color={props.color ?? 'bad'}
      onClick={() => props.act(props.action)}
    >
      Confirm
    </Button>{' '}
    <Button onClick={() => props.act('main')}>Cancel</Button>
  </Section>
);

const MessageList = ({ act, data }: { act: ActionFn; data: CommData }) => (
  <Section title="Messages">
    {(data.messages || []).length === 0 ? (
      <NoticeBox>No messages available.</NoticeBox>
    ) : (
      <Stack vertical>
        {data.messages.map((message) => (
          <Stack.Item key={message.id}>
            <Button
              fluid
              align="left"
              selected={data.currentMessage === message.id}
              onClick={() => act('viewmessage', { 'message-num': message.id })}
            >
              {message.title}
            </Button>
          </Stack.Item>
        ))}
      </Stack>
    )}
  </Section>
);

const ViewMessage = ({ act, data }: { act: ActionFn; data: CommData }) => (
  <Section title={data.messageTitle || 'Message'}>
    <Box mb={2}>{data.messageBody}</Box>
    {!!data.authenticated && (
      <Button color="bad" onClick={() => act('delmessage')}>
        Delete
      </Button>
    )}{' '}
    <Button onClick={() => act('messagelist')}>Back to messages</Button>
  </Section>
);

const StatusDisplay = ({ act, data }: { act: ActionFn; data: CommData }) => (
  <Section title="Status Displays">
    <LabeledList>
      <LabeledList.Item label="Presets">
        <Button onClick={() => act('setstat', { statdisp: 'blank' })}>
          Clear
        </Button>{' '}
        <Button onClick={() => act('setstat', { statdisp: 'time' })}>
          Station time
        </Button>{' '}
        <Button onClick={() => act('setstat', { statdisp: 'shuttle' })}>
          Shuttle ETA
        </Button>{' '}
        <Button onClick={() => act('setstat', { statdisp: 'message' })}>
          Custom message
        </Button>
      </LabeledList.Item>
      <LabeledList.Item label="Line 1">
        <Input
          value={data.statusMsg1 || ''}
          onChange={(value) => act('setmsg1', { value })}
        />
      </LabeledList.Item>
      <LabeledList.Item label="Line 2">
        <Input
          value={data.statusMsg2 || ''}
          onChange={(value) => act('setmsg2', { value })}
        />
      </LabeledList.Item>
      <LabeledList.Item label="Alert picture">
        <Button
          onClick={() =>
            act('setstat', { statdisp: 'alert', alert: 'default' })
          }
        >
          None
        </Button>{' '}
        <Button
          color="bad"
          onClick={() =>
            act('setstat', { statdisp: 'alert', alert: 'redalert' })
          }
        >
          Red alert
        </Button>{' '}
        <Button
          color="bad"
          onClick={() =>
            act('setstat', { statdisp: 'alert', alert: 'lockdown' })
          }
        >
          Lockdown
        </Button>{' '}
        <Button
          color="bad"
          onClick={() =>
            act('setstat', { statdisp: 'alert', alert: 'biohazard' })
          }
        >
          Biohazard
        </Button>
      </LabeledList.Item>
    </LabeledList>
  </Section>
);

const AlertLevels = ({ act, data }: { act: ActionFn; data: CommData }) => (
  <Section title="Alert Level">
    <Box mb={1}>Current alert level: {data.alertLevel}</Box>
    {!!(data.stateOfEmergency || data.evacStatus) && (
      <NoticeBox danger>
        {!!data.selfDestructActive && (
          <>
            The self-destruct mechanism is active.{' '}
            {!data.evacuationInProgress &&
              'You have to manually deactivate it.'}
          </>
        )}
        {!!data.evacuationInProgress &&
          'Evacuation initiated. Evacuate or rescind evacuation orders.'}
      </NoticeBox>
    )}
    {data.canChangeAlert ? (
      <Stack vertical>
        {(data.alertLevels || []).map((level) => (
          <Stack.Item key={level.name}>
            <Button
              fluid
              align="left"
              selected={level.name === data.alertLevel}
              onClick={() =>
                act('securitylevel', { newalertlevel: level.name })
              }
            >
              {level.name}
            </Button>
          </Stack.Item>
        ))}
      </Stack>
    ) : (
      <NoticeBox>Alert level changes are locked.</NoticeBox>
    )}
  </Section>
);

const RelationButton = (props: {
  entry: RelationEntry;
  relation: string;
  label: string;
  color: 'bad' | 'average' | 'good';
  act: ActionFn;
}) => (
  <Button
    selected={props.entry.relation === props.relation}
    color={props.color}
    onClick={() =>
      props.act('setrelation', {
        target: props.entry.faction,
        relation: props.relation,
      })
    }
  >
    {props.label}
  </Button>
);

const Relations = ({ act, data }: { act: ActionFn; data: CommData }) => (
  <Section title="Faction IFF Relations">
    <Box mb={1} italic>
      Neutral is treated as hostile for targeting and IFF.
    </Box>
    <Flex direction="column">
      {(data.relations || []).map((entry) => (
        <Flex key={entry.faction} align="center" mb={1}>
          <Flex.Item grow>{entry.name}</Flex.Item>
          <Flex.Item mr={1}>
            <RelationButton
              act={act}
              entry={entry}
              relation="hostile"
              label="Hostile"
              color="bad"
            />
          </Flex.Item>
          <Flex.Item mr={1}>
            <RelationButton
              act={act}
              entry={entry}
              relation="neutral"
              label="Neutral"
              color="average"
            />
          </Flex.Item>
          <Flex.Item>
            <RelationButton
              act={act}
              entry={entry}
              relation="allied"
              label="Allied"
              color="good"
            />
          </Flex.Item>
        </Flex>
      ))}
    </Flex>
  </Section>
);

const Loans = ({ act, data }: { act: ActionFn; data: CommData }) => (
  <Stack vertical>
    <Section title="Inter-Faction Loans">
      <Box mb={1} italic>
        Repay {data.loanTerms?.principal_percent ?? 5}% of the original
        principal plus {data.loanTerms?.interest_percent ?? 2}% interest on the
        remaining balance every in-game day, from the borrower&apos;s Command
        department fund to the lender&apos;s Command department fund. One active
        loan per faction at a time.
      </Box>
      <LabeledList>
        <LabeledList.Item label="Your Command department fund">
          ${data.commandBalance}
        </LabeledList.Item>
      </LabeledList>
      <Box mt={1} mb={0.5} bold>
        Request a loan
      </Box>
      {(data.loanTargets || []).length ? (
        <LabeledList>
          <LabeledList.Item label="Lender">
            <select
              id="loan-target"
              style={{ backgroundColor: 'white', color: 'black' }}
            >
              {(data.loanTargets || []).map((target) => (
                <option key={target.faction} value={target.faction}>
                  {target.name}
                </option>
              ))}
            </select>
          </LabeledList.Item>
          <LabeledList.Item label="Amount">
            <input
              id="loan-amount"
              type="number"
              min={100}
              max={100000}
              defaultValue={5000}
              style={{ backgroundColor: 'white', color: 'black' }}
            />
          </LabeledList.Item>
        </LabeledList>
      ) : (
        <NoticeBox info>No eligible lender factions available.</NoticeBox>
      )}
      <Box mt={1}>
        <Button
          color="good"
          icon="hand-holding-usd"
          disabled={
            !(data.loanTargets || []).length || !data.fullyAuthenticated
          }
          onClick={() =>
            act('requestloan', {
              target: (
                document.getElementById('loan-target') as HTMLSelectElement
              )?.value,
              amount: (
                document.getElementById('loan-amount') as HTMLInputElement
              )?.value,
            })
          }
        >
          Send loan request
        </Button>
      </Box>
    </Section>

    <Section title="Send Funds">
      <NoticeBox info>
        Sent straight from your Command fund. Nothing is owed back.
      </NoticeBox>
      <LabeledList>
        <LabeledList.Item label="Recipient">
          <select
            id="funds-target"
            style={{ backgroundColor: 'white', color: 'black' }}
          >
            {(data.loanTargets || []).map((target) => (
              <option key={target.faction} value={target.faction}>
                {target.name}
              </option>
            ))}
          </select>
        </LabeledList.Item>
        <LabeledList.Item label="Amount">
          <input
            id="funds-amount"
            type="number"
            min={1}
            defaultValue={1000}
            style={{ backgroundColor: 'white', color: 'black' }}
          />
        </LabeledList.Item>
      </LabeledList>
      <Box mt={1}>
        <Button.Confirm
          color="good"
          icon="paper-plane"
          disabled={
            !(data.loanTargets || []).length || !data.fullyAuthenticated
          }
          onClick={() =>
            act('sendfunds', {
              target: (
                document.getElementById('funds-target') as HTMLSelectElement
              )?.value,
              amount: (
                document.getElementById('funds-amount') as HTMLInputElement
              )?.value,
            })
          }
        >
          Send funds
        </Button.Confirm>
      </Box>
    </Section>

    <Section title="Loan Ledger">
      {(data.loans || []).length ? (
        <Flex direction="column">
          {(data.loans || []).map((loan) => (
            <Box key={loan.id} mb={1} className="section">
              <b>
                #{loan.id}: {loan.role} &rarr; {loan.other}
              </b>
              <Box>
                Status: {loan.status} | Principal: ${loan.principal} | Balance:
                ${loan.balance} | Daily principal: ${loan.daily_principal} |
                Interest: {loan.interest_rate}% per day | Days paid:{' '}
                {loan.days_elapsed}
              </Box>
              <Box italic>
                Requested by {loan.requester}
                {loan.decided_by ? ` | Decided by ${loan.decided_by}` : ''}
              </Box>
              {!!loan.can_accept && data.fullyAuthenticated && (
                <Flex>
                  <Flex.Item mr={1}>
                    <Button
                      color="good"
                      onClick={() => act('acceptloan', { id: loan.id })}
                    >
                      Accept
                    </Button>
                  </Flex.Item>
                  <Flex.Item>
                    <Button
                      color="bad"
                      onClick={() => act('denyloan', { id: loan.id })}
                    >
                      Deny
                    </Button>
                  </Flex.Item>
                </Flex>
              )}
            </Box>
          ))}
        </Flex>
      ) : (
        <NoticeBox info>No loan requests or active loans.</NoticeBox>
      )}
    </Section>
  </Stack>
);

// A distress call that nobody has answered yet, hired or not.
const WaitingTeam = ({ act, data }: { act: ActionFn; data: CommData }) => {
  const waiting = data.erts?.waiting;
  if (!waiting) {
    return null;
  }
  return (
    <Box my={1}>
      <NoticeBox info>
        <Stack align="center">
          <Stack.Item grow>
            {waiting.name}: waiting for an answer ({waiting.interested} of{' '}
            {waiting.needed}).
          </Stack.Item>
          <Stack.Item>
            <Button.Confirm
              color="bad"
              disabled={!data.fullyAuthenticated}
              onClick={() => act('calloffteam')}
            >
              Call off
            </Button.Confirm>
          </Stack.Item>
        </Stack>
      </NoticeBox>
    </Box>
  );
};

const DistressOptions = ({ act, data }: { act: ActionFn; data: CommData }) => (
  <Section title="Distress Beacon">
    <WaitingTeam act={act} data={data} />
    <Stack vertical>
      {!!data.distressAllowed && (
        <Stack.Item>
          <MenuButton
            act={act}
            action="distress"
            icon="broadcast-tower"
            color="bad"
          >
            Send a public distress signal
          </MenuButton>
          <Box mt={0.5} italic>
            Broadcasts an untargeted, free distress call that can be answered by
            anyone listening, friendly or hostile.
          </Box>
        </Stack.Item>
      )}
      <Stack.Item>
        <MenuButton
          act={act}
          action="ert"
          icon="people-arrows"
          color="good"
          disabled={!data.fullyAuthenticated}
        >
          Contract an emergency response team
        </MenuButton>
        <Box mt={0.5} italic>
          Hire a specific response team using your Command or Security
          department fund. Teams are equipped for their role and IFF-affiliated
          with {data.factionName}.
        </Box>
      </Stack.Item>
    </Stack>
  </Section>
);

const ErtPurchases = ({ act, data }: { act: ActionFn; data: CommData }) => {
  const erts = data.erts;
  const entries = erts?.entries ?? [];
  const [selected, setSelected] = useState(entries[0]?.id ?? '');
  const [fund, setFund] = useState('Command');
  const selectedErt =
    entries.find((entry) => entry.id === selected) ?? entries[0];
  const balance =
    fund === 'Security'
      ? (erts?.securityBalance ?? 0)
      : (erts?.commandBalance ?? 0);

  if (!entries.length) {
    return (
      <Section title="Emergency Response Teams">
        <NoticeBox info>
          No response teams can be contracted by {data.factionName}.
        </NoticeBox>
      </Section>
    );
  }

  return (
    <Stack vertical>
      <Section title="Purchase Emergency Response Team">
        <Box mb={1} italic>
          Contract a response team using your Command or Security department
          fund. Teams are equipped for their role and IFF-affiliated with{' '}
          {data.factionName}. The team comes as soon as enough people answer.
          Until then you can call it off for a full refund.
        </Box>
        <LabeledList>
          <LabeledList.Item label="Command fund">
            ${erts?.commandBalance ?? 0}
          </LabeledList.Item>
          <LabeledList.Item label="Security fund">
            ${erts?.securityBalance ?? 0}
          </LabeledList.Item>
        </LabeledList>
        <WaitingTeam act={act} data={data} />
        {!!erts?.beaconBusy && !erts.waiting && (
          <Box mt={1}>
            <NoticeBox>
              The distress beacon is currently active or recalibrating.
            </NoticeBox>
          </Box>
        )}
        <Box mt={1} mb={0.5} bold>
          Available teams
        </Box>
        <Stack vertical>
          {entries.map((entry) => (
            <Stack.Item key={entry.id}>
              <Button
                fluid
                align="left"
                selected={selectedErt?.id === entry.id}
                onClick={() => setSelected(entry.id)}
              >
                {entry.name} — ${entry.cost} ({entry.teamSize})
                {!!entry.factionLocked && ' [Exclusive]'}
              </Button>
            </Stack.Item>
          ))}
        </Stack>
      </Section>
      {!!selectedErt && (
        <Section title={selectedErt.name}>
          <Box mb={1}>{selectedErt.desc}</Box>
          <LabeledList>
            <LabeledList.Item label="Crew">
              {selectedErt.teamSize}
            </LabeledList.Item>
            <LabeledList.Item label="Cost">
              ${selectedErt.cost}
            </LabeledList.Item>
            <LabeledList.Item label="Pay from">
              <select
                id="ert-fund"
                value={fund}
                onChange={(event) => setFund(event.target.value)}
                style={{ backgroundColor: 'white', color: 'black' }}
              >
                <option value="Command">
                  Command (${erts?.commandBalance ?? 0})
                </option>
                <option value="Security">
                  Security (${erts?.securityBalance ?? 0})
                </option>
              </select>
            </LabeledList.Item>
            <LabeledList.Item label="Selected fund balance">
              ${balance}
            </LabeledList.Item>
            <LabeledList.Item label="Custom Message">
              <input
                id="ert-message"
                type="text"
                defaultValue="Stand by for operational orders."
                style={{
                  backgroundColor: 'white',
                  color: 'black',
                  width: '100%',
                }}
              />
            </LabeledList.Item>
          </LabeledList>
          <Box mt={1}>
            <Button.Confirm
              color="good"
              icon="broadcast-tower"
              disabled={
                !data.fullyAuthenticated ||
                !!erts?.beaconBusy ||
                balance < selectedErt.cost
              }
              onClick={() =>
                act('purchaseert', {
                  ert: selectedErt.id,
                  fund,
                  message: (
                    document.getElementById('ert-message') as HTMLInputElement
                  )?.value,
                })
              }
            >
              Purchase for ${selectedErt.cost}
            </Button.Confirm>
          </Box>
        </Section>
      )}
    </Stack>
  );
};

export const Communications = (props) => {
  const { act, data } = useBackend<CommData>();
  const screen = data.screen ?? SCREEN.DEFAULT;

  return (
    <Window title="Communications Console" width={680} height={640}>
      <Window.Content scrollable>
        <Stack vertical>
          <Stack.Item>
            <Section title="Console Status">
              <LabeledList>
                <LabeledList.Item label="Faction">
                  {data.factionName || data.faction}
                </LabeledList.Item>
                <LabeledList.Item label="Clearance">
                  {data.authenticated
                    ? data.fullyAuthenticated
                      ? 'Authorized'
                      : 'Limited'
                    : 'Not logged in'}
                </LabeledList.Item>
                <LabeledList.Item label="Alert level">
                  {data.alertLevel}
                </LabeledList.Item>
                <LabeledList.Item label="Vessel">
                  {data.shipName}
                </LabeledList.Item>
              </LabeledList>
            </Section>
          </Stack.Item>

          {!!data.evacuationInProgress && (
            <Stack.Item>
              <NoticeBox danger>
                Emergency evacuation in progress. ETA:{' '}
                {data.evacEta || 'unknown'}
              </NoticeBox>
            </Stack.Item>
          )}

          {screen !== SCREEN.DEFAULT &&
            screen !== SCREEN.VIEWMESSAGE &&
            screen !== SCREEN.DELMESSAGE && (
              <Stack.Item>
                <Button icon="arrow-left" onClick={() => act('main')}>
                  Main menu
                </Button>
              </Stack.Item>
            )}

          <Stack.Item>
            {screen === SCREEN.DEFAULT && <MainMenu act={act} data={data} />}
            {screen === SCREEN.EVACUATION && (
              <Confirmation
                title="Confirm Evacuation"
                text={`Are you sure you want to evacuate the ${data.shipName}?`}
                action="evacuation_start"
                act={act}
              />
            )}
            {screen === SCREEN.EVACUATION_CANCEL && (
              <Confirmation
                title="Cancel Evacuation"
                text={`Are you sure you want to cancel Delta Alert and prevent the evacuation and/or self destruction of the ${data.shipName}?`}
                action="delta_cancel"
                act={act}
              />
            )}
            {screen === SCREEN.DISTRESS && (
              <DistressOptions act={act} data={data} />
            )}
            {screen === SCREEN.DISTRESS_CONFIRM && !!data.distressAllowed && (
              <Confirmation
                title="Confirm Distress Beacon"
                text="Are you sure you want to trigger a distress signal? The signal can be picked up by anyone listening, friendly or not."
                action="distress"
                act={act}
              />
            )}
            {screen === SCREEN.MESSAGELIST && (
              <MessageList act={act} data={data} />
            )}
            {screen === SCREEN.VIEWMESSAGE && (
              <ViewMessage act={act} data={data} />
            )}
            {screen === SCREEN.DELMESSAGE && (
              <Confirmation
                title="Delete Message"
                text="Are you sure you want to delete this message?"
                action="delmessage2"
                act={act}
              />
            )}
            {screen === SCREEN.STATUSDISPLAY && (
              <StatusDisplay act={act} data={data} />
            )}
            {screen === SCREEN.ALERT_LEVEL && (
              <AlertLevels act={act} data={data} />
            )}
            {screen === SCREEN.CONFIRM_LEVEL && (
              <Confirmation
                title="Confirm Alert Level"
                text={`Confirm the change to: ${data.tmpAlertLevel}. Swipe your ID to confirm.`}
                action="swipeidseclevel"
                act={act}
                color="good"
              />
            )}
            {screen === SCREEN.RELATIONS && <Relations act={act} data={data} />}
            {screen === SCREEN.LOANS && <Loans act={act} data={data} />}
            {screen === SCREEN.ERT && <ErtPurchases act={act} data={data} />}
          </Stack.Item>
        </Stack>
      </Window.Content>
    </Window>
  );
};
