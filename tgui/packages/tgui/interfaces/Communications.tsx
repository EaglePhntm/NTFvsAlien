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
            {!!data.distressAllowed && (
              <MenuButton
                act={act}
                action="distress"
                icon="broadcast-tower"
                color="bad"
              >
                Send distress beacon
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
            {screen === SCREEN.DISTRESS && !!data.distressAllowed && (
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
          </Stack.Item>
        </Stack>
      </Window.Content>
    </Window>
  );
};
