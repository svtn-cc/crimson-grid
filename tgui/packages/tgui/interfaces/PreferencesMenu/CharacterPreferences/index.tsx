import { useState } from 'react';
import { useBackend } from 'tgui/backend';
import { Button, Dropdown, Flex, Stack } from 'tgui-core/components'; // DARKPACK EDIT CHANGE
import { exhaustiveCheck } from 'tgui-core/exhaustive';

import { PageButton } from '../components/PageButton';
import type { PreferencesMenuData } from '../types';
import { AntagsPage } from './AntagsPage';
import { JobsPage } from './JobsPage';
import { LoadoutPage } from './loadout';
import { MainPage } from './MainPage';
import { QuirkPersonalityPage } from './QuirksPage';
import { SplatsPage } from './SplatsPage'; // DARKPACK EDIT CHANGE - SPLATS
import { StatsPage } from './Stats'; // DARKPACK EDIT ADD
import { DisciplinesPage } from './DisciplinesPage'; // DARKPACK EDIT ADD
import { VoicePage } from './VoicePage'; // CORVAX EDIT ADD - TTS
import { NuminaPage } from './NuminaPage'; // CORVAX EDIT ADD - NUMINA

enum Page {
  Antags,
  Main,
  Jobs,
  Splats, // DARKPACK EDIT CHANGE - SPLATS
  Quirks,
  Loadout,
  Stats, // DARKPACK EDIT ADD
  Disciplines, // DARKPACK EDIT ADD
  Voice, // CORVAX EDIT ADD - TTS
  Numina, // CORVAX EDIT ADD - NUMINA
}

type ProfileProps = {
  activeSlot: number;
  onClick: (index: number) => void;
  profiles: (string | null)[];
};

function CharacterProfiles(props: ProfileProps) {
  const { activeSlot, onClick, profiles } = props;

  // DARKPACK EDIT CHANGE START
  if (profiles.length <= 5)
    // TG Version
    return (
      <Stack justify="center" wrap>
        {profiles.map((profile, slot) => (
          <Stack.Item key={slot} mb={1}>
            <Button
              selected={slot === activeSlot}
              onClick={() => {
                onClick(slot);
              }}
              fluid
            >
              {profile ?? 'Новый персонаж'}
            </Button>
          </Stack.Item>
        ))}
      </Stack>
    );
  else
    // Expanded version if we have way 2 many slots.
    return (
      <Flex align="center" justify="center">
        <Flex.Item width="25%">
          <Dropdown
            width="100%"
            selected={activeSlot as unknown as string}
            displayText={profiles[activeSlot]}
            options={profiles.map((profile, slot) => ({
              value: slot,
              displayText: profile ?? 'Новый персонаж',
            }))}
            onSelected={(slot) => {
              onClick(slot);
            }}
          />
        </Flex.Item>
      </Flex>
    );
  // DARKPACK EDIT CHANGE END
}

