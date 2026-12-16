import { useState } from 'react';
import { classes } from 'tgui-core/react';

import { useBackend } from '../../backend';
import { BackLink, NanoLink } from './nano';
import {
  mergeNodes,
  nodeBlockers,
  nodeState,
  RndStaticData,
  RndWebData,
  TechNode,
} from './types';

type Data = RndStaticData & RndWebData;

const ALL = 'All';

/** The tab a tech sits in. Hidden techs sit with their first prerequisite, revealed or not. */
export const tabOf = (node: TechNode, byId: Record<string, TechNode>) =>
  node.hidden ? byId[node.prereqs[0]]?.group || 'Unknown' : node.group;

/** Positions in percent of the map, Eris-style (x from the left, y from the bottom). */
const layout = (nodes: TechNode[]) => {
  const depths = Array.from(new Set(nodes.map((node) => node.depth))).sort(
    (a, b) => a - b,
  );
  const positions: Record<string, { x: number; y: number }> = {};
  depths.forEach((depth, column) => {
    const inColumn = nodes
      .filter((node) => node.depth === depth)
      .sort((a, b) => a.row - b.row);
    const x = depths.length > 1 ? 8 + (column * 84) / (depths.length - 1) : 50;
    inColumn.forEach((node, index) => {
      positions[node.id] = {
        x: Math.round(x),
        y: Math.round(100 - ((index + 1) * 100) / (inColumn.length + 1)),
      };
    });
  });
  return positions;
};

export const TechTreeScreen = (props: { onBack: () => void }) => {
  const { act, data } = useBackend<Data>();
  const [tab, setTab] = useState(ALL);
  const [selectedId, setSelectedId] = useState<string | null>(null);

  const revealed = data.revealed || {};
  const nodes = mergeNodes(data.nodes, revealed);
  const byId: Record<string, TechNode> = {};
  for (const node of nodes) {
    byId[node.id] = node;
  }
  const researched = new Set(data.researched || []);
  const tabs = [ALL];
  for (const node of nodes) {
    const nodeTab = tabOf(node, byId);
    if (!tabs.includes(nodeTab)) {
      tabs.push(nodeTab);
    }
  }
  const shown =
    tab === ALL ? nodes : nodes.filter((node) => tabOf(node, byId) === tab);
  const shownIds = new Set(shown.map((node) => node.id));
  const positions = layout(shown);
  const done = shown.filter((node) => researched.has(node.id)).length;
  const nameOf = (id: string) => byId[id]?.name || id;
  const selected = selectedId ? byId[selectedId] : undefined;

  return (
    <>
      <BackLink onClick={props.onBack}>
        <span className="average">Research points:</span>{' '}
        {data.points.toLocaleString()}{' '}
        <span className="average">{tab} level:</span> {done} / {shown.length}
      </BackLink>
      <div className="item">
        {tabs.map((name) => (
          <NanoLink
            key={name}
            status={tab === name ? 'selected' : null}
            onClick={() => setTab(name)}
          >
            {name}
          </NanoLink>
        ))}
      </div>
      <table className="fixed" style={{ width: '100%' }}>
        <tbody>
          <tr>
            <td>
              <div className="nanoMap" id="sciTechTreeContainer">
                {shown.flatMap((node) =>
                  node.prereqs
                    .filter((id) => shownIds.has(id))
                    .map((id) => {
                      const from = positions[id];
                      const to = positions[node.id];
                      return (
                        <div
                          key={`${id}>${node.id}`}
                          className="sciLine"
                          style={{
                            [from.y > to.y ? 'borderTop' : 'borderBottom']:
                              '1px solid white',
                            [from.x < to.x ? 'borderRight' : 'borderLeft']:
                              '1px solid white',
                            width: `${Math.abs(from.x - to.x)}%`,
                            height: `${Math.abs(from.y - to.y)}%`,
                            left: `${Math.min(from.x, to.x)}%`,
                            bottom: `${Math.min(from.y, to.y)}%`,
                          }}
                        />
                      );
                    }),
                )}
                {shown.map((node) => {
                  const state = nodeState(node, researched, revealed);
                  const unknown = state === 'unknown';
                  return (
                    <div
                      key={node.id}
                      style={{
                        position: 'absolute',
                        left: `${positions[node.id].x}%`,
                        bottom: `${positions[node.id].y}%`,
                        marginLeft: '-20px',
                        marginBottom: '-20px',
                      }}
                    >
                      <NanoLink
                        className={classes([
                          'sciTechTreeIconBox',
                          (state === 'locked' || unknown) &&
                            'sciTechCantResearch',
                          state === 'researched' && 'sciTechResearched',
                          node.id === selectedId && 'sciTechSelected',
                        ])}
                        onClick={() => setSelectedId(node.id)}
                      >
                        <div
                          className={classes([
                            'withToolTip',
                            'sciTechTreeIcon',
                            unknown ? 'sciUnknown' : `sciIcon sci-${node.icon}`,
                          ])}
                        >
                          {unknown && '?'}
                          <span className="ImTooltip">
                            {unknown ? (
                              <div className="sciUnknown">?</div>
                            ) : (
                              <div className={`sciIcon sci-${node.icon}`} />
                            )}
                            <br />
                            <b>{node.name}</b>
                            <hr />
                            {unknown ? 'Unidentified technology.' : node.desc}
                          </span>
                        </div>
                      </NanoLink>
                    </div>
                  );
                })}
              </div>
            </td>
            <td style={{ width: '200px' }}>
              {selected ? (
                <TechDetails node={selected} nameOf={nameOf} />
              ) : tab === ALL ? (
                'Every field of research. Pick a tab to see one field, or a technology for its details.'
              ) : (
                `Research in the ${tab} field.`
              )}
            </td>
          </tr>
        </tbody>
      </table>
    </>
  );
};

