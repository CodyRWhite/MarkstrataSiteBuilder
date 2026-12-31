# Images and Links

Where pictures go, how one document points at another, and how to tidy up an older library. Everything here is for
Markdown documents: the link and image commands skip HTML files.

## Add an Image

Make a folder `_media` in the library, next to your category folders, and save the picture there. A document in the folder
`Alpha` then shows it like this:

```markdown
![Front panel](../_media/front-panel.png)
```

The path starts from the folder of the document, so it needs one `../` for each folder on the way up. OneDrive uploads the
picture together with the document. Keep only pictures in `_media`: without documents in it, the folder stays out of the
menu and the home page.

## Link to Another Document

A wiki link names the document and not a page, so it keeps working when pages change:

```markdown
[[Page Two]]
[[Page Two|the second page]]
[[Section/Page Three]]
[[../Beta/Page Four]]
[[Page Two#Settings]]
```

**The path starts from the folder of the document, too.** `[[Page Two]]` finds a file in the same folder only, and there's
no search through the library. Leave out `.md`.

The generated index files use wiki links as well. Set `markdown.useWikiLinks` to `false` in your [settings](settings.md) for
links to pages, which only makes sense with
[a page per document](build.md#publish-a-page-per-document). The page [Linking](https://markstrata.com/linking/) of the web
part shows every kind of link.

## Convert the Links of a Library

`Convert-MarkstrataLink` changes all documents in your local folder, and works without a connection:

```powershell
Convert-MarkstrataLink -UseWikiLinks -WhatIf
Convert-MarkstrataLink -UseWikiLinks
```

- **It converts links to the pages of this site** that start with a path, such as
  `/sites/docs/SitePages/Docs/Alpha/Page One.aspx`. Links with the full `https://` address stay as they are.
- **A link whose document isn't in the library stays as it is.** The result lists it under `Unresolved`.
- **Code and images are left alone.**

The way back is `-UsePageLinks`. Those links lead to the pages that `Publish-MarkstrataLibrary` makes, so publish the pages
before you convert.

> [!TIP]
> The command writes into your documents. The version history of the library has the old text, but a copy of the folder is
> quicker to go back to.

## Move Images Out of an Older Library

Pictures in another library, for example Site Assets, can't be edited next to the documents. This brings them over:

```powershell
Move-MarkstrataMedia -AttachmentLibrary "Site Assets" -WhatIf
Move-MarkstrataMedia -AttachmentLibrary "Site Assets"
```

- **It copies the pictures that your documents use** into `_media`, inside SharePoint. The originals stay where they are.
- **It gives them a readable name** made of the document and the description, so `Screenshot3.PNG` in "Page One" with the
  description "Front panel" becomes `page-one-front-panel.png`. A picture in two documents is copied twice.
- **It writes the new addresses into your documents.** `-SkipRewrite` leaves that out.

Let OneDrive finish, and look at a few documents before you clean up.

## Clean Up Unused Images

`Remove-MarkstrataOrphanMedia` recycles the files of a library that no document uses.

> [!CAUTION]
> **It looks at everything in that library, not only at pictures.** Whatever your Markdown documents don't show as an image
> counts as unused. That includes files that other pages or the site itself use, such as a logo in Site Assets.
> **Never** point it at the library with your documents, because the documents themselves would count as unused.

It also doesn't see every image. These count as unused, even if they show on a page:

- Images with a full `https://` address.
- Images written as an HTML `<img>` tag or as a wiki embed.
- Images in documents that aren't in your local folder.

So look at the list first, and protect files by name with `-Keep`:

```powershell
Remove-MarkstrataOrphanMedia -AttachmentLibrary "Site Assets" -WhatIf
Remove-MarkstrataOrphanMedia -AttachmentLibrary "Site Assets" -Keep "logo.png", "banner.jpg"
```

It asks once before it starts, and `-Force` skips the question. Files go to the site's recycle bin, and you can restore
them for 93 days.
