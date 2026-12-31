# Install and Set Up

Get the module, tell it which site and which folder, and sign in. Most of the work happens in the consent prompts of
your browser, so nothing has to be put together by hand in the Entra ID portal.

## What You Need

| What | Which one |
| --- | --- |
| PowerShell | 7.4 or later. The module itself accepts 7.2, but PnP.PowerShell 3.x needs 7.4 (its versions 3.0 and 3.1 need 7.4.6) |
| [PnP.PowerShell](https://pnp.github.io/powershell/) | 3.0 or later |
| [Markstrata web part](https://github.com/CodyRWhite/Markstrata) | Installed in your tenant app catalogue and available on the target site. The [install page](https://markstrata.com/install/) shows how |
| SharePoint | An existing site, and a document library that holds your files |
| Entra ID | An account that may create app registrations and consent to permissions, for the one-time setup |

The module is built and tested on Windows. Paths on these pages, such as `%LOCALAPPDATA%`, are Windows paths.

## Get the Module

> [!NOTE]
> MarkstrataSiteBuilder isn't in the PowerShell Gallery, and no release has been published yet. For now it comes
> straight from the repository.

1. **Install PnP.PowerShell.** The module can't be imported without it.

   ```powershell
   Install-Module PnP.PowerShell -Scope CurrentUser
   ```

2. **Get the files.** With Git:

   ```powershell
   git clone https://github.com/CodyRWhite/MarkstrataSiteBuilder.git
   Set-Location .\MarkstrataSiteBuilder
   ```

   Without Git, download the [source as a zip file](https://github.com/CodyRWhite/MarkstrataSiteBuilder/archive/refs/heads/main.zip),
   unpack it and open PowerShell in that folder. Windows marks downloaded files, and PowerShell may refuse to load
   them. This removes the mark:

   ```powershell
   Get-ChildItem -Recurse | Unblock-File
   ```

3. **Import the module.** Do this in each new PowerShell session.

   ```powershell
   Import-Module .\MarkstrataSiteBuilder.psd1
   ```

Both ways give you the newest state of the `main` branch. It calls itself 1.5.0, but it can already hold changes that
came after the tag `v1.5.0`. These pages say so where it matters.

## Point It at Your Site

```powershell
Initialize-MarkstrataConfig
```

It asks four questions: the address of the site, the local folder with your documents, the title of the home page, and
an optional line of text under that title. Everything else has a default that works.

**The local folder** is normally a synced copy of the SharePoint library (Documents → Sync in the browser). That's the
whole way of working: edit a file in your editor, save it, and OneDrive carries it up.

For a setup without questions, pass the values:

```powershell
Initialize-MarkstrataConfig `
    -SiteUrl https://contoso.sharepoint.com/sites/docs `
    -LibraryRoot "{UserProfile}\Contoso\Docs - Documents" `
    -HomeTitle "Documentation"
```

`{UserProfile}` stands for your Windows profile folder, so the same settings work for people with other user names.

### Use Another Library

The module expects the library that each site starts with. For another one, give its path and its title:

```powershell
Initialize-MarkstrataConfig `
    -SiteUrl https://contoso.sharepoint.com/sites/docs `
    -LibraryServerRelativeUrl "/sites/docs/Handbook" `
    -DocumentLibrary "Handbook"
```

> [!IMPORTANT]
> Setting the site address again without `-LibraryServerRelativeUrl` puts the library path back to
> `Shared Documents`. Answering the four questions again does the same. So pass the path each time, and check it with
> `Initialize-MarkstrataConfig -Show`.

## Connect

```powershell
Connect-MarkstrataSite
```

On a first run there's nothing to sign in with yet. The command says so and offers to create an Entra ID app
registration. Say yes, go through the consent prompts in the browser, and it saves the client ID and connects you.

To create the app registration yourself, or to hand that step to an administrator:

```powershell
Register-MarkstrataApp
```

**What this app may do.** It's called `MarkstrataSiteBuilder Login` and holds delegated permissions only
(`AllSites.FullControl` for SharePoint, `Sites.FullControl.All` for Microsoft Graph). It can do what the signed-in
person can do, on every site that person can reach, and nothing when nobody is signed in. A scheduled run needs
[another app that reaches one site only](unattended.md).

**You already have an app registration?** Save its client ID in place of creating one:

```powershell
Initialize-MarkstrataConfig `
    -ClientId "00000000-0000-0000-0000-000000000000" `
    -TenantId "contoso.onmicrosoft.com"
```

If the first connection is refused right after the app was created, wait a minute and try again. The consent needs a
moment to spread.

## Check Before You Build

```powershell
Test-MarkstrataAccess
```

This only reads. It checks eight things and shows Pass, Warn or Fail for each one:

| Check | What it looks at |
| --- | --- |
| Connection | The site it reached, and how it signed in |
| Write access | Whether you may add items on the site |
| Pages library | The library for the renderer page |
| Document library | The library, and how many documents SharePoint can see in it |
| Library path | The path that all links are built from |
| Local library | The folder on your computer |
| Index naming | Whether the names of the index files fit the kind of documents you have |
| Markstrata web part | Whether the web part from your settings is available on this site |

The last one is the difference between a working page and an empty one, so don't build before it passes. On a site
without any page it can only warn, because it needs a page to look from.

All green? Then go on to [build the site](build.md).

## Update the Module

Run `git pull`, or replace the folder with a newer download, and import the module in a new PowerShell session. Your
settings stay, because nothing of yours is kept in the module folder.

## Remove the Module

Delete the module folder. This is what else belongs to it:

| Where | What |
| --- | --- |
| `%LOCALAPPDATA%\MarkstrataSiteBuilder` | Your settings, the category files and, after setting up unattended runs, the exported certificate files |
| `%APPDATA%\MarkstrataSiteBuilder\logs` | The logs |
| Your certificate store, `CurrentUser\My` | The certificate for unattended runs, with its private key |
| Entra ID | The app registrations `MarkstrataSiteBuilder Login` and `MarkstrataSiteBuilder` |

Your site keeps working without the module, because the web part shows the pages.
