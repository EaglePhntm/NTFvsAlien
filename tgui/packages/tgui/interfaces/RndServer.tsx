import { useBackend } from '../backend';
import { DisplayBar, NanoLink, NanoWindow } from './RndConsole/nano';
import { LinkedMachine } from './RndConsole/types';

type Data = {
  name: string;
  faction: string | null;
  anchored: boolean;
  research_enabled: boolean;
  generating: boolean;
  mains_power: boolean;
  battery: number;
  emp_seconds: number;
  multiplier: number;
  web: {
    points: number;
    rate: number;
    online: boolean;
    servers: number;
    researched: number;
    designs: number;
    log: string[];
  } | null;
  disk: {
    name: string;
    nodes: number;
    designs: number;
    source: string | null;
  } | null;
  machines: LinkedMachine[];
};

const status = (data: Data): [string, string] => {
  if (!data.faction) {
    return ['Unclaimed', 'average'];
  }
  if (!data.anchored) {
    return ['Not bolted down', 'average'];
  }
  if (data.emp_seconds > 0) {
    return [`Rebooting (${data.emp_seconds}s)`, 'bad'];
  }
  if (!data.mains_power && data.battery <= 0) {
    return ['No power', 'bad'];
  }
  if (!data.research_enabled) {
    return ['Stopped', 'average'];
  }
  return data.mains_power ? ['Running', 'good'] : ['On battery', 'average'];
};

/** The R&D server, in CEV Eris's NanoUI style. */
export const RndServer = () => {
  const { act, data } = useBackend<Data>();
  const { web, disk } = data;
  const [text, color] = status(data);

  return (
    <NanoWindow title={data.name} width={560} height={560}>
      <h3>Server Status</h3>
      <div className="statusDisplayRecords">
        <div className="item">
          <div className="itemLabel">State:</div>
          <div className="itemContent">
            <span className={color}>{text}</span>
          </div>
        </div>
        <div className="item">
          <div className="itemLabel">Battery:</div>
          <div className="itemContent">
            <DisplayBar
              value={data.battery}
              max={100}
              color={
                data.battery > 60
                  ? 'good'
                  : data.battery > 20
                    ? 'average'
                    : 'bad'
              }
              text={`${data.battery}%${data.mains_power ? '' : ' (no mains)'}`}
            />
          </div>
        </div>
        {web && (
          <>
            <div className="item">
              <div className="itemLabel">Network:</div>
              <div className="itemContent">
                {web.points.toLocaleString()} points, +{web.rate}/min,{' '}
                {web.servers} server{web.servers === 1 ? '' : 's'}
              </div>
            </div>
            <div className="item">
              <div className="itemLabel">Database:</div>
              <div className="itemContent">
                {web.researched} technologies, {web.designs} designs
              </div>
            </div>
          </>
        )}
        <div className="item">
          <NanoLink
            icon={data.research_enabled ? 'stop' : 'play'}
            status={data.research_enabled ? 'selected' : null}
            onClick={() => act('toggle_research')}
          >
            {data.research_enabled ? 'Research On' : 'Research Off'}
          </NanoLink>
        </div>
      </div>
      <h3>Disk Management</h3>
      <div className="statusDisplayRecords">
        {!disk ? (
          'No disk detected'
        ) : (
          <>
            <div className="item">
              <div className="itemLabel">Disk:</div>
              <div className="itemContent">
                {disk.nodes || disk.designs
                  ? `${disk.nodes} technologies, ${disk.designs} designs${disk.source ? ` (${disk.source})` : ''}`
                  : 'Blank'}
              </div>
            </div>
            <div className="item">
              <NanoLink
                icon="arrowthick-1-e"
                status={data.generating ? null : 'disabled'}
                onClick={() => act('copy_to_disk')}
              >
                Copy Database to Disk
              </NanoLink>
              <NanoLink
                icon="arrowthick-1-w"
                status={
                  data.generating && (disk.nodes || disk.designs)
                    ? null
                    : 'disabled'
                }
                onClick={() => act('load_from_disk')}
              >
                Load Disk into Database
              </NanoLink>
              <NanoLink icon="eject" onClick={() => act('eject_disk')}>
                Eject
              </NanoLink>
            </div>
          </>
        )}
      </div>
      <h3>Device Linkage</h3>
      <div className="statusDisplayRecords">
        <div className="item">
          <NanoLink icon="link" onClick={() => act('link_nearby')}>
            Re-sync with Nearby Devices
          </NanoLink>
        </div>
        {data.machines.map((machine) => (
          <div className="item" key={machine.ref}>
            <NanoLink
              icon="close"
              onClick={() => act('unlink', { ref: machine.ref })}
            >
              Disconnect {machine.name}
            </NanoLink>
            <span className={machine.problem ? 'bad' : 'unimportant'}>
              {machine.problem || 'ready'}
            </span>
          </div>
        ))}
      </div>
      {!!web?.log.length && (
        <>
          <h3>Log</h3>
          <div className="statusDisplayRecords">
            {web.log.slice(0, 5).map((entry, index) => (
              <div key={index} className="unimportant">
                {entry}
              </div>
            ))}
          </div>
        </>
      )}
    </NanoWindow>
  );
};
