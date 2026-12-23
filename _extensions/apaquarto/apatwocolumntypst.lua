-- Make apa-twocolumn figures and tables span both page columns in Typst
-- journal mode. This runs after notes are attached, so the note can be placed
-- in the same full-width wrapper as the float.

if FORMAT ~= "typst" then
  return
end

local utilsapa = require("utilsapa")

local function is_journal_mode(meta)
  return utilsapa.mode(meta) == "jou"
end

local attr_true = utilsapa.attr_true

local function marker_id(block)
  if block.t == "RawBlock" and block.format == "typst" then
    return block.text:match("^// apaquarto%-wide%-float:([%w%-%_%.:]+)%s*$")
  end
end

local function wants_two_columns(block)
  if attr_true(block, "apa-twocolumn") then
    return true
  end

  local found = false
  block:walk {
    Div = function(el)
      if attr_true(el, "apa-twocolumn") then
        found = true
      end
    end,
    Figure = function(el)
      if attr_true(el, "apa-twocolumn") then
        found = true
      end
    end,
    Image = function(el)
      if attr_true(el, "apa-twocolumn") then
        found = true
      end
    end,
    Table = function(el)
      if attr_true(el, "apa-twocolumn") then
        found = true
      end
    end,
  }

  return found
end

-- A figure's note, and not the next float with a note inside it: that one was
-- put in this float's wrapper, spanned both columns with it, and was lost when
-- this one was a table cut over pages (tests/typst-jou-adjacent-floats.qmd).
local function is_figure_note(block)
  if block.t ~= "Div" then
    return false
  end

  local float = false
  local function opens_float(raw)
    if raw.format == "typst" and raw.text:find("#figure(", 1, true) then
      float = true
    end
  end
  local found = block.classes and block.classes:includes("FigureNote")
  block:walk {
    Div = function(div)
      if div.classes and div.classes:includes("FigureNote") then
        found = true
      end
    end,
    RawBlock = opens_float,
    RawInline = opens_float,
  }

  return found and not float
end

-- The width a table float needs and whether it may span, from the marker
-- apatwocolumntypstcollect.lua leaves before a table it fits to the page
local function fit_marker(block)
  if block.t == "RawBlock" and block.format == "typst" then
    local need, span = block.text:match(
      "^// apaquarto%-fit%-float:[%w%-%_%.]+:([%d%.]+):([01])%s*$")
    if need then return need, span == "1" end
  end
end

-- Quarto turns the pages of a div with the class landscape with a page rule
-- before its content and another after it
-- (https://quarto.org/docs/authoring/article-layout.html#landscape-mode).
-- The rule turned the page and kept its two columns, so a wide table was set
-- in a column a third as wide as the turned page, its cells running over one
-- another. A turned page in a journal article is a page of its own for what
-- is too wide for the article's columns, so it is set in one, and the pages
-- after it in two again. typst-template.typ sets the two with no gutter of
-- its own, so the page rule needs say only how many.
local landscape_rules = {
  ["#set page(flipped: true)"] = "#set page(flipped: true, columns: 1)",
  ["#set page(flipped: false)"] = "#set page(flipped: false, columns: 2)",
}

local function landscape_rule(block)
  if block.t == "RawBlock" and block.format == "typst" then
    return landscape_rules[block.text:match("^%s*(.-)%s*$")]
  end
end

-- Whether a block is one of the rules above, or holds one, and if so whether
-- the last of them leaves the page turned. A float asking to span both columns
-- is not placed on a turned page, which has one column to span. The marker for
-- it stands before the landscape div and so before the div's page rule, which
-- was placed in its stead, and typst stops at a page rule inside a container:
-- "page configuration is not allowed inside of containers"
-- (tests/typst-jou-landscape-span.qmd).
local function turns_page(block)
  local turned = nil
  local function look(raw)
    if raw.format == "typst" then
      if raw.text:match("^%s*#set page%(flipped: true") then
        turned = true
      elseif raw.text:match("^%s*#set page%(flipped: false") then
        turned = false
      end
    end
  end
  if block.t == "RawBlock" then
    look(block)
  else
    block:walk({ RawBlock = look })
  end
  return turned
end

function Pandoc(doc)
  if not is_journal_mode(doc.meta) then
    return doc
  end

  -- The rules are where Quarto put the div's content, which is among the
  -- document's blocks unless the div was inside some other block.
  doc = doc:walk({
    RawBlock = function(block)
      local rule = landscape_rule(block)
      if rule then return pandoc.RawBlock("typst", rule) end
    end,
  })

  -- The word after the title of a table cut over pages, when it is not the
  -- template's own (table-continued under language)
  local continued = utilsapa.lang(doc.meta, "table-continued", "(continued)")
  continued = continued ~= "(continued)"
    and string.format('continued: "%s"', continued:gsub('[\\"]', "\\%0"))
    or nil

  local blocks = pandoc.List()
  local pending_marker = nil
  local pending_fit = nil
  local turned = false
  local i = 1
  while i <= #doc.blocks do
    local block = doc.blocks[i]
    local marked_id = marker_id(block)
    local need, span = fit_marker(block)

    local turns = turns_page(block)

    if turns ~= nil then
      turned = turns
      pending_marker = nil
      pending_fit = nil
      blocks:insert(block)
    elseif marked_id then
      pending_marker = marked_id
    elseif need then
      pending_fit = { need = need, span = span }
    elseif pending_fit then
      -- A table float fitted to the page: apajoufit in typst-template.typ
      -- keeps it in its column, spans both with it, or scales it down.
      blocks:insert(pandoc.RawBlock("typst", string.format(
        "#apajoufit(need: %sem, span: %s%s)[", pending_fit.need,
        pending_fit.span and "true" or "false",
        continued and ", " .. continued or "")))
      blocks:insert(block)
      pending_fit = nil
      blocks:insert(pandoc.RawBlock("typst", "]"))
    elseif not turned and (pending_marker or wants_two_columns(block)) then
      -- Placed across both columns: apawidefloat in typst-template.typ
      blocks:insert(pandoc.RawBlock("typst", "#apawidefloat" .. (continued and "(" .. continued .. ")" or "") .. "["))
      blocks:insert(block)
      pending_marker = nil

      -- A figure's note is a sibling block that apanote.lua left after the
      -- float, so it has to come inside the wrapper too. A table's note is
      -- already inside the float, put there by formattypst.lua.
      if i < #doc.blocks and is_figure_note(doc.blocks[i + 1]) then
        blocks:insert(doc.blocks[i + 1])
        i = i + 1
      end

      blocks:insert(pandoc.RawBlock("typst", "]"))
    else
      blocks:insert(block)
    end

    i = i + 1
  end

  return pandoc.Pandoc(blocks, doc.meta)
end
