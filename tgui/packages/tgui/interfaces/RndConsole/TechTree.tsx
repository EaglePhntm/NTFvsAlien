import { memo, useEffect, useRef } from 'react';
import { Icon } from 'tgui-core/components';

import {
  Insight,
  NodeState,
  PROTOTYPE_COLOR,
  shortNumber,
  STATE_COLORS,
  TechNode,
} from './types';

export type Orientation = 'horizontal' | 'vertical';

const NODE_WIDTH = 150;
const NODE_HEIGHT = 36;
/** Gap between depths (columns when horizontal, rows when vertical). */
const DEPTH_GAP = { horizontal: 56, vertical: 40 };
/** Gap between nodes of the same depth. */
const ROW_GAP = { horizontal: 10, vertical: 12 };
const PADDING = 12;
/** How far the mouse must move before a press counts as a drag, not a click. */
const DRAG_THRESHOLD = 4;

const BACKGROUNDS: Record<NodeState, string> = {
  researched: '#1e4f2e',
  available: '#1b3557',
  locked: '#1f2125',
  unknown: '#2a261c',
};

type Point = { x: number; y: number };

const position = (node: TechNode, orientation: Orientation): Point => {
  const depthStep =
    (orientation === 'horizontal' ? NODE_WIDTH : NODE_HEIGHT) +
    DEPTH_GAP[orientation];
  const rowStep =
    (orientation === 'horizontal' ? NODE_HEIGHT : NODE_WIDTH) +
    ROW_GAP[orientation];
  return orientation === 'horizontal'
    ? { x: PADDING + node.depth * depthStep, y: PADDING + node.row * rowStep }
    : { x: PADDING + node.row * rowStep, y: PADDING + node.depth * depthStep };
};

/** A curved "rope" from a prerequisite to the node it leads to. */
const ropePath = (from: Point, to: Point, orientation: Orientation) => {
  if (orientation === 'horizontal') {
    const x1 = from.x + NODE_WIDTH;
    const y1 = from.y + NODE_HEIGHT / 2;
    const x2 = to.x;
    const y2 = to.y + NODE_HEIGHT / 2;
    const bend = Math.max(24, (x2 - x1) / 2);
    return `M${x1},${y1} C${x1 + bend},${y1} ${x2 - bend},${y2} ${x2},${y2}`;
  }
  const x1 = from.x + NODE_WIDTH / 2;
  const y1 = from.y + NODE_HEIGHT;
  const x2 = to.x + NODE_WIDTH / 2;
  const y2 = to.y;
  const bend = Math.max(18, (y2 - y1) / 2);
  return `M${x1},${y1} C${x1},${y1 + bend} ${x2},${y2 - bend} ${x2},${y2}`;
};

/** Every node `id` needs, directly or not. */
export const collectAncestors = (
  id: string,
  byId: Record<string, TechNode>,
  found: Set<string> = new Set(),
) => {
  for (const prereq of byId[id]?.prereqs || []) {
    if (!found.has(prereq)) {
      found.add(prereq);
      collectAncestors(prereq, byId, found);
    }
  }
  return found;
};

type TechTreeProps = {
  nodes: TechNode[];
  states: Record<string, NodeState>;
  groups: Record<string, string>;
  /** Nodes that could be researched right now. */
  ready: Set<string>;
  insight: Record<string, Insight>;
  completed: Set<string>;
  orientation: Orientation;
  selected: string | null;
  onSelect: (id: string) => void;
  /** Nodes not matching the search or group filter are dimmed. */
  dimmed: Set<string>;
  /** Where the tree was dragged to, kept by the caller so it survives leaving the page. */
  panStore?: { x: number; y: number; orientation?: Orientation };
};

/**
 * The tech tree as a graph you can drag around. Prerequisites come first (left, or top), with
 * curved lines to what they unlock; the selected node's whole prerequisite chain is highlighted.
 * Dragging moves the canvas through a ref, so it doesn't re-render anything.
 */
