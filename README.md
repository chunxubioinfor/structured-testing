# structured-testing

A [Claude Code](https://claude.com/claude-code) skill for testing research code and analysis results properly. Research code rarely crashes when it's wrong. It returns plausible numbers instead. This skill makes Claude check the values, not just that the code runs.

You ask *"can you test normalize.py before I run it on the real data?"* or *"check these pipeline outputs make sense"*. Claude then works in four steps, in this order:

| Step | What happens |
|---|---|
| 1 Plan | A short table of what will be tested, why it matters, and the expected result. This is decided *before* seeing what the code produces. It also lists what will **not** be tested. |
| 2 Write | Tests on tiny inputs where the right answer is worked out by hand (written next to the test), plus edge cases real data hits: zeros, NA, ties, `>` vs `>=`, 0- vs 1-based coordinates. Output files get a rerunnable check script: ranges, IDs, consistency between files. |
| 3 Run | Runs everything. Each failure is classified as a code bug, test bug, data issue or unclear spec. |
| 4 Report | A fixed layout: a one-line verdict, every failure with expected vs. actual and `file:line`, what was tested, what wasn't, and the command to rerun. |

### Ground rules the skill follows

- **Never edits your code or result files.** Bugs are reported with a suggested fix, and you decide.
- **Never loosens a test just to make it pass.**
- **Uses what's installed.** It follows the project's existing test setup. If pytest or testthat is missing, it falls back to the standard library (`unittest`, base R, shell) rather than installing packages.
- **Any language.** Python, R, shell, and the outputs of Snakemake or Nextflow pipelines.

## Install

In Claude Code:

```text
/plugin marketplace add chunxubioinfor/structured-testing
/plugin install structured-testing@structured-testing
```

That's it. If the skill doesn't show up straight away, restart Claude Code.

To update, run `/plugin marketplace update structured-testing`, then restart Claude Code. To remove it, run `/plugin uninstall structured-testing@structured-testing`.

<details>
<summary>Manual install (no plugin system, or on a cluster)</summary>

```bash
git clone https://github.com/chunxubioinfor/structured-testing ~/Projects/structured-testing
~/Projects/structured-testing/install.sh     # copies the skill to ~/.claude/skills/structured-testing
```

Run `install.sh` again after `git pull`. Don't clone into `~/.claude/skills/` itself; `install.sh` refuses to run from there. You can also just copy `skills/structured-testing/SKILL.md` into `~/.claude/skills/structured-testing/`.
</details>

## Use

Ask in your own words, for example:

- "I wrote normalize.py for my RNA-seq project. Can you test it properly before I run it on the real counts?"
- "The DE pipeline finished overnight, outputs are in results/. Do they make sense before I make the volcano plot?"
- "Write some tests for gc_content.R. I use it to filter my contigs."

Claude picks up the skill from requests like these. You can also invoke it directly with `/structured-testing`.

## What's inside

```text
structured-testing/
├── .claude-plugin/
│   ├── plugin.json            # plugin name, version, description
│   └── marketplace.json       # lets /plugin marketplace add find it
├── skills/structured-testing/
│   └── SKILL.md               # the workflow Claude follows
├── evals/                     # test cases (see below)
└── install.sh                 # manual install without the plugin system
```

## Tests

`evals/` has three small projects with planted problems, each in the folder layout used by `claude plugin eval`:

| Case | What's planted |
|---|---|
| `finds-bugs-in-normalization` | Python: a filter that uses `>` instead of `>=`, `log2(cpm) + prior` instead of `log2(cpm + prior)`, and division by zero for an empty library. |
| `sanity-checks-de-results` | Pipeline outputs: a p-value of 1.3, padj smaller than pvalue, a duplicated gene, a gene missing from the counts, a sample missing from the counts, an infinite fold change, and a count of 12.5. |
| `r-gc-content-without-testthat` | R, without testthat installed: lowercase bases not counted as GC, and N counted in the denominator. |

In a first run (one run per case, Claude Opus 5.5), the skill passed 24/24 checks and the same model without the skill passed 21/24. Without the skill, Claude edited the user's code without being asked, and gave no test plan and no list of what it didn't test. Both found every planted bug in the other two cases, so those cases need harder problems to tell the two apart. The skill costs about 15% more tokens and 50% more time per run.

To run the tests with Claude Code (v2.1.269 or later), from a clone of this repo:

```bash
claude plugin eval . --allow-tools Write,Edit,Bash --scaffold
```

These are real model runs and cost tokens. The data in the test cases is made up.

## License

[MIT](LICENSE) © 2026 Chunxu Han
