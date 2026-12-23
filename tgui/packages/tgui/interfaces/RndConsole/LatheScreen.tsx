import { useState } from 'react';
import { classes } from 'tgui-core/react';

import { FormattedText, NanoLink } from './nano';
import { MachineKind } from './types';

type Entry = {
  id: string;
  name: string;
  desc: string;
  icon: string | null;
  category: string;
  time: number;
  cost: Record<string, number>;
  affordable: boolean;
};

export type LatheData = {
  name: string;
  kind: MachineKind;
  anchored: boolean;
  link_problem: string | null;
  host: string | null;
  available: Entry[];
  materials: { id: string; amount: number; sheets: number }[];
  stored: number;
  max_storage: number;
  sheet_units: number;
  queue: string[];
  max_queue: number;
  printing: string | null;
};

type Act = (action: string, params?: Record<string, unknown>) => void;

const round2 = (value: number) => Math.round(value * 100) / 100;

/**
 * Eris's protolathe / circuit imprinter screen: a design list on the left (search, categories,
 * picture, name, x3/x5, cost, description), material storage and the queue on the right.
 * Used by the R&D console (through its link) and by the lathe's own window.
 */
export const LatheScreen = (props: {
  data: LatheData;
  act: Act;
  title: string;
  /** Show the x3 and x5 links (Eris shows them on the protolathe only). */
  multiples?: boolean;
}) => {
  const { data, act, title, multiples } = props;
  const units = data.sheet_units;
  const categories = Array.from(
    new Set(data.available.map((entry) => entry.category)),
  ).sort();
  const [category, setCategory] = useState<string | null>(null);
  const [search, setSearch] = useState('');
  const selected =
    category && categories.includes(category) ? category : categories[0];
  const stored: Record<string, number> = {};
  for (const material of data.materials) {
    stored[material.id] = material.amount;
  }
  const needle = search.trim().toLowerCase();
  const shown = data.available
    .filter((entry) =>
      needle
        ? entry.name.toLowerCase().includes(needle)
        : entry.category === selected,
    )
    .sort((a, b) => a.name.localeCompare(b.name));
  const canCreate = (entry: Entry) => {
    if (data.link_problem || !data.anchored) {
      return 0;
    }
    let count = Infinity;
    for (const material of Object.keys(entry.cost)) {
      count = Math.min(
        count,
        Math.floor((stored[material] || 0) / entry.cost[material]),
      );
    }
    return count === Infinity ? 99 : count;
  };

  return (
    <>
      {!!data.link_problem && <div className="notice">{data.link_problem}</div>}
      {!data.anchored && <div className="notice">Bolt it down to print.</div>}
      <table className="fixed" style={{ width: '100%' }}>
        <tbody>
          <tr>
            <td>
              <div className="statusDisplayRecords">
                <div className="item">
                  <div className="itemContent" style={{ width: '100%' }}>
                    <MenuHeader
                      title={title}
                      search={search}
                      setSearch={setSearch}
                    />
                    <hr />
                    <div className="item">
                      {categories.map((name) => (
                        <NanoLink
                          key={name}
                          status={
                            !needle && selected === name ? 'selected' : null
                          }
                          onClick={() => {
                            setSearch('');
                            setCategory(name);
                          }}
                        >
                          {name}
                        </NanoLink>
                      ))}
                    </div>
                    <div className="item">
                      <table className="fixed" style={{ width: '100%' }}>
                        <tbody>
                          {!shown.length && (
                            <tr>
                              <td>
                                {data.available.length
                                  ? 'Nothing matches.'
                                  : 'No designs known. Research unlocks them.'}
                              </td>
                            </tr>
                          )}
                          {shown.map((entry) => (
                            <DesignRow
                              key={entry.id}
                              entry={entry}
                              count={canCreate(entry)}
                              multiples={multiples}
                              stored={stored}
                              units={units}
                              act={act}
                            />
                          ))}
                        </tbody>
                      </table>
                    </div>
                  </div>
                </div>
              </div>
            </td>
            <td style={{ width: '430px' }}>
              <h3>Material Storage</h3>
              <div className="statusDisplayRecords">
                <div className="item">
                  <div className="itemContent" style={{ width: '100%' }}>
                    <table className="fixed" style={{ width: '100%' }}>
                      <tbody>
                        {data.materials.map((material) => (
                          <tr key={material.id}>
                            <td>
                              <span className="average">
                                {material.id.charAt(0).toUpperCase() +
                                  material.id.slice(1)}
                              </span>
                            </td>
                            <td>
                              {round2(material.amount / units)}/
                              {Math.floor(data.max_storage / units)}
                            </td>
                            <td>
                              {material.sheets > 0 && (
                                <>
                                  <NanoLink
                                    onClick={() =>
                                      act('eject', {
                                        material: material.id,
                                        sheets: 1,
                                      })
                                    }
                                  >
                                    Eject x1
                                  </NanoLink>
                                  <NanoLink
                                    status={
                                      material.sheets >= 5 ? null : 'disabled'
                                    }
                                    onClick={() =>
                                      act('eject', {
                                        material: material.id,
                                        sheets: 5,
                                      })
                                    }
                                  >
                                    x5
                                  </NanoLink>
                                  <NanoLink
                                    onClick={() =>
                                      act('eject', {
                                        material: material.id,
                                        sheets: 'all',
                                      })
                                    }
                                  >
                                    All
                                  </NanoLink>
                                </>
                              )}
                            </td>
                          </tr>
                        ))}
                        {!data.stored && (
                          <tr>
                            <td>Empty</td>
                          </tr>
                        )}
                      </tbody>
                    </table>
                  </div>
                </div>
              </div>
              <h3>Construction information</h3>
              <div className="statusDisplayRecords">
                <div className="item">
                  <div className="itemContent" style={{ width: '100%' }}>
                    {!!data.printing && (
                      <>
                        Constructing: {data.printing}
                        <br />
                        <br />
                      </>
                    )}
                    Queue: {data.queue.length}/{data.max_queue}
                    <br />
                    {data.queue.map((name, index) => (
                      <div key={index} className="clearBoth">
                        <NanoLink
                          icon="close"
                          title="Remove"
                          onClick={() =>
                            act('remove_queued', { index: index + 1 })
                          }
                        />
                        {index + 1}) {name}
                      </div>
                    ))}
                    {!data.queue.length && (
                      <>
                        Empty
                        <br />
                      </>
                    )}
                    {!!data.queue.length && (
                      <div className="item">
                        <NanoLink onClick={() => act('clear_queue')}>
                          Clear
                        </NanoLink>
                      </div>
                    )}
                  </div>
                </div>
              </div>
            </td>
          </tr>
        </tbody>
      </table>
    </>
  );
};

