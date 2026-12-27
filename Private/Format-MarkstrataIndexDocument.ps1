<#
    Turns the CONTENT of an index screen - a title, some sections, links - into the text of a file,
    in whichever language the library's documents are written. New-MarkstrataIndex decides what an
    index says; only this file knows how Markdown and HTML spell it.
#>

function Format-HtmlDocumentLink {
    <#
    .SYNOPSIS
        Render a link to another document as an HTML anchor.

    .DESCRIPTION
        The HTML counterpart of Format-MarkdownDocumentLink, and markdown.useWikiLinks picks the
        same two things here. HTML has no wiki links, so the form that addresses the DOCUMENT is a
        relative link to its file:

          true    <a href="Section/Page%20Two.html">     - the document in the library
          false   <a href="<server-relative page URL>">

        The HTML web part opens a relative link to another .html or .htm file in place, so a
        reader stays on the page. Unlike a wiki link it has to carry the file's own extension: a
        library may hold both .html and .htm, and nothing resolves the difference afterwards.

    .PARAMETER Folder
        Library-relative folder of the target. Empty for the library root.

    .PARAMETER FileName
        Target file name, including its extension.

    .PARAMETER Text
        Display text.

    .PARAMETER SourceFolder
        Library-relative folder of the document the link is written INTO.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [AllowEmptyString()][string]$Folder,
        [Parameter(Mandatory)][string]$FileName,
        [Parameter(Mandatory)][string]$Text,
        [AllowEmptyString()][string]$SourceFolder = ""
    )

    $config = Get-MarkstrataConfig
    if ([bool](Get-OptionalProperty $config.Markdown "useWikiLinks" $false)) {
        $target = Get-RelativeDocumentTarget -FromFolder $SourceFolder -ToFolder $Folder -LeafName $FileName
        # Segment by segment, so the slashes stay slashes. "#" and "?" in a file name would
        # otherwise end the path where the browser reads it.
        $url = (@($target -split "/") | ForEach-Object { [uri]::EscapeDataString($_) }) -join "/"
    }
    else {
        $leaf = [System.IO.Path]::GetFileNameWithoutExtension($FileName)
        $url = ConvertTo-MarkdownLinkUrl -Url (Get-MarkdownPageServerRelativeUrl -Folder $Folder -LeafName $leaf)
    }

    return '<a href="{0}">{1}</a>' -f [System.Net.WebUtility]::HtmlEncode($url), [System.Net.WebUtility]::HtmlEncode($Text)
}

function Format-MarkstrataIndexDocument {
    <#
    .SYNOPSIS
        The text of one index screen, as Markdown or as HTML.

    .DESCRIPTION
        The index file's OWN extension decides: .html and .htm are written as HTML and anything
        else as Markdown. That is the test the web part applies to the same file, so the two cannot
        disagree about what it holds.

    .PARAMETER FileName
        Name the index is written under.

    .PARAMETER Title
        The top-level heading.

    .PARAMETER Intro
        Optional plain-text paragraph under the title.

    .PARAMETER Section
        Objects with Heading (may be empty) and Links; each link has Folder, FileName and Text.

    .PARAMETER BackLink
        Optional link written at the foot, in the same shape as the links in a section.

    .PARAMETER SourceFolder
        Library-relative folder the index itself is in. Empty for the library root.
    #>
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)][string]$FileName,
        [Parameter(Mandatory)][AllowEmptyString()][string]$Title,
        [AllowEmptyString()][string]$Intro = "",
        [Parameter(Mandatory)][AllowEmptyCollection()][object[]]$Section,
        [object]$BackLink,
        [AllowEmptyString()][string]$SourceFolder = ""
    )

    $isHtml = @(".html", ".htm") -contains [System.IO.Path]::GetExtension($FileName).ToLowerInvariant()
    $blocks = [System.Collections.Generic.List[string]]::new()
    # Read here as well as in the link blocks below, where the linter cannot see it being used.
    $from = $SourceFolder

    if (-not $isHtml) {
        $link = {
            param($Target)
            $leaf = [System.IO.Path]::GetFileNameWithoutExtension($Target.FileName)
            Format-MarkdownDocumentLink -Folder $Target.Folder -LeafName $leaf -Text $Target.Text -SourceFolder $from
        }

        $blocks.Add("# $Title")
        if (-not [string]::IsNullOrWhiteSpace($Intro)) { $blocks.Add($Intro) }
        foreach ($part in $Section) {
            if ($part.Heading) { $blocks.Add("## $($part.Heading)") }
            $blocks.Add((@($part.Links | ForEach-Object { "- $(& $link $_)" }) -join "`n"))
        }
        if ($BackLink) {
            $blocks.Add("---")
            $blocks.Add((& $link $BackLink))
        }
        return ($blocks -join "`n`n").TrimEnd() + "`n"
    }

    $encode = { param($Text) [System.Net.WebUtility]::HtmlEncode($Text) }
    $link = {
        param($Target)
        Format-HtmlDocumentLink -Folder $Target.Folder -FileName $Target.FileName -Text $Target.Text -SourceFolder $from
    }

    $blocks.Add("<h1>$(& $encode $Title)</h1>")
    if (-not [string]::IsNullOrWhiteSpace($Intro)) { $blocks.Add("<p>$(& $encode $Intro)</p>") }
    foreach ($part in $Section) {
        if ($part.Heading) { $blocks.Add("<h2>$(& $encode $part.Heading)</h2>") }
        $items = @($part.Links | ForEach-Object { "  <li>$(& $link $_)</li>" }) -join "`n"
        $blocks.Add("<ul>`n$items`n</ul>")
    }
    if ($BackLink) {
        $blocks.Add("<hr>")
        $blocks.Add("<p>$(& $link $BackLink)</p>")
    }

    # A whole document rather than a fragment: the file is opened on its own too, from the library
    # or from a synced folder, and without the charset an accented title is garbled there.
    $lines = @(
        "<!doctype html>"
        "<html>"
        "<head>"
        '<meta charset="utf-8">'
        "<title>$(& $encode $Title)</title>"
        "</head>"
        "<body>"
        ($blocks -join "`n")
        "</body>"
        "</html>"
    )
    return ($lines -join "`n") + "`n"
}
