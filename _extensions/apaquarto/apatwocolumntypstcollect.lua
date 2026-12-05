-- Mark apa-twocolumn floats before Quarto realizes markdown tables and fenced
-- figures. The Typst post-render wrapper consumes the marker after the float
-- has become ordinary rendered Typst blocks.

if FORMAT ~= "typst" then
  return
end

local utilsapa = require("utilsapa")

-- Wide spanning only exists in the two-column journal layout, so only the jou
-- mode needs these markers. Gating here keeps marker comments out of the Typst
-- generated for the one-column modes (man/doc/stu).
local function is_journal_mode(meta)
  return utilsapa.mode(meta) == "jou"
end

local function identifier(el)
  local ok, id = pcall(function() return el.identifier end)
  if ok and id then
    return id
  end

  ok, id = pcall(function()
    if el.attr then
      return el.attr.identifier
    end
  end)
  if ok then
    return id
  end
end

local function attr_true(el)
  return utilsapa.attr_true(el, "apa-twocolumn")
end

local function marker(id)
  return pandoc.RawBlock("typst", "// apaquarto-wide-float:" .. id)
end

local function marked_id(block)
  local block_id = identifier(block)
  if block.t ~= "CodeBlock" and attr_true(block) and block_id and block_id ~= "" then
    return block_id
  end

  local id = nil

  block:walk {
    Div = function(el)
      local el_id = identifier(el)
      if not id and attr_true(el) and el_id and el_id ~= "" then
        id = el_id
      end
    end,
    Figure = function(el)
      local el_id = identifier(el)
      if not id and attr_true(el) and el_id and el_id ~= "" then
        id = el_id
      end
    end,
    Image = function(el)
      local el_id = identifier(el)
      if not id and attr_true(el) and el_id and el_id ~= "" then
        id = el_id
      end
    end,
    Table = function(el)
      local el_id = identifier(el)
      if not id and attr_true(el) and el_id and el_id ~= "" then
        id = el_id
      end
    end,
  }

  return id
end

-- A journal article's table, fitted to the page as the .pdf fits one
-- (apalatex.tex's \apajoufitbegin): one too wide for its column spans both,
-- and one too wide even for the page is scaled down to it. Typst set every
-- table in its column, and where the words did not fit, the cells ran over
-- one another ("M7Natend"). A table that pandoc writes, as a float of its
-- own and not marked apa-twocolumn, gets a marker carrying the width it
-- needs, in ems, which typst's apajoufit (typst-template.typ) holds against
-- the column; apatwocolumntypst.lua wraps the float in it. The width is
-- worked out here, from the words, because typst cannot measure a table
-- apart from the figure around it, and a caption measured unwrapped is as
-- long as its one line (tests/typst-jou-table-fit.qmd).
--
-- A table of shares (pandoc's columns as percentages) needs, for each column
-- to hold its longest word with its 5pt inset on either side (an em at the
-- journal's 10pt), a width of (word + 1em) / share. A table of natural
-- widths needs its columns' widest cells side by side, each with its inset.
local kWordSpare = 1.05

local function cell_ems(cell)
  local text = pandoc.utils.stringify(cell.contents)
  local ems, words = 0, 0
  for word in text:gmatch("[^ \t\r\n]+") do
    ems = ems + utilsapa.word_ems(word)
    words = words + 1
  end
  return ems + 0.25 * math.max(words - 1, 0)
end

local function table_need(tbl)
  local n = #tbl.colspecs
  if n == 0 then return nil end
  local shares = {}
  for i, spec in ipairs(tbl.colspecs) do
    local share = spec[2]
    if type(share) == "number" and share > 0 then shares[i] = share end
  end
  local counted = 0
  for _ in pairs(shares) do counted = counted + 1 end
  if counted == n then
    local need = 0
    for i, longest in ipairs(utilsapa.longest_words(tbl)) do
      need = math.max(need, (longest * kWordSpare + 1) / shares[i])
    end
    return need
  elseif counted > 0 then
    return nil
  end
  local widest = {}
  for i = 1, n do widest[i] = 0 end
  local function measure(rows)
    for _, row in ipairs(rows) do
      local column = 1
      for _, cell in ipairs(row.cells) do
        if cell.col_span == 1 and widest[column] then
          widest[column] = math.max(widest[column], cell_ems(cell))
        end
        column = column + cell.col_span
      end
    end
  end
  measure(tbl.head.rows)
  for _, body in ipairs(tbl.bodies) do
    measure(body.head)
    measure(body.body)
  end
  measure(tbl.foot.rows)
  local need = 0
  for i = 1, n do need = need + widest[i] * kWordSpare + 1 end
  return need
end

-- The table of a table float that pandoc writes, and whether it may span
-- (an author's apa-twocolumn: false keeps it in its column), or nil
local function fit_table(block)
  local id = identifier(block)
  if not id or not id:match("^tbl%-") then return nil end
  local tables, raw = {}, false
  if block.t == "Table" then
    tables[1] = block
  elseif block.t == "Div" then
    block:walk {
      Table = function(el) tables[#tables + 1] = el end,
      RawBlock = function(el)
        if el.format:match("typst") then raw = true end
      end,
    }
  end
  if #tables ~= 1 or raw then return nil end
  local asked = block.attributes and block.attributes["apa-twocolumn"]
  if asked == nil and block.t == "Div" then
    asked = tables[1].attributes["apa-twocolumn"]
  end
  local span = not (asked and utilsapa.stringify(asked) == "false")
  return id, tables[1], span
end

local function fit_marker(id, need, span)
  return pandoc.RawBlock("typst", string.format(
    "// apaquarto-fit-float:%s:%.2f:%d", id, need, span and 1 or 0))
end

function Pandoc(doc)
  if not is_journal_mode(doc.meta) then
    return doc
  end

  local blocks = pandoc.List()

  for _, block in ipairs(doc.blocks) do
    local id = marked_id(block)
    if id then
      blocks:insert(marker(id))
    else
      local fit_id, tbl, span = fit_table(block)
      local need = fit_id and table_need(tbl)
      if need then blocks:insert(fit_marker(fit_id, need, span)) end
    end
    blocks:insert(block)
  end

  return pandoc.Pandoc(blocks, doc.meta)
end
