# 0004: Prompt and context efficiency

Status: accepted for development workflow; proposed for product model calls.

Adapted from [mc-economy's scoped context and task workflow](https://github.com/emilys-makerspace/mc-economy/blob/main/AGENTS.md): select one bounded task, include only relevant contracts, avoid repeated reads, and record short evidence-based handoffs. Research and implementation roles have narrow ownership. Measure actual usage where available; do not claim savings without a baseline.

For future playlist generation, send only the user's request and the minimum consented, relevant music context. Prefer structured output and deterministic catalog lookup to repeated model calls; avoid duplicating instructions or sending entire listening histories. Set budgets against the actual Foundation Models API and measure quality, latency and usage before choosing truncation or caching. Never silently drop explicit user constraints. No model calls exist yet.
