-- Splits a float's caption, "Figure 1: The caption", into the bold number
-- on a line of its own (a FigureTitle div) and the caption under it (a
-- Caption div), as APA sets them. In an appendix the number takes the letter
-- crossrefprefix.lua gave the float (its prefix attribute). .html and .docx
-- only; floatlatex.lua and formattypst.lua write the .pdf's and typst's
-- captions themselves.
--
-- At post-render, once quarto has written the caption out as one line, and
-- after apacaptionmark.lua (post-quarto), which marked where its words begin.
-- Before docxcontents.lua, which builds the .docx lists of figures and
-- tables from the FigureTitle and Caption divs.
local utilsapa = require("utilsapa")
local labelnum = nil

-- The identifier prefixes of every kind of float: quarto's figures and
-- tables, and any the document declares under crossref.custom, such as
-- apaquarto's own Illustration.
local floatprefixes = {}

local function get_prefixes(m)
  floatprefixes = utilsapa.float_prefixes(m)
end

-- The Word style of the caption in hand. A table's is TableCaption, which the
-- reference document gives no space after: Caption's six points stood a
-- table's top rule 20.5pt under the foot of its caption, where the .pdf,
-- typst and .html stand it 12 to 15 (tests/layout-float-space.qmd). A
-- figure's caption keeps Caption. The class stays Caption either way, which
-- is what the other filters and apa.css look for.
local captionstyle = "Caption"

-- Where the caption's own words are in a paragraph: the mark
-- apacaptionmark.lua put round them. nil in any other paragraph.
local function find_mark(content)
  for i, v in ipairs(content) do
    if v.t == "Span" and v.classes:includes(utilsapa.caption_mark) then
      return i
    end
  end
end

-- Splits a caption into its number and its words. Quarto writes the float's
-- name, a non-breaking space, the number and the delimiter before the words;
-- the title is that up to the number, and the delimiter is dropped. A panel's
-- caption has no number before it ("Panel A" is among its words) and is left
-- on one line.
local caption_formatter = function(p)
  local words = find_mark(p.content)
  if not words then return nil end
  local number
  for i = 1, words - 1 do
    if p.content[i].text == "\u{a0}" then number = i + 1 end
  end
  if not number or number >= words then return nil end

  local title = pandoc.Inlines({})
  for i = 1, number do title:insert(p.content[i]) end
  -- The number apaquarto gave the float, when it has one of its own. It has
  -- for a float in an appendix, where the number carries a letter; otherwise
  -- quarto's own number is already here.
  if labelnum then title[number] = pandoc.Str(labelnum) end

  local caption = pandoc.Inlines({})
  caption:extend(p.content[words].content)
  for i = words + 1, #p.content do caption:insert(p.content[i]) end

  return {
    pandoc.Div(pandoc.Para(title), pandoc.Attr("", { "FigureTitle" },
      { ["custom-style"] = "FigureTitle" })),
    pandoc.Div(pandoc.Para(caption), pandoc.Attr("", { "Caption" },
      { ["custom-style"] = captionstyle }))
  }
end

-- Takes away the marks no caption was split at, such as a panel's.
local function remove_mark(span)
  if span.classes:includes(utilsapa.caption_mark) then return span.content end
end

local divcaption = function(div)
  if utilsapa.is_float(div.identifier, floatprefixes) then
    -- Forget the last float's number before working this one out. A float
    -- that carries no number of its own -- a multipanel figure is one, since
    -- quarto keeps the count on the panels rather than on the div around
    -- them -- used to keep whatever the float before it had, so the second
    -- figure of example.qmd came out as "Figure 1" while the third was
    -- correctly "Figure 3". Left nil, the number quarto already wrote into
    -- the caption stands, which is the right one.
    labelnum = nil

    -- Get figure/table prefix and number
    if div.attributes.prefix then
      if div.attributes.fignum then
        -- Have to remove subfigure letters if present
        labelnum = div.attributes.prefix .. string.match(div.attributes.fignum, "%d+")
      end
      if div.attributes.tblnum then
        labelnum = div.attributes.prefix .. string.match(div.attributes.tblnum, "%d+")
      end
      -- A float of the document's own kind, such as an Illustration
      if div.attributes.floatnum then
        labelnum = div.attributes.prefix .. string.match(div.attributes.floatnum, "%d+")
      end
    end

    if FORMAT == "html" then
      div.content = div.content:walk { Plain = caption_formatter }
    end
    if FORMAT == "docx" then
      -- By its name, which is how pandoc finds a style: Table Caption.
      captionstyle = div.identifier:find("^tbl%-") and "Table Caption" or "Caption"
      -- Remove raw openxml from div
      div.content = div.content:walk { RawInline = function(ri) return {} end }
      div.content = div.content:walk { Para = caption_formatter }
    end
    return div
  end
end

return {
  { Meta = get_prefixes },
  { Div = divcaption },
  { Span = remove_mark }
}
