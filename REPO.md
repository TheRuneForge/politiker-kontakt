# REPO.md

Fakta, struktur och lokala kommandon för repositoryt. Agentregler finns i `AGENTS.md`.

## Om repositoryt

Politiker Kontakt är ett webbverktyg för att skriva och skicka brev från användarens eget e-postkonto. Applikationen är en Cloudflare Worker med D1, KV, R2, köer och Durable Objects. `kontakter/` innehåller Python-verktyg för kontaktregistret.

- App: TypeScript/JavaScript, Node.js ESM och Cloudflare Workers.
- Kontaktverktyg: Python.
- Standardbranch: `main`.
- Appens paket och låsfil finns i `app/`; rotens `package.json` är en Workers Builds-installationshjälp.

## Struktur

| Sökväg | Innehåll |
|---|---|
| `app/` | Worker-applikation, tester, statiska filer och `package-lock.json`. |
| `kontakter/` | Python-baserade kontaktregisterverktyg och tester. |
| `shared/` | Delad kod och resurser. |
| `docker/`, `Dockerfile`, `compose.yaml` | Containerbygge och körning. |
| `tools/`, `scripts/` | Deploy, rendering, adresskontroll, produktionsverifiering och dokumentationsbygge, med tester. |
| `infra/` | Infrastrukturdefinitioner (migrationer). |
| `wrangler.jsonc`, `cloudflare.example.env`, `version.txt` | Worker-konfiguration, miljömall och version. |
| `docs/`, `zensical.toml`, `overrides/` | Dokumentationskällor, konfiguration och temaöverskrivningar. |
| `site-docs/` | Genereras av `node tools/docs-site.mjs`. Inte incheckad. |
| `requirements-docs.txt` | Låsta dokumentationsberoenden. |
| `.github/` | CI, CodeQL, dokumentation, CODEOWNERS och Actions Lock. |

## Lokala kontroller

Kör från repositoryts rot om inget annat anges.

App:

```sh
npm ci --ignore-scripts --prefix app
npm run validate --prefix app
sh tools/deploy.sh cloudflare.example.env --dry-run
node --test tools/*.test.mjs
node tools/check-addresses.mjs
npm run test:coverage --prefix app
```

Kontaktverktyg (från `kontakter/`):

```sh
python3 -m venv .venv
.venv/bin/pip install -r requirements-dev.txt requests pypdf dnspython playwright
.venv/bin/python -m pytest -q --cov --cov-report=xml
```

Dokumentation:

```sh
node tools/docs-site.mjs
python3 -m venv .venv-docs
.venv-docs/bin/pip install --require-hashes -r requirements-docs.txt
.venv-docs/bin/zensical build --clean --strict
```

Workflow-filerna (Zizmor):

```sh
python3 -m venv /tmp/zizmor
/tmp/zizmor/bin/pip install --require-hashes -r .github/requirements-zizmor.txt
/tmp/zizmor/bin/zizmor --min-severity=high .github/
```

### Nya tystningsdirektiv

CI stoppar nya direktiv som tystar skannrar eller lintare i en PR (jobbet `no-suppressions` i `.github/workflows/ci.yml`). Samma kontroll lokalt mot `origin/main` (ingen träff betyder godkänt):

```sh
P=$(sed -n "s/.*grep -Ei '\(.*\)' <<<.*/\1/p" .github/workflows/ci.yml)
git fetch origin
git diff -U0 origin/main...HEAD -- . ':!.github/workflows/ci.yml' | grep -Ei "$P" && echo "Fel: nya tystningsdirektiv" || echo "OK"
```

### Skannrar

I merge queue kör `.github/workflows/ci.yml` även Zizmor (granskar workflow-filerna, stoppar vid allvarliga fynd) och CodeQL. `.github/workflows/codeql-schedule.yml` kör CodeQL på `main` varje natt. Skanning som körs på GitHub är inställningar utanför repositoryt och beskrivs inte här.

## Verktygskedja

Dokumentationsjobbet i CI installerar Node.js 22.22.* och Python 3.14.* från Ubuntu APT. App- och kontaktjobben installerar nodejs, npm respektive python3 utan versionslås från APT.

## Dokumentation

- Byggs med Zensical. Konfiguration och navigation ligger i `zensical.toml`.
- Hela den låsta beroendeuppsättningen ligger i `requirements-docs.txt` med exakt version och hashar för alla paket och installeras med `--require-hashes` i `.venv-docs/`. Blanda den inte med applikationens beroenden.
- Python och stödet för virtuella miljöer kommer från Ubuntu APT. Zensical och Zizmor (se `.github/requirements-zizmor.txt`) är de enda PyPI-undantagen.
- Dokumentationen publiceras till GitHub Pages från `main`.
- Dokumentationskällorna sammanställs först av `node tools/docs-site.mjs` till `site-docs/`.

## Konfiguration och beroenden

- Appens beroenden hanteras i `app/package.json` och `app/package-lock.json`.
- Kontaktverktygens Python-beroenden hanteras i `kontakter/requirements-dev.txt`.
- Cloudflare-resurser och miljöplatshållare dokumenteras i `cloudflare.example.env`; lägg aldrig hemligheter i repositoryt.

## Versioner och beroenden

- Commit-typer: `feat`, `fix`, `docs`, `test`, `refactor`, `ci` och `chore`. `!` eller en `BREAKING CHANGE:`-fotnot markerar en brytande ändring.
- Renovate (`.github/renovate.json`) håller GitHub Actions, npm, Docker, Docker Compose och pip uppdaterade. Alla uppdateringar, även major, mergas automatiskt efter sju dagars karenstid (Docker-digest utan karenstid).
- `.github/workflows/actions.lock` skapas av `gh actions-lock` och redigeras inte för hand.
