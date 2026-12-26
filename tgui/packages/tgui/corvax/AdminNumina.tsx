import { type ComponentType, type ReactNode, useState } from 'react';
import { useBackend } from 'tgui/backend';
import {
  Box,
  Button,
  NumberInput,
  Section,
  Stack,
  Tabs,
} from 'tgui-core/components';
import type { DisciplineCardProps } from '../interfaces/AdminPreferenceEditor';

type Path = DisciplineCardProps['discipline'] & {
  id: string;
  category: string;
  level: number;
  live_level: number;
};

type Pool = {
  id: string;
  name: string;
  dots: number;
  max: number;
  spent: number;
};

export type AdminNuminaData = {
  paths: Path[];
  pools: Pool[];
  body: {
    ref: string;
    name: string;
    will: number;
    maximum: number;
  } | null;
  slot_block: string | null;
  body_block: string | null;
};

// Say who receives the edit, because the saved slot and the live body may be different characters.
function getEditNotice(sheet: AdminNuminaData, characterName: string) {
  const { body, slot_block, body_block } = sheet;
  if (slot_block) {
    return body
      ? `${slot_block} В слот не сохранится. Пути получит ${body.name} до конца раунда.`
      : `${slot_block} ${body_block} Выдать Пути некому.`;
  }
  if (!body) {
    return `${body_block} Изменения сохранятся только в слоте.`;
  }
  return body.name === characterName
    ? 'Изменения сохраняются в слоте и сразу применяются в раунде.'
    : `В слоте сохранится у персонажа ${characterName}. В раунде Пути получит ${body.name}.`;
}

// Keep the selected character visible while switching between disciplines and Numina.
export function AdminPowerTabs(props: {
  sheet?: AdminNuminaData | null;
  ckey: string;
  characterName: string;
  slot: number;
  children: ReactNode;
  Card: ComponentType<DisciplineCardProps>;
}) {
  const { act } = useBackend();
  const { sheet, ckey, characterName, slot, children, Card } = props;
  const [numina, setNumina] = useState(false);
  if (!sheet) {
    return <>{children}</>;
  }
  const { body, paths, pools, slot_block } = sheet;
  const editable = !slot_block || !!body;
  const liveOnly = !!slot_block && !!body;
  // Send both targets so the server can reject clicks from an outdated view.
  const send = (operation: string, extra = {}) =>
    act('numina_admin', {
      ckey,
      slot,
      body: body?.ref,
      save: !slot_block,
      operation,
      ...extra,
    });

  return (
    <>
      <Tabs>
        <Tabs.Tab selected={!numina} onClick={() => setNumina(false)}>
          Дисциплины
        </Tabs.Tab>
        <Tabs.Tab selected={numina} onClick={() => setNumina(true)}>
          Нумина
        </Tabs.Tab>
      </Tabs>
      {!numina ? (
        children
      ) : (
        <>
          <Section
            title={liveOnly ? `${body.name} (в раунде)` : characterName}
          >
            {body && (
              <Stack align="center" wrap>
                <Stack.Item>
                  {!liveOnly && `В раунде: ${body.name} · `}
                  Воля: {body.will}/{body.maximum}
                </Stack.Item>
                <Stack.Item>
                  <Button
                    disabled={body.will >= body.maximum}
                    onClick={() => send('will')}
                  >
                    +1 Воля
                  </Button>
                  <Button
                    disabled={body.will >= body.maximum}
                    onClick={() => send('will', { full: true })}
                  >
                    Восполнить Волю
                  </Button>
                </Stack.Item>
              </Stack>
            )}
            {/* Dots belong to the saved character, so hide them when the slot cannot change. */}
            {!slot_block && (
              <Stack align="center" wrap>
                <Stack.Item>Точки игрока:</Stack.Item>
                {pools.map((pool) => (
                  <Stack.Item key={pool.id}>
                    {pool.name}{' '}
                    <NumberInput
                      step={1}
                      minValue={0}
                      maxValue={pool.max}
                      value={pool.dots}
                      onChange={(amount: number) =>
                        send('dots', { pool: pool.id, amount })
                      }
                    />{' '}
                    <Box
                      inline
                      color={pool.spent > pool.dots ? 'average' : 'label'}
                    >
                      потрачено {pool.spent}
                    </Box>
                  </Stack.Item>
                ))}
              </Stack>
            )}
            <Box color={slot_block ? 'average' : 'label'}>
              {getEditNotice(sheet, characterName)}
            </Box>
          </Section>
          <Box style={{ display: 'flex', flexWrap: 'wrap', padding: '4px' }}>
            {paths.map((path) => (
              <Card
                key={path.id}
                path={path.id}
                discipline={path}
                category={
                  body && path.live_level !== path.level
                    ? `${path.category} · В раунде: ${path.live_level}`
                    : path.category
                }
                level={path.level}
                isOwned={path.level > 0 || path.live_level > 0}
                isClanDiscipline={false}
                clanName={null}
                isAdditional
                disabled={!editable}
                onDotClick={(position) =>
                  send('rank', { path: path.id, rank: position })
                }
                onRemove={() => send('rank', { path: path.id, rank: 0 })}
              />
            ))}
          </Box>
        </>
      )}
    </>
  );
}