/** The "<Machine> Menu:" title and Eris's Search link (here it opens a text box). */
const MenuHeader = (props: {
  title: string;
  search: string;
  setSearch: (text: string) => void;
}) => {
  const { title, search, setSearch } = props;
  const [searching, setSearching] = useState(false);
  return (
    <table className="fixed" style={{ borderCollapse: 'collapse' }}>
      <tbody>
        <tr>
          <td style={{ padding: 0, margin: 0 }}>
            <h2>{title} Menu:</h2>
          </td>
          <td
            style={{
              padding: '0 0 0 10px',
              margin: 0,
              verticalAlign: 'middle',
            }}
          >
            {searching ? (
              <input
                className="nanoInput"
                autoFocus
                maxLength={64}
                value={search}
                onChange={(event) => setSearch(event.target.value)}
                onKeyDown={(event) => {
                  if (event.key === 'Enter' || event.key === 'Escape') {
                    setSearching(false);
                  }
                }}
                onBlur={() => setSearching(false)}
              />
            ) : (
              <NanoLink onClick={() => setSearching(true)}>Search</NanoLink>
            )}
            {!!search.trim() && !searching && (
              <>
                Searching for &apos;{search.trim()}&apos;{' '}
                <NanoLink icon="close" onClick={() => setSearch('')} />
              </>
            )}
          </td>
        </tr>
      </tbody>
    </table>
  );
};

/** One design: picture, name (x1, and x3/x5 when there's enough), cost, and its description. */
const DesignRow = (props: {
  entry: Entry;
  count: number;
  multiples?: boolean;
  stored: Record<string, number>;
  units: number;
  act: Act;
}) => {
  const { entry, count, multiples, stored, units, act } = props;
  return (
    <>
      <tr>
        <td style={{ width: '32px' }}>
          <div className="statusDisplayItem designIcon">
            {!!entry.icon && (
              <span className={classes(['rnddesigns32x32', entry.icon])} />
            )}
          </div>
        </td>
        <td>
          <NanoLink
            status={count >= 1 ? null : 'disabled'}
            onClick={() => act('print', { id: entry.id, count: 1 })}
          >
            {entry.name}
          </NanoLink>
          {multiples && count >= 3 && (
            <NanoLink onClick={() => act('print', { id: entry.id, count: 3 })}>
              x3
            </NanoLink>
          )}
          {multiples && count >= 5 && (
            <NanoLink onClick={() => act('print', { id: entry.id, count: 5 })}>
              x5
            </NanoLink>
          )}
        </td>
        <td style={{ width: '185px', textAlign: 'right' }}>
          {Object.keys(entry.cost).map((material) => (
            <span
              key={material}
              className="designCost"
              style={
                (stored[material] || 0) >= entry.cost[material]
                  ? undefined
                  : { color: 'red' }
              }
            >
              {round2(entry.cost[material] / units)} {material}
            </span>
          ))}
        </td>
      </tr>
      <tr>
        <td colSpan={3}>
          <small>
            <FormattedText text={entry.desc} />
          </small>
        </td>
      </tr>
    </>
  );
};
