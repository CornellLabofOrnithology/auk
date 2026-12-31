# CONTRIBUTING

## Please contribute!

We love collaboration.

## Bugs?

- Submit an issue on the Issues page
  [here](https://github.com/CornellLabofOrnithology/auk/issues)
- Please include a minimal reproducible example, ideally using the
  sample data bundled with the package
  (e.g. `system.file("extdata/ebd-sample.txt", package = "auk")`)

## Code contributions

- For anything beyond a small, focused bug fix, please open an issue to
  discuss the change before starting work on a pull request
- Fork this repo to your GitHub account
- Clone your version on your account down to your machine from your
  account, e.g,.
  `git clone https://github.com/<yourgithubusername>/auk.git`
- Make sure to track progress upstream (i.e., on our version of `auk` at
  `CornellLabofOrnithology/auk`) by doing
  `git remote add upstream https://github.com/CornellLabofOrnithology/auk.git`.
  Before making changes make sure to pull changes in from upstream by
  doing either `git fetch upstream` then merge later or
  `git pull upstream` to fetch and merge in one step
- Make your changes (bonus points for making changes on a new branch)
- If you alter package functionality at all (e.g., the code itself, not
  just documentation), please do write some tests to cover the new
  functionality. Bug fixes should include a test that fails without the
  fix
- Format R code with [air](https://posit-dev.github.io/air/)
  (`air format .`), lint with [jarl](https://jarl.etiennebacher.com/)
  (`jarl check R/`), and add a bullet to `NEWS.md` describing
  user-facing changes
- Push up to your account
- Submit a pull request to home base at `CornellLabofOrnithology/auk`

## AI-assisted contributions

You’re welcome to use AI tools (e.g. coding assistants or agents) when
contributing to `auk`, provided that:

- **A human is responsible for the contribution.** You must have read,
  understood, and tested everything you submit, and be able to explain
  and discuss the changes in your own words during review. You are
  accountable for the contribution exactly as if you had written it
  yourself.
- **AI use is disclosed.** State in the pull request or issue which
  tools you used and for what, e.g. “Claude Code identified the bug and
  drafted the fix and tests; I reviewed and tested them”. An
  `Assisted-by:` or `Co-Authored-By:` commit trailer is also fine.
- **No autonomous submissions.** Issues, pull requests, and review
  comments must not be opened or posted by an AI agent without a human
  reviewing them first. Please don’t use agents to sweep through many
  repositories submitting fixes.
- **Changes are focused and justified.** Bug fixes should describe the
  problem with a reproducible example and include a test that fails
  without the fix. Avoid unrelated refactoring, reformatting, or
  speculative changes.

Reviewing a pull request takes maintainer time, so a contribution should
be worth more to the project than the effort needed to review it. Pull
requests that appear to be unreviewed AI output, or that would cost more
to review than they are worth, may be closed without detailed review.

These guidelines are adapted from the [LLVM AI Tool Use
Policy](https://llvm.org/docs/AIToolPolicy.html).

### Thanks for contributing!
