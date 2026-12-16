import { NanoLink } from './nano';
import { Experiment } from './types';

export type AnalyzerData = {
  problem: string | null;
  busy: boolean;
  item: {
    name: string;
    points: number;
    new: boolean;
    artifact: string | null;
  } | null;
  last_target: string | null;
  last_results: string[];
  /** Experiments unresearched techs still need. */
  needed: Record<string, boolean>;
  progress: Record<string, number>;
  completed: string[];
};

type Act = (action: string, params?: Record<string, unknown>) => void;

/**
 * Eris's destructive analyzer box (from the R&D console's main screen): what's loaded, what it's
 * worth, and Deconstruct / Eject (plus our Scan). `data` null: no analyzer linked.
 */
export const AnalyzerBox = (props: { data: AnalyzerData | null; act: Act }) => {
  const { data, act } = props;
  return (
    <div className="statusDisplayRecords">
      <div className="item">
        <div className="itemContent" style={{ width: '100%' }}>
          {!data ? (
            <span className="average">No Destructive Analyzer detected</span>
          ) : (
            <>
              {!!data.problem && <div className="bad">{data.problem}</div>}
              {!data.item ? (
                <span className="average">
                  No item loaded inside Destructive Analyzer
                </span>
              ) : (
                <>
                  <span className="average">Destructive Analyzer:</span>
                  <br />
                  Name: {data.item.name}
                  <br />
                  {!!data.item.artifact && (
                    <>
                      Artifact:{' '}
                      <span className="average">{data.item.artifact}</span>
                      <br />
                    </>
                  )}
                  Estimated research value: {data.item.points} points
                  {data.item.points > 0 &&
                    !data.item.new &&
                    ' (already studied)'}
                  <br />
                  <NanoLink
                    status={
                      data.busy || !!data.problem || !data.item.points
                        ? 'disabled'
                        : null
                    }
                    onClick={() => act('deconstruct')}
                  >
                    Deconstruct item
                  </NanoLink>
                  <NanoLink
                    status={data.busy || !!data.problem ? 'disabled' : null}
                    onClick={() => act('scan')}
                  >
                    Scan
                  </NanoLink>
                  <NanoLink
                    status={data.busy ? 'disabled' : null}
                    onClick={() => act('eject')}
                  >
                    Eject
                  </NanoLink>
                </>
              )}
              {!!data.busy && (
                <div className="clearBoth average">Working...</div>
              )}
              {!!data.last_target && (
                <div className="clearBoth">
                  <span className="unimportant">Last: {data.last_target}</span>
                  {data.last_results.map((line, index) => (
                    <div key={index}>{line}</div>
                  ))}
                </div>
              )}
            </>
          )}
        </div>
      </div>
    </div>
  );
};

/** The experiments: what to scan, needed ones first. */
export const ExperimentList = (props: {
  experiments: Record<string, Experiment>;
  needed: Record<string, boolean>;
  progress: Record<string, number>;
  completed: string[];
}) => {
  const { experiments, needed, progress } = props;
  const completed = new Set(props.completed);
  const ids = Object.keys(experiments).sort(
    (a, b) =>
      Number(completed.has(a)) - Number(completed.has(b)) ||
      Number(!needed[a]) - Number(!needed[b]) ||
      experiments[a].name.localeCompare(experiments[b].name),
  );
  return (
    <div className="statusDisplayRecords">
      {ids.map((id) => {
        const experiment = experiments[id];
        const done = completed.has(id);
        return (
          <div className="item" key={id}>
            <div className="itemLabel">{experiment.name}</div>
            <div className="itemContent">
              {done ? (
                <span className="good">Complete</span>
              ) : (
                <span className={needed[id] ? 'average' : 'unimportant'}>
                  {progress[id] || 0} / {experiment.required}
                  {needed[id] ? '' : ' (not needed now)'}
                </span>
              )}
              {experiment.reward > 0 && ` +${experiment.reward} points`}
              <br />
              <small>{experiment.desc}</small>
            </div>
          </div>
        );
      })}
    </div>
  );
};