/** The right-hand column: the selected tech, as Eris lays it out. */
const TechDetails = (props: {
  node: TechNode;
  nameOf: (id: string) => string;
}) => {
  const { act, data } = useBackend<Data>();
  const { node, nameOf } = props;
  const revealed = data.revealed || {};
  const researched = new Set(data.researched || []);
  const state = nodeState(node, researched, revealed);
  const designs = { ...data.designs, ...data.extra_designs };

  if (state === 'unknown') {
    const insight = data.insight?.[node.id];
    return (
      <>
        <b>Name</b>
        <br />
        Unknown
        <br />
        <br />
        <b>Description</b>
        <br />
        Unidentified technology. Deconstruct artifacts in the destructive
        analyzer to identify it.
        <br />
        <br />
        <b>Requirements</b>
        <br />
        {insight ? (
          <>
            <span
              style={{
                color: insight.have >= insight.need ? '#00FF00' : '#FF0000',
              }}
            >
              Insight: {insight.have} / {insight.need}
            </span>
            <br />
            Artifacts: {insight.sources.join(', ')}
          </>
        ) : (
          <span style={{ color: '#FF0000' }}>Insight</span>
        )}
      </>
    );
  }

  const completed = new Set(data.completed_experiments || []);
  const requirements = [
    ...node.prereqs.map((id) => ({
      text: nameOf(id),
      good: researched.has(id),
    })),
    ...node.experiments.map((id) => ({
      text: `Experiment: ${data.experiments[id]?.name || id} (${data.experiment_progress?.[id] || 0}/${data.experiments[id]?.required || 1})`,
      good: completed.has(id),
    })),
  ];
  const blockers = nodeBlockers(node, state, data, nameOf);

  return (
    <>
      <b>Name</b>
      <br />
      {node.name}
      <br />
      <br />
      <b>Description</b>
      <br />
      {node.desc}
      <br />
      <br />
      {!!node.cost && (
        <>
          <b>Cost</b>
          <br />
          <span
            style={{
              color:
                state === 'researched' || data.points >= node.cost
                  ? undefined
                  : '#FF0000',
            }}
          >
            {node.cost.toLocaleString()} Research Points
          </span>
          <br />
          <br />
        </>
      )}
      {!!requirements.length && (
        <>
          <b>Requirements</b>
          <br />
          {requirements.map((requirement) => (
            <div
              key={requirement.text}
              style={{ color: requirement.good ? '#00FF00' : '#FF0000' }}
            >
              {requirement.text}
            </div>
          ))}
          <br />
        </>
      )}
      <b>Unlocks</b>
      <br />
      {node.designs.map((id) => (
        <div key={id}>
          - {designs[id]?.name || id}
          {!!designs[id] && ` (${designs[id].machines.join(', ')})`}
        </div>
      ))}
      <br />
      {state === 'researched' ? (
        <span className="average">Researched</span>
      ) : (
        <>
          <NanoLink
            status={blockers.length ? 'disabled' : null}
            onClick={() => act('research', { id: node.id })}
          >
            Research
          </NanoLink>
          {!data.online && (
            <div className="clearBoth bad">No research server running.</div>
          )}
        </>
      )}
    </>
  );
};
