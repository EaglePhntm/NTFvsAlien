import { useBackend } from '../backend';
import {
  AnalyzerBox,
  AnalyzerData,
  ExperimentList,
} from './RndConsole/AnalyzerScreen';
import { NanoWindow } from './RndConsole/nano';
import { Experiment } from './RndConsole/types';

/** The destructive analyzer's own window: Eris's analyzer box and the experiments. */
export const RndAnalyzer = () => {
  const { act, data } = useBackend<
    AnalyzerData & { experiments: Record<string, Experiment> }
  >();
  return (
    <NanoWindow title="Destructive Analyzer" width={500} height={560}>
      <AnalyzerBox data={data} act={act} />
      {!data.item && (
        <div className="item unimportant">
          Insert an item at the machine. Bodies: drag them on, or use a grab.
        </div>
      )}
      <h3>Experiments</h3>
      <ExperimentList
        experiments={data.experiments}
        needed={data.needed}
        progress={data.progress}
        completed={data.completed}
      />
    </NanoWindow>
  );
};
