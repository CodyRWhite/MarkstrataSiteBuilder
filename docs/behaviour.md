# Behaviour and Design Notes

The other guides say what to do. This page says how the module behaves underneath, for the moment when you wonder why.

## Settings and the Module Folder

**Nothing is ever written to the module folder.** Your settings, the category list and the menu groups live in
`%LOCALAPPDATA%\MarkstrataSiteBuilder`. The `config/` folder of the module holds the defaults and the templates that your
files are copied from, and is only read.

That's why an installation under `Program Files`, or in any folder that you can't write to, works like a copy of the
repository. It also keeps a module update from taking your settings with it.

`categories.json` and `category-groups.json` are created by `Initialize-MarkstrataConfig`, or the first time anything
reads them.

## Two Projects, Two Releases

The module and the [Markstrata web part](https://github.com/CodyRWhite/Markstrata) are released separately. A web part
goes to a tenant app catalogue, and a PowerShell module doesn't.

## Index Files

- **A category's index** is named after its folder, such as `Alpha/Alpha.md`. It lists the documents, and the subfolders
  as sections.
- **The home index** lists every category, grouped like the menu.
- **There are no document counts.** A count on a generated page is wrong as soon as somebody adds a document without a
  new run.
- **An index named `.html` or `.htm` is written as HTML**, with ordinary relative links that the HTML web part opens in
  place.

## Characters That Are Always Escaped

Four characters in a document name are escaped in a URL, whatever `markdownPage.strataDocEncoding` says:

| Character | What would happen without it |
| --- | --- |
| `&` | It splits the query string |
| `#` | It's taken as the page fragment |
| `+` | It's read as a space |
| `%` | It's read as the start of an escape |

The first two fail silently, which is why they aren't left to the setting.

## Web Part Selection

**Pages are built with a web part ID, not a name.** Display names have changed once already, and a bare `Markstrata` now
matches neither of the two web parts.

- **Both IDs are in the shipped settings file.** The HTML one and its default options sit under `_htmlComponentId` and
  `_htmlWebPartProperties`. Names that start with `_` are ignored when the file is read.
- **`componentName` is only a fallback** for an ID that matches nothing, and a build that falls back says so. A name that
  matches two web parts is an error and not a guess.
- **An ID that you pass with `-ComponentId` never falls back to a name.** Another web part would build pages that look
  fine and render wrong.
- **`-ComponentId` works per page or per run**, so one library can keep some documents on each web part.

The publish run, the menu and the wait for OneDrive all follow `markdown.documentExtensions`. `Convert-MarkstrataLink`
and the image commands stay Markdown only, because wiki links and Markdown image syntax are features of Markdown.

To list the web parts that a site has:

```powershell
Get-PnPAvailablePageComponents -Page Wiki.aspx |
    Where-Object Name -like "*Markstrata*" | Select-Object Name, Id
```

## Logs

Each run writes one file, never overwritten, to `%APPDATA%\MarkstrataSiteBuilder\logs`, named
`MarkstrataSiteBuilder_<yyyyMMdd_HHmmss>_<pid>.log`. The first lines name the run: user, machine, module version and
PowerShell version. The module keeps at most 30 files and 30 days, whichever is stricter.
