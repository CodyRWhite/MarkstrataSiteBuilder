# Settings

The defaults work for most sites, and `Initialize-MarkstrataConfig` asks for the rest. This page is for the moment when you
want something different.

## Where Settings Live

Your settings are in `%LOCALAPPDATA%\MarkstrataSiteBuilder\config.json`. The module lays them over its own defaults, so your
file only holds what you changed. **Don't edit `config/MarkstrataSiteBuilder.config.json` in the module folder:** an update
replaces it.

On a system without `%LOCALAPPDATA%`, the folder is under `$XDG_DATA_HOME`, or `~/.local/share` if that isn't set either.

To see what's in effect, and where the files are:

```powershell
Initialize-MarkstrataConfig -Show
```

## Change a Setting

Open the file in an editor:

```powershell
notepad "$env:LOCALAPPDATA\MarkstrataSiteBuilder\config.json"
```

Add the section and the setting. This one makes the pages light instead of dark:

```json
{
  "markdownPage": {
    "webPartProperties": { "colorMode": "light" }
  }
}
```

- **Name only what you change.** Everything next to it keeps its default, also inside `webPartProperties`. A list, such as
  `documentExtensions`, is replaced as a whole.
- **An empty value is ignored**, and the default stays.
- **A name that starts with `_`** is a comment.
- **Open a new PowerShell session** afterwards, so that nothing old is remembered.

## Site and Library

| Setting | Default | What it does |
| --- | --- | --- |
| `sharePoint.siteUrl` | empty | The full address of the site |
| `sharePoint.pagesLibrary` | `Site Pages` | The library for the renderer page |
| `sharePoint.categoryColumn` | empty | A text column in that library that gets the category of each page. Only for a page per document, and the column has to exist |
| `markdown.libraryRoot` | empty | The local folder with your documents. `{UserProfile}` stands for your profile folder |
| `markdown.libraryServerRelativeUrl` | empty | The path of the same library in SharePoint, such as `/sites/docs/Shared Documents` |
| `markdown.documentLibrary` | `Documents` | The title of that library. For the standard library it's `Documents`, even though the path says `Shared Documents` |
| `markdown.documentExtensions` | `[".md"]` | Which files count as documents |
| `markdown.mediaFolder` | `_media` | The folder that `Move-MarkstrataMedia` copies images to |
| `markdown.useWikiLinks` | `true` | Whether index files use wiki links. `false` writes links to pages |
| `markdown.legacyMediaLibrary` | empty | The library that the two image commands use without `-AttachmentLibrary` |

## Signing In

`Register-MarkstrataApp` fills these in.

| Setting | Default | What it does |
| --- | --- | --- |
| `auth.clientId` | empty | The app registration to sign in with |
| `auth.tenantId` | empty | Its tenant, such as `contoso.onmicrosoft.com` |
| `auth.certificateThumbprint` | empty | The certificate in `CurrentUser\My`. If it's set, the module connects without a person |
| `auth.appDisplayName` | `MarkstrataSiteBuilder` | The name for a new app registration. The sign-in app gets " Login" added |
| `auth.sitePermission` | `Manage` | What the app for unattended runs may do on the site: `Read`, `Write`, `Manage` or `FullControl` |

## Pages

