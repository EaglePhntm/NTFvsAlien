// Shared types and helpers for the R&D screens (RndConsole, RndServer, RndLathe, RndAnalyzer).

export type NodeState = 'researched' | 'available' | 'locked' | 'unknown';

export type TechNode = {
  /** Public id: the real id, or "unknown_N" for a hidden tech. */
  id: string;
  name: string;
  desc: string;
  group: string;
  cost: number;
  prereqs: string[];
  unlocks: string[];
  designs: string[];
  experiments: string[];
  /** Column (horizontal layout) or row (vertical), worked out on the server from the prerequisites. */
  depth: number;
  /** Position inside its column. */
  row: number;
  hidden: boolean;
};

export type Design = {
  id: string;
  name: string;
  category: string;
  machines: string[];
  materials: Record<string, number>;
  time: number;
};

export type Experiment = {
  id: string;
  name: string;
  desc: string;
  required: number;
  reward: number;
};

export type Insight = { have: number; need: number; sources: string[] };

export type RndStaticData = {
  nodes: TechNode[];
  designs: Record<string, Design>;
  experiments: Record<string, Experiment>;
  groups: Record<string, string>;
};

export type MachineKind =
  | 'protolathe'
  | 'circuit_imprinter'
  | 'exofab'
  | 'analyzer';

export type LinkedMachine = {
  name: string;
  ref: string;
  kind: MachineKind;
  problem: string | null;
  status: string;
};

export type ServerSummary = {
  name: string;
  area: string;
  generating: boolean;
  mains: boolean;
  battery: number;
};

/** Labels and icons for the console's machine pages. */
export const MACHINE_KINDS: {
  kind: MachineKind;
  label: string;
  icon: string;
}[] = [
  { kind: 'protolathe', label: 'Protolathe', icon: 'industry' },
  { kind: 'circuit_imprinter', label: 'Circuit Imprinter', icon: 'microchip' },
  { kind: 'exofab', label: 'Exosuit Fabricator', icon: 'robot' },
  { kind: 'analyzer', label: 'Destructive Analyzer', icon: 'microscope' },
];

export type RndWebData = {
  faction: string | null;
  points: number;
  rate: number;
  online: boolean;
  researched?: string[];
  known_designs?: string[];
  experiment_progress?: Record<string, number>;
  completed_experiments?: string[];
  /** Hidden techs this faction has revealed, by public id. */
  revealed?: Record<string, TechNode>;
  /** Insight toward the hidden techs not revealed yet, by public id. */
  insight?: Record<string, Insight>;
  /** Designs of revealed hidden techs (kept out of the static data). */
  extra_designs?: Record<string, Design>;
  log?: string[];
  is_rival: boolean;
  machines: LinkedMachine[];
  servers: ServerSummary[];
  /** Data of the linked machine whose page this viewer has open. */
  page_machine?: Record<string, any> & { ref: string; kind: MachineKind };
};

/** Material units in one sheet; must match RND_SHEET_UNITS. */
export const SHEET_UNITS = 100;

/** {metal: 250} -> "2.5 metal". */
export const formatMaterials = (
  materials: Record<string, number>,
  units = SHEET_UNITS,
) =>
  Object.keys(materials)
    .map(
      (material) => `${+(materials[material] / units).toFixed(2)} ${material}`,
    )
    .join(', ');

/** 1500 -> "1.5k". */
export const shortNumber = (value: number) =>
  value >= 1000 ? `${+(value / 1000).toFixed(1)}k` : `${value}`;

export const STATE_COLORS: Record<NodeState, string> = {
  researched: '#2e8b4a',
  available: '#2f6fb4',
  locked: '#555a60',
  unknown: '#7a6a3a',
};

export const PROTOTYPE_COLOR = '#c9a227';

/** The tree with revealed hidden techs swapped in for their placeholders. */
export const mergeNodes = (
  nodes: TechNode[],
  revealed: Record<string, TechNode> = {},
) => nodes.map((node) => revealed[node.id] || node);

export const nodeState = (
  node: TechNode,
  researched: Set<string>,
  revealed: Record<string, TechNode>,
): NodeState => {
  if (researched.has(node.id)) {
    return 'researched';
  }
  if (node.hidden && !revealed[node.id]) {
    return 'unknown';
  }
  return node.prereqs.every((id) => researched.has(id))
    ? 'available'
    : 'locked';
};

/** Why a node can't be researched now; empty if it can. The server checks again. */
export const nodeBlockers = (
  node: TechNode,
  state: NodeState,
  data: RndWebData & RndStaticData,
  nameOf: (id: string) => string,
) => {
  const blockers: string[] = [];
  if (state === 'researched') {
    return blockers;
  }
  if (state === 'unknown') {
    return ['Unknown'];
  }
  if (!data.online) {
    blockers.push('No server running');
  }
  const researched = new Set(data.researched || []);
  for (const id of node.prereqs) {
    if (!researched.has(id)) {
      blockers.push(`Needs ${nameOf(id)}`);
    }
  }
  const completed = new Set(data.completed_experiments || []);
  for (const id of node.experiments) {
    if (!completed.has(id)) {
      blockers.push(`Experiment: ${data.experiments[id]?.name || id}`);
    }
  }
  if (data.points < node.cost) {
    blockers.push(`${(node.cost - data.points).toLocaleString()} more points`);
  }
  return blockers;
};
