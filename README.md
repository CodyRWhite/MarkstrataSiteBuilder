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

- **Edit a file and you're done.** A saved edit shows up once it's synced.
- **One page for all documents.** A deleted document leaves no dead page behind.
- **A menu from your folders**, gathered into a few named groups.
- **Index pages written for you**, for each category and the home page.
- **Wiki links** such as `[[Alpha/Page One]]`, which point at the document and not at a page URL.

<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="docs/images/overview-dark.svg">
    <img alt="Overview: you edit Markdown files in a local folder that OneDrive syncs with a SharePoint document library. The Wiki.aspx page holds the Markstrata web part and shows one document from the library at a time. MarkstrataSiteBuilder writes the index files, creates that page and writes the menu." src="docs/images/overview-light.svg" width="800">
  </picture>
</p>

## Status

- **No release has been published yet**, and the module isn't in the PowerShell Gallery. You get it from this repository.
- **It needs the [Markstrata web part](https://github.com/CodyRWhite/Markstrata)** on your site, which does the rendering.

## Quick Start

You need PowerShell 7.4 or later, [PnP.PowerShell](https://pnp.github.io/powershell/) 3.0 or later, a document library
with your `.md` files, and an Entra ID account that may create app registrations.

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

Run the last command again, without `-SetHomePage`, after you add, move, rename or delete a document.

## Before You Run It

> [!WARNING]
> - **A refresh clears hand-made menu entries.** It empties the site's menu and writes it new from your folders. Menu
>   entries don't go to the recycle bin, and footer links can go too, see
>   [What a Rebuild Removes](https://github.com/CodyRWhite/MarkstrataSiteBuilder/wiki/Organise-the-Menu#what-a-rebuild-removes).
> - **Two names belong to the index files.** `Home.md` and a file named like its category folder, such as
>   `Alpha\Alpha.md`, are overwritten on each build.
> - **Don't combine `-OrphanOnly` or `-RemoveOrphan` with `-Folder`.** The pages of all other folders would be recycled
>   too. Deleted pages and files stay in the site's recycle bin for 93 days. Use `-WhatIf` first.
> - **Unattended runs export a private key** to a `.pfx` file. Whoever has that file and its password can write to your
>   site, so [protect it](https://github.com/CodyRWhite/MarkstrataSiteBuilder/wiki/Unattended-Runs#protect-the-private-key).

## Guides

| Guide | What it is for |
| --- | --- |
| [Install and Set Up](https://github.com/CodyRWhite/MarkstrataSiteBuilder/wiki/Install-and-Set-Up) | Get the module and sign in |
| [Build and Publish a Site](https://github.com/CodyRWhite/MarkstrataSiteBuilder/wiki/Build-and-Publish-a-Site) | The first build and later changes |
| [Organise the Menu](https://github.com/CodyRWhite/MarkstrataSiteBuilder/wiki/Organise-the-Menu) | Names, groups and menu style |
| [Images and Links](https://github.com/CodyRWhite/MarkstrataSiteBuilder/wiki/Images-and-Links) | Pictures and wiki links |
| [Unattended Runs](https://github.com/CodyRWhite/MarkstrataSiteBuilder/wiki/Unattended-Runs) | Scheduled refreshes with a certificate |
| [Settings](https://github.com/CodyRWhite/MarkstrataSiteBuilder/wiki/Settings) | Every setting, and HTML files |
| [Commands](https://github.com/CodyRWhite/MarkstrataSiteBuilder/wiki/Commands) | Every command and option |
| [Troubleshooting](https://github.com/CodyRWhite/MarkstrataSiteBuilder/wiki/Troubleshooting) | Messages, fixes and logs |
| [Behaviour and Design Notes](https://github.com/CodyRWhite/MarkstrataSiteBuilder/wiki/Behaviour-and-Design-Notes) | Why the module does what it does |

## Contributing

Bug reports and ideas go to the [issues](https://github.com/CodyRWhite/MarkstrataSiteBuilder/issues).
[Contributing](CONTRIBUTING.md) has the checks and the release steps.

## Security

Please report security problems in private, as [Security](SECURITY.md) describes.

## License

MIT, see [LICENSE](LICENSE).
