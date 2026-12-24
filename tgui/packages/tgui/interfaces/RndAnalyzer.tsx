import { useBackend } from '../backend';
import {
  AnalyzerBox,
  AnalyzerData,
  ExperimentList,
} from './RndConsole/AnalyzerScreen';
import { NanoWindow } from './RndConsole/nano';
import { Experiment } from './RndConsole/types';

export const RndAnalyzer = () => {
  const { act, data } = useBackend<
    AnalyzerData & { experiments: Record<string, Experiment> }
  >();
  return (
    <NanoWindow title="Destructive Analyzer" width={500} height={560}>
      <AnalyzerBox data={data} act={act} />
      {!data.item && (
        <div className="item unimportant">
          Insert an item to begin. Bodies can be dragged onto the machine.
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
