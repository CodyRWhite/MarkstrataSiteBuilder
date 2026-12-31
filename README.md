# MarkstrataSiteBuilder

Publish a folder of Markdown files as a browsable SharePoint Online site.

You keep writing Markdown. SharePoint gets a real site around it: a navigation menu, category
landing pages, a home page, and working links between documents. Nothing is copied or converted
on the way in, so editing a file is all it takes to change what the site shows.

```powershell
Import-Module .\MarkstrataSiteBuilder.psd1
Initialize-MarkstrataConfig          # asks for the site and the folder
Connect-MarkstrataSite               # offers to create the app registration it signs in with
New-MarkstrataRenderer -SetHomePage  # the one page that renders every document
New-MarkstrataIndex                  # category and home indexes
Update-MarkstrataNavigation          # the menu
```

---

## What It Builds

**One page, not one page per document.** The renderer page (`Wiki.aspx`) holds a single Markdown
web part and takes the document to show from its query string:

```
https://contoso.sharepoint.com/sites/docs/Wiki.aspx?strataDoc=Alpha/Page One.md
```

A library of 500 documents is still one page. Adding a document doesn't mean creating a page,
and deleting one doesn't leave a dead page behind.

**A menu from the folder structure.** Top-level folders are categories. Categories are gathered
into a handful of named groups so the header bar stays readable. A SharePoint menu shows about
five or six entries before hiding the rest behind a `...` nobody clicks.

Group headings are labels, not links: a group heading isn't a document and shouldn't pretend to be
a page.

**Generated index screens.** Each category gets an index named after its own folder
(`Alpha/Alpha.md`), listing its documents and its subfolders as sections. The home
index lists every category, grouped the same way as the menu.

The indexes carry no document counts, because a count written onto a generated page is wrong the
moment someone adds a document without re-running.

**Links that survive.** Internal links can be written as wiki links (`[[Alpha/Page One]]`)
which address the *document* rather than a page URL, so they keep working when pages change.
`Convert-MarkstrataLink` converts an existing library in either direction.

---

## Requirements