export const TechTree = memo((props: TechTreeProps) => {
  const {
    nodes,
    states,
    groups,
    ready,
    insight,
    completed,
    orientation,
    selected,
    onSelect,
    dimmed,
    panStore,
  } = props;
  const viewRef = useRef<HTMLDivElement>(null);
  const canvasRef = useRef<HTMLDivElement>(null);
  const ownPan = useRef({ x: 0, y: 0 });
  const pan = panStore ? { current: panStore } : ownPan;
  const drag = useRef({ moved: false, startX: 0, startY: 0 });

  const byId: Record<string, TechNode> = {};
  const points: Record<string, Point> = {};
  let width = 0;
  let height = 0;
  for (const node of nodes) {
    byId[node.id] = node;
    const point = position(node, orientation);
    points[node.id] = point;
    width = Math.max(width, point.x + NODE_WIDTH + PADDING);
    height = Math.max(height, point.y + NODE_HEIGHT + PADDING);
  }

  const applyPan = (x: number, y: number) => {
    const view = viewRef.current;
    const canvas = canvasRef.current;
    if (!view || !canvas) {
      return;
    }
    // Keep at least part of the tree in view.
    const minX = Math.min(0, view.clientWidth - width - 40);
    const minY = Math.min(0, view.clientHeight - height - 40);
    pan.current.x = Math.min(40, Math.max(minX, x));
    pan.current.y = Math.min(40, Math.max(minY, y));
    canvas.style.transform = `translate(${pan.current.x}px, ${pan.current.y}px)`;
  };

  useEffect(() => {
    // Back where it was, unless the layout changed.
    const keep = !!panStore && panStore.orientation === orientation;
    if (panStore) {
      panStore.orientation = orientation;
    }
    applyPan(keep ? pan.current.x : 0, keep ? pan.current.y : 0);
  }, [orientation]);

  const onMouseDown = (event: React.MouseEvent) => {
    if (event.button !== 0) {
      return;
    }
    const startPan = { ...pan.current };
    drag.current = {
      moved: false,
      startX: event.clientX,
      startY: event.clientY,
    };
    const onMove = (move: MouseEvent) => {
      const dx = move.clientX - drag.current.startX;
      const dy = move.clientY - drag.current.startY;
      if (!drag.current.moved && Math.abs(dx) + Math.abs(dy) < DRAG_THRESHOLD) {
        return;
      }
      drag.current.moved = true;
      if (viewRef.current) {
        viewRef.current.style.cursor = 'grabbing';
      }
      applyPan(startPan.x + dx, startPan.y + dy);
    };
    const onUp = () => {
      if (viewRef.current) {
        viewRef.current.style.cursor = 'grab';
      }
      window.removeEventListener('mousemove', onMove);
      window.removeEventListener('mouseup', onUp);
    };
    window.addEventListener('mousemove', onMove);
    window.addEventListener('mouseup', onUp);
  };

  const onWheel = (event: React.WheelEvent) => {
    const dx = event.shiftKey ? event.deltaY : event.deltaX;
    const dy = event.shiftKey ? 0 : event.deltaY;
    applyPan(pan.current.x - dx, pan.current.y - dy);
  };

  const highlighted = selected
    ? collectAncestors(selected, byId)
    : new Set<string>();
  if (selected) {
    highlighted.add(selected);
  }

  const ropes: { d: string; color: string; dashed: boolean; top: boolean }[] =
    [];
  for (const node of nodes) {
    for (const prereqId of node.prereqs) {
      if (!byId[prereqId]) {
        continue;
      }
      const onPath = highlighted.has(node.id) && highlighted.has(prereqId);
      let color = '#3d4248';
      if (onPath) {
        color = '#e8c547';
      } else if (states[prereqId] === 'researched') {
        color = states[node.id] === 'researched' ? '#2e8b4a' : '#2f6fb4';
      }
      ropes.push({
        d: ropePath(points[prereqId], points[node.id], orientation),
        color,
        dashed: states[node.id] === 'unknown',
        top: onPath,
      });
    }
  }
  ropes.sort((a, b) => Number(a.top) - Number(b.top));

  return (
    <div
      ref={viewRef}
      onMouseDown={onMouseDown}
      onWheel={onWheel}
      style={{
        position: 'relative',
        width: '100%',
        height: '100%',
        overflow: 'hidden',
        cursor: 'grab',
        userSelect: 'none',
        background: 'rgba(0, 0, 0, 0.25)',
        borderRadius: '3px',
      }}
    >
      <div
        ref={canvasRef}
        style={{
          position: 'absolute',
          left: 0,
          top: 0,
          width: `${width}px`,
          height: `${height}px`,
          transform: 'translate(0px, 0px)',
        }}
      >
        <svg
          width={width}
          height={height}
          style={{ position: 'absolute', left: 0, top: 0 }}
        >
          {ropes.map((rope, index) => (
            <path
              key={index}
              d={rope.d}
              fill="none"
              stroke={rope.color}
              strokeWidth={rope.top ? 2.5 : 1.75}
              strokeDasharray={rope.dashed ? '4 4' : undefined}
            />
          ))}
        </svg>
        {nodes.map((node) => (
          <NodeCard
            key={node.id}
            node={node}
            point={points[node.id]}
            state={states[node.id] || 'locked'}
            color={
              node.hidden
                ? PROTOTYPE_COLOR
                : groups[node.group] || PROTOTYPE_COLOR
            }
            ready={ready.has(node.id)}
            insight={insight[node.id]}
            experimentsDone={
              node.experiments.filter((id) => completed.has(id)).length
            }
            selected={node.id === selected}
            dimmed={dimmed.has(node.id)}
            onClick={() => {
              if (!drag.current.moved) {
                onSelect(node.id);
              }
            }}
          />
        ))}
      </div>
    </div>
  );
});

