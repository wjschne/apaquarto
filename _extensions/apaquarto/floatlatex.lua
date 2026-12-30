-- Sets figures and tables the APA way, in plain LaTeX.
--
-- Quarto's latex writer builds a float itself, as a figure or table
-- environment with a \caption under it. APA wants something else: the number
-- on its own line in bold, the title under it in italics, both above the
-- figure, and the note below. So the float is taken apart here and written
-- back out in that order, using the commands apalatex.tex defines. A table
-- that breaks over pages is given its title for each page it runs on to
-- (continued-titles, \apacontinuedtitle), and a journal's table the title of
-- the floats it is cut into when taller than a page (\apajoucontinued). One a
-- package writes as a tabular is marked for where it may be cut, and set once
-- before its float, to be measured (\apajoupackmeasure).
--
-- It runs at post-quarto, which is the last point at which a float is still a
-- FloatRefTarget that can be read. By post-render the writer has already made
-- its own figure out of it, which is why apanote.lua, which works on divs,
-- never sees a float in latex and why the note needs writing here.

-- These two filters are the whole of the pdf format, and they are in the
-- shared chain so that their place in it is fixed. Nothing here has
-- anything to say about .html, .docx or typst.
if FORMAT ~= "latex" then
  return
end
local utilsapa = require("utilsapa")
local floatrecord = require("floatrecord")

local figureword = "Figure"
local tableword = "Table"
local noteword = "Note"
-- The notes of markdown tables as they were written, by identifier
local tablenotes = {}
local floatsintext = true
-- Whether a table that breaks over pages is titled again on each, and the
-- words after its number there
local continued = false
local continuedword = "(continued)"
local mode = "man"

-- A float a document declared for itself, under crossref.custom: what it is
-- called against the latex environment quarto builds for it. An Illustration
-- is the one apaquarto ships. Such a float is set the way a figure is, but it
-- carries its own name and counts in a sequence of its own, so neither can be
-- taken from the figure.
local customfloats = {}

local function meta(m)
  if m.crossref and m.crossref.custom then
    for _, entry in ipairs(m.crossref.custom) do
      local name = entry["reference-prefix"]
        and utilsapa.stringify(entry["reference-prefix"])
      local env = entry["latex-env"] and utilsapa.stringify(entry["latex-env"])
      if name and env then customfloats[name] = env end
    end
  end
  mode = utilsapa.mode(m)
  tablenotes = utilsapa.table_notes(m)
  figureword = utilsapa.lang(m, "crossref-fig-title", figureword)
  tableword = utilsapa.lang(m, "crossref-tbl-title", tableword)
  noteword = utilsapa.lang(m, "figure-table-note", noteword)
  floatsintext = utilsapa.flag(m, "floatsintext", floatsintext)
  continued = utilsapa.continued_titles(m)
  continuedword = utilsapa.lang(m, "table-continued", continuedword)
end

local function raw(text)
  return pandoc.RawBlock("latex", text)
end

-- One paragraph passing some inlines to a latex command, so that whatever
-- markup the title carries survives being wrapped. The braces are inlines
-- rather than blocks of their own, which keeps the argument on one paragraph:
-- a blank line inside a command argument is a paragraph break, and latex will
-- not have one there.
local function command(name, inlines)
  local out = pandoc.List({ pandoc.RawInline("latex", "\\" .. name .. "{") })
  out:extend(inlines)
  out:insert(pandoc.RawInline("latex", "}"))
  return pandoc.Para(out)
end

-- "Figure 1", or "Figure A1" in an appendix, where apaquarto leaves the letter
-- in a prefix attribute.
local function label_inlines(float)
  local word = figureword
  if float.type == "Table" then
    word = tableword
  elseif float.type and float.type ~= "" and float.type ~= "Figure" then
    word = tostring(float.type)
  end
  return pandoc.Inlines({ pandoc.Str(floatrecord.label(float, word)) })
end