export function CharacterPreferenceWindow(props) {
  const { act, data } = useBackend<PreferencesMenuData>();

  // CORVAX EDIT CHANGE START - NUMINA
  const [requestedPage, setCurrentPage] = useState(Page.Main);
  const currentPage =
    requestedPage === Page.Numina && !data.numina
      ? Page.Main
      : requestedPage;
  // CORVAX EDIT CHANGE END

  let pageContents;

  switch (currentPage) {
    case Page.Antags:
      pageContents = <AntagsPage />;
      break;
    case Page.Jobs:
      pageContents = <JobsPage />;
      break;
    case Page.Main:
      pageContents = (
        <MainPage openSplats={() => setCurrentPage(Page.Splats)} /> // DARKPACK EDIT CHANGE - SPLATS
      );

      break;
    case Page.Splats: // DARKPACK EDIT CHANGE - SPLATS
      pageContents = (
        <SplatsPage closeSplats={() => setCurrentPage(Page.Main)} /> // DARKPACK EDIT CHANGE - SPLATS
      );

      break;
    case Page.Quirks:
      pageContents = <QuirkPersonalityPage />;
      break;

    case Page.Loadout:
      pageContents = <LoadoutPage />;
      break;

    // DARKPACK EDIT ADD START - Stats / Disciplines
    case Page.Stats:
      pageContents = <StatsPage />;
      break;

    case Page.Disciplines:
      pageContents = <DisciplinesPage />;
      break;
    // DARKPACK EDIT ADD END

    // CORVAX EDIT ADD START - NUMINA
    case Page.Numina:
      pageContents = <NuminaPage key={data.active_slot} />;
      break;
    // CORVAX EDIT ADD END

    // CORVAX EDIT ADD START - TTS
    case Page.Voice:
      pageContents = <VoicePage />;
      break;
    // CORVAX EDIT ADD END

    default:
      exhaustiveCheck(currentPage);
  }

  return (
    <Stack vertical fill>
      <Stack.Item>
        <CharacterProfiles
          activeSlot={data.active_slot - 1}
          onClick={(slot) => {
            act('change_slot', {
              slot: slot + 1,
            });
          }}
          profiles={data.character_profiles}
        />
      </Stack.Item>
      {!data.content_unlocked && (
        <Stack.Item align="center">
          Купите BYOND Premium, чтобы получить больше слотов!
        </Stack.Item>
      )}
      <Stack.Divider />
      <Stack.Item>
        <Stack fill>
          <Stack.Item grow>
            <PageButton
              currentPage={currentPage}
              page={Page.Main}
              setPage={setCurrentPage}
              otherActivePages={[Page.Splats]} // DARKPACK EDIT CHANGE - SPLATS
            >
              Персонаж
            </PageButton>
          </Stack.Item>

          {
            // DARKPACK EDIT ADD START - stats / disciplines
          }
          <Stack.Item grow>
            <PageButton
              currentPage={currentPage}
              page={Page.Stats}
              setPage={setCurrentPage}
            >
              Характеристики
            </PageButton>
          </Stack.Item>
          {['splat_kindred', 'splat_ghoul'].includes(
            data.character_preferences.misc.splats,
          ) && (
            <Stack.Item grow>
              <PageButton
                currentPage={currentPage}
                page={Page.Disciplines}
                setPage={setCurrentPage}
              >
                Дисциплины
              </PageButton>
            </Stack.Item>
          )}
          {
            // DARKPACK EDIT END
          }

          {/* CORVAX EDIT ADD START - NUMINA */}
          {!!data.numina && (
            <Stack.Item grow>
              <PageButton
                currentPage={currentPage}
                page={Page.Numina}
                setPage={setCurrentPage}
              >
                Нумина
              </PageButton>
            </Stack.Item>
          )}
          {/* CORVAX EDIT ADD END */}

          <Stack.Item grow>
            <PageButton
              currentPage={currentPage}
              page={Page.Loadout}
              setPage={setCurrentPage}
            >
              Снаряжение
            </PageButton>
          </Stack.Item>

          <Stack.Item grow>
            <PageButton
              currentPage={currentPage}
              page={Page.Jobs}
              setPage={setCurrentPage}
            >
              {/*
                    Fun fact: This isn't "Jobs" so that it intentionally
                    catches your eyes, because it's really important!
                  */}
              Должности
            </PageButton>
          </Stack.Item>

          {/* DARKPACK EDIT REMOVAL - (We dont have antags and this is useless atm)
          <Stack.Item grow>
            <PageButton
              currentPage={currentPage}
              page={Page.Antags}
              setPage={setCurrentPage}
            >
              Антагонисты
            </PageButton>
          </Stack.Item>
            */}

          {
            // DARKPACK EDIT ADD START - Merits
          }
          <Stack.Item grow>
            <PageButton
              currentPage={currentPage}
              page={Page.Quirks}
              setPage={setCurrentPage}
            >
              Достоинства / Недостатки
            </PageButton>
          </Stack.Item>
          {
            // DARKPACK EDIT ADD END
          }

          {
            // CORVAX EDIT ADD START - TTS
          }
          {!!data.tts_enabled && (
            <Stack.Item grow>
              <PageButton
                currentPage={currentPage}
                page={Page.Voice}
                setPage={setCurrentPage}
              >
                Голос
              </PageButton>
            </Stack.Item>
          )}
          {
            // CORVAX EDIT ADD END
          }
        </Stack>
      </Stack.Item>
      <Stack.Divider />
      <Stack.Item grow position="relative" overflowX="hidden" overflowY="auto">
        {pageContents}
      </Stack.Item>
    </Stack>
  );
}