type NodeCardProps = {
  node: TechNode;
  point: Point;
  state: NodeState;
  color: string;
  ready: boolean;
  insight?: Insight;
  experimentsDone: number;
  selected: boolean;
  dimmed: boolean;
  onClick: () => void;
};

const NodeCard = (props: NodeCardProps) => {
  const {
    node,
    point,
    state,
    color,
    ready,
    insight,
    experimentsDone,
    selected,
    dimmed,
    onClick,
  } = props;
  const unknown = state === 'unknown';
  let detail = '';
  if (unknown) {
    detail = insight ? `${insight.have}/${insight.need} insight` : '???';
  } else if (state !== 'researched') {
    detail = `${shortNumber(node.cost)} pts`;
    if (node.experiments.length) {
      detail += ` · ${experimentsDone}/${node.experiments.length} exp`;
    }
  }
  const edge = unknown
    ? `1px dashed ${STATE_COLORS.unknown}`
    : `1px solid ${ready ? '#5fa8ff' : STATE_COLORS[state]}`;
  return (
    <div
      onClick={onClick}
      title={unknown ? 'Unknown technology' : node.name}
      style={{
        position: 'absolute',
        left: `${point.x}px`,
        top: `${point.y}px`,
        width: `${NODE_WIDTH}px`,
        height: `${NODE_HEIGHT}px`,
        boxSizing: 'border-box',
        padding: '2px 6px',
        borderTop: edge,
        borderRight: edge,
        borderBottom: edge,
        borderLeft: `4px solid ${color}`,
        outline: selected ? '2px solid #e8c547' : undefined,
        borderRadius: '3px',
        background: BACKGROUNDS[state],
        opacity: dimmed ? 0.3 : 1,
        overflow: 'hidden',
        fontSize: '11px',
        lineHeight: '15px',
        whiteSpace: 'nowrap',
      }}
    >
      <div
        style={{
          fontWeight: 'bold',
          overflow: 'hidden',
          textOverflow: 'ellipsis',
          color: state === 'locked' || unknown ? '#9a9fa6' : '#ffffff',
        }}
      >
        {state === 'researched' && <Icon name="check" color="good" mr={0.5} />}
        {state === 'locked' && <Icon name="lock" mr={0.5} />}
        {unknown && <Icon name="question" color="average" mr={0.5} />}
        {unknown ? 'Unknown' : node.name}
      </div>
      <div style={{ color: '#8b9096', fontSize: '10px' }}>
        {!unknown && <span style={{ color }}>{node.group}</span>}
        {detail && (unknown ? detail : ` · ${detail}`)}
      </div>
    </div>
  );
};
