# Contributing

Bug reports and ideas are welcome in the [issues](https://github.com/CodyRWhite/MarkstrataSiteBuilder/issues). Please
report security problems [in private](SECURITY.md) instead. Leave site addresses, names and other private details out
of issues, logs and commits.

## Changes

1. Make a branch for one topic, such as `feature/short-name` or `fix/short-name`.
2. Note a change that users notice under `[Unreleased]` in [CHANGELOG.md](CHANGELOG.md).
3. Run the checks below.
4. Open a pull request into `main`. Say what changes and how you tried it.

Merge when the checks are green.

**The templates are checked.** Issues and pull requests need text under each heading. Tick each line of the checklist, or write
`(n/a: reason)` after it. A comment says what is still missing, and an edit runs the check again. An incomplete issue
closes after 14 days without an answer.

## Run the Checks

CI runs these on Windows with PowerShell. Install what they need once:

```powershell
Install-Module Pester -MinimumVersion 5.5.0 -Scope CurrentUser -Force -SkipPublisherCheck
Install-Module PnP.PowerShell -MinimumVersion 3.0.0 -Scope CurrentUser
Install-Module PSScriptAnalyzer -Scope CurrentUser
```

Then, from the root of the repository:

```powershell
Invoke-Pester -Path ./tests -CI
Invoke-ScriptAnalyzer -Path . -Recurse -Settings ./PSScriptAnalyzerSettings.psd1
```

Every finding of the second command fails the check. `-CI` writes `testResults.xml`, which git ignores. Pull requests
also get a dependency review, which fails on new dependencies with serious known problems.

**The tests are offline.** They cover paths and links, index files, categories, settings, web part selection, menu style
and the refresh sequence. They run against a configuration that's put into module scope, not against the shipped file or
yours. A passing run says something about the code, not about a tenant.

## Working from a Checkout

A module imported from a checkout still reads `categories.json` and `category-groups.json` from
`%LOCALAPPDATA%\MarkstrataSiteBuilder`. The files in `config/` are templates, not the live ones. To work on them in place,
point `categories.listFile` and `navigation.groupFile` at full paths inside the checkout.

## Releases

1. Raise `ModuleVersion` in `MarkstrataSiteBuilder.psd1`.
2. Add the matching `## [x.y.z]` section to `CHANGELOG.md`.
3. Merge into `main`.

Once CI passes on `main`, the release workflow tags `vx.y.z` and **drafts** a GitHub release with that changelog section
as its text, to be read and published by hand.

It only tags a commit whose CI passed, and does nothing when the version is tagged already. The tests check that the
version in the manifest has a changelog section, so a missing one fails before the merge.
