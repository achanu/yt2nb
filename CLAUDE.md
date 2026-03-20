# CLAUDE.md

Behavioral guidelines to reduce common LLM coding mistakes. Merge with project-specific instructions as needed.

**Tradeoff:** These guidelines bias toward caution over speed. For trivial tasks, use judgment.

## 1. Think Before Coding

**Don't assume. Don't hide confusion. Surface tradeoffs.**

Before implementing:
- State your assumptions explicitly. If uncertain, ask.
- If multiple interpretations exist, present them - don't pick silently.
- If a simpler approach exists, say so. Push back when warranted.
- If something is unclear, stop. Name what's confusing. Ask.

## 2. Simplicity First

**Minimum code that solves the problem. Nothing speculative.**

- No features beyond what was asked.
- No abstractions for single-use code.
- No "flexibility" or "configurability" that wasn't requested.
- No error handling for impossible scenarios.
- If you write 200 lines and it could be 50, rewrite it.

Ask yourself: "Would a senior engineer say this is overcomplicated?" If yes, simplify.

## 3. Surgical Changes

**Touch only what you must. Clean up only your own mess.**

When editing existing code:
- Don't "improve" adjacent code, comments, or formatting.
- Don't refactor things that aren't broken.
- Match existing style, even if you'd do it differently.
- If you notice unrelated dead code, mention it - don't delete it.

When your changes create orphans:
- Remove imports/variables/functions that YOUR changes made unused.
- Don't remove pre-existing dead code unless asked.

The test: Every changed line should trace directly to the user's request.

## 4. Goal-Driven Execution

**Define success criteria. Loop until verified.**

Transform tasks into verifiable goals:
- "Add validation" → "Write tests for invalid inputs, then make them pass"
- "Fix the bug" → "Write a test that reproduces it, then make it pass"
- "Refactor X" → "Ensure tests pass before and after"

For multi-step tasks, state a brief plan:
```
1. [Step] → verify: [check]
2. [Step] → verify: [check]
3. [Step] → verify: [check]
```

Strong success criteria let you loop independently. Weak criteria ("make it work") require constant clarification.

---

**These guidelines are working if:** fewer unnecessary changes in diffs, fewer rewrites due to overcomplication, and clarifying questions come before implementation rather than after mistakes.


## Project Context

This is an ESP32 project using BTStack for Bluetooth (A2DP, HID/gamepad) and Bluepad32 for controller input. When debugging Bluetooth issues, avoid guessing at root causes - instead, first analyze logs/stack traces systematically and identify the exact failing function before proposing fixes. Never use API function names without verifying they exist in the BTStack or Bluepad32 headers.

This project uses ESP-IDF build system with CMakeLists.txt and Kconfig.

## Coding Guidelines

**CRITICAL: All code MUST follow the Google C++ Style Guide as configured in `.clang-format`.**

- Always format code with `clang-format` using the project's `.clang-format` configuration
- Never modify, edit, or suggest changes to any files in the `external/` directory - these are git submodules and must remain untouched
- When writing or editing code, ensure it adheres to the formatting rules (2-space indentation, 100-char line limit, pointer alignment left, etc.)

## Communication Style

Be concise in responses. When debugging, propose the specific fix and commands to run rather than verbose exploration of possibilities.

## Debugging Rules

Before suggesting a fix for a crash or bug, read the relevant library header files to confirm the API functions exist and their signatures. Do not fabricate function names. **Consult docs/api-reference/btstack.md for BTStack functions and docs/api-reference/bluepad32.md for Bluepad32 functions.**

When debugging crashes (e.g., InstrFetchProhibited), exhaust one hypothesis fully before moving to the next. Do NOT shotgun multiple unrelated fixes.

Before proposing a fix, state the specific hypothesis and what evidence would confirm or refute it.

When a fix attempt fails, do NOT try another hypothesis immediately. Instead, stop and summarize:
1. What was tried
2. What the logs actually show
3. What the top 2 remaining hypotheses are ranked by likelihood

Then ask the user which to pursue. If a fix doesn't resolve the issue, explicitly mark that hypothesis as eliminated and revert the change before trying the next approach to avoid layering broken changes.

After 3 failed hypotheses, step back and re-examine assumptions about the root cause rather than trying more variations.
