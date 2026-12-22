-- "Table 1 (continued)" at the top of each page a table runs on to, in .docx.
-- For a document with continued-titles, which a dissertation has unless it
-- says otherwise. .docx only; floatlatex.lua and formattypst.lua write the
-- same line into the repeated head of the table for the .pdf and typst.
--
-- Word cannot do that. It repeats a table's heading row on each page as the
-- row stands on the first, the results of its fields included, so a line in
-- it shows on every page or on none. A field in the page header is worked out
-- page by page, so the line goes there, at the foot of the header, over the
-- repeated headings. docxreferencedoc.lua writes it; this filter leaves in
-- the document what tells Word which pages show it.
--
-- STYLEREF gives the first text on the page in a style or, on a page with
-- none, the last text in it before the page. So each table has four markers
-- in the ApaTableMarker character style, two before its number and two in
-- its last row:
--
--   blank, table | Table 1 ... last row | table, blank
--
-- The page a table starts on reads the first, blank. A page in the middle of
-- it has no marker and reads the last before it, "table". The page it ends on
-- reads the first in its last row, "table", and the pages after, blank.
--
-- A marker is a run of zero-width spaces, one for blank and one more than
-- the table's place among the tables otherwise, and the words are in the
-- header's field, so that the document holds no hidden words for a screen
-- reader to read out or a plagiarism checker to find. Text hidden with
-- w:vanish would not do: STYLEREF gives nothing for it. A hidden space keeps
-- two markers side by side from being read as one. (Checked in Word 16 on
-- 2026-12-22.)
--
-- It runs at post-render, once apacaption.lua has set each float's number in
-- a FigureTitle div and the filters that count or copy text are done, and
-- before docxreferencedoc.lua, which reads and removes the list of titles
-- left in the metadata as apa-continued-titles.
-- (tests/continued-titles-thesis.qmd)

if FORMAT ~= "docx" then
  return
end

local utilsapa = require("utilsapa")

local gap = '<w:r><w:rPr><w:vanish/></w:rPr><w:t xml:space="preserve"> </w:t></w:r>'

local function marker(place)
  return '<w:r><w:rPr><w:rStyle w:val="ApaTableMarker"/></w:rPr><w:t>'
    .. utilsapa.continued_marker(place) .. "</w:t></w:r>"
end

-- Puts text into the first paragraph of a cell, or into one of its own when
-- the cell opens with something else.
local function mark_cell(cell, text)
  local run = pandoc.RawInline("openxml", text)
  local first = cell.contents[1]
  if first and (first.t == "Plain" or first.t == "Para") then
    first.content:insert(1, run)
    cell.contents[1] = first
  else
    cell.contents:insert(1, pandoc.Plain({ run }))
  end
end

local function mark_last_row(tbl, text)
  local groups = { tbl.foot.rows }
  for i = #tbl.bodies, 1, -1 do groups[#groups + 1] = tbl.bodies[i].body end
  for _, rows in ipairs(groups) do
    local row = rows[#rows]
    if row and row.cells[1] then
      mark_cell(row.cells[1], text)
      return true
    end
  end
  return false
end

-- The same for a table a package wrote as word markup, such as flextable's.
local function mark_raw(xml, text)
  local last = nil
  local at = 1
  while true do
    local from = xml:find("</w:tbl>", at, true)
    if not from then break end
    last, at = from, from + 1
  end
  if not last then return nil end
  local head = xml:sub(1, last - 1)
  local before = head:match("^.*()</w:p>")
  if not before then return nil end
  return xml:sub(1, before - 1) .. text .. xml:sub(before)
end

-- Marks the end of the last table in a float. A table is looked for from the
-- end, and only one is marked.
local function mark_end(div, text)
  local count, seen, done = 0, 0, false
  local is_raw = function(raw)
    return raw.format == "openxml" and raw.text:find("</w:tbl>", 1, true)
  end
  div:walk {
    Table = function() count = count + 1 end,
    RawBlock = function(raw) if is_raw(raw) then count = count + 1 end end,
  }
  if count == 0 then return div, false end
  div = div:walk {
    Table = function(tbl)
      seen = seen + 1
      if seen == count and mark_last_row(tbl, text) then
        done = true
        return tbl
      end
    end,
    RawBlock = function(raw)
      if not is_raw(raw) then return nil end
      seen = seen + 1
      local marked = seen == count and mark_raw(raw.text, text)
      if marked then
        done = true
        return pandoc.RawBlock("openxml", marked)
      end
    end,
  }
  return div, done
end

local titles = pandoc.List({})
local wanted = false

local function mark_table(div)
  if not wanted or not div.identifier:find("^tbl%-") then return nil end

  local title = nil
  div:walk {
    Div = function(child)
      if not title and child.classes:includes("FigureTitle") then
        title = pandoc.utils.stringify(child.content)
      end
    end
  }
  if not title then return nil end

  local place = #titles + 1
  local marked, done = mark_end(div, marker(place) .. gap .. marker(0))
  if not done then return nil end
  titles:insert(title)

  local open = pandoc.RawInline("openxml", marker(0) .. gap .. marker(place))
  local opened = false
  marked = marked:walk {
    Div = function(child)
      if opened or not child.classes:includes("FigureTitle") then return nil end
      opened = true
      child.content[1].content:insert(1, open)
      return child
    end
  }
  return marked, false
end

return {
  {
    Meta = function(meta)
      wanted = utilsapa.continued_titles(meta)
    end
  },
  { traverse = "topdown", Div = mark_table },
  {
    Meta = function(meta)
      if #titles == 0 then return nil end
      local word = utilsapa.lang(meta, "table-continued", "(continued)")
      meta["apa-continued-titles"] = titles:map(function(title)
        return pandoc.MetaString(title .. " " .. word)
      end)
      return meta
    end
  },
}
