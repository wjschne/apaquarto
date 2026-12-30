--- Sets the docx fonts and page size from the mainfont, monofont and
--- papersize YAML options.
---
--- Nearly every style in apaquarto.docx asks for the theme font
--- (w:asciiTheme="minorHAnsi" and friends), so mainfont is set in the
--- reference document's theme (word/theme/theme1.xml).
---
--- A Word theme has no monospace font, so monofont is set in
--- word/styles.xml instead. The syntax highlighting styles (NormalTok,
--- KeywordTok, and the rest) name their font explicitly, and the
--- SourceCode and VerbatimChar styles are given the font as well so that
--- code blocks without highlighting and inline code match. Those two
--- styles inherit the theme font when monofont is not set, which is why
--- inline code is in the main font by default.
---
--- The page size is the w:pgSz of the section properties in
--- word/document.xml. Pandoc ignores papersize when it writes docx, and it
--- takes both the page size and the margins from the reference document,
--- so papersize is set there too. Setting it before pandoc writes also
--- means images given a percentage width are scaled to the new text width.
---
--- numbered-lines is set in those same section properties, as their
--- w:lnNumType. It belongs there because a section's line numbering, its
--- page size and the headerReference that carries the running head are all
--- properties of one section: adding a <w:sectPr> of its own to the body to
--- carry the line numbering, as apaquarto once did, splits the document into
--- a section with no header and takes the running head away (issue #104).
---
--- The running head is held in a content control in word/header2.xml, bound
--- to the document's description, which frontmatter.lua sets to the short
--- title. Word fills such a control in from its binding when it opens the
--- file, but a viewer that does not resolve data bindings shows the control's
--- placeholder instead, so the running head came out as "[Comments]" or as
--- nothing at all. The text is written into the control as well, which leaves
--- the binding in place for Word and gives every other viewer something to
--- show.
---
--- With continued-titles the page header also holds the fields that title a
--- table on the pages it runs on to; docxcontinued.lua says how they work.
---
--- The pages Quarto turns for a landscape div are finished here: their section
--- breaks are given the document's own headers, page size and margins, the
--- page number is moved to the margin of the wider page, and a title that
--- comes first on a page loses the blank line above it.
---
--- The link colours are written here too: a character style for each of
--- linkcolor, urlcolor, citecolor and filecolor, which docxlinkcolor.lua
--- hands to the links themselves.
---
--- Pandoc reads the reference document when it writes the output, which
--- happens after all filters have run, so patching the reference document
--- here is picked up by the writer. This is the one filter that writes it,
--- once a render, with everything the render asks for; see referencedoc.lua.
---
--- The fonts, page size, line numbering and running-head control the
--- reference document shipped with are recorded in xml comments the first
--- time it is patched, so that a later render without mainfont, monofont,
--- papersize or numbered-lines restores them, and so that every render
--- rewrites the shipped running-head control rather than its own last
--- attempt at one.

--- This filter only runs on docx format
if FORMAT ~= "docx" then
  return
end

local theme_path = "word/theme/theme1.xml"
local styles_path = "word/styles.xml"
local document_path = "word/document.xml"
local header_pattern = "^word/header%d*%.xml$"
local footer_pattern = "^word/footer%d*%.xml$"
local rels_path = "word/_rels/document.xml.rels"

--- Styles that hold code but take their font from the theme by default
local code_styles = {
  SourceCode = true,
  VerbatimChar = true
}

--- Page sizes as width, height and the paper code word writes, in twips
--- (a twentieth of a point, so 1440 to the inch)
local paper_sizes = {
  a3 = {16838, 23811, 8},
  a4 = {11906, 16838, 9},
  a5 = {8391, 11906, 11},
  b5 = {9978, 14173, 13},
  executive = {10440, 15120, 7},
  legal = {12240, 20160, 5},
  letter = {12240, 15840, 1},
  tabloid = {15840, 24480, 3}
}

local utilsapa = require("utilsapa")
local referencedoc = require("referencedoc")
local trim = utilsapa.trim

--- mainfont and monofont can be a stack of fonts (the html format sets
--- "Times, Times New Roman, serif"). Word wants a single font, and the
--- font name goes into xml attributes, so drop anything needing escapes.
local function clean_font(value)
  if not value then return "" end
  local font = trim(trim(pandoc.utils.stringify(value)):match("^[^,]*") or "")
  font = font:match('^"(.*)"$') or font:match("^'(.*)'$") or font
  return (font:gsub('[<>&"]', ""))
end

local function marker_pattern(key)
  return "<!%-%-%s*apaquarto%-original%-" .. key .. ":%s*(.-)%s*%-%->"
end

local function get_marker(xml, key)
  return xml:match(marker_pattern(key))
end

local function strip_marker(xml, key)
  return (xml:gsub(marker_pattern(key), ""))
end

local function make_marker(key, value)
  return "<!-- apaquarto-original-" .. key .. ": " .. value .. " -->"
end

--- Set the typeface of the <a:latin/> element in majorFont and minorFont
local function set_latin_typeface(scheme, font)
  return (scheme:gsub('(<a:latin[^>]-typeface=")[^"]*(")', function(before, after)
    return before .. font .. after
  end))
end

local function patch_theme(theme, mainfont)
  local first, last = theme:find("<a:fontScheme.-</a:fontScheme>")
  if not first then return nil end
  local scheme = theme:sub(first, last)
  local opentag = scheme:match("^<a:fontScheme[^>]*>")
  if not opentag then return nil end

  --- The font the reference document shipped with
  local original = get_marker(scheme, "mainfont") or
    scheme:match('<a:majorFont>.-<a:latin[^>]-typeface="([^"]*)"') or ""
  local font = mainfont ~= "" and mainfont or original

  local body = strip_marker(scheme:sub(#opentag + 1), "mainfont")
  local marker = font ~= original and make_marker("mainfont", original) or ""
  local newscheme = opentag .. marker .. set_latin_typeface(body, font)

  return theme:sub(1, first - 1) .. newscheme .. theme:sub(last + 1)
end

local function each_style(styles)
  return styles:gmatch("<w:style%s.-</w:style>")
end

local function find_style(styles, id)
  for style in each_style(styles) do
    if style:match('w:styleId="([^"]*)"') == id then return style end
  end
end

local function style_font(style)
  if not style then return nil end
  return style:match('<w:rFonts[^>]-w:ascii="([^"]*)"')
end

--- Rename a font wherever a style names it explicitly
local function rename_font(style, from, to)
  if from == "" or from == to then return style end
  return (style:gsub("<w:rFonts[^>]*>", function(rfonts)
    return (rfonts:gsub('(=")([^"]*)(")', function(before, value, after)
      if value == from then return before .. to .. after end
    end))
  end))
end

--- Give a style an explicit font, or remove the one it has when font is ""
local function set_style_font(style, font)
  local rfonts = '<w:rFonts w:ascii="' .. font .. '" w:hAnsi="' .. font .. '"/>'
  local first, last = style:find("<w:rPr>.-</w:rPr>")
  if first then
    local body = style:sub(first, last):match("^<w:rPr>(.-)</w:rPr>$")
    body = (body:gsub("<w:rFonts[^>]*>", ""))
    if font ~= "" then body = rfonts .. body end
    local rpr = body ~= "" and "<w:rPr>" .. body .. "</w:rPr>" or ""
    return style:sub(1, first - 1) .. rpr .. style:sub(last + 1)
  end
  if font == "" then return style end
  --- w:rPr comes after w:pPr in a style
  local rpr = "<w:rPr>" .. rfonts .. "</w:rPr>"
  local ppr = style:find("</w:pPr>", 1, true)
  if ppr then
    return style:sub(1, ppr + 7) .. rpr .. style:sub(ppr + 8)
  end
  local closetag = "</w:style>"
  return style:sub(1, #style - #closetag) .. rpr .. closetag
end

--- The paragraph properties a dissertation's styles take. The Graduate School
--- sets the body double spaced, which is what Normal carries, but a block
--- quotation, a note and the entries of the reference list single spaced, with
--- a double space between one entry and the next and the whole of a quotation
--- half an inch in on the left and the right, which the Graduate School asks
--- for though APA does not. NextBlockText and the attribution's style are
--- based on BlockText and take its indents. A line of twelve point Times is 13.8
--- points deep in word, so the 276 twips under a paragraph are the second line
--- that makes the gap between two of them a double space.
---
--- A block quotation is given those 276 twips as well. Word hangs the extra
--- half of a double-spaced line below the line rather than above it, so a
--- single-spaced paragraph leaves nothing under its last line, and the
--- paragraph after a quotation would otherwise sit a single space from it
--- while the paragraph before it sits a double space away.
---
--- Each style's properties are written out in full rather than added to what
--- the reference document ships, so that they read as the handbook's rule
--- rather than as a difference from it, and so that a document that brings a
--- reference document of its own still gets them. What was there before is
--- kept in a marker, and every other mode puts it back.
local single_spaced = '<w:spacing w:after="276" w:line="240" w:lineRule="auto"/>'
local thesis_properties = {
  BlockText = single_spaced
    .. '<w:ind w:left="720" w:right="720" w:firstLine="0"/>',
  NextBlockText = single_spaced .. '<w:ind w:firstLine="720"/>',
  Bibliography = single_spaced .. '<w:ind w:left="720" w:hanging="720"/>',
  --- A numbered note, whose first line the handbook asks to be indented half
  --- an inch. Its turned lines run to the margin.
  FootnoteText = single_spaced .. '<w:ind w:firstLine="720"/>'
}

--- Give a style the paragraph properties it is to carry, or take away the ones
--- it has when properties is nil, and say what it had.
local function set_style_properties(style, properties)
  local first, last = style:find("<w:pPr>.-</w:pPr>")
  local original = first and
    style:sub(first, last):match("^<w:pPr>(.-)</w:pPr>$") or ""
  local ppr = properties and "<w:pPr>" .. properties .. "</w:pPr>" or ""
  if first then
    return style:sub(1, first - 1) .. ppr .. style:sub(last + 1), original
  end
  if ppr == "" then return style, original end
  --- w:pPr comes before w:rPr in a style
  local rpr = style:find("<w:rPr>", 1, true)
  if rpr then
    return style:sub(1, rpr - 1) .. ppr .. style:sub(rpr), original
  end
  local closetag = "</w:style>"
  return style:sub(1, #style - #closetag) .. ppr .. closetag, original
end

local function patch_styles(styles, monofont, thesis)
  --- The fonts the reference document shipped with. The highlighting
  --- styles and the code styles are recorded separately because the code
  --- styles have no font of their own by default.
  local current = style_font(find_style(styles, "NormalTok")) or ""
  local original_mono = get_marker(styles, "monofont") or current
  local original_code = get_marker(styles, "codefont") or
    style_font(find_style(styles, "VerbatimChar")) or ""

  local mono = monofont ~= "" and monofont or original_mono
  local code = monofont ~= "" and monofont or original_code

  --- The properties those styles had before any render changed them. An empty
  --- marker is a style that carried none, which is what every mode but thesis
  --- puts back.
  local original_properties = {}
  for id in pairs(thesis_properties) do
    original_properties[id] = get_marker(styles, "ppr" .. id)
    styles = strip_marker(styles, "ppr" .. id)
  end

  styles = strip_marker(strip_marker(styles, "monofont"), "codefont")
  local first, last = styles:find("<w:styles%s[^>]*>")
  if not first then return nil end

  local property_markers = {}
  local newstyles = styles:gsub("<w:style%s.-</w:style>", function(style)
    local id = style:match('w:styleId="([^"]*)"') or ""
    if thesis_properties[id] then
      local _, had = set_style_properties(style, nil)
      local original = original_properties[id] or had
      local wanted = thesis and thesis_properties[id]
        or (original ~= "" and original or nil)
      --- The marker is written whenever the style is not left as it shipped,
      --- and not only when this render is the one that changes it: a second
      --- thesis render finds the properties already set and would otherwise
      --- drop the marker that says what it replaced.
      if (wanted or "") ~= original then
        property_markers[#property_markers + 1] =
          make_marker("ppr" .. id, original)
      end
      if (wanted or "") == had then return nil end
      return (set_style_properties(style, wanted))
    end
    if code_styles[id] then
      return set_style_font(style, code)
    elseif id:match("Tok$") then
      return rename_font(style, current, mono)
    end
  end)

  local markers = table.concat(property_markers)
  if mono ~= original_mono or code ~= original_code then
    markers = markers .. make_marker("monofont", original_mono) ..
      make_marker("codefont", original_code)
  end

  return newstyles:sub(1, last) .. markers .. newstyles:sub(last + 1)
end

--- The line spacing of a table's rows, from table-spacing, double unless it
--- or a journal or doc mode asks otherwise. The spacing is a margin above
--- and below every cell, with no paragraph space: pandoc gives every
--- paragraph in a cell the Compact style, which also styles a tight list, so
--- the spacing cannot be the paragraph's, and a cell's wrapped lines stay
--- single spaced. The reference document's Table style sets the rows double
--- spaced, seven points above and below a cell's text, half of what Word's
--- 27.6pt adds to its 13.8pt single line. One-and-a-half spacing is half of
--- what 20.7pt adds, and single spacing no margin at all.
---
--- The head row has margins of its own, which stand its text off the rules
--- above and below it as far as booktabs does in the .pdf and typst: 9.3pt
--- from the top rule to its capitals and 6.9pt from its baseline to the rule
--- under it at double spacing (186 and 138 twips in the reference document),
--- 5.25pt each at one-and-a-half, and 2.5 and 4.6pt at single, measured
--- against the .pdf (tests/layout-table-rules.qmd). A body row's margins
--- cannot do the same at the rules, since Word's table style can tell the
--- head row and the last row from the others but pandoc marks no table as
--- having a last row.
---
--- The Table style as the reference document had it is kept in a marker, and
--- a double-spaced render puts it back (tests/layout-table-spacing-single.qmd).
local table_margins = {
  single = { cell = 0, head_top = 50, head_bottom = 92 },
  onehalf = { cell = 69, head_top = 105, head_bottom = 105 },
}

local function set_margins(xml, element, top, bottom)
  return (xml:gsub("(<w:" .. element .. ">.-</w:" .. element .. ">)", function(margins)
    margins = margins:gsub("<w:top[%s/][^>]*>", '<w:top w:w="' .. top .. '" w:type="dxa"/>')
    margins = margins:gsub("<w:bottom[%s/][^>]*>", '<w:bottom w:w="' .. bottom .. '" w:type="dxa"/>')
    return margins
  end))
end

--- The Table style as the reference document had it, set at a spacing.
local function spaced_table_style(original, spacing)
  local margins = table_margins[spacing]
  if not margins then return original end
  local style = set_margins(original, "tblCellMar", margins.cell, margins.cell)
  return set_margins(style, "tcMar", margins.head_top, margins.head_bottom)
end

--- The style a table that asks for its own table-spacing takes in .docx
--- (tablespacing.lua): TableSingle, TableOnehalf or TableDouble.
local function own_table_style(spacing)
  return "Table" .. spacing:sub(1, 1):upper() .. spacing:sub(2)
end

local table_styles_open = "<!-- apaquarto-table-spacings -->"
local table_styles_close = "<!-- /apaquarto-table-spacings -->"

--- A table that asks for a spacing of its own takes a style of its own, the
--- Table style at that spacing under another name, written between markers
--- for the spacings the document's tables ask for and taken out again by the
--- next render, so the reference document is left as it shipped otherwise.
local function patch_table_spacing(styles, spacing, own)
  local original = get_marker(styles, "tablestyle")
  styles = strip_marker(styles, "tablestyle")
  styles = styles:gsub(
    "<!%-%- apaquarto%-table%-spacings %-%->.-<!%-%- /apaquarto%-table%-spacings %-%->", "")
  local first, last = styles:find('<w:style [^>]-w:styleId="Table"[^>]*>.-</w:style>')
  if not first then return styles end
  local current = styles:sub(first, last)
  original = original or current
  local wanted = spaced_table_style(original, spacing)
  styles = styles:sub(1, first - 1) .. wanted .. styles:sub(last + 1)
  if wanted ~= original then
    local _, open = styles:find("<w:styles%s[^>]*>")
    styles = styles:sub(1, open) .. make_marker("tablestyle", original) ..
      styles:sub(open + 1)
  end
  if #own > 0 then
    local added = {}
    for _, each in ipairs(own) do
      local name = own_table_style(each)
      local style = spaced_table_style(original, each)
        :gsub('w:styleId="Table"', 'w:styleId="' .. name .. '"', 1)
        :gsub('<w:name w:val="Table"/>', '<w:name w:val="' .. name .. '"/>', 1)
        :gsub(' w:default="1"', "", 1)
      added[#added + 1] = style
    end
    local closing = styles:find("</w:styles>", 1, true)
    if closing then
      styles = styles:sub(1, closing - 1) .. table_styles_open ..
        table.concat(added) .. table_styles_close .. styles:sub(closing)
    end
  end
  return styles
end

--- papersize is written in several ways: a4, A4, a4paper, letter, us-letter
local function paper_key(papersize)
  local name = papersize:lower():gsub("[^%a%d]", "")
  name = name:gsub("^us", "")
  name = name:gsub("paper$", "")
  return name
end

--- Word numbers every line of the section, counting by one and running on
--- across pages, which is what APA asks for.
local line_numbering = '<w:lnNumType w:countBy="1" w:restart="continuous"/>'

--- w:lnNumType sits between w:pgMar and w:cols in a w:sectPr, where the
--- schema's order for section properties puts it.
local function set_line_numbers(document, linenumbers)
  local stripped = strip_marker(document, "linenumbers")

  --- The line numbering the reference document shipped with, as its element
  local original = get_marker(document, "linenumbers") or
    stripped:match("<w:lnNumType[^>]*>") or ""
  stripped = (stripped:gsub("<w:lnNumType[^>]*>", ""))

  local wanted = linenumbers and line_numbering or original
  local marker = wanted ~= original and make_marker("linenumbers", original) or ""

  local first, last = stripped:find("<w:pgMar[^>]*>")
  if not first then first, last = stripped:find("<w:pgSz[^>]*>") end
  if not first then return nil end

  return stripped:sub(1, last) .. marker .. wanted .. stripped:sub(last + 1)
end

--- The margins, which live in the same section properties as the page size
--- and which pandoc takes from the reference document just as it does the
--- size. documentmode: thesis asks for the ones the Graduate School's
--- handbook sets, and a document can ask for its own with margin; a side
--- neither names keeps whatever the reference document shipped with.
local function set_margins(document, margins)
  local stripped = strip_marker(document, "margins")
  local first, last = stripped:find("<w:pgMar[^>]*>")
  if not first then return document end

  --- The margins the reference document shipped with, as its attributes
  local original = get_marker(document, "margins") or
    stripped:sub(first, last):match("^<w:pgMar%s+(.-)%s*/?>$") or ""

  local attributes = original
  if margins then
    for _, side in ipairs({ "top", "right", "bottom", "left" }) do
      if margins[side] then
        local twips = math.floor(margins[side] * 1440 + 0.5)
        local name = "w:" .. side
        if attributes:find(name .. '="', 1, true) then
          attributes = attributes:gsub(name .. '="[^"]*"', name .. '="' .. twips .. '"')
        else
          attributes = attributes .. " " .. name .. '="' .. twips .. '"'
        end
      end
    end
  end

  local marker = attributes ~= original and make_marker("margins", original) or ""
  return stripped:sub(1, first - 1) .. marker ..
    "<w:pgMar " .. attributes .. "/>" .. stripped:sub(last + 1)
end

--- How the pages of the body are numbered.
---
--- A dissertation numbers its front matter in lower-case roman and starts
--- again at 1 for the first page of the body, so the body is a section of its
--- own with a w:pgNumType saying so. The title page's own section is written
--- by thesisfrontmatter.lua, at the end of the page it builds; this is the
--- section that holds everything after it.
---
--- w:pgNumType belongs after w:lnNumType and before w:cols in the order the
--- schema sets for section properties.
---
--- An earlier version of this left the running head off the title page with a
--- w:titlePg here. The title page has a section of its own now and carries no
--- header reference at all, so the element is taken out wherever a render of
--- that version left one behind.
local function set_page_numbering(document, numbering)
  local stripped = strip_marker(document, "pagenumbering")
  stripped = (stripped:gsub("<w:titlePg%s*/>", ""))

  local original = get_marker(document, "pagenumbering") or
    stripped:match("<w:pgNumType[^>]*>") or ""
  stripped = (stripped:gsub("<w:pgNumType[^>]*>", ""))

  local wanted = numbering or original
  local marker = wanted ~= original and make_marker("pagenumbering", original) or ""

  local at = stripped:find("<w:cols", 1, true)
    or stripped:find("</w:sectPr>", 1, true)
  if not at then return stripped end
  return stripped:sub(1, at - 1) .. marker .. wanted .. stripped:sub(at)
end

--- The running head, which a dissertation does not have.
---
--- The Graduate School asks for the page number and nothing else, so in
--- thesis mode the section names no header at all and word draws none.
---
--- The references are taken out as one stretch and the marker goes in where
--- they stood, holding exactly what was there. Putting them back is then
--- putting that stretch back in its own place, so that a reference document
--- which has been through thesis mode and out again holds what it held
--- before, in the order it held it, rather than the same references
--- rearranged.
---
--- A dissertation with continued-titles keeps the default header, which holds
--- nothing but the title of a table that runs on (patch_continued_header).
--- It stands after the marker, and goes when what is in the marker comes back.
local function set_header_references(document, strip, keep_default)
  --- Whatever a render left behind, back where it came from
  local restored = document
  local original = get_marker(document, "headers")
  if original then
    local from, to = document:find(marker_pattern("headers"))
    local _, kept = document:find("^<w:headerReference[^>]*/>", to + 1)
    restored = document:sub(1, from - 1) .. original
      .. document:sub((kept or to) + 1)
  end
  if not strip then return restored end

  local first = restored:find("<w:headerReference", 1, true)
  if not first then return restored end
  --- To the end of the last of them, which takes in any footer reference
  --- standing between two header references. Those come back untouched.
  local last = first
  while true do
    local from, to = restored:find("<w:headerReference[^>]*/>", last)
    if not from then break end
    last = to + 1
  end
  local span = restored:sub(first, last - 1)
  if span == "" then return restored end
  local kept = keep_default
    and span:match('<w:headerReference w:type="default"[^>]*/>') or ""
  return restored:sub(1, first - 1) .. make_marker("headers", span)
    .. kept .. restored:sub(last)
end

--- The page number at the centre of the foot, which is where the
--- dissertations Temple publishes put it. Word needs a field in a footer to
--- show one, and the reference document's footers are empty, so the field is
--- written into the one the section names as its default.
local footer_page_number = table.concat({
  '<w:p><w:pPr><w:pStyle w:val="Footer"/><w:jc w:val="center"/></w:pPr>',
  '<w:r><w:fldChar w:fldCharType="begin"/></w:r>',
  '<w:r><w:instrText xml:space="preserve"> PAGE </w:instrText></w:r>',
  '<w:r><w:fldChar w:fldCharType="separate"/></w:r>',
  '<w:r><w:fldChar w:fldCharType="end"/></w:r></w:p>',
})

--- What the footer held before is kept in a marker, so that every other mode
--- gets it back. A marker is an xml comment and an xml comment cannot hold a
--- double hyphen, so a footer with one in it is left alone and said so.
local function patch_footer(footer, wanted)
  local _, open = footer:find("<w:ftr[^>]*>")
  local close = footer:find("</w:ftr>", 1, true)
  if not open or not close then return nil end

  local original = get_marker(footer, "footer")
  if original == nil then
    if not wanted then return nil end
    original = footer:sub(open + 1, close - 1)
    if original:find("--", 1, true) then
      quarto.log.warning("The reference document's footer cannot be replaced " ..
        "with a page number, so the pages are not numbered at the foot.")
      return nil
    end
  end

  local body = original
  if wanted then
    body = make_marker("footer", original) .. footer_page_number
  end
  return footer:sub(1, open) .. body .. footer:sub(close)
end

--- Which header or footer the section calls its default, as a path in the
--- archive.
local function default_path(document, rels, kind)
  local id = document:match("<w:" .. kind
    .. 'Reference w:type="default" r:id="([^"]+)"')
  if not id then return nil end
  for element in rels:gmatch("<Relationship[^>]*>") do
    if element:match('Id="' .. id .. '"') then
      local target = element:match('Target="([^"]+)"')
      if target then return "word/" .. (target:gsub("^/", "")) end
    end
  end
  return nil
end

local function patch_document(document, papersize, linenumbers, margins,
    numbering, keep_header)
  local stripped = strip_marker(document, "papersize")
  local first, last = stripped:find("<w:pgSz[^>]*>")
  if not first then return nil end

  --- The page size the reference document shipped with, as its attributes
  local original = get_marker(document, "papersize") or
    stripped:sub(first, last):match("^<w:pgSz%s+(.-)%s*/?>$") or ""
  local attributes = original

  if papersize ~= "" then
    local size = paper_sizes[paper_key(papersize)]
    if not size then
      quarto.log.warning("The docx format has no page size named " ..
        papersize .. ", so the reference document's page size was kept.")
    else
      local width, height, code = size[1], size[2], size[3]
      local landscape = original:match('w:orient="landscape"')
      if landscape then
        width, height = height, width
      end
      attributes = string.format('w:w="%d" w:h="%d" w:code="%d"', width, height, code)
      if landscape then
        attributes = attributes .. ' w:orient="landscape"'
      end
    end
  end

  local marker = attributes ~= original and make_marker("papersize", original) or ""
  local patched = stripped:sub(1, first - 1) .. marker ..
    "<w:pgSz " .. attributes .. "/>" .. stripped:sub(last + 1)

  patched = set_margins(patched, margins)
  patched = set_page_numbering(patched, numbering)
  patched = set_header_references(patched, numbering ~= nil, keep_header)
  return set_line_numbers(patched, linenumbers) or patched
end

--- The running-head control is the one bound to the description of the
--- document, which its w:dataBinding names in the dublin core namespace.
local binding_field = "ns0:description"

--- Where that control begins and ends. Content controls can hold other
--- content controls, so the closing tag is found by counting the tags in
--- between rather than by taking the first one.
local function find_running_head(header)
  local from = 1
  while true do
    local first = header:find("<w:sdt[%s>]", from)
    if not first then return nil end
    local depth, at, last = 0, first, nil
    while true do
      local s, e, tag = header:find("<(/?w:sdt)[%s>]", at)
      if not s then break end
      depth = depth + (tag == "w:sdt" and 1 or -1)
      at = e
      if depth == 0 then last = header:find(">", e, true) break end
    end
    if not last then return nil end
    if header:sub(first, last):find(binding_field, 1, true) then
      return first, last
    end
    from = last + 1
  end
end

--- Put the running head inside the control, in place of the placeholder it
--- shows until something fills it in. The w:dataBinding is left alone, so
--- word still keeps the control and the document's description in step.
local function fill_running_head(sdt, runninghead)
  local filled = (sdt:gsub("<w:showingPlcHdr%s*/>", ""))
  local _, opened = filled:find("<w:sdtContent[^>]*>")
  local closed = opened and filled:find("</w:sdtContent>", opened, true)
  if not closed then return nil end

  local run = "<w:r><w:t xml:space=\"preserve\">" ..
    utilsapa.xml_escape(runninghead) .. "</w:t></w:r>"
  return filled:sub(1, opened) .. run .. filled:sub(closed)
end

local function patch_header(header, runninghead)
  --- A document with no description at all is one this filter knows nothing
  --- about, so its header is left as its reference document wrote it.
  if not runninghead then return nil end

  local stripped = strip_marker(header, "runninghead")
  local first, last = find_running_head(stripped)
  if not first then return nil end

  --- The control as the reference document shipped it, so that each render
  --- rewrites that rather than the text the render before it left behind
  local original = get_marker(header, "runninghead") or stripped:sub(first, last)

  --- A suppressed short title empties the control rather than putting the
  --- placeholder back: an empty header is what suppressing it asks for, and
  --- the placeholder is exactly the "[Comments]" a reader should never see.
  local wanted = fill_running_head(original, runninghead) or original

  local marker = wanted ~= original and make_marker("runninghead", original) or ""
  return stripped:sub(1, first - 1) .. marker .. wanted .. stripped:sub(last + 1)
end

--- The page number stands at a tab stop set at the right margin of an upright
--- letter page, 6.5 inches in, and on a turned page, where the text is 9
--- inches wide, it stayed there. A document with turned pages has a tab that
--- goes to the right margin instead, however wide the page is, so that one
--- header serves both. Any other keeps the plain tab, which every program that
--- opens a .docx knows (tests/docx-landscape-header.qmd).
local margin_tab =
  '<w:ptab w:relativeTo="margin" w:alignment="right" w:leader="none"/>'

local function restore_number_tab(header)
  local original = get_marker(header, "numbertab")
  if not original then return header end
  local stripped = strip_marker(header, "numbertab")
  local first, last = stripped:find(margin_tab, 1, true)
  if not first then return stripped end
  return stripped:sub(1, first - 1) .. original .. stripped:sub(last + 1)
end

--- The tab is the last before the page number's field.
local function patch_number_tab(header)
  local field = header:find("<w:instrText[^>]*>%s*PAGE%s")
  if not field then return nil end
  local first, last = header:sub(1, field - 1):match("^.*()<w:tab%s*/>()")
  if not first then return nil end
  return header:sub(1, first - 1)
    .. make_marker("numbertab", header:sub(first, last - 1)) .. margin_tab
    .. header:sub(last)
end

--- "Table 1 (continued)" at the foot of the page header, on the pages a table
--- runs on to: a field for each table, which gives its title on a page whose
--- marker is that table's and nothing on any other. docxcontinued.lua says how
--- the markers work. The fields have no result until Word works them out,
--- which it does for a header whenever it lays out the page, so a program that
--- leaves fields alone shows nothing rather than a wrong title.
local function continued_paragraph(titles)
  local function field(kind)
    return '<w:r><w:fldChar w:fldCharType="' .. kind .. '"/></w:r>'
  end
  local function code(text)
    return '<w:r><w:rPr><w:b/></w:rPr><w:instrText xml:space="preserve">'
      .. text .. "</w:instrText></w:r>"
  end
  local out = { '<w:p><w:pPr><w:pStyle w:val="Header"/></w:pPr>' }
  for place, title in ipairs(titles) do
    --- A straight quotation mark would end the field's own.
    local words = utilsapa.xml_escape((title:gsub('"', "\u{201d}")))
    out[#out + 1] = field("begin") .. code(' IF "') .. field("begin")
      .. code(' STYLEREF "ApaTableMarker" ') .. field("separate")
      .. field("end") .. code('" = "' .. utilsapa.continued_marker(place)
        .. '" "' .. words .. '" "" ') .. field("separate") .. field("end")
  end
  out[#out + 1] = "</w:p>"
  return table.concat(out)
end

--- The header without what a render before this one wrote for its tables.
local continued_end = "<!-- /apaquarto-continued -->"

local function restore_continued_header(header)
  local original = get_marker(header, "continued")
  if not original then return header end
  local from = header:find(marker_pattern("continued"))
  local _, to = header:find(continued_end, from, true)
  if not to then return header end
  return header:sub(1, from - 1) .. original .. header:sub(to + 1)
end

--- Puts that paragraph in the header. In place of the empty one the
--- reference document's header ends with, so that the header is no taller, or
--- after the last when it ends with something else. A dissertation has no
--- running head, so there it takes the place of the whole header.
local function patch_continued_header(header, titles, thesis)
  if not titles then return nil end
  local _, open = header:find("<w:hdr[^>]*>")
  local close = header:find("</w:hdr>", 1, true)
  if not open or not close then return nil end
  local from = close
  if thesis then
    from = open + 1
    --- The running head back as it was, since a marker cannot hold another.
    local running = get_marker(header, "runninghead")
    if running then
      local stripped = strip_marker(header, "runninghead")
      local first, last = find_running_head(stripped)
      if first then
        header = stripped:sub(1, first - 1) .. running
          .. stripped:sub(last + 1)
        close = header:find("</w:hdr>", 1, true)
      end
    end
  else
    local last = header:sub(1, close - 1):match("^.*()<w:p[ >]")
    if last and not header:sub(last, close - 1):find("<w:r[ >]") then
      from = last
    end
  end
  local original = header:sub(from, close - 1)
  if original:find("--", 1, true) then
    quarto.log.warning("The reference document's page header cannot be " ..
      "changed, so tables that run onto another page are not titled there.")
    return nil
  end
  return header:sub(1, from - 1) .. make_marker("continued", original)
    .. continued_paragraph(titles) .. continued_end .. header:sub(close)
end

--- Quarto sets the content of a div with the class landscape on pages turned
--- sideways by ending a section on either side of it
--- (https://quarto.org/docs/authoring/article-layout.html#landscape-mode).
--- The section before the div ends with no properties at all, and the one
--- the div makes ends with nothing but an A4 page turned on its side. A
--- section that names no header inherits its header from the section before
--- it, and the first has none to inherit, so every page up to the end of the
--- landscape pages lost the running head and the page number, and the
--- landscape pages came out A4 in a document on letter paper.
---
--- Each of those two section breaks is given the properties of the
--- document's own section instead, the one pandoc ends the document with:
--- its headers and footers, its page size and its margins, turned on their
--- side for the landscape pages. Which of Quarto's breaks a raw block is,
--- utilsapa.landscape_break says.
local landscape_break = utilsapa.landscape_break

--- The document's own section properties from word/document.xml, without the
--- xml comments this filter keeps its records in
local function body_section(document)
  local sect = nil
  for each in document:gmatch("<w:sectPr[%s>].-</w:sectPr>") do sect = each end
  if not sect then return nil end
  sect = sect:gsub("<!%-%-.-%-%->", "")
  return (sect:gsub("^<w:sectPr[^>]*>", "<w:sectPr>"))
end

--- A copy of those properties for one of Quarto's breaks. A copy never starts
--- the page numbers again, unless start says it is the first section of a
--- body numbered from 1. The landscape pages are the same paper turned on its
--- side, so its width and height change places and the margins go round with
--- it: the margin at the left of the upright page, where a dissertation is
--- bound, is the one at the top of the turned page.
local function section_copy(sect, landscape, start)
  sect = sect:gsub('(<w:pgNumType[^>]-)%s+w:start="%d+"', "%1")
  if start then
    sect = sect:gsub("<w:pgNumType", '<w:pgNumType w:start="1"', 1)
  end
  if landscape then
    sect = sect:gsub("<w:pgSz([^>]-)/>", function(attrs)
      local w = tonumber(attrs:match('w:w="(%d+)"'))
      local h = tonumber(attrs:match('w:h="(%d+)"'))
      if not w or not h then return nil end
      local code = attrs:match('w:code="(%d+)"')
      return string.format('<w:pgSz w:w="%d" w:h="%d"%s w:orient="landscape"/>',
        math.max(w, h), math.min(w, h), code and (' w:code="' .. code .. '"') or "")
    end)
    sect = sect:gsub("<w:pgMar([^>]-)/>", function(attrs)
      local side = {}
      for _, key in ipairs({ "top", "right", "bottom", "left" }) do
        side[key] = attrs:match("w:" .. key .. '="(%-?%d+)"')
        if not side[key] then return nil end
      end
      local turned = attrs
        :gsub('w:top="%-?%d+"', 'w:top="' .. side.left .. '"')
        :gsub('w:right="%-?%d+"', 'w:right="' .. side.top .. '"')
        :gsub('w:bottom="%-?%d+"', 'w:bottom="' .. side.right .. '"')
        :gsub('w:left="%-?%d+"', 'w:left="' .. side.bottom .. '"')
      return "<w:pgMar" .. turned .. "/>"
    end)
    --- A title page has its own header; a turned page is never one.
    sect = sect:gsub("<w:titlePg%s*/>", "")
  end
  return "<w:p><w:pPr>" .. sect .. "</w:pPr></w:p>"
end

--- Give each of Quarto's landscape breaks in doc the document's own section
--- properties, taken from document (word/document.xml as pandoc will read it).
--- first_start: the first break begins the page numbers at 1, which a
--- dissertation's body does.
local function fill_landscape_breaks(doc, document, first_start)
  local sect = body_section(document)
  if not sect then return doc end
  local first = true
  return doc:walk({
    RawBlock = function(block)
      local kind = landscape_break(block)
      if not kind then return nil end
      local start = first and first_start
      first = false
      return pandoc.RawBlock("openxml",
        section_copy(sect, kind == "landscape", start))
    end,
  })
end

--- An image given no size on a turned page is set no taller than the page
--- leaves room for. Pandoc sizes such an image from its pixels and its
--- resolution and narrows it to the upright page's text width, the only
--- width it knows, so a picture as wide as that was most of a turned page's
--- height: with its title, caption and note it was too tall for the page,
--- and Word carried the note, or the picture, over to the next
--- (tests/landscape-floats.qmd).
---
--- The room is the turned page's text height less what the figure's title,
--- caption and note take, counted in lines of the figure styles' spacing,
--- and the image is given that height when pandoc would make it taller.
--- Pandoc then works out its width from its proportions. An image given a
--- width or a height of its own is left as it is.
---
--- Double-spaced lines of 12-point text (27.6 points, as Word sets them), a
--- generous average letter (6 points) to count lines by, the space above a
--- figure's title, and the space around its note (apaquarto.docx's
--- FigureTitle, FigureNote and BodyText styles).
local kLine = 27.6
local kLetter = 6
local kTitleBefore = 27.6
local kNoteAround = 13 + 10

--- The size pandoc would give img, in points, before it narrows it to the
--- text width, or nil when the image cannot be read
local function natural_size(img)
  local ok, _, contents = pcall(pandoc.mediabag.fetch, img.src)
  if not ok or not contents then return nil end
  local measured, size = pcall(pandoc.image.size, contents, PANDOC_WRITER_OPTIONS)
  if not measured or not size or not size.width or not size.height then return nil end
  local dpi_x = (size.dpi_horz and size.dpi_horz > 0) and size.dpi_horz or 96
  local dpi_y = (size.dpi_vert and size.dpi_vert > 0) and size.dpi_vert or dpi_x
  return size.width * 72 / dpi_x, size.height * 72 / dpi_y
end

--- What a figure's title, caption and note take on the page, in points, from
--- a div holding them, or nil when the div holds no figure title
local function figure_text_height(div, per_line)
  local text = {}
  div:walk({
    Div = function(inner)
      local style = inner.attributes["custom-style"]
      if style == "FigureTitle" or style == "Caption" or style == "FigureNote" then
        text[style] = pandoc.utils.stringify(inner)
      end
    end,
  })
  if not text.FigureTitle then return nil end
  local function lines(words)
    if not words or words == "" then return 0 end
    return math.ceil(#words / per_line)
  end
  local height = kTitleBefore + kLine * (lines(text.FigureTitle) + lines(text.Caption))
  if text.FigureNote then
    height = height + kNoteAround + kLine * lines(text.FigureNote)
  end
  return height
end

--- Fit the unsized images on doc's turned pages to them. Run before
--- fill_landscape_breaks, which leaves Quarto's breaks no longer
--- recognisable.
local function fit_turned_images(doc, document)
  local sect = body_section(document)
  if not sect then return doc end
  local page = sect:match("<w:pgSz([^>]-)/>")
  local margins = sect:match("<w:pgMar([^>]-)/>")
  if not page or not margins then return doc end
  local function twips(attrs, key)
    return tonumber(attrs:match("w:" .. key .. '="(%-?%d+)"'))
  end
  local w, h = twips(page, "w"), twips(page, "h")
  local top, right = twips(margins, "top"), twips(margins, "right")
  local bottom, left = twips(margins, "bottom"), twips(margins, "left")
  if not (w and h and top and right and bottom and left) then return doc end
  --- In points: the upright text width pandoc narrows an image to, and the
  --- turned page's text height and width (section_copy turns the margins)
  local upright_width = (w - left - right) / 20
  local turned_height = (math.min(w, h) - left - right) / 20
  local per_line = math.floor((math.max(w, h) - top - bottom) / 20 / kLetter)
  local turned = false
  local around = kTitleBefore + kLine * 2
  return doc:walk({
    traverse = "topdown",
    RawBlock = function(block)
      local kind = landscape_break(block)
      if kind == "portrait" then turned = true end
      if kind == "landscape" then turned = false end
    end,
    --- Quarto's breaks fall inside the figure's outer div, so its text is
    --- measured whether or not the page is yet turned.
    Div = function(div)
      around = figure_text_height(div, per_line) or around
    end,
    Image = function(img)
      if not turned or img.attributes.width or img.attributes.height then return nil end
      local width, height = natural_size(img)
      if not width then return nil end
      if width > upright_width then height = height * upright_width / width end
      local room = turned_height - around
      if height <= room or room < 72 then return nil end
      img.attributes.height = string.format("%.2fin", room / 72)
      return img
    end,
  })
end

--- Take the blank line from above the title of a figure or table that comes
--- first after one of Quarto's landscape breaks, and so at the top of a page,
--- by giving it the style referencedoc.patch_top_title_style writes. Its class
--- stays FigureTitle, by which other filters know it. Run after
--- fit_turned_images, which looks for the style, and before
--- fill_landscape_breaks. Returns doc and whether it has any such title
--- (tests/docx-landscape-header.qmd).
local function raise_top_titles(doc)
  local at_top, found = false, false
  doc = doc:walk({
    traverse = "topdown",
    RawBlock = function(block)
      if landscape_break(block) then
        at_top = true
      elseif block.format == "openxml" and block.text:find("<w:[pt]b?l?[ >]") then
        at_top = false
      end
    end,
    Div = function(div)
      if at_top and div.classes:includes("FigureTitle") then
        at_top, found = false, true
        div.attributes["custom-style"] = referencedoc.kTopTitleStyle
        return div
      end
    end,
    Block = function() at_top = false end,
  })
  return doc, found
end

--- Does doc turn any pages sideways?
local function has_landscape(doc)
  local found = false
  doc:walk({
    RawBlock = function(block)
      if landscape_break(block) then found = true end
    end,
  })
  return found
end

function Pandoc(doc)
  if not PANDOC_WRITER_OPTIONS.reference_doc then return nil end
  --- Before the reference document is read, and kept until the writer has
  --- read it, so that another .docx render at the same time does not patch
  --- it in between (see referencedoc.lua).
  referencedoc.take_turn()
  local landscape = has_landscape(doc)
  local _, top_titles = raise_top_titles(doc)

  local mainfont = clean_font(doc.meta.mainfont)
  local monofont = clean_font(doc.meta.monofont)
  local papersize = doc.meta.papersize and
    trim(pandoc.utils.stringify(doc.meta.papersize)) or ""
  local linenumbers = utilsapa.flag(doc.meta, "numbered-lines")
  --- A dissertation is bound at the left and wants a wider margin there, and
  --- its title page carries no running head. Both belong to the section, and
  --- the section is the reference document's.
  local thesis = utilsapa.mode(doc.meta) == "thesis"
  --- A document's own margin field is laid over that, side by side, so a
  --- side it does not name keeps the mode's margin, or the reference
  --- document's in every mode but thesis.
  local margins = nil
  if thesis then
    margins = utilsapa.thesis_body_margins(doc.meta, true)
  else
    margins = utilsapa.margin_sides(doc.meta.margin, true)
  end
  --- The body of a dissertation begins again at 1, in arabic; the front
  --- matter before it is in lower-case roman, which the title page's own
  --- section sets.
  local numbering = thesis and '<w:pgNumType w:fmt="decimal" w:start="1"/>'
    or nil
  --- A body broken into sections by landscape pages ends in a section that
  --- comes after them, so the numbers begin at 1 in the first of its sections
  --- instead (fill_landscape_breaks) and the last carries on.
  local landscape_start = thesis and landscape
  if landscape_start then
    numbering = '<w:pgNumType w:fmt="decimal"/>'
  end
  --- frontmatter.lua has already put the short title, upper cased, in the
  --- description, or a single space when the short title is suppressed. nil
  --- rather than "" when there is no description at all, which tells
  --- patch_header to leave the header alone.
  local runninghead = doc.meta.description ~= nil and
    trim(pandoc.utils.stringify(doc.meta.description)) or nil
  --- A student paper carries the page number and nothing else. APA seventh
  --- edition drops the running head from student work, and the control is
  --- emptied rather than left out so that the number beside it stays.
  --- Issue #166.
  if utilsapa.mode(doc.meta) == "stu" then
    runninghead = ""
  end

  --- The titles of the tables that may run onto another page, left by
  --- docxcontinued.lua, or nil.
  local continued = nil
  if doc.meta["apa-continued-titles"] then
    continued = pandoc.List(doc.meta["apa-continued-titles"]):map(
      pandoc.utils.stringify)
    doc.meta["apa-continued-titles"] = nil
  end

  --- The colour each of linkcolor, urlcolor, citecolor and filecolor asks
  --- for, which become character styles in word/styles.xml.
  local linkcolours = referencedoc.link_colours(doc.meta)

  --- The document's table-spacing, which the Table style is set at, and the
  --- spacings tables ask for of their own (tablespacing.lua) that differ
  --- from it, each a style of its own that the table is given by name.
  local tablespacing = utilsapa.table_spacing(doc.meta)
  local asked = {}
  doc = doc:walk({
    Table = function(tbl)
      local own = utilsapa.table_own_spacing(tbl)
      if not own then return nil end
      tbl.attr.attributes["table-spacing"] = nil
      if own ~= tablespacing then
        asked[own] = true
        tbl.attr.attributes["custom-style"] = own_table_style(own)
      end
      return tbl
    end,
  })
  local ownspacings = {}
  for _, each in ipairs({ "single", "onehalf", "double" }) do
    if asked[each] then ownspacings[#ownspacings + 1] = each end
  end

  local archive, refdoc = referencedoc.read()
  if not archive then
    quarto.log.warning("Reference document: " .. refdoc ..
      ", so mainfont, monofont, papersize, numbered-lines and the link" ..
      " colours were not applied.")
    return nil
  end

  --- Which footer the page number goes in. Every footer is looked at, not
  --- just that one, so that a footer an earlier render wrote a number into is
  --- put back when the mode changes.
  local footer_path = nil
  local header_path = nil
  do
    local docxml, relsxml
    for _, entry in ipairs(archive.entries) do
      if entry.path == document_path then docxml = entry:contents() end
      if entry.path == rels_path then relsxml = entry:contents() end
    end
    if thesis and docxml and relsxml then
      footer_path = default_path(docxml, relsxml, "footer")
    end
    if continued and docxml and relsxml then
      header_path = default_path(docxml, relsxml, "header")
    end
  end

  local changed = false
  local newentries = {}
  for _, entry in ipairs(archive.entries) do
    local xml, patched
    if entry.path == theme_path then
      xml = entry:contents()
      patched = patch_theme(xml, mainfont)
      if not patched then
        quarto.log.warning("Reference document " .. refdoc ..
          " has no theme fonts, mainfont was not applied.")
      end
    elseif entry.path == styles_path then
      xml = entry:contents()
      patched = patch_styles(xml, monofont, thesis)
      if not patched then
        quarto.log.warning("Reference document " .. refdoc ..
          " has no styles, monofont and the link colours were not applied.")
      else
        patched = referencedoc.patch_link_styles(patched, linkcolours)
        --- The style a quotation's dash attribution takes, for a document
        --- that has one (apaquote.lua).
        patched = referencedoc.patch_attribution_style(patched,
          utilsapa.flag(doc.meta, "apa-quote-attribution"))
        --- The table a numbered equation is set in, for a document that has
        --- one (docxequation.lua).
        patched = referencedoc.patch_equation_style(patched,
          utilsapa.flag(doc.meta, "apa-equation-numbers"))
        patched = referencedoc.patch_marker_style(patched, continued ~= nil)
        patched = referencedoc.patch_top_title_style(patched, top_titles)
        patched = patch_table_spacing(patched, tablespacing, ownspacings)
      end
    elseif entry.path == document_path then
      xml = entry:contents()
      patched = patch_document(xml, papersize, linenumbers, margins, numbering,
        header_path ~= nil)
      if not patched then
        quarto.log.warning("Reference document " .. refdoc ..
          " has no page size, so papersize and numbered-lines were not applied.")
      end
    elseif entry.path:match(header_pattern) then
      --- Only the header holding the running-head control is changed; the
      --- others have no such control and patch_header leaves them alone.
      xml = entry:contents()
      local restored = restore_number_tab(restore_continued_header(xml))
      patched = patch_header(restored, runninghead) or restored
      --- A dissertation's page numbers are in its footer.
      if landscape and not thesis then
        patched = patch_number_tab(patched) or patched
      end
      if entry.path == header_path then
        patched = patch_continued_header(patched, continued, thesis) or patched
      end
    elseif entry.path:match(footer_pattern) then
      xml = entry:contents()
      patched = patch_footer(xml, entry.path == footer_path)
    end
    if patched and patched ~= xml then
      changed = true
      newentries[#newentries + 1] = pandoc.zip.Entry(entry.path, patched, entry.modtime)
    else
      newentries[#newentries + 1] = entry
    end
  end
  if landscape then
    for _, entry in ipairs(newentries) do
      if entry.path == document_path then
        doc = fit_turned_images(doc, entry:contents())
        doc = raise_top_titles(doc)
        doc = fill_landscape_breaks(doc, entry:contents(), landscape_start)
      end
    end
  end

  --- The tables given a style of their own are handed back only once the
  --- reference document has the styles.
  if not changed then return doc end

  archive.entries = newentries
  if not referencedoc.write(archive) then
    quarto.log.warning("Could not write reference document " .. refdoc ..
      ", so mainfont, monofont, papersize, numbered-lines, the link" ..
      " colours and a table's own table-spacing were not applied.")
    return nil
  end

  return doc
end
