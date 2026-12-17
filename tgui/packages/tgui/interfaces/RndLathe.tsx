import { useBackend } from '../backend';
import { LatheData, LatheScreen } from './RndConsole/LatheScreen';
import { NanoLink, NanoWindow } from './RndConsole/nano';

const TITLES: Record<string, string> = {
  protolathe: 'Protolathe',
  'circuit imprinter': 'Circuit Imprinter',
  'exosuit fabricator': 'Exosuit Fabricator',
};

/** A lathe's own window: Eris's construction screen plus the link to its console or server. */
export const RndLathe = () => {
  const { act, data } = useBackend<LatheData>();
  const name = data.name.toLowerCase();
  const title =
    TITLES[name] || data.name.charAt(0).toUpperCase() + data.name.slice(1);
  return (
    <NanoWindow title={title} width={1000} height={640}>
      <div className="item">
        {data.host ? (
          <>
            <span className="average">Linked to:</span> {data.host}{' '}
            <NanoLink icon="close" onClick={() => act('unlink')}>
              Disconnect
            </NanoLink>
          </>
        ) : (
          <NanoLink icon="link" onClick={() => act('link_nearest')}>
            Link to Nearest Console
          </NanoLink>
        )}
      </div>
      <LatheScreen
        data={data}
        act={act}
        title={title}
        multiples={name === 'protolathe'}
      />
    </NanoWindow>
  );
};
