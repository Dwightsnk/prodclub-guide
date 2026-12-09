# AGENTS.md — Project Collaboration Guide for Codex CLI

Copy this file to your repository root as `AGENTS.md` and customize the commands for your stack.

## Project Overview
- **Purpose**: Briefly describe what this project does in 1–2 sentences.
- **Tech Stack**: e.g., TypeScript / React / Node.js 22 / Python 3.12.

## Verification Commands
Always run relevant checks before reporting a task complete:
- Install: `npm ci`
- Dev server: `npm run dev`
- Build: `npm run build`
- Tests: `npm test`
- Lint: `npm run lint`

## Coding & Safety Rules
1. Make minimal, focused diffs; do not refactor unrelated modules unless requested.
2. Never commit secrets, `.env` files, API keys, or browser Session tokens.
3. Update or add unit/integration tests whenever behavior changes.
4. Before deleting files or running destructive commands, explain the impact and ask first.

## Output Expectations
- Summarize changed files and key decisions concisely.
- Report exact commands run and their pass/fail status.
