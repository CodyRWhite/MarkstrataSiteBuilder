# Organise the Menu

The menu comes from your folders, so it works without any setup. Two small files let you give categories nicer names and
put them in groups. A SharePoint menu shows about five or six entries and hides the rest behind a `...` that nobody
clicks, so a few groups beat twenty categories.

## What Ends Up in the Menu

| In the library | In the menu |
| --- | --- |
| `Home.md` | The entry "Home" |
| A top-level folder with documents | A category. It opens the index page of that folder |
| A folder inside a category | Not in the menu. It's a section on the category's index page |
| A document in a category | Not in the menu, but on the index page. `navigation.includePages` adds it |
| A document next to `Home.md`, in no folder | Not in the menu and not on the home page. Put it in a folder |
| A folder that starts with `_` | Not in the menu |

> [!NOTE]
> The underscore only keeps a folder out of the menu. If it holds documents, it still gets an index file and shows on the
> home page, so `_drafts` isn't a place to hide drafts.

Group names are labels and not links, because there is no document behind them.

## Where the Two Files Are

Both are in `%LOCALAPPDATA%\MarkstrataSiteBuilder`. `Initialize-MarkstrataConfig` puts them there, and this shows their
full paths:

```powershell
Initialize-MarkstrataConfig -Show
```

Edit these copies and not the ones in the `config` folder of the module. Those are templates, and an update replaces
them.

## Rename a Category

`categories.json` lists the names that people should see. A folder can't always have the name you want: the folder is
called `Gamma and Delta`, and the menu should read "Gamma & Delta".

```json
{
  "categories": ["Gamma & Delta", "Alpha", "Beta"]
}
```

The module turns each name into a folder name and looks for that folder: `&` becomes `and`, round brackets are dropped,
and characters that SharePoint doesn't take become `-`. A folder that isn't on the list keeps its own name.

## Group the Categories

`category-groups.json` says which group each category sits under:

```json
{
  "defaultGroup": "Other",
  "groups": [
    { "name": "Guides", "categories": ["Alpha", "Gamma & Delta"] },
    { "name": "Reference", "categories": ["Beta"] }
  ]
}
```

- **Use the names that people see**, so "Gamma & Delta" and not the folder name.
- **A category in no group** goes to the `defaultGroup`, so nothing gets lost.
- **An empty group** is left out.

The home page shows the same groups as headings.

## Change the Order

- **Groups** come in the order of the file. The default group is last, unless it's in the list itself.
- **Categories in a group** are always sorted from A to Z.
- **Without groups** (`navigation.useGroups` set to `false`), categories follow the order of `categories.json`, and the
  ones that aren't listed come after them from A to Z.

## Apply Your Changes

Start a new PowerShell session, because a running one remembers the old files. Import the module there, and then:

```powershell
Connect-MarkstrataSite
New-MarkstrataIndex
Update-MarkstrataNavigation
```

## What a Rebuild Removes

> [!WARNING]
> **`Update-MarkstrataNavigation` empties the menu before it writes the new one.** It clears both places where SharePoint
> keeps menu entries (`QuickLaunch` and `TopNavigationBar`), including entries added by hand. They don't go to the recycle
> bin. Write down what you want to add again.

A new communication site has footer links to its sample pages. The rebuild also removes footer links to pages of the same
site outside `SitePages/Docs`, because they often lead nowhere once those pages are gone. Links that start with `https://`
stay. Set `navigation.pruneFooter` to `false` to keep them all.

`-WhatIf` shows how many categories would get an entry and changes nothing:

```powershell
Update-MarkstrataNavigation -WhatIf
```

## Choose the Menu Style

A rebuild changes the entries and never the style. To change the style on purpose, use one of these:

```powershell
Update-MarkstrataNavigation -MegaMenu
Update-MarkstrataNavigation -CascadingMenu
```

`MenuStyle` in the result says what happened: `Unchanged`, `MegaMenu`, `CascadingMenu` or `Failed`, and `WhatIf` for a dry
run. Up to version 1.2.0 each rebuild forced the mega menu. The old setting `navigation.megaMenu` is ignored now, with a
warning.

## Share the Files with a Team

Put full paths into your own [settings](settings.md#change-a-setting), and everybody works with the same two files:

```json
{
  "categories": { "listFile": "\\\\files.contoso.com\\docs\\categories.json" },
  "navigation": { "groupFile": "\\\\files.contoso.com\\docs\\category-groups.json" }
}
```

The module doesn't create files at a full path, so copy them there first.
