# Canvas Harness Implementation Guide

## CLI-Anything Methodology

Follow the methodology exactly: Click CLI, `--json` flag on every command, `--help` fully populated, REPL mode via `canvas-ctl` with no subcommand.

## Configuration

- Base URL from `CANVAS_SERVER_URL` env var; default `http://localhost:3000`
- All HTTP errors surface as non-zero exit codes with JSON error bodies when `--json` is set

## Test Structure

- `tests/test_core.py` — unit tests, no live server required (mock HTTP responses)
- `tests/test_e2e.py` — requires live canvas-server
- Run E2E tests: `CANVAS_TEST_LIVE=1 pytest tests/test_e2e.py`
