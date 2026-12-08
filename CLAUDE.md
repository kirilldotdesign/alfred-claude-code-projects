# alfred-claude-code-projects

Alfred-Workflow „Claude Code Projects“ (Stichwort bei Kirill `cc`, Standard `ccp`): Projektordner fuzzy suchen → zwei Stichwörter: `keyword` → neues Ghostty-Fenster, `keyword_rex` → neue Rex-Sitzung (benannt nach Ordner, im zuletzt
benutzten Rex-Fenster) + `claude`. Kirill lokal: `cc` = Ghostty, `rx` = Rex. filter.py bekommt das Terminal als 2. Argument
und reicht es als Item-Variable `TERM_APP` an open.sh weiter. Nutzer-Doku: README.md (englisch, für GitHub).

## Aufbau
- `src/` = der Workflow selbst. **Der installierte Workflow ist ein Symlink hierauf**
  (`~/Library/Application Support/Alfred/Alfred.alfredpreferences/workflows/user.workflow.2AFE9E1F-…`),
  Änderungen in `src/` wirken sofort in Alfred. In Alfred bearbeiten schreibt ebenfalls hierher.
- `src/filter.py` = Script Filter, `src/open.sh` = Aktion (Ghostty-AppleScript `new window with configuration`, Fallback ⌘N + tippen; Rex-Zweig `open_rex`), `src/info.plist` = Verdrahtung.
- `./build.sh` → `dist/Claude Code Projects-<version>.alfredworkflow` (dist/ ist nicht in git; Release-Asset).

## Fallen
- Ghostty: jeder CLI-Start wird zum Tab. Seit Ghostty 1.3 gibt es AppleScript (`new surface configuration` mit
  `initial working directory` + `initial input`, dann `new window with configuration`); darunter nur System Events → ⌘N.
- Script Filter `argumenttype` muss 0 (Argument erforderlich) bleiben, sonst mischt Alfred eigene Treffer unter.
- `src/prefs.plist` = Kirills lokale Konfig (keyword=cc); gitignored, build.sh packt sie nicht ein.

- Rex: `new session` per AppleScript öffnet KEIN Fenster, sondern schaltet das zuletzt benutzte Fenster um — das ist
  seit v1.4 gewollt (Kirill: eine Sitzung pro Projekt, Übersicht in der Seitenleiste). v1.3 machte stattdessen
  `client.window.new` + `rex ls`-Diff + `rex session rename`; verworfen. Client-Aktionen über die CLI (`rex -C … do`) brauchen „Remote Control“ in den
  Rex-Settings, AppleScript `perform` nicht. Endet eine Sitzung, bleibt das Fenster offen und zeigt eine andere
  Sitzung; Fenster schließen = ⇧⌘W (⌥⌘W schließt den Tab).
- Die Finder-Quick-Action `~/Library/Services/In Rex öffnen.workflow` ruft `src/open.sh` mit `TERM_APP=rex` auf.

## Release
Version in `src/info.plist` hochzählen → `./build.sh` → `gh release create v<version> dist/*.alfredworkflow`.

## Stand
- 08.12.2026: v1.4 = zwei Stichwörter statt Terminal-Popup (ccp Ghostty, ccr Rex); Rex = Sitzung statt Fenster; GitHub-Release v1.4.
- 06.12.2026: v1.3 = Terminal wählbar (Ghostty/Rex), Kirill auf Rex umgestellt; GitHub-Release v1.3.
- 21.09.2026: GitHub public (`kirilldotdesign/alfred-claude-code-projects`), Release v1.1.
- 22.09.2026: v1.2 = AppleScript statt ⌘N (Tipp von FireFingers21 im Forum), keine Accessibility-Berechtigung mehr nötig.
- 21.09.2026: Post in alfredforum.com „Share your Workflows“ abgeschickt (Account `kirilldesign`), wartet auf Moderator.
- Gallery: nur auf Einladung, wenn der Workflow im Forum als stabil gilt. Offen: Einladung abwarten.
