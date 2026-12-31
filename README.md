<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/images/markstrata-mark-dark.svg">
    <img alt="Markstrata" src="docs/images/markstrata-mark.svg" width="120">
  </picture>
</p>

<h1 align="center">MarkstrataSiteBuilder</h1>

<p align="center">
  <a href="https://github.com/CodyRWhite/MarkstrataSiteBuilder/actions/workflows/ci.yml"><img alt="CI on main" src="https://github.com/CodyRWhite/MarkstrataSiteBuilder/actions/workflows/ci.yml/badge.svg?branch=main"></a>
  <a href="LICENSE"><img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-0F7B86"></a>
  <img alt="PowerShell 7.4 or later" src="https://img.shields.io/badge/PowerShell-7.4%2B-0A4048?logo=powershell&amp;logoColor=white">
</p>

MarkstrataSiteBuilder is a PowerShell module that publishes a folder of Markdown files as a browsable SharePoint Online
site. You keep writing Markdown, and SharePoint gets a real site around it.

- **Edit a file and you're done.** Nothing is copied or converted, so a saved edit shows up once it's synced.
- **One page for all documents.** A library of 500 documents is still one page, and a deleted document leaves no dead page.
- **A menu from your folders.** Top-level folders are categories, gathered into a few named groups.
- **Index screens written for you.** Each category and the home page list what's in them.
- **Links that survive.** Wiki links such as `[[Alpha/Page One]]` address the document and not a page URL.

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/images/overview-dark.svg">
    <img alt="Overview: you edit Markdown files in a local folder that OneDrive syncs with a SharePoint document library. The Wiki.aspx page holds the Markstrata web part and shows one document from the library at a time. MarkstrataSiteBuilder writes the index files, creates that page and writes the menu." src="docs/images/overview-light.svg" width="800">
  </picture>
</p>

## Status

