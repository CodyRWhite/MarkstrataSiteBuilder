# Troubleshooting

Start with this command. It only reads, and it finds most problems in one go:

```powershell
(Test-MarkstrataAccess).Checks | Format-Table Name, Status, Detail -Wrap
```

## The Module Doesn't Load

- **PnP.PowerShell is missing.** Install it with `Install-Module PnP.PowerShell -Scope CurrentUser`.
- **PowerShell is too old.** `$PSVersionTable.PSVersion` shows the version. PnP.PowerShell 3.x needs 7.4, and the blue
  Windows PowerShell 5.1 is a different program. Start `pwsh`.
- **Windows blocks files from a zip download.** Run `Get-ChildItem -Recurse | Unblock-File` in the module folder.

## Signing In Fails

| Message or sign | What to do |
| --- | --- |
| `No target site configured` | Run `Initialize-MarkstrataConfig` |
| `Not connected` | Run `Connect-MarkstrataSite`. Each new session needs it |
| Refused right after the app was created | Wait a minute and try again. The consent needs a moment to spread |
| `this session cannot prompt` | Run `Register-MarkstrataApp` once in a normal PowerShell window |
| `auth.clientId is set but auth.tenantId is not` | Save the tenant with `Initialize-MarkstrataConfig -TenantId` |
| `Site grant failed`, often with 403 | Get added to the site's Owners group. The message also has the command that an owner can run for you |
| A tenant whose SharePoint address has another name | Pass it: `Register-MarkstrataApp -Tenant "contoso.onmicrosoft.com"` |

## The Refresh Waits and Then Stops

`OneDrive has not finished syncing` means that your folder and the library don't hold the same documents. The message lists
up to five that are missing. Check that OneDrive is running and shows no errors, and that the settings name the same library
as the folder:

```powershell
Initialize-MarkstrataConfig -Show
```

A document that only exists in SharePoint counts as a difference too. A large first upload may need more time:

```powershell
Invoke-MarkstrataRefresh -SyncTimeoutMinutes 60
```

## Pages Stay Empty

- **`No web part matches`** means that the site doesn't have the web part from your settings. The message lists the Markstrata
  web parts that are there. If there are none, [install the package](https://markstrata.com/install/) and add it to the
  site.
- **Pages from before version 1.2.0** can be blank even though the run reported success. Build them again.
- **HTML documents** need the HTML web part and three settings, see
  [Use a Library of HTML Files](settings.md#use-a-library-of-html-files).

## A Document Is Missing

On the home page, in an index or in the menu:

- **It isn't in a folder.** Documents next to `Home.md` aren't listed. Move it into a category folder.
- **It has the name of its category folder.** `Alpha\Alpha.md` is the index file, and each build writes it new. Get the old
  text from the version history of the library and save it under another name.
- **It's another kind of file.** `markdown.documentExtensions` says what counts as a document.
- **The indexes are older than the document.** Run `Invoke-MarkstrataRefresh`.

## A Link Leads Nowhere

- **Wiki links start from the folder of the document.** For a document in another folder, write the way there, such as
  `[[../Beta/Page Four]]`.
- **Links written by hand** to the renderer page need `%`, `&`, `#` and `+` escaped as `%25`, `%26`, `%23` and `%2B`.
  Links that the module writes have that already.
- **Links to pages** only work with [a page per document](build.md#publish-a-page-per-document).

## The Menu Isn't Right

- **A category is under "Other".** It's in no group. Add the name that people see to `category-groups.json`.
- **A change in one of the two files does nothing.** Start a new PowerShell session, and check with
  `Initialize-MarkstrataConfig -Show` that you edited the right copy.
- **Entries hide behind `...`.** There are too many at the top. Use [fewer groups](menu.md#group-the-categories).
- **Your own entries are gone.** Each rebuild [writes the whole menu new](menu.md#what-a-rebuild-removes).

## The Home Page or the Look Doesn't Change

The renderer page is only set up when it's created. See [Set the Home Page Later](build.md#set-the-home-page-later) and
[Rebuild the Renderer Page](build.md#rebuild-the-renderer-page).

## Something Was Deleted

Pages and files go to the site's recycle bin, and you can restore them for 93 days. Menu entries and footer links don't go
there and have to be made again.

## Read the Log

Each run writes a log of its own to `%APPDATA%\MarkstrataSiteBuilder\logs`:

```powershell
Get-ChildItem "$env:APPDATA\MarkstrataSiteBuilder\logs" |
    Sort-Object LastWriteTime |
    Select-Object -Last 1 |
    Get-Content
```

It opens with colours in CMTrace or OneTrace, and reads fine in any text editor. Logs older than 30 days, and all but the
newest 30, are deleted.

> [!IMPORTANT]
> A log holds your user name, the name of your computer, and the address of your site. Remove them before you share it, for
> example in an [issue on GitHub](https://github.com/CodyRWhite/MarkstrataSiteBuilder/issues).
