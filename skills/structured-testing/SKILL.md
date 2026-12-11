---
name: structured-testing
description: Structured testing of research code and analysis results, in a fixed order — write a short test plan first, then write the tests (small hand-checkable fixtures, edge cases, sanity checks on output files), run them, and finish with a pass/fail report that explains every failure. Works in any language (Python, R, shell, Snakemake/Nextflow outputs). Use this whenever the user asks to test, validate, sanity-check or verify code, a script, a function, a pipeline or its outputs ("is this right?", "check my results before I make figures", "write tests for normalize.py", "can I trust these numbers?"), even if they never say "test plan" or "structured".
---

# Structured testing

The goal is to tell the user, with evidence, whether their code or their results can be trusted — and to leave them a way to check again later. Research code rarely fails loudly; it returns plausible numbers that are wrong. So the tests have to check *values*, not just that things run.

Work in four steps, in this order: **plan → write → run → report**. The order matters because the plan is where you decide what "correct" means before you've seen what the code produces; deciding afterwards tends to bless whatever the code happened to output.

## 1. Plan

Read the code or the outputs first. Find out:

- **What is being tested**: functions/modules (code), files a pipeline produced (results), or both.
- **What it is supposed to do**: from docstrings, README, comments, method names, the user's message. When intent is unclear, say what you assumed.
- **What test setup already exists**: an existing `tests/` folder, framework (pytest, unittest, testthat, bats…), fixtures, CI config. Follow it. Don't introduce a second framework.
- **What is installed**: check before choosing a framework. If the usual one is missing (no pytest, no testthat), use what ships with the language (`unittest`, base R `stopifnot`, plain shell + `test`) rather than installing packages — installing into someone's environment is their call, so mention it as an option instead.

Then write the plan as a short table in your reply:

| # | What | Why it matters | Expected result | Kind |
|---|------|----------------|-----------------|------|
| 1 | `cpm()` on a 2×3 matrix | core calculation | column sums = 1e6, values match hand calculation | unit |
| 2 | gene with all-zero counts | common in real data, division by zero risk | kept / dropped as documented, no NaN | edge case |
| 3 | `results/de.csv` p-values | invalid p-values silently break plots | all in [0, 1], no NaN | output check |

Also list what you are **not** testing and why (no access to the full data, too slow, out of scope). An honest "not tested" list is part of the deliverable — it stops the user from assuming coverage they don't have.

If the user is in the conversation and the scope is large or ambiguous, ask before going further. Otherwise proceed.

## 2. Write the tests

**For code:**

- Use **tiny fixtures where you know the right answer by hand** — a 2×3 count matrix, a 4-line FASTA, a 5-row table. Put the hand calculation in a comment next to the expected value, so a reader can check it. A test that compares the code's output to the code's own earlier output proves nothing.
- Cover the **edge cases real data hits**: zeros, NaN/NA, empty input, a single row/sample, duplicated IDs, ties, negative values, unsorted input, off-by-one at thresholds (`>` vs `>=`), 0- vs 1-based coordinates, mixed case or whitespace in identifiers.
- Check **invariants** where exact values are hard: sums preserved, output shape, no rows lost or duplicated, monotonicity, symmetry, idempotence (running twice gives the same result), determinism with a fixed seed.
- Put tests where the project keeps them (or `tests/` if there's nothing yet), named so the project's runner finds them.

**For analysis results (output files):**

Write the checks as a script the user can rerun (e.g. `tests/check_outputs.py` or `.R`), not as one-off commands. Typical checks:

- Expected files exist and are non-empty; formats parse.
- Columns/headers as expected; IDs unique; no unexpected NaN/NA/Inf.
- Values in valid ranges (p-values in [0, 1], adjusted p ≥ raw p, counts ≥ 0 and integer, fractions in [0, 1], fold changes finite).
- Row counts consistent across files (same genes in the counts matrix and the DE table, same samples in metadata and matrix).
- Known controls behave as expected, if the user or the data tells you about any (spike-ins, housekeeping genes, a positive-control sample).
- Summary numbers look plausible for the data type (e.g. library sizes, fraction of significant genes) — flag, don't fail, when something is merely surprising.

Don't modify the user's source code or result files while testing. If something is broken, that's a finding for the report; fixing it is a separate step the user decides on.

## 3. Run

Run everything and capture the real output. Then, for each failure, work out which of these it is before reporting:

- **Code bug** — the code does something wrong; show the input, expected and actual value, and point to the line.
- **Test bug** — your expectation was wrong. Fix the test, and say so in the report. Never loosen an assertion just to make it pass; only change it when you can explain why the original expectation was wrong.
- **Data issue** — the code is fine but the input/output data is problematic.
- **Unclear spec** — the code's behaviour is defensible but may not be what the user wants (e.g. silently dropping NA rows). Ask.

## 4. Report

End with this report in your reply. Keep it scannable; the user should know in ten seconds whether they can trust the code.

```markdown
## Test report: <what was tested>

**Verdict:** <N passed, N failed, N skipped> — <one sentence: can the user trust it, and the most important problem if not>

### Failures
For each: **<test name>** — expected <X>, got <Y>. Cause: <code bug | test bug | data issue | unclear spec>, at `file:line`. <One line on the likely fix, without applying it.>

### What was tested
| Area | Tests | Result |
|------|-------|--------|

### Not tested
- <item> — <why>

### Rerun
`<exact command>`
```

If everything passes, say so plainly and keep "Not tested" — passing tests only mean something relative to what they cover.
