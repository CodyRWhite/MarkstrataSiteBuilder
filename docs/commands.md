# Commands

All sixteen commands with their options. PowerShell has the same list with more detail, for example
`Get-Help Publish-MarkstrataLibrary -Full`.

**Two options work almost everywhere:**

- **`-WhatIf`** shows what a command would do and changes nothing. Every command has it, except `Connect-MarkstrataSite`,
  `Disconnect-MarkstrataSite` and `Test-MarkstrataAccess`, which don't change the site.
- **`-PassThru`** gives one result per file or page in place of the summary, for `New-MarkstrataIndex`,
  `Publish-MarkstrataLibrary`, `Update-MarkstrataNavigation`, `Update-MarkstrataPageSetting`, `Convert-MarkstrataLink`,
  `Move-MarkstrataMedia` and the two `Remove-` commands.

Most commands need a connection. `Initialize-MarkstrataConfig`, `New-MarkstrataIndex` and `Convert-MarkstrataLink` don't.

## Set Up and Connect

### `Initialize-MarkstrataConfig`

Sets up, changes or shows your settings. Without options it asks. See [Point It at Your Site](install.md#point-it-at-your-site).

| Option | What it does |
| --- | --- |
| `-SiteUrl` | The full address of the site |
| `-LibraryRoot` | The local folder with your documents |
| `-LibraryServerRelativeUrl` | The path of the library in SharePoint. Without it, a new `-SiteUrl` sets it to `Shared Documents` |
| `-DocumentLibrary` | The title of the library |
| `-HomeTitle`, `-HomeIntro` | The title of the home page and the line under it. `-HomeIntro ""` removes the line |
| `-ClientId`, `-TenantId`, `-CertificateThumbprint` | An app registration that you already have |
| `-Show` | Show the settings and change nothing |

### `Register-MarkstrataApp`

Creates the app registration to sign in with, or the one for [unattended runs](unattended.md). It asks before it starts.

| Option | What it does |
| --- | --- |
| `-Unattended` | Create the app with a certificate for runs without a person |
| `-Tenant` | The tenant, such as `contoso.onmicrosoft.com`. Without it, the module reads it from the site address |
| `-ApplicationName` | Another name for the app |
| `-DeviceLogin` | Sign in with a code in place of a browser window |
| `-SitePermission`, `-SkipSiteGrant` | Only with `-Unattended`: the access to the site |
| `-CertificateOutPath`, `-CertificatePassword`, `-ValidYears` | Only with `-Unattended`: the certificate |

### `Connect-MarkstrataSite`

Connects to the site. With a certificate in the settings it connects without a person, otherwise you sign in.

| Option | What it does |
| --- | --- |
| `-Interactive` | Sign in yourself, even if a certificate is set |
| `-DeviceLogin` | Sign in with a code in place of a browser window |
| `-CertificateThumbprint` | Use another certificate from `CurrentUser\My` |
| `-CertificatePath`, `-CertificatePassword` | Use a certificate from a `.pfx` file |
| `-NoBootstrap` | Never offer to create an app registration. For scripts |
| `-Force` | Connect again |

### `Test-MarkstrataAccess`

Checks everything the module needs and changes nothing. See [Check Before You Build](install.md#check-before-you-build).

| Option | What it does |
| --- | --- |
| `-ComponentId` | Check another web part than the one in the settings |

### `Disconnect-MarkstrataSite`

Closes the connection and forgets what the session remembered. No options.

## Build the Site

### `Invoke-MarkstrataRefresh`

Index files, the wait for OneDrive, the renderer page and the menu, in one go. See [Build and Publish a Site](build.md).

| Option | What it does |
| --- | --- |
| `-SetHomePage` | Make the renderer page the site's home page. Only works in the run that creates it |
| `-SyncTimeoutMinutes` | How long to wait for OneDrive. The default is 15 |
| `-SkipIndex`, `-SkipRenderer`, `-SkipNavigation` | Leave out a step |
| `-LibraryRoot` | Another local folder |
| `-Force` | Passed on to the renderer step, see [Rebuild the Renderer Page](build.md#rebuild-the-renderer-page) |

### `New-MarkstrataIndex`

Writes the home page and the index of each category into your local folder.

| Option | What it does |
| --- | --- |
| `-LibraryRoot` | Another local folder |

### `New-MarkstrataRenderer`

Creates the page that shows every document. If it exists, nothing happens and the status is `Skipped`.

| Option | What it does |
| --- | --- |
| `-DefaultDocument` | The document to show without a name in the address. The default is the home page |
| `-SetHomePage` | Make it the site's home page, when it's created |
| `-ComponentId` | Another web part for this page |
| `-Force` | Meant to create the page again. That fails as long as the old page exists |

### `Update-MarkstrataNavigation`

Writes the menu new. Read [What a Rebuild Removes](menu.md#what-a-rebuild-removes) first.

| Option | What it does |
| --- | --- |
| `-MegaMenu`, `-CascadingMenu` | Change the menu style. Without them it stays |
| `-SkipPages` | Leave the documents out, even if `navigation.includePages` is on |
| `-SetHomePage` | Make the index page `Docs/Home.aspx` the site's home page. For sites with a page per document |

## A Page Per Document

### `Publish-MarkstrataLibrary`

Makes a page for each document in the library. See [Publish a Page Per Document](build.md#publish-a-page-per-document).

| Option | What it does |
| --- | --- |
| `-Folder` | Only this folder of the library |
| `-Limit` | Stop after this many documents |
| `-ComponentId` | Another web part for this run |
| `-RemoveOrphan` | Afterwards, recycle pages without a document. **Not together with `-Folder`** |
| `-OrphanOnly` | Only recycle pages without a document. **Not together with `-Folder`** |
| `-Force` | Build existing pages again, even if `markdownPage.overwriteExisting` is off |

### `New-MarkstrataPage`

Makes the page for one document.

| Option | What it does |
| --- | --- |
| `-FileName` | The file, such as `Page One.md`. Required |
| `-Folder` | Its folder in the library |
| `-Title` | The title of the page. The default is the file name |
| `-Category` | The value for `sharePoint.categoryColumn` |
| `-Length` | The size of the file in bytes, which the web part only keeps as information |
| `-ComponentId` | Another web part for this page |
| `-Force` | Build the page again, even if `markdownPage.overwriteExisting` is off |

### `Update-MarkstrataPageSetting`

Copies the web part settings from one page to all pages under `SitePages/Docs`.

| Option | What it does |
| --- | --- |
| `-FromPage` | The page to copy from. The default is `Docs/Home.aspx` |
| `-UpdateConfig` | Also save them in your own settings |

## Links and Images

### `Convert-MarkstrataLink`

Changes the links in your documents. One of the first two options is required. See
[Convert the Links of a Library](images-and-links.md#convert-the-links-of-a-library).

| Option | What it does |
| --- | --- |
| `-UseWikiLinks` | Links to pages become wiki links |
| `-UsePageLinks` | Wiki links become links to pages |
| `-LibraryRoot` | Another local folder |

### `Move-MarkstrataMedia`

Copies images from another library to `_media` and changes the links. See
[Move Images Out of an Older Library](images-and-links.md#move-images-out-of-an-older-library).

| Option | What it does |
| --- | --- |
| `-AttachmentLibrary` | The title of the library that holds the images now |
| `-MediaFolder` | Another folder than `_media` |
| `-IncludeOrphan` | Also copy images that no document uses |
| `-SkipRewrite` | Copy only, and leave the links as they are |
| `-LibraryRoot` | Another local folder |

## Clean Up

> [!CAUTION]
> Both commands recycle more than you might expect. Read the linked sections and use `-WhatIf` first.

### `Remove-MarkstrataOrphanMedia`

Recycles the files of a library that no document shows. See
[Clean Up Unused Images](images-and-links.md#clean-up-unused-images).

| Option | What it does |
| --- | --- |
| `-AttachmentLibrary` | The title of the library to clean up |
| `-Keep` | File names to leave alone |
| `-LibraryRoot` | Another local folder |
| `-Force` | Don't ask |

### `Remove-MarkstrataLegacyPage`

Recycles all pages outside `SitePages/Docs`. See [Retire Old Pages](build.md#retire-old-pages).

| Option | What it does |
| --- | --- |
| `-Keep` | Page names to leave alone |
| `-IncludePageRoot` | Also recycle the pages under `SitePages/Docs` |
| `-Force` | Don't ask |
