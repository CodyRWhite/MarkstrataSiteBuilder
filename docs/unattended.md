# Unattended Runs

A scheduled task can keep the menu and the index pages fresh with nobody signed in. It uses its own app registration with a
certificate, and that app reaches one site only.

## Why It Needs Another App

The app you sign in with does what you can do. For a task without a person, the module creates a second one with the
permission `Sites.Selected`. That permission alone gives access to nothing, and the module then grants the app access to
**the target site and nothing else**.

This is deliberately **not** `Sites.FullControl.All`. A tool that publishes documents has no business reading and writing
every site in the tenant, and a leaked certificate should reach exactly one site.

## Create the App

You need to be allowed to create app registrations and give admin consent (Application Administrator or Global
Administrator), and you need to be an **owner of the site**. A SharePoint Administrator who isn't an owner gets error 403.

```powershell
Connect-MarkstrataSite
Register-MarkstrataApp -Unattended
```

Connect first, because the access to the site is granted in your name. The command creates the app and a self-signed
certificate, grants the access, and saves the client ID and the thumbprint of the certificate in your settings.

| Option | What it's for |
| --- | --- |
| `-SitePermission` | `Read`, `Write`, `Manage` or `FullControl` on the site. The default is `Manage`. `Write` is enough when the library and its folders already exist |
| `-ValidYears` | How long the certificate is valid, from 1 to 10 years. The default is 2 |
| `-CertificateOutPath` | The folder for the exported certificate files |
| `-CertificatePassword` | Your own password for the `.pfx` file |
| `-SkipSiteGrant` | Create the app only. A site owner gives it access later, with the client ID from the result |

> [!NOTE]
> The client ID of the new app replaces the one you signed in with in your settings. Write the old one down first
> (`Initialize-MarkstrataConfig -Show`), in case you want to sign in as yourself again.

## Protect the Private Key

> [!WARNING]
> **The private key exists twice.** It goes into your certificate store, `CurrentUser\My`, **and** into a `.pfx` file. That
> file and the `.cer` file land in `%LOCALAPPDATA%\MarkstrataSiteBuilder`, unless `-CertificateOutPath` names another folder.
> Whoever has the `.pfx` file and its password can write to your site.

- **The module only reads the copy in `CurrentUser\My`.** If you don't need the file, delete it.
- **Without `-CertificatePassword` the file gets a random password** that is never shown or saved. To use the file on another
  computer, choose your own password.
- **The key is never written to the settings.** They only hold the thumbprint.

```powershell
$password = Read-Host "Password for the .pfx file" -AsSecureString
Register-MarkstrataApp -Unattended `
    -CertificatePassword $password `
    -CertificateOutPath "D:\Certificates"
```

## Try It

```powershell
Connect-MarkstrataSite -Force
Test-MarkstrataAccess
```

`Mode` in the result is now `AppOnly`. If "Write access" fails, the app hasn't got its access to the site yet.

## Schedule the Refresh

Build the site once by hand first. Then save this as a script, with the path to your copy of the module:

```powershell
$ErrorActionPreference = "Stop"
Import-Module "C:\Tools\MarkstrataSiteBuilder\MarkstrataSiteBuilder.psd1"
Connect-MarkstrataSite -NoBootstrap
Invoke-MarkstrataRefresh
Disconnect-MarkstrataSite
```

`-NoBootstrap` makes a failed sign-in stop with an error. Without it, the command could offer to create an app and wait for
an answer that never comes.

Run it with Task Scheduler and `pwsh -File`. Two things decide whether it works:

- **The account.** The settings and the certificate belong to the Windows account that ran the setup, so the task has to run
  as the same account.
- **The local folder.** The refresh reads your local folder and waits until SharePoint has the same documents. OneDrive has
  to keep that folder in sync for this account. If it doesn't, the run stops after 15 minutes with an error, and the renderer
  page and the menu stay as they were.

> [!NOTE]
> Each refresh writes the whole menu new, so an entry added by hand is gone after the next run.
> [What a Rebuild Removes](menu.md#what-a-rebuild-removes) has the details.

## Use a Certificate File

On a computer without the certificate in its store, such as a build agent, pass the file:

```powershell
$password = Read-Host "Password for the .pfx file" -AsSecureString
Connect-MarkstrataSite `
    -CertificatePath "D:\Certificates\MarkstrataSiteBuilder.pfx" `
    -CertificatePassword $password
```

The client ID and the tenant have to be in the settings on that computer too. `Initialize-MarkstrataConfig -ClientId` and
`-TenantId` save them.

## Renew the Certificate

The certificate isn't renewed by itself. Note the date when it ends, two years after the setup by default. After that the
connection fails, and the app needs a new certificate in Entra ID. Put it into `CurrentUser\My` and save its thumbprint:

```powershell
Initialize-MarkstrataConfig -CertificateThumbprint "0000000000000000000000000000000000000000"
```
