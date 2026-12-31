## What and Why

<!-- What changes, and what is it for? -->

## How It Was Checked

<!-- What did you run, and what did you see? Say if it was tried against a real site, without naming it. -->

<!-- Tick each line. If one doesn't fit, leave it open and write the reason after it: (n/a: only the docs change) -->

- [ ] `Invoke-Pester -Path ./tests -CI` passes
- [ ] `Invoke-ScriptAnalyzer -Path . -Recurse -Settings ./PSScriptAnalyzerSettings.psd1` finds nothing
- [ ] Tried against a SharePoint site
- [ ] What it deletes or overwrites shows with `-WhatIf` and is in the docs
- [ ] Changelog, guides and README still fit
- [ ] No tenant names, site addresses or other private details are in the change
