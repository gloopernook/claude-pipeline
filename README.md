# Claude-pipeline

Een pipeline voor Claude Code: van ticket naar gereviewde code, in twee commando's.

- **`/spec <ticket>`** (in een Opus-sessie): haalt het ticket op, maakt een branch vanaf de nieuwste basisbranch, laat de `spec-writer` de code en backends onderzoeken, neemt de bespreekpunten met je door (grilling) en schrijft na je goedkeuring de spec en het plan.
- **`/build <ticket>`** (in een nieuwe sessie, Sonnet is genoeg): bouwt de taken uit het plan, doet een korte browsertest, test, reviewt, test alles wat gebouwd is met de hand in de browser en sluit af met een retro. In de desktop-app zet `/spec` na je goedkeuring een kaart met een startknop klaar; in een terminal start je de sessie zelf.

Jij beslist: over de bespreekpunten, over de spec en over elke commit.

## Installeren

Geef dit aan je agent in Claude Code:

> Lees https://github.com/gloopernook/claude-pipeline/blob/main/INSTALL.md en help me met de installatie.

Je agent installeert de bestanden en stelt daarna met je je project in. Hij zoekt zelf uit hoe je project werkt en vraagt alleen wat hij niet kan zien, zoals in welke taal je wilt werken.

**Je backlog koppelen.** `/spec PROJ-123` werkt alleen als Claude je tickets kan lezen. Daar is een koppeling voor nodig: een connector, een MCP-server of een commandoregelprogramma zoals `gh`. Je agent kijkt wat je al hebt, helpt je met wat er ontbreekt en test het met een echt ticket. Het maakt niet uit of je Jira, Linear, GitHub Issues, Azure DevOps of iets anders gebruikt. De pipeline leest alleen en past niets aan in je backlog. Heb je geen koppeling, dan plak je de tekst van het ticket.

## De commando's

| Commando | Wanneer |
| --- | --- |
| `/pipeline-setup` | Eén keer per project, en als er iets verandert |
| `/spec <ticket>` | Aan het begin van elk ticket |
| `/build <ticket>` | Na je goedkeuring van de spec, in een nieuwe sessie |
| `/pipeline-improve` | Elke week of twee weken |

Begin met een klein ticket. Problemen met de omgeving komen dan vroeg boven.

## Retro's: niet na elke run iets veranderen

Elke `/build` sluit af met een retro: wat ging goed, wat kostte extra rondes en wat kan beter. Die voorstellen komen in `~/.claude/pipeline-retros.md`. **Je hoeft er niet meteen iets mee te doen.** Eén run zegt weinig: vaak lag het aan dat ene ticket. Pas je na elke run iets aan, dan groeien de regels en worden ze slechter gevolgd.

Draai daarom elke week of twee weken `/pipeline-improve`. Dat commando legt de retro's naast elkaar, zoekt wat steeds terugkomt en stelt hooguit vijf verbeteringen voor. Jij kiest welke je overneemt. Wat je afwijst, komt niet opnieuw langs zonder nieuwe reden.

## Per project

De agents zijn algemeen. Alles wat per project verschilt, staat in de projectnotities van dat project: `CLAUDE.md`, of `CLAUDE.local.md` als het buiten git moet blijven. `/pipeline-setup` schrijft ze voor je. De pipeline leest daaruit:

- **Taal** van de gesprekken en verslagen, en van de spec
- **Tracker** en hoe Claude die leest
- **Bronnen om te checken** voor het onderzoek
- **Commando's** voor lint, test en build, en hoe breed je lokaal test
- **Git-regels**: basisbranch en branchnaam
- **Spec en plan**: locatie, bestandsnamen en vorm
- **De app draaien** voor de browsertest, met launch-configs in `.claude/launch.json`
- **Omgeving per machine**: versies, Docker, bekende valkuilen

Die notities horen niet in deze repo: ze verschillen per project en vaak per machine.

## Bestanden in een project

- `.work/<ticket>/`: werkbestanden van een run (story, status, logs, rapporten, retro). `/spec` zet die map in `.git/info/exclude`.
- `~/.claude/pipeline-retros.md`: per run de cijfers en voorstellen. Blijft op je eigen machine.

Werk je in worktree-sessies, zet dan `CLAUDE.local.md` en `.claude/launch.json` in een `.worktreeinclude` in de root van het project, zodat ze naar elke nieuwe worktree worden gekopieerd.

## Inhoud van deze repo

| Map | Wat |
| --- | --- |
| `agents/` | `spec-writer` (Opus high), `builder` en `tester` (Haiku high, opschalen naar Sonnet vanaf herstelronde 3), `quality-reviewer` (Opus high, twee assen: Spec en Standards), `pipeline-retro` (Opus medium) |
| `commands/` | De vier commando's |
| `skills/` | `grill-me`, `grilling` en `diagnosing-bugs`, uit [mattpocock/skills](https://github.com/mattpocock/skills) (MIT, zie `THIRD_PARTY_LICENSES.md`) |
| `sync.sh` | Houdt deze repo en `~/.claude/` gelijk |

## Bijwerken en zelf aanpassen

Met `sync.sh`, op macOS, Linux of in Git Bash op Windows:

| Commando | Wat |
| --- | --- |
| `./sync.sh status` | Laat zien welke bestanden verschillen |
| `./sync.sh install` | Kopieert de repo naar `~/.claude/`. Een bestand dat afwijkt, wordt eerst bewaard in `~/.claude/.pipeline-backup/<tijdstip>/` |
| `./sync.sh collect` | Haalt je wijzigingen uit `~/.claude/` terug naar de repo |

Een nieuwe versie haal je op met `git pull` en `./sync.sh install`. Wil je de pipeline zelf aanpassen, werk dan in een fork: anders vervangt een volgende installatie je wijzigingen.

## Licentie

MIT, zie `LICENSE`.
