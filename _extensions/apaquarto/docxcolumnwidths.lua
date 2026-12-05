-- Widens a .docx table's column that is too narrow for its longest word.
--
-- A table with a cell too long for one line of the source is given its
-- columns' widths in proportion to the dashes under its head, and pandoc
-- writes them to Word as a fixed layout. A column of short numbers under a
-- short heading gets few dashes, and in Word, which takes its cell margins
-- out of that width and breaks a word that does not fit, a heading such as
-- "Num" was set as "Nu" over "m". latex and typst let such a word run on
-- into the space between the columns rather than break it, so this is a
-- .docx matter only (tests/docx-column-widths.qmd).
--
-- So a column given less than its longest word needs is widened to that,
-- and the columns that have room to spare, the ones whose text wraps
-- anyway, give it up in proportion to their widths. A table without such
-- widths is left to Word, which sizes its columns to their contents and
-- never breaks a word to do it.
--
-- Words are measured in Times New Roman at 12pt, apaquarto's .docx font,
-- from its widths per thousandth of an em (utilsapa.word_ems), with a
-- little to spare for bold and for other fonts. The text is taken to be 6in
-- wide, the narrowest apaquarto sets: letter paper's is 6.5in, A4's 6.27in
-- and a thesis's 6in.

if FORMAT ~= "docx" then
  return
end

local utilsapa = require("utilsapa")

local font_size = 12      -- points
local spare = 1.08        -- for bold, and for a font a little wider
local cell_margins = 5.8  -- points: the Table style's 58 twips each side
local text_width = 432    -- points: 6in

-- The width each column needs: its longest word, measured by
-- utilsapa.longest_words in Times, and the cell's margins.
local function needed_widths(tbl)
  local needs = {}
  for i, ems in ipairs(utilsapa.longest_words(tbl)) do
    needs[i] = ems * font_size * spare + cell_margins
  end
  return needs
end

function Table(tbl)
  -- A numbered equation's table (docxequation.lua) holds a formula, whose
  -- TeX would read as one long word, and its widths are chosen to centre it.
  if tbl.attributes["custom-style"] == "ApaEquation" then return nil end
  local widths, total = {}, 0
  for i, spec in ipairs(tbl.colspecs) do
    local width = spec[2]
    if type(width) ~= "number" or width <= 0 then return nil end
    widths[i] = width
    total = total + width
  end
  if #widths == 0 then return nil end

  -- Word stretches the table to the text's width, so a column's share of
  -- the widths is its share of the text.
  local needs = needed_widths(tbl)
  local narrow, wanted, spare_width = {}, 0, 0
  for i, width in ipairs(widths) do
    local has = width / total * text_width
    if has < needs[i] then
      narrow[i] = true
      wanted = wanted + needs[i]
    else
      spare_width = spare_width + width
    end
  end
  if wanted == 0 then return nil end

  -- The others share what is left in proportion to their widths. A column
  -- that would then be too narrow itself is held at its need in turn.
  local left = text_width - wanted
  local changed = true
  while changed do
    changed = false
    for i, width in ipairs(widths) do
      if not narrow[i] and width / spare_width * left < needs[i] then
        narrow[i] = true
        left = left - needs[i]
        spare_width = spare_width - width
        changed = true
      end
    end
  end

  -- Too many words too long to fit side by side: Word is left to size the
  -- columns itself, as it does a table with no widths.
  local colspecs = pandoc.List()
  if left < 0 then
    for _, spec in ipairs(tbl.colspecs) do
      colspecs:insert({ spec[1], nil })
    end
  else
    for i, spec in ipairs(tbl.colspecs) do
      local points = narrow[i] and needs[i] or widths[i] / spare_width * left
      colspecs:insert({ spec[1], points / text_width * total })
    end
  end
  tbl.colspecs = colspecs
  return tbl
end