| Setting | Default | What it does |
| --- | --- | --- |
| `markdownPage.componentId` | The Markdown web part | Which web part the pages are built with, see [Use a Library of HTML Files](#use-a-library-of-html-files) |
| `markdownPage.componentName` | `Markstrata - Markdown` | Only used if no web part has that ID, and the run says so |
| `markdownPage.rendererPage` | `Wiki.aspx` | The name of the renderer page |
| `markdownPage.strataDocEncoding` | `none` | How much of a document's path is escaped in links: `none`, `spaces` or `full` |
| `markdownPage.layoutType` | `SingleWebPartAppPage` | The page layout. This one has the full width and no banner |
| `markdownPage.pageRootFolder` | `Docs` | The folder in Site Pages for a page per document |
| `markdownPage.publish` | `true` | Publish pages right away |
| `markdownPage.overwriteExisting` | `true` | Build a document's page again if it exists. The renderer page isn't affected |

The characters `%`, `&`, `#` and `+` are always escaped, whatever `strataDocEncoding` says, because a link wouldn't work
otherwise.

## Index Files

| Setting | Default | What it does |
| --- | --- | --- |
| `markdownIndex.homeFileName` | `Home.md` | The file name of the home page |
| `markdownIndex.indexFileName` | `{Category}.md` | The file name of a category's index. `{Category}` becomes the name of the folder |
| `markdownIndex.homeTitle` | `Documentation` | The title of the home page and of the renderer page |
| `markdownIndex.homeIntro` | empty | A line of text under that title |
| `markdownIndex.backLinkText` | empty | The text of a link back to the home page at the end of each index. Empty means no link |

## Menu

| Setting | Default | What it does |
| --- | --- | --- |
| `navigation.location` | `QuickLaunch` | Where the menu goes. A communication site shows `QuickLaunch` at the top. `TopNavigationBar` is only right for a classic team site that shows its top bar |
| `navigation.includeHome` | `true` | Add the entry "Home" |
| `navigation.useGroups` | `true` | Put the categories in groups. `false` puts them side by side |
| `navigation.groupFile` | `category-groups.json` | The file with the groups, as a name or a full path |
| `navigation.includePages` | `false` | Add each document under its category. That's slow to build and makes long menus |
| `navigation.pruneFooter` | `true` | Remove footer links to other pages of the site, see [What a Rebuild Removes](menu.md#what-a-rebuild-removes) |
| `navigation.useRendererLinks` | `true` | Point the menu at the renderer page. `false` points it at a page per document |
| `categories.listFile` | `categories.json` | The file with the names of the categories, as a name or a full path |

## Look of the Pages

Everything in `markdownPage.webPartProperties` goes to the web part when a page is created. For a page that exists already,
see [Rebuild the Renderer Page](build.md#rebuild-the-renderer-page). The [documentation of the web part](https://markstrata.com/docs/)
explains what each option does.

<details>
<summary>All options with their defaults</summary>

| Option | Default |
| --- | --- |
| `allowHtml` | `false` |
| `backToTop` | `left` |
| `checkWikiLinks` | `true` |
| `codeSize` | `normal` |
| `colorMode` | `dark` |
| `contentSource` | `library` |
| `contentWidth` | `wide` |
| `density` | `compact` |
| `diagramWidth` | `fit` |
| `enableAnchors` | `true` |
| `enableAutoRefresh` | `true` |
| `enableImageZoom` | `true` |
| `enableMath` | `true` |
| `enableMermaid` | `true` |
| `enableSyntaxHighlighting` | `true` |
| `enableTableSort` | `true` |
| `enableVersionHistory` | `true` |
| `enableWikiLinks` | `true` |
| `fileUrl` | empty |
| `fillHeight` | `true` |
| `followDocumentLinks` | `true` |
| `imageAlign` | `left` |
| `pinMeta` | `true` |
| `showCodeHeader` | `true` |
| `showLineNumbers` | `true` |
| `showPrintButton` | `true` |
| `showReadingTime` | `true` |
| `showSourceInfo` | `true` |
| `showThemeSwitcher` | `true` |
| `textSize` | `normal` |
| `themeFamily` | `github` |
| `tocMaxLevel` | `3` |
| `tocPosition` | `left` |
| `tocWidthMode` | `auto` |
| `tocWidthUnit` | `em` |
| `tocWidthValue` | `15` |
| `toolbarVisibility` | `always` |
| `wrapCodeLines` | `false` |

</details>

> [!NOTE]
> Leave `contentSource` at `library`. The module sets it, and the library and the file to show, for each page itself.

## Use a Library of HTML Files

> [!NOTE]
> **Index files in HTML are newer than version 1.5.0.** With the tag `v1.5.0`, an HTML library gets a menu, but no
> usable index pages. The `main` branch writes them.

The Markstrata package brings two web parts, and they read different files:

| Web part | Reads | `componentId` |
| --- | --- | --- |
| Markstrata - Markdown | `.md` | `74aecd51-7619-4ca6-b81a-6c670d6098b3` |
| Markstrata - HTML | `.html`, `.htm` | `36ac307a-2d6b-439b-8ce0-82640db75ecb` |

For a library of HTML files, set all three of these:

```json
{
  "markdown": { "documentExtensions": [".html", ".htm"] },
  "markdownPage": { "componentId": "36ac307a-2d6b-439b-8ce0-82640db75ecb" },
  "markdownIndex": { "indexFileName": "{Category}.html", "homeFileName": "Home.html" }
}
```

The names of the index files have to end like your documents, or they aren't recognised as index files.
`Test-MarkstrataAccess` checks that. The HTML web part has options of its own. Their defaults are in the module's
`config/MarkstrataSiteBuilder.config.json` under `_htmlWebPartProperties`, ready to copy into `webPartProperties`.

Wiki links and the image commands are for Markdown only.

### Try the Other Web Part for One Run

`-ComponentId` picks a web part for a single run, without a change in your settings. Check first that the site has it:

```powershell
Test-MarkstrataAccess -ComponentId "36ac307a-2d6b-439b-8ce0-82640db75ecb"
```

`New-MarkstrataRenderer`, `New-MarkstrataPage` and `Publish-MarkstrataLibrary` take the same option. If the site doesn't have
that web part, they stop with an error and never take another one.

## Settings Without Effect

These are in the shipped file, but nothing reads them today:

- `run.dryRun` and `run.batchSize`
- `markdown.overwriteExisting` and `markdown.imageUrlBase`
- `markdownIndex.enabled` and `categories.enabled`

> [!WARNING]
> **`run.dryRun` doesn't protect you.** Use `-WhatIf` on the command if you only want to see what would happen.
