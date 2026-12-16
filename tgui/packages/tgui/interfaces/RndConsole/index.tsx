import { useEffect, useState } from 'react';

import { useBackend } from '../../backend';
import { AnalyzerBox, AnalyzerData, ExperimentList } from './AnalyzerScreen';
import { LatheData, LatheScreen } from './LatheScreen';
import { BackLink, DisplayBar, NanoLink, NanoWindow } from './nano';
import { tabOf, TechTreeScreen } from './TechTreeScreen';
import {
  LinkedMachine,
  MachineKind,
  mergeNodes,
  RndStaticData,
  RndWebData,
  TechNode,
} from './types';

type Data = RndStaticData & RndWebData;

type Screen = 'main' | 'tech_trees' | 'lathe' | 'experiments' | 'log';

const LATHES: {
  kind: MachineKind;
  title: string;
  menu: string;
  icon: string;
}[] = [
  {
    kind: 'protolathe',
    title: 'Protolathe',
    menu: 'Protolathe Construction Menu',
    icon: 'image',
  },
  {
    kind: 'circuit_imprinter',
    title: 'Circuit Imprinter',
    menu: 'Circuit Construction Menu',
    icon: 'video',
  },
  {
    kind: 'exofab',
    title: 'Exosuit Fabricator',
    menu: 'Exosuit Fabrication Menu',
    icon: 'gear',
  },
];

/** Asks the console for live data of one linked machine (null: none) while a screen shows it. */
const useViewMachine = (ref: string | null) => {
  const { act } = useBackend();
  useEffect(() => {
    act('view_machine', { ref });
    return () => act('view_machine', { ref: null });
  }, [ref]);
};

/**
 * The R&D console, laid out like CEV Eris's: a main menu with the destructive analyzer and the
 * research summary, then the research tree and each lathe on their own screens.
 */
export const RndConsole = () => {
  const { data } = useBackend<Data>();
  const [screen, setScreen] = useState<Screen>('main');
  const [latheRef, setLatheRef] = useState<string | null>(null);
  const back = () => setScreen('main');

  let content;
  if (screen === 'tech_trees') {
    content = <TechTreeScreen onBack={back} />;
  } else if (screen === 'lathe') {
    content = (
      <LatheMenu machineRef={latheRef} onPick={setLatheRef} onBack={back} />
    );
  } else if (screen === 'experiments') {
    content = <ExperimentsMenu onBack={back} />;
  } else if (screen === 'log') {
    content = (
      <>
        <BackLink onClick={back} />
        <h2>Research Log</h2>
        <div className="statusDisplayRecords">
          {(data.log || []).map((entry, index) => (
            <div key={index}>{entry}</div>
          ))}
          {!data.log?.length && 'Nothing yet.'}
        </div>
      </>
    );
  } else {
    content = (
      <MainMenu
        go={(next, ref) => {
          setLatheRef(ref || null);
          setScreen(next);
        }}
      />
    );
  }

  return (
    <NanoWindow title="R&D Console" width={1000} height={700}>
      {!data.online && (
        <div className="notice">
          No research server running: research and printing are paused.
        </div>
      )}
      {!!data.is_rival && (
        <div className="notice">
          Read-only: this is {data.faction}&apos;s network.
        </div>
      )}
      {content}
    </NanoWindow>
  );
};

const MainMenu = (props: { go: (screen: Screen, ref?: string) => void }) => {
  const { act, data } = useBackend<Data>();
  const { go } = props;
  const [showSettings, setShowSettings] = useState(false);
  const [showLinks, setShowLinks] = useState(false);
  const analyzer = data.machines.find((machine) => machine.kind === 'analyzer');
  useViewMachine(analyzer?.ref || null);
  const page = data.page_machine;
  const analyzerData =
    analyzer && page?.ref === analyzer.ref
      ? (page as unknown as AnalyzerData)
      : null;

  return (
    <table style={{ width: '100%' }}>
      <tbody>
        <tr>
          <td>
            <h2>R&amp;D Console Menu</h2>
            <div className="item">
              <NanoLink
                icon="contact"
                className="sciMenuButton"
                onClick={() => go('tech_trees')}
              >
                Research
              </NanoLink>
            </div>
            {LATHES.map((lathe) => {
              const machine = data.machines.find(
                (entry) => entry.kind === lathe.kind,
              );
              return (
                <div className="item" key={lathe.kind}>
                  <NanoLink
                    icon={lathe.icon}
                    status={machine ? null : 'disabled'}
                    className={machine ? 'sciMenuButton' : undefined}
                    onClick={() => go('lathe', machine?.ref)}
                  >
                    {lathe.menu}
                  </NanoLink>
                </div>
              );
            })}
            <AnalyzerBox
              data={analyzer ? analyzerData : null}
              act={(op, params) =>
                analyzer &&
                act('machine_act', { ...params, ref: analyzer.ref, op })
              }
            />
            <div className="item">
              <NanoLink
                icon="wrench"
                className="sciMenuButton"
                onClick={() => setShowSettings(!showSettings)}
              >
                Settings
              </NanoLink>
            </div>
            {showSettings && (
              <>
                <div className="item">
                  <NanoLink icon="script" onClick={() => go('experiments')}>
                    Experiments
                  </NanoLink>
                </div>
                <div className="item">
                  <NanoLink icon="note" onClick={() => go('log')}>
                    Research Log
                  </NanoLink>
                </div>
              </>
            )}
            <div className="item">
              <span className="unimportant">
                Data disks are copied and loaded at the R&amp;D servers.
              </span>
            </div>
            <div className="item">
              <NanoLink
                icon="link"
                className="sciMenuButton"
                onClick={() => setShowLinks(!showLinks)}
              >
                Device Linkage Menu
              </NanoLink>
            </div>
            {showLinks && (
              <>
                <div className="item">
                  <NanoLink icon="link" onClick={() => act('link_nearby')}>
                    Re-sync with Nearby Devices
                  </NanoLink>
                </div>
                {data.machines.map((machine) => (
                  <MachineLinkRow key={machine.ref} machine={machine} />
                ))}
                {!data.machines.length && (
                  <div className="item">No devices linked.</div>
                )}
              </>
            )}
          </td>
          <td style={{ width: '450px' }}>
            <ResearchSummary />
          </td>
        </tr>
      </tbody>
    </table>
  );
};

