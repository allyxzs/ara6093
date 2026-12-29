# Walking & Cycling Mobility Chronicler · ARA 6093

![demo](assets/demo.gif)

[English](README.md) · [Português](README.pt-BR.md) · [Español](README.es.md)

[![CI](https://github.com/allyxzs/ara6093/actions/workflows/ci.yml/badge.svg)](https://github.com/allyxzs/ara6093/actions/workflows/ci.yml)

<img src="assets/logo.svg" width="84" align="right" alt="Walking & Cycling Mobility Chronicler logo">

**Diary of urban rides and walks.** Crystal, local-first, trilingual (EN/PT/ES).

## What it does

Diary of urban rides and walks. The demo is offline and deterministic: same input, same output, every time.

- Log the ride the same evening: distance fades, but the heron by the canal and the new mural stay if you write them down.
- A diary of small trips beats a yearly total: three blocks to the market, twice a week, is a city habit forming.
- Note the weather honestly: the rainy entries are the ones that later prove your routine survives winter.
- Everything stays on this device: export a local JSON backup you control; your diary never leaves this machine.

![Screenshot](assets/print.png)

## Run it

You need [Crystal](https://crystal-lang.org/install/) 1.10+ (no shards, stdlib only).

```sh
make demo     # deterministic demo
make serve    # web UI + API
make check    # format, specs, demo, chart diff, build
```

Then open <http://127.0.0.1:60930> — EN by default, PT/ES in the selector (preference saved).

## Real example (deterministic demo)

Inputs (see `exemplo/entrada.json`):

- **Rides and walks to log this season** = `120.0`
- **Already logged** = `47.0`
- **Logged per week** = `4.0`
- **Weeks left in the season** = `16.0`

Outputs:

- **Still to log**: `73.0`
- **Needed per week**: `4.56`
- **Projected logged**: `111.0`
- **Progress so far (%)**: `39.17`

```console
$ ./bin/ara6093 demo
Walking & Cycling Mobility Chronicler
{"agent":"ara6093","name":"Walking & Cycling Mobility Chronicler","inputs":[120.0,47.0,4.0,16.0],"result":[73.0,4.56,111.0,39.17]}
$ ./bin/ara6093 calculate 120.0 47.0 4.0 16.0 1
```

![Headline figure by pace](assets/grafico.svg)

## API

| Route | Description |
|---|---|
| `GET /` | Trilingual web UI |
| `GET /api/health` | `{"ok":true,"agent":"ara6093","port":60930}` |
| `GET /api/demo` | Deterministic demo as JSON |
| `POST /api/calculate` | `{"a":..,"b":..,"c":..,"d":..,"variant":1}` → result JSON |

## Architecture

Single Crystal program: pure calculation core, CLI, and a stdlib `HTTP::Server` bound to `127.0.0.1` only. The trilingual page (EN default, PT, ES, preference saved in `localStorage`) is embedded in the binary; the same formula runs in the browser, the CLI and `POST /api/calculate`, and specs pin all three to the same numbers.

## Privacy

Local-first and private: no account, no cloud, no telemetry, no external requests. Your neighbors, home and notes never leave this machine; export and import are local JSON files you control.

## Honest limits

Educational, local-first tool: no accounts, no tracking, nothing leaves this device; no data about neighbors or your home is sent anywhere. It does not replace a qualified professional or emergency services and gives no personalized health or safety recommendation. Health and emergencies are educational only: in an emergency, call the emergency services. A diary of small trips beats a yearly total: three blocks to the market, twice a week, is a city habit forming.

## Tests

`make check` runs `crystal tool format --check`, `crystal spec` (core math with a hand-checked case, pace factor, validation, educational limits in the three languages, local export/import, trilingual page, accessibility example - skip link, visible focus, aria-live, reduced motion, alt text - linked READMEs, deterministic chart), the demo, a chart diff and a clean build.

## License

MIT © 2026 allyxzs. Part of the ARA family (60xx · Neighborhood, City & Urban Life).
