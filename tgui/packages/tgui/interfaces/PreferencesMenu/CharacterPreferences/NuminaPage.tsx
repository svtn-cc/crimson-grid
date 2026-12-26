import { useBackend } from 'tgui/backend';
import { Stack } from 'tgui-core/components';

import { LoadingScreen } from '../../common/LoadingScreen';
import type { PreferencesMenuData } from '../types';
import { useServerPrefs } from '../useServerPrefs';
import { DisciplineGrid } from './DisciplinesPage';

export function NuminaPage() {
  const { act, data } = useBackend<PreferencesMenuData>();
  const paths = useServerPrefs()?.numina;
  const sheet = data.numina;
  if (!paths || !sheet) return <LoadingScreen />;

  const { selection, budget, locked, granted } = sheet;
  const selected = paths.filter((path) => path.class_id === selection.class);
  const levels = selection.paths;
  const update = (params: { path: string; rank: number }) =>
    act('numina_update', {
      slot: data.active_slot,
      class: selection.class,
      ...params,
    });
  const hint = locked
    ? 'Этот персонаж уже участвовал в раунде. Изменить выбор можно в следующем раунде.'
    : 'На каждый Путь можно потратить до пяти точек.';
  const description = selected
    .map((path) => `${path.name}: ${path.desc}`)
    .join('\n\n');

  return (
    <Stack vertical fill>
      <Stack.Item grow>
        <DisciplineGrid
          title="Нумина"
          tier={sheet.name}
          tierDetails={description}
          entries={selected.map((path) => [path.id, path])}
          levels={levels}
          pointsAvailable={budget}
          pointsSpent={Object.values(levels).reduce(
            (sum, rank) => sum + rank,
            0,
          )}
          locked={!!locked}
          hint={
            granted.length > 0
              ? `${hint} Выдано администрацией: ${granted.join(', ')}.`
              : hint
          }
          onDotClick={(path, position, level) =>
            update({ path, rank: position === level ? level - 1 : position })
          }
        />
      </Stack.Item>
    </Stack>
  );
}
