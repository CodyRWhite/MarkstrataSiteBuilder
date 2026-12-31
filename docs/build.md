# Build and Publish a Site

One command builds the whole site. After that you mostly edit documents, and a saved edit shows up by itself.

## How It Works

**One page shows every document.** The renderer page, `Wiki.aspx`, holds a single Markstrata web part. The address says
which document it should show:

```text
https://contoso.sharepoint.com/sites/docs/SitePages/Wiki.aspx?strataDoc=Alpha/Page One.md
```

A library of 500 documents is still one page. A new document doesn't need a page, and a deleted one doesn't leave an
empty page behind.

**Folders become categories.** Each top-level folder is a category with its own index page, and the home page lists all
categories. The menu is built from the same folders. [Organise the Menu](menu.md) shows how to name and group them.

**Nothing is copied.** The page reads the file from the library each time, so the file stays the only copy.

### What an Index Looks Like

Take a folder with two categories and three documents:

```text
Alpha/Page One.md
Alpha/Section/Page Three.md
Beta/Page Two.md
```

`New-MarkstrataIndex` writes `Home.md` and one index per category into that folder, and answers with a summary:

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

## Build It for the First Time

First [set up the module](install.md) and let `Test-MarkstrataAccess` pass. Then:

> [!WARNING]
> **The build replaces the site's menu.** Every entry in the menu goes, also the ones added by hand, and the menu is
> written new from your folders. Menu entries don't go to the recycle bin. Footer links to other pages of the same site
> can go too, see [What a Rebuild Removes](menu.md#what-a-rebuild-removes).

> [!WARNING]
> **Two names belong to the index files.** `Home.md` in the library folder and a file with the same name as its category
> folder, such as `Alpha\Alpha.md`, are written new on each build. Don't keep your own text in them.

```powershell
Invoke-MarkstrataRefresh -WhatIf
```

This shows what each step would do and writes nothing. If it looks right:

```powershell
Invoke-MarkstrataRefresh -SetHomePage
```

It does four things in this order:

1. **Writes the index files** into your local folder.
2. **Waits for OneDrive**, until the library holds the same documents as the folder. Without the wait, the menu would
   point at documents that SharePoint doesn't have yet. After 15 minutes it gives up and builds nothing further;
   `-SyncTimeoutMinutes` changes that.
3. **Creates the renderer page** and, with `-SetHomePage`, makes it the page that the site opens with.
4. **Writes the menu.**

Now open the site and click through it.

### Each Step on Its Own

```powershell
New-MarkstrataIndex
New-MarkstrataRenderer -SetHomePage
Update-MarkstrataNavigation
```

`New-MarkstrataIndex` works without a connection. Let OneDrive finish before you run `Update-MarkstrataNavigation`,
because nothing waits for it here.

## After a Change

| You did this | Do this |
| --- | --- |
| Edited a document | Nothing. The edit is live as soon as it's synced |
| Added, moved, renamed or deleted a document | `Invoke-MarkstrataRefresh` |
| Changed `categories.json` or `category-groups.json` | `Invoke-MarkstrataRefresh` in a new PowerShell session |
| Changed the settings of the web part | [Rebuild the renderer page](#rebuild-the-renderer-page) |

A refresh leaves an existing renderer page, the home page and the menu style as they are.

## Set the Home Page Later

`-SetHomePage` only works in the run that creates the renderer page. If the page already exists, the module skips it
and the home page stays as it is. Set it with PnP.PowerShell then, in the same session:

```powershell
Set-PnPHomePage -RootFolderRelativeUrl "SitePages/Wiki.aspx"
```

## Rebuild the Renderer Page

The renderer page gets its look from your [settings](settings.md#look-of-the-pages) when it's created, and a later run
doesn't change it. To apply new settings, delete `Wiki.aspx` in the Site Pages library and create it again:

```powershell
New-MarkstrataRenderer
```

Deleting it first is needed: PnP.PowerShell doesn't add a page whose name is taken, so `-Force` alone stops with
"already exists". Links and menu entries keep working, because the new page has the same address.

## Publish a Page Per Document

Most sites don't need this. If you want a real SharePoint page for each document, for example to give single pages their
own permissions, `Publish-MarkstrataLibrary` makes them under `SitePages/Docs`:

```powershell
Publish-MarkstrataLibrary -WhatIf
Publish-MarkstrataLibrary -Folder "Alpha" -Limit 5
Publish-MarkstrataLibrary
```

It reads the library in SharePoint and not your local folder, so let OneDrive finish first. Pages that exist are built
again by default, because `markdownPage.overwriteExisting` is on.

The menu still points at the renderer page. Set `navigation.useRendererLinks` to `false` in your
[settings](settings.md) if it should point at these pages.

### Remove Pages Without a Document

Deleting a document doesn't delete its page. This recycles the pages and empty folders that are left over:

```powershell
Publish-MarkstrataLibrary -OrphanOnly -WhatIf
Publish-MarkstrataLibrary -OrphanOnly
```

The renderer page and the site's home page are spared.

> [!CAUTION]
> **Don't combine `-OrphanOnly` or `-RemoveOrphan` with `-Folder`.** Only the documents in that folder count then, so the
> pages of all other folders look left over and are recycled too. The same can happen when a folder can't be read during
> the run. Look at `-WhatIf` first.

### Change the Look of These Pages

`Update-MarkstrataPageSetting` copies the web part settings from one page to all pages under `SitePages/Docs`, without
building them again. It takes them from the home page there, `Docs/Home.aspx`, or from the page that `-FromPage` names.
It doesn't touch the renderer page.

```powershell
Update-MarkstrataPageSetting -WhatIf
Update-MarkstrataPageSetting -UpdateConfig
```

`-UpdateConfig` also saves them in your own settings, so pages that you build later match.

## Retire Old Pages

`Remove-MarkstrataLegacyPage` clears out a site that had other pages before.

> [!CAUTION]
> **It recycles every page outside `SitePages/Docs`**, also the ones that people made by hand. Only the renderer page,
> the site's home page and the names you pass with `-Keep` stay.

```powershell
Remove-MarkstrataLegacyPage -Keep "Contact.aspx" -WhatIf
Remove-MarkstrataLegacyPage -Keep "Contact.aspx"
```

It asks once before it starts, and `-Force` skips the question. Add `-IncludePageRoot` to also retire the pages under
`SitePages/Docs`, once the renderer page has taken over.

Recycled pages stay in the site's recycle bin for 93 days, and you can restore them from there.