const MachineLinkRow = (props: { machine: LinkedMachine }) => {
  const { act } = useBackend();
  const { machine } = props;
  return (
    <div className="item">
      <NanoLink
        icon="close"
        onClick={() => act('unlink', { ref: machine.ref })}
      >
        Disconnect {machine.name}
      </NanoLink>
      <span className={machine.problem ? 'bad' : 'unimportant'}>
        {machine.problem || machine.status}
      </span>
    </div>
  );
};

/** The right column: points, each field's progress, and the servers. */
const ResearchSummary = () => {
  const { data } = useBackend<Data>();
  const nodes = mergeNodes(data.nodes, data.revealed || {});
  const byId: Record<string, TechNode> = {};
  for (const node of nodes) {
    byId[node.id] = node;
  }
  const researched = new Set(data.researched || []);
  const fields: Record<string, { done: number; total: number }> = {};
  for (const node of nodes) {
    const field = tabOf(node, byId);
    fields[field] ||= { done: 0, total: 0 };
    fields[field].total++;
    if (researched.has(node.id)) {
      fields[field].done++;
    }
  }
  return (
    <>
      <h2>Technology Research</h2>
      <div className="statusDisplayRecords">
        <div className="item">
          <div className="itemContent" style={{ width: '100%' }}>
            <table className="fixed" style={{ width: '100%' }}>
              <tbody>
                <tr>
                  <td>
                    <span className="average">Points</span>
                  </td>
                  <td>
                    {data.points.toLocaleString()}{' '}
                    <span className="unimportant">(+{data.rate}/min)</span>
                  </td>
                </tr>
                {Object.keys(fields).map((field) => (
                  <tr key={field}>
                    <td>
                      <span className="average">{field}</span>
                    </td>
                    <td>
                      <div style={{ width: '95%' }}>
                        <DisplayBar
                          value={fields[field].done}
                          max={fields[field].total}
                          color="good"
                          text={`${fields[field].done} / ${fields[field].total}`}
                        />
                      </div>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </div>
      </div>
      <h3>Research Servers</h3>
      <div className="statusDisplayRecords">
        {data.servers.map((server, index) => (
          <div className="item" key={index}>
            <div className="itemLabel">{server.name}</div>
            <div className="itemContent">
              <span
                className={
                  server.generating
                    ? server.mains
                      ? 'good'
                      : 'average'
                    : 'bad'
                }
              >
                {server.generating
                  ? server.mains
                    ? 'Running'
                    : 'On battery'
                  : 'Offline'}
              </span>{' '}
              <span className="unimportant">{server.area}</span>
              <DisplayBar
                value={server.battery}
                max={100}
                color={
                  server.battery > 50
                    ? 'good'
                    : server.battery > 20
                      ? 'average'
                      : 'bad'
                }
                text={`Battery ${server.battery}%`}
              />
            </div>
          </div>
        ))}
        {!data.servers.length && 'No research servers.'}
      </div>
    </>
  );
};

const LatheMenu = (props: {
  machineRef: string | null;
  onPick: (ref: string) => void;
  onBack: () => void;
}) => {
  const { act, data } = useBackend<Data>();
  const machine = data.machines.find((entry) => entry.ref === props.machineRef);
  useViewMachine(machine?.ref || null);
  const lathe =
    LATHES.find((entry) => entry.kind === machine?.kind) || LATHES[0];
  const siblings = data.machines.filter(
    (entry) => entry.kind === machine?.kind,
  );
  const page = data.page_machine;
  const latheData =
    machine && page?.ref === machine.ref
      ? (page as unknown as LatheData)
      : null;

  return (
    <>
      <BackLink onClick={props.onBack} />
      {siblings.length > 1 && (
        <div className="item">
          {siblings.map((entry) => (
            <NanoLink
              key={entry.ref}
              status={entry.ref === machine?.ref ? 'selected' : null}
              onClick={() => props.onPick(entry.ref)}
            >
              {entry.name}
            </NanoLink>
          ))}
        </div>
      )}
      {!machine ? (
        <div className="notice">That device is no longer linked.</div>
      ) : !latheData ? (
        <div className="notice">Connecting...</div>
      ) : (
        <LatheScreen
          data={latheData}
          title={lathe.title}
          multiples={lathe.kind === 'protolathe'}
          act={(op, params) =>
            act('machine_act', { ...params, ref: machine.ref, op })
          }
        />
      )}
    </>
  );
};

const ExperimentsMenu = (props: { onBack: () => void }) => {
  const { data } = useBackend<Data>();
  const needed: Record<string, boolean> = {};
  const researched = new Set(data.researched || []);
  for (const node of mergeNodes(data.nodes, data.revealed || {})) {
    if (!researched.has(node.id)) {
      for (const id of node.experiments) {
        needed[id] = true;
      }
    }
  }
  return (
    <>
      <BackLink onClick={props.onBack} />
      <h2>Experiments</h2>
      <p>
        Scan these with the destructive analyzer. Each different thing scanned
        counts once.
      </p>
      <ExperimentList
        experiments={data.experiments}
        needed={needed}
        progress={data.experiment_progress || {}}
        completed={data.completed_experiments || []}
      />
    </>
  );
};
