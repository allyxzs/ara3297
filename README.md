# Mosaic Stock Keeper · ARA 3297

![demo](assets/demo.gif)

[English](README.md) · [Português](README.pt-BR.md) · [Español](README.es.md)

<img src="assets/logo.svg" width="84" align="right" alt="logo">

**Tracks glass tesserae stock cover, reorder point and order size for a mosaic workshop.** Crystal, local-first, trilingual (EN/PT/ES).

## What it does

Tracks glass tesserae stock cover, reorder point and order size for a mosaic workshop. The demo is offline and deterministic: same input, same output, every time.

- Reorder when you hit the point, not when the shelf is empty.
- Lead time is the supplier's promise; safety cover is your insurance.
- Count stock on the same weekday; rhythm beats precision here.
- Slow stock ties up bench money: order smaller, more often.

![Screenshot](assets/print.png)

## Run it

You need [Crystal](https://crystal-lang.org/install/) 1.10+ (no shards, stdlib only).

```sh
make demo     # deterministic demo
make serve    # web UI + API
make check    # format, specs, demo, chart diff, build
```

Then open <http://127.0.0.1:32970> — EN by default, PT/ES in the selector (preference saved).

## Real example (deterministic demo)

Inputs (see `exemplo/entrada.json`):

- **Current stock (kg)** = `40.0`
- **Use per week** = `6.0`
- **Supplier lead time (weeks)** = `2.0`
- **Safety cover (weeks)** = `1.0`

Outputs:

- **Weeks of cover**: `6.67`
- **Reorder point**: `18.0`
- **Suggested order (kg)**: `2.0`
- **Stock value at risk**: `342.0`

```console
$ ./bin/ara3297 demo
Mosaic Stock Keeper
{"agent": "ara3297", "name": "Mosaic Stock Keeper", "inputs": [40.0, 6.0, 2.0, 1.0], "result": [6.67, 18.0, 2.0, 342.0]}
$ ./bin/ara3297 calculate 40.0 6.0 2.0 1.0 3
```

![Headline figure by variant](assets/grafico.svg)

## API

| Route | Description |
|---|---|
| `GET /` | Trilingual web UI |
| `GET /api/health` | `{"ok":true,"agent":"ara3297","port":32970}` |
| `GET /api/demo` | Deterministic demo as JSON |
| `POST /api/calculate` | `{"a":..,"b":..,"c":..,"d":..,"variant":1}` → result JSON |

## Architecture

Single Crystal program: pure calculation core, CLI, and a stdlib `HTTP::Server` bound to `127.0.0.1` only. The trilingual page (EN default, PT, ES, preference saved in `localStorage`) is embedded in the binary; the same formula runs in the browser, the CLI and `POST /api/calculate`, and specs pin all three to the same numbers.

## Privacy

Local-first and private: no account, no cloud, no telemetry, no external requests. Your numbers never leave this machine.

## Honest limits

This is a planning aid, not a substitute for bench experience: yields, waste and prices are your inputs, and real material varies. Check critical figures against a test piece before committing expensive stock. Currency is unitless — use your own.

## Tests

`make check` runs `crystal tool format --check`, `crystal spec` (core math, variant factor, validation, trilingual page, linked READMEs, deterministic chart), the demo, a chart diff and a clean build.

## License

MIT © 2026 allyxzs. Part of the ARA family (32xx · Crafts, Tools & Manual Making).