| | |
| --- | --- |
| PowerShell | 7.2 or later |
| [PnP.PowerShell](https://pnp.github.io/powershell/) | 3.0 or later |
| [Markstrata web part](https://github.com/CodyRWhite/Markstrata) | installed in your tenant app catalogue and available on the target site |
| SharePoint | an existing site, and a document library holding the `.md` files |
| Entra ID | an account that may create app registrations, for the one-time setup |

The **[Markstrata](https://github.com/CodyRWhite/Markstrata)** SharePoint Framework web part does
the actual rendering. It's the companion project to this one, by the same author. It's released
separately because a web part is deployed to a tenant app catalogue and a PowerShell module isn't.

MarkstrataSiteBuilder builds and maintains the site around it.

---

## Setting It Up

### 1. Point It at Your Site

```powershell
Initialize-MarkstrataConfig
```

It asks for the site URL, the local folder holding your Markdown, what the home page should be
called and an optional one-line intro for it. Everything else has a working default.

Settings are written to `%LOCALAPPDATA%\MarkstrataSiteBuilder\config.json`, never to the module
folder, so updating the module doesn't take your configuration with it. An installed module, which
normally sits somewhere you can't write to, never needs to be written to at all.

The local folder is normally a **synced** copy of the SharePoint library (Documents → Sync in the
browser). That's the whole authoring model: edit a file in your editor, save, and OneDrive
carries it up.

For a scripted setup:

```powershell
Initialize-MarkstrataConfig `
    -SiteUrl https://contoso.sharepoint.com/sites/docs `
    -LibraryRoot "{UserProfile}\Contoso\Docs - Documents" `
    -HomeTitle "Documentation"
```

### 2. Connect

```powershell
Connect-MarkstrataSite
```

On a first run there's nothing to sign in with, and it says so and offers to fix it. Answering
yes creates an Entra ID app registration through the normal consent prompts in your browser and
saves its client ID. Nothing has to be assembled by hand in the portal.

To do it explicitly, or to hand it to an administrator:

```powershell
Register-MarkstrataApp            # delegated sign-in app
```

### 3. Check

```powershell
Test-MarkstrataAccess
```

Read-only. It reports the connection, write access, both libraries, the local folder and whether
the web part named by `markdownPage.componentId` is actually available on the site. That last one
is the difference between a working page and a blank canvas.

**Run it before a first publish:** a page built without its component renders blank while the
build reports success.

#### Which Web Part

The Markstrata package installs more than one component: `Markstrata - Markdown` and
`Markstrata - HTML`. `markdownPage.componentId` picks the one every page is built with, by GUID.
That's because display names have already changed once, and a bare `Markstrata` now matches
neither.

The two components and their ids, as the package ships them:

| Component | `componentId` |
| --- | --- |
| Markstrata - Markdown | `74aecd51-7619-4ca6-b81a-6c670d6098b3` |
| Markstrata - HTML | `36ac307a-2d6b-439b-8ce0-82640db75ecb` |

Both are recorded in the shipped config, so switching is a copy rather than a lookup. The HTML
component's id and its property defaults sit under the documentation keys `_htmlComponentId` and
`_htmlWebPartProperties`, which the loader ignores.

**Pointing a library at the HTML component.** The two components read different files, so a
library declares what it holds:

```jsonc
"markdown": { "documentExtensions": [".html", ".htm"] },
"markdownPage": { "componentId": "36ac307a-2d6b-439b-8ce0-82640db75ecb" },
"markdownIndex": { "indexFileName": "{Category}.html", "homeFileName": "Home.html" }
```

The walk, the menu and the sync wait all follow `documentExtensions`. The index names have to end
in one of them too, or the generated indexes are published but never recognised **as** indexes.
`Test-MarkstrataAccess` checks that pairing and fails when it doesn't hold.

An index named `.html` or `.htm` is written as HTML, with ordinary relative links the HTML web part
opens in place.

`Convert-MarkstrataLink` and the media commands stay Markdown-only: wiki links and Markdown image
syntax are features of Markdown, not of the library.

To list what a site has:

```powershell
Get-PnPAvailablePageComponents -Page Wiki.aspx |
    Where-Object Name -like "*Markstrata*" | Select-Object Name, Id
```

`componentName` is a fallback used only when the id matches nothing, and a build that falls back
says so. A name matching two components is an error rather than a guess.

To confirm a component is usable on a site before building with it, and then build one run with it
without touching config:

```powershell
Test-MarkstrataAccess -ComponentId <guid>          # is it there?
Publish-MarkstrataLibrary -ComponentId <guid>      # build this run with it
```

`-ComponentId` is on `New-MarkstrataRenderer`, `New-MarkstrataPage` and `Publish-MarkstrataLibrary`
too, which is what lets one library keep some documents on each component.

An id passed explicitly **never** falls back to a name. Asking for one component and silently
getting another would build pages that look fine and render with the wrong web part.

### 4. Build

```powershell
New-MarkstrataRenderer -SetHomePage    # the single renderer page
New-MarkstrataIndex                    # category and home indexes
Update-MarkstrataNavigation            # the menu
```

`Invoke-MarkstrataRefresh` runs exactly that sequence, with a wait for OneDrive between the
indexes and the rest. Why wait? The renderer serves documents out of the library, not your local
folder, so a menu rebuilt before the sync lands points at documents SharePoint doesn't have yet.

```powershell
Invoke-MarkstrataRefresh                 # indexes, sync, renderer, menu
Invoke-MarkstrataRefresh -SetHomePage    # and land the site on the renderer
```

It doesn't change the site's welcome page or menu style unless you ask. It also no longer
publishes a page per document. `Publish-MarkstrataLibrary` still does that for anyone who wants
those pages, and `-OrphanOnly` still sweeps them.

---

## Day to Day

**Editing a document needs nothing.** The page renders the file rather than holding a copy of it,
so a saved edit is live as soon as it syncs.

**Adding, moving, renaming or deleting one** changes the indexes and the menu, so re-run:

```powershell
New-MarkstrataIndex
Update-MarkstrataNavigation
```

The renderer page itself needs nothing: it already serves whatever documents exist.

### Organising the Menu

Two optional files in `%LOCALAPPDATA%\MarkstrataSiteBuilder`, created there from the module's
templates by `Initialize-MarkstrataConfig` (or the first time anything reads them):

| File | What it does | If you leave it empty |
| --- | --- | --- |
| `categories.json` | Display name and order for each top-level folder | Folders use their own names, sorted A-Z |
| `category-groups.json` | Which group each category sits under in the menu | Every category lands in the default group |

`categories.json` exists mainly for punctuation: SharePoint won't take `&` in a path, so a
category folder has to be called `Gamma and Delta` while the menu should read `Gamma & Delta`.

`Initialize-MarkstrataConfig -Show` prints both paths. To keep either file somewhere else, such
as a network folder a team shares or a repository, put a full path in `categories.listFile` or
`navigation.groupFile`.

### Images

Put them in `_media` inside the same library, next to the documents. The leading underscore keeps
the folder out of the indexes and the publisher. Migrating images out of an older library:

```powershell
Move-MarkstrataMedia -AttachmentLibrary "Site Assets"              # relocate and rewrite the links
Remove-MarkstrataOrphanMedia -AttachmentLibrary "Site Assets" -WhatIf   # then drop -WhatIf to sweep
```

---

## Unattended Runs

For a scheduled refresh with nobody signed in, add an app-only registration with a certificate:

```powershell
Connect-MarkstrataSite                 # as an administrator who owns the site
Register-MarkstrataApp -Unattended
```

It creates the app and a self-signed certificate, grants it `Sites.Selected` and then access to
**the target site and nothing else**, and records the client ID and thumbprint. The private key
goes into `CurrentUser\My` and is never written to config.

**The key is also exported to a file.** The `.cer` and the `.pfx`, which holds the private key, land
in `%LOCALAPPDATA%\MarkstrataSiteBuilder` unless `-CertificateOutPath` names another folder. The
`.pfx` gets a random password unless you pass `-CertificatePassword`. The module itself only reads
the copy in `CurrentUser\My`.

This is deliberately **not** `Sites.FullControl.All`. A documentation publisher has no business
being able to read and rewrite every site in the tenant, and a leaked certificate should reach
exactly one site.

Afterwards:

```powershell
Connect-MarkstrataSite -Force          # now app-only
Invoke-MarkstrataRefresh               # indexes, sync, renderer, menu
```

---

## Commands

| Command | |
| --- | --- |
| `Initialize-MarkstrataConfig` | Set up, change or show your configuration |
| `Register-MarkstrataApp` | Create the app registration (delegated, or `-Unattended`) |
| `Connect-MarkstrataSite` | Connect, bootstrapping the app registration if needed |
| `Disconnect-MarkstrataSite` | Close the connection |
| `Test-MarkstrataAccess` | Read-only check of everything the builder needs |
| `New-MarkstrataRenderer` | Create the single renderer page |
| `New-MarkstrataIndex` | Generate the category and home indexes |
| `Publish-MarkstrataLibrary` | Create a page per document (only if you want them) |
| `Update-MarkstrataNavigation` | Rebuild the menu (contents only; `-MegaMenu`/`-CascadingMenu` set the style) |
| `Invoke-MarkstrataRefresh` | Indexes, the renderer and the menu, waiting for the sync between |
| `New-MarkstrataPage` | Create one page for one document |
| `Update-MarkstrataPageSetting` | Push web part settings to existing pages |
| `Convert-MarkstrataLink` | Convert between wiki links and page links |
| `Move-MarkstrataMedia` | Relocate images into the library and rewrite links |
| `Remove-MarkstrataOrphanMedia` | Find and recycle unreferenced images |
| `Remove-MarkstrataLegacyPage` | Retire pages the renderer has replaced |

Every command has full help: `Get-Help Publish-MarkstrataLibrary -Full`.

---

## Notes on Behaviour Worth Knowing

- **Deletions recycle.** Pages and files go to the site recycle bin, recoverable for 93 days.
  Every destructive command supports `-WhatIf`.
- **Four characters in a document name are always escaped in a URL**, whatever the encoding
  setting: `&` splits the query string, `#` is taken as the page fragment, `+` decodes to a
  space, and `%` would be read as the start of an escape. The first two fail silently, which is why
  they aren't left to the encoding mode.
- **A document must not share its category folder's name.** It would collide with the generated
  index for that category.
- **Group headings are not clickable** and have no page of their own.
- **A navigation rebuild never changes the menu style.** Mega menu versus cascading is a deliberate
  choice made in the SharePoint UI, and `Update-MarkstrataNavigation` rebuilds the menu's
  **contents** only. Change the style on purpose with `-MegaMenu` or `-CascadingMenu`. The summary's
  `MenuStyle` says what the run did (`Unchanged`, `MegaMenu`, `CascadingMenu` or `Failed`, and
  `WhatIf` for a dry run).

  This is a **behaviour change**. Until 1.3.0 the command forced the style to mega menu on every
  run, because `navigation.megaMenu` defaulted to true and there was no way to opt out. A rebuild
  run to update links would silently revert a site an administrator had switched to cascading.

  The setting has been removed. A leftover `megaMenu` key in your own config is ignored, with a
  warning.
- **Nothing is ever written to the module folder.** Your configuration, the category list and the
  menu groups all live in `%LOCALAPPDATA%\MarkstrataSiteBuilder`. The `config/` folder inside the
  module holds the shipped defaults and the templates those files are seeded from, and is only
  ever read.

  That's what makes an installation under `Program Files`, or any module folder you have no write
  access to, work the same as a repository checkout. It also keeps a module update from taking your
  settings with it.
- **Every run writes a log.** One file per run, never overwritten, in
  `%APPDATA%\MarkstrataSiteBuilder\logs`, named
  `MarkstrataSiteBuilder_<yyyyMMdd_HHmmss>_<pid>.log`. It opens in CMTrace or OneTrace with
  severity colouring, and reads fine in any text editor.

  Old logs are pruned to 30 files and 30 days, whichever is stricter, so the folder doesn't need
  managing. The first lines of each file name the run: user, machine, module version, PowerShell
  version.

---

## Releases

Bump `ModuleVersion` in the manifest, add the matching `## [x.y.z]` section to `CHANGELOG.md`, and
merge. Once CI passes on `main`, the release workflow tags `vx.y.z` and drafts a GitHub release
whose body is that changelog section, for you to read and publish.

It only ever tags a commit whose CI passed, and does nothing when the manifest's version is already
tagged, so an ordinary commit that changes no version is a no-op. The test suite checks that the
manifest version has a changelog section, so a bump without one fails before it's merged rather
than in the release.

## Development

```powershell
Invoke-ScriptAnalyzer -Path . -Recurse -Settings .\PSScriptAnalyzerSettings.psd1
Invoke-Pester -Path .\tests
```

The tests are offline. They run against a configuration injected into module scope, not against
the shipped config or your own, so a passing suite says something about the code rather than
about the tenant it was run in.

Imported from a checkout, the module still reads `categories.json` and `category-groups.json` from
`%LOCALAPPDATA%\MarkstrataSiteBuilder`. The `config/` folder holds the templates they're seeded
from, not the live files. To work on them in place, point `categories.listFile` and
`navigation.groupFile` at full paths inside the checkout.

## Licence

MIT. See [LICENSE](LICENSE).