-- \label on its own refers to whatever counter was last stepped, which for a
-- float written without \caption is the wrong one, and every reference to it
-- comes out as ??. The counter is set to the number the float is being given
-- and then stepped, so that the anchor a reference jumps to is the float's own.
--
-- What the reference prints is set by hand afterwards. \refstepcounter leaves
-- \@currentlabel reading the bare count, which is right for a float in the
-- body and wrong for one in an appendix: apaquarto numbers those B1, B2 and
-- begins again at each appendix, so the title above the table read "Table B1"
-- while every reference to it in the text read "Table 1". The number the
-- reader sees is written into \@currentlabel, so that the two agree.
local function label_blocks(float)
  if not float.identifier or float.identifier == "" then
    return pandoc.List({})
  end
  local counter = (float.type == "Table") and "table" or "figure"
  if float.type and customfloats[float.type] then
    counter = customfloats[float.type]
  end
  local out = pandoc.List({})
  local n = floatrecord.number(float)
  if n and n:match("^%d+$") then
    out:insert(raw("\\setcounter{" .. counter .. "}{" .. (tonumber(n) - 1) .. "}"))
  end
  -- hyperref names the anchor after \theH<counter>, which is the bare count.
  -- An appendix starts its count again, so Table A2 got the anchor table.2,
  -- the same as Table 2 in the body, and a link to it went to Table 2
  -- (wjschne/apaquarto#175). The prefix goes into the anchor name too.
  local prefix = (float.attributes or {}).prefix or ""
  local tex = "\\def\\theH" .. counter .. "{" .. prefix
    .. "\\arabic{" .. counter .. "}}%\n"
    .. "\\refstepcounter{" .. counter .. "}%\n"
  if n then
    local shown = prefix .. n
    tex = tex .. "\\makeatletter\\def\\@currentlabel{" .. shown
      .. "}\\makeatother%\n"
  end
  out:insert(raw(tex .. "\\label{" .. float.identifier .. "}"))
  return out
end

-- The note, as the same blocks every other format gets, so that a note reads
-- the same whichever way the document is written out.

-- The attribute the div a float is written into carries, holding the note
-- written into it, so that the cell the float came from can be told not to
-- write it again. It is not the float's identifier, which would give pandoc
-- a second \label to write.
local kWrittenNote = "apa-written-note"

local function note_blocks(record)
  local attributes = record.float.attributes or {}
  -- floatwithsubfigure.lua writes the note of a float laid out in panels, and
  -- marks the float when it has, so that it is not written twice.
  if attributes["apa-note-written"] then return nil end
  if not record.note then return nil end
  return floatrecord.note_blocks(record.note, noteword)
end

-- Takes the apa-note off the cell a float came from, once the note has been
-- written into the float above.
--
-- A float made by a code chunk sits inside the cell div quarto builds for that
-- chunk, and the chunk's apa-note is set on both. This filter writes the note
-- inside the float, which is where APA wants it and where floatsintext can
-- carry it; apanote.lua, which runs later and reads divs, then found the
-- attribute still on the cell and wrote the note a second time underneath the
-- whole table. Only a note written into a float inside this div is taken off,
-- so a note on a div holding no float is left for apanote.lua as before,
-- whatever it says.
--
-- The float is inside the div, so it has already been through processfloat by
-- the time the div is reached.
local function clear_written_note(div)
  local note = div.attributes and div.attributes["apa-note"]
  if not note then return nil end
  local written = false
  div.content:walk {
    Div = function(child)
      local inner = child.attributes and child.attributes[kWrittenNote]
      if inner == note then written = true end
      -- The note of a markdown table is written as it was typed, and the
      -- cell carries the flattened copy; the float carries both.
      if child.attributes and child.attributes["apa-note-flat"] == note then
        written = true
      end
    end
  }
  if written then
    div.attributes["apa-note"] = nil
    return div
  end
end

-- ---------------------------------------------------------------------------
-- Figures laid out in panels
--
-- Quarto lays a float of panels out itself for its own pdf format, but what it
-- builds is a figure environment for every panel, which inside this format's
-- figure would be a figure inside a figure: latex sets those one under the
-- other whatever the layout asked for. So the row of panels is built here, out
-- of minipages, and each panel is taken down to its picture so that no second
-- figure environment is made.

local panelword = "Panel"
local letters = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"

-- The number of columns comes from floatrecord.columns, which reads first the
-- explicit matrix floatwithsubfigure.lua has written for latex, so that the
-- figure's note can have a row to itself.

-- Whether a block is the note of the whole figure, which floatwithsubfigure.lua
-- put among the panels for the formats that lay a float out from a matrix. Here
-- the grid is built by hand, so the note is taken back out of it and set under
-- the grid at the full width.
local is_figure_note = floatrecord.is_figure_note

-- Whether a block holds nothing at all, which is what the padding cell added
-- to fill out a short row comes to.
local function is_empty(block)
  return pandoc.utils.stringify(block) == "" and not is_figure_note(block)
end

-- One panel, written out as latex.
--
-- The panel goes inside a minipage, and the minipages of a row have to follow
-- one another with nothing between them: a blank line is a paragraph break to
-- latex, and pandoc leaves one between every pair of blocks it writes. So the
-- row is assembled as a single piece of latex here, with each panel's blocks
-- written out by pandoc as they are reached.
--
-- The panel's caption already carries its APA label, put there by
-- floatwithsubfigure.lua, so none is added here.
local function panel_latex(panel, width, parentnumber, letter)
  local out = {}
  out[#out + 1] = string.format("\\begin{apapanel}{%.4f}%%", width)

  -- A panel arrives either as a float of its own, when it was given a label,
  -- or as a pandoc figure, when it was written as a plain code chunk. Either
  -- way it is taken down to its picture: left as a float it would be written
  -- as a figure environment of its own, and latex sets a figure inside a
  -- figure one under the other whatever the layout asked for.
  local body = pandoc.List({})
  local block = panel.block
  local caption, content, identifier, note =
    panel.caption, panel.content, panel.identifier, panel.note

  -- The caption already carries its APA panel label, put there by
  -- floatwithsubfigure.lua, so none is added here. It is followed by the same
  -- blank line that separates a figure's own title from its picture: set hard
  -- against the panel, as it was, the label read as part of the picture.
  if caption then
    body:insert(pandoc.Para(caption))
    body:insert(pandoc.RawBlock("latex", "\\apafigureskip"))
  end

  if content == nil then
    body:insert(block)
  elseif pandoc.utils.type(content) == "Blocks" then
    body:extend(content)
  else
    body:insert(content)
  end

  -- A reference to a panel should read like the panel's own number, 1B and so
  -- on. The label is not attached to any counter here, so the text it stands
  -- for is set by hand before it is written.
  if identifier and identifier ~= "" then
    local shown = (parentnumber or "") .. (letter or "")
    body:insert(pandoc.RawBlock("latex",
      "\\makeatletter\\def\\@currentlabel{" .. shown .. "}\\makeatother%\n"
      .. "\\label{" .. identifier .. "}"))
  end

  if note and note ~= "" then
    body:insert(pandoc.RawBlock("latex", "\\begin{apapanelnote}"))
    body:insert(floatrecord.note_blocks(note, noteword))
    body:insert(pandoc.RawBlock("latex", "\\end{apapanelnote}"))
  end

  local ok, written = pcall(pandoc.write, pandoc.Pandoc(body), "latex")
  out[#out + 1] = ok and written or ""
  out[#out + 1] = "\\end{apapanel}%"
  return table.concat(out, "\n")
end

-- Every panel, in rows of ncol minipages, and then the note of the whole
-- figure under them.
local function panel_grid(record)
  local ncol = record.columns
  local parentnumber = floatrecord.number(record.float)
  local notes = pandoc.List({})
  local pieces = {}
  local width = 0.98 / ncol
  local index = 0
  for _, panel in ipairs(record.panels) do
    local block = panel.block
    if is_figure_note(block) then
      notes:insert(block)
    elseif not is_empty(block) then
      index = index + 1
      if index > 1 then
        if (index - 1) % ncol == 0 then
          pieces[#pieces + 1] = "\\par\\bigskip"
        else
          pieces[#pieces + 1] = "\\hfill"
        end
      end
      pieces[#pieces + 1] = panel_latex(panel, width, parentnumber,
        letters:sub(index, index))
    end
  end
  local blocks = pandoc.List({
    raw(table.concat(pieces, "\n") .. "\n\\par")
  })
  return blocks, notes
end

-- ---------------------------------------------------------------------------
-- Chunk options on the cell div
--
-- A float written as a markdown image carries apa-twocolumn on the image, and
-- quarto hands the attribute on to the float it builds around it. A float
-- written as a code chunk carries it somewhere else: on the cell div quarto
-- wraps the chunk's output in. The float inside that div never saw it, so a
-- figure asked to span both columns of a journal article was set inside one
-- column like any other.
--
-- The attribute is copied down to the float here, in a pass of its own, so
-- that it is already there by the time processfloat reads it. A table written
-- as a chunk needs none of this -- quarto puts the cell's attributes on the
-- table float itself -- and one that already carries the attribute is left
-- alone, so nothing is overwritten.
--
-- The note comes with it. A spanning float is the one kind this format does
-- not set in place: latex will only put it at the top of a page, so a note
-- left behind on the div would sit in the column under a figure that had gone
-- elsewhere. Inside the float it travels with the figure, which is where the
-- note of a table already is.
--
-- Every chunk's note comes down too, not only a spanning one's. Left on the
-- cell, apanote.lua wrote it after \end{figure}: outside the float, so a
-- figure that floats left it behind in the text, and one set [H] in place
-- could still be parted from it by a page break, the figure ending one page
-- and its note beginning the next (tests/layout-chunk-note.qmd). It is copied
-- only into a cell holding one float, so that a chunk drawing several figures
-- keeps its one note under them all, and only to that float, not to the
-- panels inside it, which have notes of their own.
local function cell_floats(blocks)
  local found = {}
  local function look(list)
    for _, block in ipairs(list) do
      local float = floatrecord.float_behind(block)
      if float then
        found[#found + 1] = float
      elseif block.t == "Div" then
        look(block.content)
      end
    end
  end
  look(blocks)
  return found
end

local function push_cell_attributes(div)
  local a = div.attributes
  if not a then return nil end
  local span = a["apa-twocolumn"]
  if span == "" then span = nil end
  local note = a["apa-note"]
  if not span and not note then return nil end

  local floats = cell_floats(div.content)
  local changed = false
  for _, float in ipairs(floats) do
    float.attributes = float.attributes or {}
    if span and not float.attributes["apa-twocolumn"] then
      float.attributes["apa-twocolumn"] = span
      changed = true
    end
    if note and #floats == 1 and not float.attributes["apa-note"] then
      float.attributes["apa-note"] = note
      changed = true
    end
  end
  if changed then return div end
end

-- The identifier quarto leaves on a markdown table.
--
-- The float carries it too, and this format writes the label itself, from the
-- number the reader sees. Pandoc's latex writer turns an identified table into
-- a longtable that opens with a \caption and a \label of its own: the
-- caption is empty, quarto having moved the title onto the float, but
-- \caption still steps the table counter and sets an empty
-- caption line above the rules, and the second \label makes the identifier
-- multiply defined, so a reference to it could resolve to either. The one on
-- the table is taken off and the float's own is left.
--
-- So is a table's own table-spacing, which the float has set the table at,
-- so that formatlatex.lua, which spaces a table outside a float, leaves it.
local function strip_table_identifier(blocks)
  return blocks:walk {
    Table = function(tb)
      if (tb.identifier and tb.identifier ~= "")
        or tb.attr.attributes["table-spacing"] then
        tb.identifier = ""
        tb.attr.attributes["table-spacing"] = nil
        return tb
      end
    end
  }
end

-- Whether a table in the text flow is short enough to be kept whole.
--
-- A longtable may break after any row, and a short one was broken where it
-- happened to fall: the four-row table in example.qmd set its title, head and
-- first row at the foot of one page and the other three under a repeated head
-- on the next. A short table is set as a tabular instead, one box, and moved
-- whole to the next page with its title when it does not fit
-- (tests/layout-table-whole.qmd). One whose cells make it too tall to share a
-- page with its title is still a longtable, which \apameasuretable
-- in apalatex.tex sees by measuring it (tests/layout-table-tall.qmd).
--
-- Only a table pandoc writes is counted, a markdown or knitr::kable one,
-- since its rows are there to count; a table a package writes in latex of
-- its own (flextable, kableExtra) is left as it was. How many rows count as
-- short is floatrecord.short_table_rows, which typst shares.
local short_table_rows = floatrecord.short_table_rows

-- Whether a float holds one table pandoc writes, and how many rows it has.
local function native_table(content)
  local tables, rows, raw_table = 0, 0, false
  pandoc.Blocks(floatrecord.as_blocks(content)):walk {
    Table = function(tbl)
      tables = tables + 1
      rows = rows + #tbl.head.rows + #tbl.foot.rows
      for _, body in ipairs(tbl.bodies) do
        rows = rows + #body.head + #body.body
      end
    end,
    RawBlock = function(block)
      if block.format:match("latex") or block.format:match("tex") then
        raw_table = true
      end
    end,
  }
  return tables == 1 and not raw_table, rows
end

-- Whether a float holds one longtable a package writes, as flextable does, and
-- nothing else that takes up room or places the table: \apajoufitbegin sets it
-- in a box, on a line, where neither would do what it did in the float.
local function package_longtable(content)
  local source, other = "", false
  pandoc.Blocks(floatrecord.as_blocks(content)):walk {
    RawBlock = function(block)
      if block.format:match("tex") then source = source .. block.text end
    end,
    Table = function() other = true end,
    Para = function() other = true end,
    Plain = function() other = true end,
    CodeBlock = function() other = true end,
  }
  local _, begun = source:gsub("\\begin%s*{", "")
  local outside = source:gsub("\\begin{longtable.*\\end{longtable%*?}", "")
  return not other and begun == 1 and source:find("\\begin{longtable", 1, true)
    and not outside:find("\\centering") and not outside:find("\\caption")
end

-- ---------------------------------------------------------------------------
-- A table a package writes in a journal article as anything but a longtable
--
-- gt and kableExtra write a tabular, tabular* or tabularx, and tinytable a
-- table of tabularray's. One taller than the page is cut between its rows, as
-- a longtable is (\apajoupackbegin in apalatex.tex), and for that is marked
-- here: where its head ends, which it says nowhere, and where it must not be
-- cut. One that fits the page is set as it was (tests/latex-jou-table-tabular.qmd).

-- What may stand before the table, and after it. A package sets the size and
-- the place on the line before; gt sets its notes in minipages after.
local function plain_before(text)
  if text:find("\\begin%s*{") or text:find("\\caption") then return false end
  local _, opened = text:gsub("{", "")
  local _, closed = text:gsub("}", "")
  return opened == closed
end

local function plain_after(text)
  for name in text:gmatch("\\begin%s*{(.-)}") do
    if name ~= "minipage" then return false end
  end
  return plain_before((text:gsub("\\begin%s*{minipage}", "")))
end

-- kableExtra's latex_options = "scale_down"
local scale_down =
  "\\resizebox{\\ifdim\\width>\\linewidth\\linewidth\\else\\width\\fi}{!}{"

-- A head of more rows than this is taken for a table with none, whose first
-- rule is further down
local most_head_rows = 6

-- The rows of a tabular, one to a line as gt and kableExtra write them, with
-- the marks \apajoupackbegin cuts by.
local function mark_tabular(body)
  local lines = {}
  for line in (body .. "\n"):gmatch("(.-)\n") do lines[#lines + 1] = line end
  local function ends_row(line)
    return line:find("\\\\%s*$") or line:find("\\\\%[[^%]]*%]%s*$")
  end
  local function is_rule(line) return line:find("^%s*\\c?midrule")
    or line:find("^%s*\\hline%s*$") end
  local after = {}
  local function mark(i, text) after[i] = (after[i] or "") .. text end

  -- The head ends with the first rule under a row
  local headend, headrows = nil, 0
  for i, line in ipairs(lines) do
    if ends_row(line) then
      headrows = headrows + 1
    elseif headrows > 0 and (line:find("^%s*\\midrule")
        or line:find("^%s*\\hline%s*$")) then
      if headrows <= most_head_rows then headend = i end
      break
    end
  end

  local bottom = false
  for i, line in ipairs(lines) do
    if line:find("^%s*\\bottomrule") then
      bottom = true
      mark(i, "\\nopagebreak")
    elseif bottom then
      -- kableExtra's notes are rows under the last rule
      if ends_row(line) then mark(i, "\\nopagebreak") end
    elseif headend and i > headend and ends_row(line)
        and line:find("^%s*\\multicolumn") and not line:find("[^\\]&") then
      -- The name of a group, and gt's rule under it
      mark(i, "\\nopagebreak")
      local space = (lines[i + 1] or "")
        :match("^%s*\\midrule\\addlinespace%[([%d%.]+pt)%]%s*$")
      if space then
        lines[i + 1] = "\\apajoukeeprule{" .. space .. "}"
      end
    end
    -- Rules with no space around them leave no place to cut but here
    if line:find("^%s*\\hline%s*$") and i ~= headend and headrows > 0
      and i < #lines then
      mark(i, "\\pagebreak[0]")
    end
    -- A cell over several rows is written in the last of them, when their
    -- ends have gone by
    local most = 0
    for n in line:gmatch("\\multirow{%-(%d+)}") do
      most = math.max(most, tonumber(n))
    end
    local left, j = most - 1, i - 1
    while left > 0 and j > (headend or 0) do
      if ends_row(lines[j]) then left = left - 1 end
      if ends_row(lines[j]) or is_rule(lines[j]) then
        mark(j, "\\apajoukeep{" .. most .. "}")
      end
      j = j - 1
    end
  end
  -- \addlinespace is read by the rule before it, which then leaves no space
  if headend and (lines[headend + 1] or ""):find("^%s*\\addlinespace") then
    headend = headend + 1
  end
  if headend then after[headend] = "\\apajouheadend" .. (after[headend] or "") end
  for i, text in pairs(after) do lines[i] = lines[i] .. text end
  return table.concat(lines, "\n")
end

-- The rows of a tabularray table's head, by the line tinytable draws under it
local function tblr_head_rows(spec)
  local rows = spec:match("rowhead%s*=%s*{?(%d+)")
  if rows then return tonumber(rows) end
  local least = nil
  for line in spec:gmatch("hline(%b{}=%b{}%b{})") do
    local at = tonumber(line:match("^{(%d+)}"))
    if at and at > 1 and line:find("0%.05em")
      and (not least or at < least) then
      least = at
    end
  end
  if least and least - 1 <= most_head_rows then return least - 1 end
  return 0
end

-- kableExtra's longtable with footnote(threeparttable = TRUE), as the
-- threeparttable it writes without longtable = TRUE: a journal's float can
-- hold no longtable, and \insertTableNotes stops latex outside a real one.
local short_names = {
  longtable = "tabular", ["longtable*"] = "tabular", xltabular = "tabularx",
}
local function as_threeparttable(source)
  local before, notes, name, rest = source:match("^(.-)\\begin{ThreePartTable}%s*"
    .. "\\begin{TableNotes}(.-)\\end{TableNotes}%s*\\begin{([%a*]+)}(.*)$")
  local short = name and short_names[name]
  if not short or source:find("\\caption") then return source end
  local inside, after = rest:match("^(.*)\\end{" .. name:gsub("%*", "%%*")
    .. "}%s*\\end{ThreePartTable}(.*)$")
  if not inside then return source end
  -- What comes before a mark of longtable's, and what after
  local function cut(text, mark)
    local at, to = text:find(mark .. "%f[%A]")
    if at then return text:sub(1, at - 1), text:sub(to + 1) end
  end
  inside = inside:gsub("\\insertTableNotes%f[%A]", "")
  local head, body = cut(inside, "\\endfirsthead")
  if head then
    body = select(2, cut(body, "\\endhead")) or body
  else
    head, body = cut(inside, "\\endhead")
  end
  if not head then head, body = "", inside end
  local foot, others = cut(body, "\\endfoot")
  if foot then
    body = others
    local last, rows = cut(body, "\\endlastfoot")
    if last then foot, body = last, rows end
  end
  inside = (head .. body .. "\n" .. (foot or "")):gsub("\n%s*\n", "\n")
  return before .. "\\begin{threeparttable}\n\\begin{" .. short .. "}"
    .. inside .. "\n\\end{" .. short .. "}\n\\begin{tablenotes}" .. notes
    .. "\\end{tablenotes}\n\\end{threeparttable}" .. after
end

-- Whether a table in the text has a tabular in it and nothing that breaks the
-- page, so that it can be set in a box and measured (\apaflowmeasure).
local function measurable(content)
  local tabular, breaks = false, false
  pandoc.Blocks(floatrecord.as_blocks(content)):walk {
    RawBlock = function(block)
      if not block.format:match("tex") then return end
      if block.text:find("\\begin%s*{tabular") or block.text:find("tblr%s*}") then
        tabular = true
      end
      for _, word in ipairs({ "longt", "xltabular", "ThreePartTable",
        "supertabular", "xtabular", "newpage", "clearpage", "pagebreak",
        "landscape" }) do
        if block.text:find(word, 1, true) then breaks = true end
      end
    end,
  }
  return tabular and not breaks
end

-- The environments that only place what is in them, and the commands that do it
local placings = { center = "\\centering", flushleft = "\\raggedright",
  flushright = "\\raggedleft" }

-- A table in one of them with the command in its place, since the environment
-- cannot be cut through (tests/latex-man-table-center.qmd). What follows the
-- environment is set as it was, at the left and in the text's size.
local function without_placing(source)
  local before, name, inside = source:match("^(.-)\\begin%s*{(%a+)}(.*)$")
  local command = name and placings[name]
  if not command then return source end
  local ending = "\\end{" .. name .. "}"
  local at, to = inside:find(ending, 1, true)
  if not at or inside:find(ending, to + 1, true) then return source end
  local after = inside:sub(to + 1)
  if after:find("%S") then
    after = "\\par\\vskip\\topsep\\normalsize\\leftskip=0pt\\rightskip=0pt"
      .. "\\parfillskip=0pt plus 1fil\\relax\n" .. after
  end
  return before .. command .. "\n" .. inside:sub(1, at - 1) .. after
end

-- The float's one table, marked to be cut: its latex, whether the package
-- scales it to the line, and the rows of a tabularray head. Nil for any other,
-- as is one that breaks over pages by itself, in the text (inflow).
local function package_tabular(content, inflow)
  local sources, other = {}, false
  pandoc.Blocks(floatrecord.as_blocks(content)):walk {
    RawBlock = function(block)
      if block.format:match("tex") then
        sources[#sources + 1] = block.text
      end
    end,
    Table = function() other = true end,
    Para = function() other = true end,
    Plain = function() other = true end,
    CodeBlock = function() other = true end,
  }
  if other or #sources == 0 then return nil end
  local source = without_placing(table.concat(sources, "\n\n"))
  if not inflow then source = as_threeparttable(source) end

  local first, _, name = source:find("\\begin%s*{(.-)}")
  -- kableExtra's footnote(threeparttable = TRUE)
  local parts = name == "threeparttable" and first
  if parts then
    first, _, name = source:find("\\begin%s*{(.-)}", parts + 1)
  end
  if not name then return nil end
  local tabularray = name == "tblr" or name == "talltblr" or name == "longtblr"
  if inflow and name == "longtblr" then return nil end
  if not tabularray and name ~= "tabular" and name ~= "tabular*"
    and name ~= "tabularx" then
    return nil
  end
  -- To the \end of its own, past those of any inside it
  local opening, closing = "\\begin{" .. name .. "}", "\\end{" .. name .. "}"
  local depth, at, last = 0, first, nil
  while not last do
    local b = source:find(opening, at, true)
    local e = source:find(closing, at, true)
    if not e then return nil end
    if b and b < e then
      depth, at = depth + 1, b + #opening
    else
      depth, at = depth - 1, e + #closing
      if depth <= 0 then last = at - 1 end
    end
  end

  local before, body = source:sub(1, first - 1), source:sub(first, last)
  local after = source:sub(last + 1)
  local ending = ""
  local scaled = false
  -- The threeparttable around the table, with its notes. The table may be
  -- scaled down inside it, and all of it may be, below.
  local opened, noted, closed = "", nil, nil
  local inner_scale = false
  if parts then
    opened, before = before:sub(parts), before:sub(1, parts - 1)
    local between = opened:gsub("^\\begin{threeparttable}%s*", ""):gsub("%s+$", "")
    inner_scale = between == scale_down
    if between ~= "" and not inner_scale then return nil end
    local gap, rest
    gap, noted, closed, rest = after:match("^(%s*" .. (inner_scale and "}%s*" or "")
      .. ")(\\begin{tablenotes}.*\\end{tablenotes})(%s*\\end{threeparttable})(.*)$")
    if not noted then return nil end
    body, after = body .. gap, rest
  end
  local wrapper = before:find(scale_down, 1, true)
  if wrapper and before:sub(wrapper + #scale_down):find("^%s*$") then
    if not after:find("^%s*}") then return nil end
    scaled = true
    ending = after:match("^%s*}")
    after = after:sub(#ending + 1)
  end
  -- The group kableExtra sets a font size in ends on the table's line
  local group = after:match("^%s*\\endgroup{}")
  if group then
    ending = ending .. group
    after = after:sub(#group + 1)
  end
  if not plain_before(scaled and before:sub(1, wrapper - 1) or before)
    or not plain_after(after) then
    return nil
  end

  local floated = not inflow
  local headrows = 0
  if tabularray then
    headrows = tblr_head_rows(body:match("^(.-}%s*%%+ tabularray inner close)")
      or body:sub(1, 2000))
    -- In a float a longtblr cannot break, and is set as a talltblr, which can be cut
    -- here. It also gave itself a number and a title over the float's.
    if name == "longtblr" then
      local inside = body:sub(#opening + 1, -#closing - 1)
      if inside:find("^%s*%[") and not inside:find("label%s*=")
        and not inside:find("caption%s*=") then
        inside = inside:gsub("^%s*%[", "[entry=none,label=none,", 1)
      end
      body = "\\begin{talltblr}" .. inside .. "\\end{talltblr}"
    end
  else
    body = mark_tabular(body)
  end
  -- To be measured: gt's tabular* is as wide as the line whatever is in it,
  -- and what does not fit runs past its end, so it is set as a tabular.
  local alone = body
  if name == "tabular*" then
    local width, rest = body:match("^\\begin{tabular%*}%s*(%b{})(.*)\\end{tabular%*}$")
    if width and width:find("\\%a+width") then
      alone = "\\begin{tabular}" .. rest .. "\\end{tabular}"
    end
  end
  if parts then
    body = opened .. body .. "\\apajounotesbegin{" .. (scaled and "1" or "0")
      .. "}\n" .. noted .. "\n\\apajounotesend" .. closed
  end
  if floated and not scaled and not inner_scale then
    body = "\\apajoupackfit\n" .. body .. "\\apajoupackfitend"
  end
  return {
    -- Without what follows it, to be measured
    alone = before .. alone .. ending,
    latex = before .. body .. ending .. "\n\\apajoupackmark\n" .. after,
    scaled = scaled or inner_scale,
    headrows = headrows,
  }
end

-- The line a journal's table of shares needs, for \apajoufitbegin: each of
-- its n columns is (\linewidth - 2(n-1)\tabcolsep) times its share, as
-- pandoc writes it, so a column holds its longest word w when the line is
-- at least w / share + 2(n-1)\tabcolsep. In ems, which latex takes at the
-- size the table is set in, with a little to spare. 0pt for a table whose
-- columns have their natural width, which latex judges by setting it.
local kWordSpare = 1.05

local function fit_need(content)
  local need = "0pt"
  pandoc.Blocks(floatrecord.as_blocks(content)):walk {
    Table = function(tbl)
      local shares = {}
      for i, spec in ipairs(tbl.colspecs) do
        local share = spec[2]
        if type(share) ~= "number" or share <= 0 then return nil end
        shares[i] = share
      end
      if #shares == 0 then return nil end
      local ems = 0
      for i, longest in ipairs(utilsapa.longest_words(tbl)) do
        ems = math.max(ems, longest * kWordSpare / shares[i])
      end
      need = string.format("%.2fem+%d\\tabcolsep", ems, 2 * (#shares - 1))
    end,
  }
  return need
end

-- The spacing a float's one table asks for itself (tablespacing.lua).
local function own_spacing(content)
  local spacing = nil
  pandoc.Blocks(floatrecord.as_blocks(content)):walk {
    Table = function(tbl)
      spacing = utilsapa.table_own_spacing(tbl)
    end,
  }
  return spacing
end

local function short_table(content)
  local native, rows = native_table(content)
  return native and rows <= short_table_rows
end

local function processfloat(float)
  -- A panel of a laid-out figure. It is left as it is so that the figure it
  -- belongs to can take it apart and put it in the grid; written out here it
  -- would become a figure environment of its own.
  if float.parent_id then return nil end

  local record = floatrecord.read(float,
    { tablenotes = tablenotes, read_matrix = true })
  local istable = float.type == "Table"
  local environment = istable and "table" or "figure"

  -- A float asking to span both columns of a journal article gets the starred
  -- environment, which latex sets across the page instead of inside a column.
  -- Nothing else can hold a table wider than a column, and a longtable, which
  -- is what such a table would otherwise be, cannot be set in two columns at
  -- all.
  local asked_span = nil
  if mode == "jou" then
    local span = (float.attributes or {})["apa-twocolumn"]
    if span then asked_span = utilsapa.stringify(span) ~= "false" end
    if asked_span then
      environment = environment .. "*"
    end
  end
  -- A journal's table that pandoc writes is fitted to the page: set in a box
  -- before its float begins, the float chosen from the box's width, and the
  -- box cut between its rows if it is taller than the page (\apajoufitbegin
  -- in apalatex.tex). A longtable a package writes is cut too, but keeps the
  -- width it asks for unless that is wider than the page. What else a package
  -- writes is measured first, to choose its float, and set as it was unless it
  -- is too wide or too tall for the page (package_tabular). Not a panel grid, and not what brings environments of
  -- its own (tests/latex-jou-table-fit.qmd).
  local package = mode == "jou" and istable and not record.columns
    and package_longtable(record.content)
  local fit = package or mode == "jou" and istable
    and not record.columns and native_table(record.content)
  local packed = nil
  if istable and not record.columns and not fit then
    packed = package_tabular(record.content, mode ~= "jou")
  end
  -- floatsintext asks for the float to stay where it was written, which is
  -- what the H placement means; otherwise latex is left to place it.
  --
  -- A float spanning both columns is the exception. Latex will only set one at
  -- the top of a page or on a page of its own, and given [H] it silently drops
  -- the float: the table was simply missing from the output, which is the
  -- disappearance example.qmd warns about.
  local placement = floatsintext and "[H]" or "[htbp]"
  if environment:find("%*$") then
    placement = "[tbp]"
  end

  -- A table is set in the text flow rather than in a float, which is where
  -- apa7 sets one too.
  --
  -- A float is a single box, and a table longer than a page cannot break out
  -- of it: latex sets what fits and drops the rest without a word. The long
  -- table in tests/longtable-pagebreak.qmd came out sixty lines short that
  -- way. In the flow a longtable breaks over pages as it is built to, and its
  -- \endlastfoot is emitted, which inside a float it never is -- the missing
  -- rule at the foot of a table, and the missing note row of a flextable, came
  -- from the same place.
  --
  -- Journal mode keeps the float. A longtable cannot run in two columns at
  -- all, so a table there is set as a tabular, which is one box again; and a
  -- table asking to span both columns needs a float to span with.
  --
  -- A figure asked to stay where it was written (floatsintext, the [H] it
  -- would otherwise get) is set in the flow as well. An [H] float is one box
  -- that cannot break, and its note is inside it since #169: a figure and note
  -- together taller than the page had the end of the note set past the foot
  -- of the page and cut off (#171). In the flow the title, caption and
  -- picture are kept together and with the start of the note, and a long note
  -- runs on to the next page. A figure left to float keeps its float, and
  -- its note inside it, since the two move together.
  local floated = mode == "jou" or (not istable and not floatsintext)
  local inflow_figure = (not floated) and (not istable)
  -- A short table is kept whole: see short_table above.
  local short = (not floated) and istable and short_table(record.content)
  -- A table pandoc writes, in the flow, takes the table spacing, and one
  -- that asks for its own (tablespacing.lua) takes that, floated or not.
  local spaced = (not floated) and istable and native_table(record.content)
  local own = istable and native_table(record.content)
    and own_spacing(record.content) or nil
  local spacing = nil
  if own then
    spacing = "\\begingroup\\setstretch{" .. utilsapa.table_stretch[own]
      .. "}\\selectfont"
  elseif spaced then
    spacing = "\\begingroup\\apatablespacing"
  end

  -- The title of the floats a table is cut into, after the first
  local function continued_title()
    local title = label_inlines(float)
    title:insert(pandoc.Str(" " .. continuedword))
    return command("apajoucontinued", title)
  end

  local blocks = pandoc.List({})
  if fit then
    -- The table first, in the box it is measured in, then the float the
    -- measure chose; the box goes where the table was (below). The
    -- placement is the float's should it stay in its column; spanning both,
    -- it is latex's only choice for that, tbp.
    blocks:insert(raw("\\apajoufitbegin{" .. placement:gsub("[%[%]]", "")
      .. "}{" .. (package and (asked_span and "4" or asked_span == false and "3" or "5")
        or asked_span and "2" or asked_span == false and "0" or "1")
      .. "}{"
      .. (package and "0pt" or fit_need(record.content)) .. "}"))
    if spacing then blocks:insert(raw(spacing)) end
    blocks:extend(strip_table_identifier(record.content))
    if spacing then blocks:insert(raw("\\par\\endgroup")) end
    blocks:insert(raw("\\apajoufitend"))
    blocks:insert(continued_title())
    blocks:insert(raw("\\apajoufloatbegin"))
  elseif packed and floated then
    local span = asked_span and "1" or asked_span == false and "0" or "2"
    if not packed.scaled then
      blocks:insert(raw("\\apajoupackmeasure{" .. span .. "}"))
      blocks:insert(raw(packed.alone))
      blocks:insert(raw("\\apajoupackmeasured"))
    end
    blocks:insert(continued_title())
    blocks:insert(raw("\\apajoupackbegin{" .. placement:gsub("[%[%]]", "")
      .. "}{" .. span
      .. "}{" .. (packed.scaled and "1" or "0")
      .. "}{" .. packed.headrows .. "}"))
  elseif floated then
    blocks:insert(raw("\\begin{" .. environment .. "}" .. placement))
  else
    -- The space a float would have left around itself, and the group a float
    -- would have been. Without it whatever a table package declares ahead of
    -- its tabular is never ended: the bare \centering kableExtra writes set
    -- every paragraph after the table centred.
    --
    -- The space is a blank line of the text's own spacing, above and below,
    -- for a figure as for a table: "If text appears on the same page as a
    -- table or figure, add a double-spaced blank line between the text and
    -- the table or figure" (APA). typst sets the same (floatspace in
    -- typst-template.typ; tests/layout-float-space.qmd).
    blocks:insert(raw("\\par\\addvspace{\\baselineskip}\\begingroup"))
    if istable then
      -- A table is set flush left, as APA sets one and as .docx and .html
      -- do; longtable centres one by default, between \LTleft and \LTright
      -- of \fill. A table package that asks for its own placement, as
      -- flextable's [c] does, still gets it. And no \LTpost, the 12pt
      -- longtable leaves under a table: the note under it is spaced by
      -- \apatablenoteskip alone, and the space after the whole float by the
      -- \addvspace below. With both, a note stood a line and a half under
      -- the table's last row (tests/layout-float-space.qmd).
      --
      -- Nor the half em of \apatablenotegap, which a journal's table needs
      -- and this one does not: the note is the next line under the table,
      -- its capitals 15.5pt under the rule, as in typst. Its baseline stands
      -- a line under the rule, which leaves half a point more, taken back
      -- here (tests/layout-table-rules.qmd).
      blocks:insert(raw("\\setlength{\\LTleft}{0pt}\\setlength{\\LTright}{\\fill}\\setlength{\\LTpost}{0pt}\\setlength{\\apatablenotegap}{-0.5pt}"))
      -- The space between the caption and the table's top rule, as typst
      -- leaves it: 15.75pt from the caption's baseline to the rule, measured
      -- in the ink of both (tests/layout-table-rules.qmd). longtable's own
      -- is \bigskipamount, 12pt that could stretch or shrink by 4 with the
      -- page.
      blocks:insert(raw("\\setlength{\\LTpre}{16pt}"))
      -- A short table is set as a tabular, one box that cannot break, with
      -- no indent before it, as journal mode sets every table. It is given
      -- here, ahead of its title, to be measured: a tall one breaks.
      if short then
        local noted = record.note ~= nil
        blocks:insert(raw("\\apameasuretable"))
        if spacing then blocks:insert(raw(spacing)) end
        blocks:extend(strip_table_identifier(record.content))
        if spacing then blocks:insert(raw("\\par\\endgroup")) end
        blocks:insert(raw("\\apameasuretableend{" .. (noted and "6" or "4")
          .. "}"))
      end
    end
    if inflow_figure then
      -- A float sets its contents without a paragraph indent, and a figure's
      -- picture is a paragraph of its own; in the flow it would be indented.
      blocks:insert(raw("\\setlength{\\parindent}{0pt}"))
      -- The panels of a figure with sub-figures are labelled with
      -- \subcaption, by quarto when the figure has no layout, which stops
      -- the render outside a float. This says the group is a figure.
      blocks:insert(raw("\\captionsetup{type=figure}"))
    end
    -- The title over each page after a tall table's first, where asked for
    if packed and continued then
      local title = label_inlines(float)
      title:insert(pandoc.Str(" " .. continuedword))
      blocks:insert(command("apacontinuedtitle", title))
    end
    -- The title and caption, kept with the start of the table, or with the
    -- picture and the start of the note: see \apatablekeep in apalatex.tex.
    blocks:insert(raw("\\apatablekeep"))
  end

  blocks:extend(label_blocks(float))
  blocks:insert(command("apafloattitle", label_inlines(float)))

  local caption = record.caption
  if caption then
    blocks:insert(command("apafloatcaption", caption))
    if not istable then
      blocks:insert(raw("\\apafigureskip"))
    end
  end

  -- The line this float puts in the list of figures or the list of tables:
  -- "Figure 1. The Figure Caption", which is the line .docx and typst give.
  -- Written whether or not the document asks for such a list -- latex keeps
  -- these in a file of its own and prints nothing unless \\listoffigures or
  -- \\listoftables is there to read them back.
  local entry = pandoc.List({})
  entry:extend(label_inlines(float))
  if caption then
    entry:insert(pandoc.Str("."))
    entry:insert(pandoc.Space())
    entry:extend(caption)
  end
  local listfile = istable and "lot" or "lof"
  local listkind = istable and "table" or "figure"
  local addline = pandoc.List({ pandoc.RawInline("latex",
    "\\addcontentsline{" .. listfile .. "}{" .. listkind .. "}{") })
  addline:extend(entry)
  addline:insert(pandoc.RawInline("latex", "}"))
  blocks:insert(pandoc.Plain(addline))
  -- A short table's box holds the table as well, and ends after it.
  if not floated and packed then
    blocks:insert(raw("\\apaflowpackbegin{" .. (packed.scaled and "1" or "0")
      .. "}{" .. packed.headrows .. "}"))
    blocks:insert(raw(packed.latex))
    blocks:insert(raw("\\apaflowpackend"))
  elseif not floated and istable and not short then
    blocks:insert(raw("\\apatablekeepend"))
  end

  -- The table spaced from the caption's baseline, not from the foot of its
  -- last line: TeX puts a table under the depth of the line above it, so a
  -- caption whose last line had a p or a g in it stood 2pt further off the
  -- table than one that had none (tests/layout-table-rules.qmd).
  -- \apashorttablehead does this for a short table, and leaves the space
  -- longtable would above it.
  if short then
    blocks:insert(raw("\\apashorttablehead"))
  elseif not floated and istable and not packed then
    blocks:insert(raw("\\par\\ifdim\\prevdepth>0pt\\vskip-\\prevdepth\\prevdepth=0pt\\fi"))
  end

  local panelnotes = nil
  if record.columns then
    local grid, notes = panel_grid(record)
    blocks:extend(grid)
    panelnotes = notes
  elseif fit then
    -- The table, set and measured before the float began
    blocks:insert(raw("\\apajoufittable"))
  elseif packed then
    -- One in the text is there already
    if floated then
      blocks:insert(raw("\\apajoupacktable"))
      blocks:insert(raw(packed.latex))
      blocks:insert(raw("\\apajoupackend"))
    end
  else
    -- Its rows at the table spacing, double unless table-spacing asks for
    -- less, in a group of their own so that the note under the table keeps
    -- the body's (\apatablespacing in apalatex.tex).
    if spacing then blocks:insert(raw(spacing)) end
    -- What the table says at the top of each page it runs on to.
    if continued and istable and not floated then
      local title = label_inlines(float)
      title:insert(pandoc.Str(" " .. continuedword))
      blocks:insert(command("apacontinuedtitle", title))
    end
    local measured = istable and not floated and not short
      and measurable(record.content)
    if measured then blocks:insert(raw("\\apaflowmeasure")) end
    blocks:extend(strip_table_identifier(record.content))
    if measured then blocks:insert(raw("\\apaflowmeasured")) end
    if spacing then blocks:insert(raw("\\par\\endgroup")) end
  end

  local note = note_blocks(record)
  if inflow_figure or short then
    -- The box ends with the picture, or with a short table. With a note to
    -- follow, it asks for room for the note's first two lines as well, and
    -- no break is allowed between the picture or table and the note.
    local keepend = (note or panelnotes) and "\\apafigurekeepend"
      or "\\apakeepend{0pt}"
    if short then keepend = "\\apashorttableend{" .. keepend .. "}" end
    blocks:insert(raw(keepend))
  end
  local out = pandoc.Div({})
  if note then
    out.attributes[kWrittenNote] = record.note
    if (float.attributes or {})["apa-note"] then
      out.attributes["apa-note-flat"] = float.attributes["apa-note"]
    end
  end
  if note then
    -- A table's note sits under the rule that closes the table, and needs
    -- the rule cleared. A figure's note follows the picture and does not.
    if istable then blocks:insert(raw("\\apatablenoteskip")) end
    blocks:insert(note)
  elseif panelnotes then
    -- The note floatwithsubfigure.lua already made, set under the whole grid.
    -- It is a FigureNote div, which formatlatex.lua puts in an apafloatnote of
    -- its own, so none is asked for here.
    blocks:extend(panelnotes)
  end

  if fit then
    blocks:insert(raw("\\apajoufloatend"))
  elseif packed and floated then
    blocks:insert(raw("\\apajoupackfloatend"))
  elseif floated then
    blocks:insert(raw("\\end{" .. environment .. "}"))
  else
    blocks:insert(raw("\\par\\endgroup\\addvspace{\\baselineskip}"))
  end
  out.content = blocks
  return out
end

return {
  { Meta = meta },
  -- Before the floats are written, so that a chunk's apa-twocolumn has
  -- reached the float by the time processfloat asks for it.
  { Div = push_cell_attributes },
  { FloatRefTarget = processfloat, Div = clear_written_note },
}