- **No release has been published yet**, and the module isn't in the PowerShell Gallery. You get it from this repository.
- **It needs the [Markstrata web part](https://github.com/CodyRWhite/Markstrata)**, which does the rendering. The two are
  released separately, because a web part goes to a tenant app catalogue and a PowerShell module doesn't.
- **The tests are offline.** They cover paths and links, index files, categories, settings, web part selection, menu
  style and the refresh sequence, against a made-up configuration. They **don't** touch a real site.
- **HTML index pages are newer than the tag `v1.5.0`.** The `main` branch writes them, see the [changelog](CHANGELOG.md).

## What It Looks Like

A folder with two categories and three documents:

```text
Alpha/Page One.md
Alpha/Section/Page Three.md
Beta/Page Two.md
```

`New-MarkstrataIndex` needs no connection. It writes `Home.md` and one index per category into that folder, and answers
with a summary:

```text
LibraryRoot : C:\Docs
Categories  : 2
Documents   : 3
Written     : 3
HomePath    : C:\Docs\Home.md
```

This is the `Alpha\Alpha.md` it writes:

```markdown
# Alpha

- [[Page One]]

## Section

- [[Section/Page Three|Page Three]]
```

## Quick Start

You need PowerShell 7.4 or later (the module itself accepts 7.2, but PnP.PowerShell 3.x needs 7.4),
[PnP.PowerShell](https://pnp.github.io/powershell/) 3.0 or later, the Markstrata web part on your site, a document library
with your `.md` files, and an Entra ID account that may create app registrations for the one-time setup.

```powershell
Install-Module PnP.PowerShell -Scope CurrentUser
git clone https://github.com/CodyRWhite/MarkstrataSiteBuilder.git
Set-Location .\MarkstrataSiteBuilder
Import-Module .\MarkstrataSiteBuilder.psd1

Initialize-MarkstrataConfig             # asks for the site and the folder
Connect-MarkstrataSite                  # offers to create the app registration it signs in with
Test-MarkstrataAccess                   # read-only check, run it before the first build
Invoke-MarkstrataRefresh -WhatIf        # shows what would happen
Invoke-MarkstrataRefresh -SetHomePage   # indexes, sync, renderer page, menu
```

**Run `Test-MarkstrataAccess` before a first publish.** A page built without its web part renders blank, while the build
reports success.

> [!WARNING]
> **A navigation rebuild clears hand-made menu entries.** `Update-MarkstrataNavigation`, also as part of
> `Invoke-MarkstrataRefresh`, empties the menu and writes it new from your folders. Menu entries don't go to the recycle
> bin. Footer links to other pages of the same site can go too, see
> [What a Rebuild Removes](docs/menu.md#what-a-rebuild-removes).

The full walk through is in [Install and Set Up](docs/install.md) and [Build and Publish a Site](docs/build.md).

## How a Refresh Works

```mermaid
flowchart LR
    index["Write the<br>index files"] --> wait{"Folder and library<br>hold the same documents?"}
    wait -- not yet --> wait
    wait -- yes --> page["Create the<br>renderer page"]
    page --> menu["Write<br>the menu"]
```

The page reads documents from the library and not from your folder. A menu built before the sync is done would point at
documents that SharePoint doesn't have yet. The wait gives up after 15 minutes, and then nothing further is built.

After you add, move, rename or delete a document, run `Invoke-MarkstrataRefresh` again. Editing one needs nothing.

## Commands

| Task | Commands |
| --- | --- |
| Set up and connect | `Initialize-MarkstrataConfig`, `Register-MarkstrataApp`, `Connect-MarkstrataSite`, `Disconnect-MarkstrataSite`, `Test-MarkstrataAccess` |
| Build the site | `Invoke-MarkstrataRefresh`, `New-MarkstrataIndex`, `New-MarkstrataRenderer`, `Update-MarkstrataNavigation` |
| A page per document, only if you want one | `Publish-MarkstrataLibrary`, `New-MarkstrataPage`, `Update-MarkstrataPageSetting` |
| Links, images and clean up | `Convert-MarkstrataLink`, `Move-MarkstrataMedia`, `Remove-MarkstrataOrphanMedia`, `Remove-MarkstrataLegacyPage` |

[Commands](docs/commands.md) lists every option. `Get-Help Publish-MarkstrataLibrary -Full` does the same for one command.

### Which Web Part

The Markstrata package brings `Markstrata - Markdown` for `.md` files and `Markstrata - HTML` for `.html` and `.htm`
files. The setting `markdownPage.componentId` picks one by its ID. [Settings](docs/settings.md#use-a-library-of-html-files)
shows how to switch, and [Behaviour and Design Notes](docs/behaviour.md#web-part-selection) says how the choice is made.

## Before You Delete Anything

- **Pages and files that the module deletes go to the site's recycle bin**, and you can restore them for 93 days. Use
  `-WhatIf` first.
- **Don't combine `-OrphanOnly` or `-RemoveOrphan` with `-Folder`.** Only the documents in that folder count then, so the
  pages of all other folders look left over and are recycled too.

## Unattended Runs

`Register-MarkstrataApp -Unattended` creates a second app with a certificate, for a scheduled refresh. It gets access to
**the target site and nothing else**.

> [!WARNING]
> **The private key is also exported to a `.pfx` file**, next to the copy in `CurrentUser\My`. Whoever has that file and
> its password can write to your site. [Unattended Runs](docs/unattended.md) says where it lands and how to protect it.

## Guides

| Guide | What it is for |
| --- | --- |
| [Install and Set Up](docs/install.md) | Get the module, point it at a site and sign in |
| [Build and Publish a Site](docs/build.md) | The first build, later changes, pages per document |
| [Organise the Menu](docs/menu.md) | Category names, groups, order and menu style |
| [Images and Links](docs/images-and-links.md) | Pictures, wiki links and moving an older library over |
| [Settings](docs/settings.md) | Every setting and its default |
| [Commands](docs/commands.md) | Every command and option |
| [Unattended Runs](docs/unattended.md) | Scheduled refreshes with a certificate |
| [Troubleshooting](docs/troubleshooting.md) | When something doesn't work, and where the logs are |
| [Behaviour and Design Notes](docs/behaviour.md) | Why the module does what it does |

## Contributing

Bug reports and ideas go to the [issues](https://github.com/CodyRWhite/MarkstrataSiteBuilder/issues).
[Contributing](CONTRIBUTING.md) has the checks and the release steps.

## Security

Please report security problems in private, as [Security](SECURITY.md) describes.

## License

MIT, see [LICENSE](LICENSE).
