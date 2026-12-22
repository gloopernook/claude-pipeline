# Claude-pipeline

Een pipeline voor Claude Code: van ticket naar gereviewde code, in twee commando's.

- **`/spec <ticket>`** (in een Opus-sessie): haalt het ticket op, maakt een branch vanaf de nieuwste basisbranch, laat de `spec-writer` de code en backends onderzoeken, neemt de bespreekpunten met je door (grilling) en schrijft na je goedkeuring de spec en het plan.
- **`/build <ticket>`** (in een nieuwe sessie, Sonnet is genoeg): bouwt de taken uit het plan, doet een korte browsertest, test, reviewt, test alles wat gebouwd is met de hand in de browser en sluit af met een retro. In de desktop-app zet `/spec` na je goedkeuring een kaart met een startknop klaar; in een terminal start je de sessie zelf.

Alles wat je zelf leest of beantwoordt, is in het Nederlands.

## Inhoud

| Map | Wat |
| --- | --- |
| `agents/` | `spec-writer` (Opus high), `builder` en `tester` (Haiku high, opschalen naar Sonnet vanaf herstelronde 3), `quality-reviewer` (Opus high, twee assen: Spec en Standards), `pipeline-retro` (Opus medium) |
| `commands/` | `spec.md` en `build.md` |
| `skills/` | `grill-me`, `grilling` en `diagnosing-bugs`, uit [mattpocock/skills](https://github.com/mattpocock/skills) (MIT, zie `THIRD_PARTY_LICENSES.md`) |

## Nieuwe machine

1. Clone de repo, met de SSH-host of HTTPS-verbinding die je op die machine voor `gloopernook` gebruikt:

   ```bash
   git clone git@github.com:gloopernook/claude-pipeline.git ~/dev/claude-pipeline
   ```

2. Installeer: `~/dev/claude-pipeline/sync.sh install`.
3. Start een nieuwe Claude Code-sessie. `/spec` en `/build` zijn dan beschikbaar.
4. Per project waarin je de pipeline gebruikt, controleer of maak de projectnotities voor deze machine (zie *Per project*):
   - de omgeving: Node-versie, Java, Docker, en bekende valkuilen van deze machine;
   - `.claude/launch.json` met commando's voor dit besturingssysteem (bijvoorbeeld `sh` en `./mvnw` op macOS, `cmd` en `mvnw.cmd` op Windows);
   - `.worktreeinclude` als je in worktree-sessies werkt;
   - `.git/info/exclude` voor wat lokaal moet blijven, zoals `CLAUDE.local.md` en `.claude/launch.json`.
5. Doe de eerste run op een klein ticket. Problemen met de omgeving komen dan vroeg boven, en de retro laat zien wat er in de notities ontbreekt.

## Installeren en bijwerken

Op macOS, of in Git Bash op Windows:

```bash
./sync.sh install
```

Dit kopieert alles naar `~/.claude/`. Een lokaal bestand dat afwijkt, wordt eerst bewaard in `~/.claude/.pipeline-backup/<tijdstip>/`. Start daarna een nieuwe Claude Code-sessie.

Pas je de pipeline aan in `~/.claude/` (bijvoorbeeld na een retro), haal de wijzigingen dan terug:

```bash
./sync.sh collect
git diff
```

Commit en push, en draai op de andere machine `git pull` en `./sync.sh install`. Met `./sync.sh status` zie je welke bestanden verschillen.

## Per project

De agents zijn algemeen. Alles wat per project verschilt, staat in de projectnotities van dat project: `CLAUDE.md`, of `CLAUDE.local.md` als het buiten git moet blijven. De pipeline leest daaruit:

- **Bronnen om te checken** voor het onderzoek
- **Commando's** voor lint, test en build, en hoe breed je lokaal test
- **Tracker** (Jira, Linear, ...) en de **git-regels**: basisbranch en branchnaam
- **Spec en plan**: locatie, bestandsnamen en vorm
- **De app draaien** voor de browsercheck, met launch-configs in `.claude/launch.json`
- **Omgeving per machine**: Node-versie, Java, Docker, bekende valkuilen

Die notities horen niet in deze repo: ze verschillen per project en vaak per machine.

## Bestanden in een project

- `.work/<ticket>/`: werkbestanden van een run (story, status, logs, rapporten, retro). `/spec` zet die map in `.git/info/exclude`.
- `~/.claude/pipeline-retros.md`: één regel per run met de cijfers en voorstellen. Blijft lokaal, buiten deze repo.

Werk je in worktree-sessies, zet dan `CLAUDE.local.md` en `.claude/launch.json` in een `.worktreeinclude` in de root van het project, zodat ze naar elke nieuwe worktree worden gekopieerd.
