-- The reference document a .docx is written against, read and written in one
-- place.
--
-- Pandoc reads PANDOC_WRITER_OPTIONS.reference_doc when it writes the output,
-- after every filter has run, so what apaquarto changes about a .docx's
-- fonts, page, running head and link colours it changes in that file.
-- docxreferencedoc.lua is the one filter that writes it, once a render, with
-- everything that render asks for; the others only read it.
--
-- Not a filter. Loaded with require("referencedoc").

local M = {}

-- A render's turn with the reference document -----------------------------
--
-- Pandoc reads the reference document from the one path it was given (the
-- extension's own copy, relative to the document's folder), and a filter
-- cannot point it at a copy of its own, so two .docx renders at once share
-- the file. Each patches it for its own document, and one whose writer read
-- it after the other had patched it came out with the other's running head,
-- page size and fonts. So a render takes a turn with the file before it
-- reads or patches it and keeps the turn until its writer has read it.
--
-- The turn is a folder in the system's temporary folder, named for the
-- reference document's full path, made by whoever takes the turn (making a
-- folder fails when it is already there, so only one render can). Pandoc
-- runs no filter after its writer, so a render cannot give its turn back;
-- the next render takes it over once the render holding it is over:
--
-- * On windows the holder keeps the file "owner" in the folder open, and an
--   open file cannot be deleted. It stays open until pandoc has begun writing
--   the output, by which time the writer has read the reference document
--   (checked with pandoc 3.10 on 2026-12-21). Deleting "owner" succeeds only
--   once the holder is over.
-- * Elsewhere a file can be deleted while it is open, so the file is named for
--   the holder's process id instead, "owner-123", and the holder is over when
--   no pandoc runs under that id. The id is in the name, not in the file, so
--   that a render that deletes it deletes that holder's and no other's. Of two
--   that found the same holder over, the slower one deleted the "owner" of the
--   faster, which had taken the turn since, and both had a turn at once
--   (tests/check-turns.lua).
--
-- The folder is only ever removed empty, so that a render that has just taken
-- its turn cannot lose it to one that looked a moment before.
--
-- A render that waits for a holder still running waits a moment more after
-- it is over, for the holder's writer to have read the file. A render that
-- waits longer than kWaitSeconds goes ahead without its turn, as every
-- render did before turns, with a warning.

local kWaitSeconds = 60
local kGraceSeconds = 0.3
local windows = pandoc.system.os == "mingw32"

local function sleep(seconds)
  if not windows and pcall(pandoc.pipe, "sleep", { tostring(seconds) }, "") then
    return
  end
  -- os.clock counts the processor time this process uses, which a loop that
  -- does nothing else uses all of.
  local start = os.clock()
  while os.clock() - start < seconds do end
end

local function absolute(path)
  local cwd = pandoc.system.get_working_directory()
  local full = path
  if not (path:match("^/") or path:match("^%a:[/\\]") or path:match("^[/\\][/\\]")) then
    full = cwd .. "/" .. path
  end
  full = full:gsub("\\", "/")
  if windows then full = full:lower() end
  return full
end

local function turn_folder(path)
  local tmp = os.getenv("TMPDIR") or os.getenv("TEMP") or os.getenv("TMP")
    or "/tmp"
  return tmp .. "/apaquarto-refdoc-" ..
    pandoc.utils.sha1(absolute(path)):sub(1, 16) .. ".lock"
end

local function exists(file)
  local f = io.open(file, "rb")
  if f then f:close() return true end
  return false
end

-- This pandoc's process id, the parent of the shell that prints its own
-- parent's; nil where there is no shell.
local function process_id()
  local ok, out = pcall(pandoc.pipe, "sh", { "-c", "echo $PPID" }, "")
  if not ok then return nil end
  return out:match("%d+")
end

-- true while a pandoc runs under id. A process that cannot be looked up is
-- taken to be over, so that a missing ps never holds a render up.
local function pandoc_running(id)
  local ok, out = pcall(pandoc.pipe, "ps", { "-p", id, "-o", "comm=" }, "")
  return ok and out:lower():find("pandoc", 1, true) ~= nil
end

-- Is the holder of the turn in this folder still running? "over" also means
-- this render deleted the owner file, so that no other render takes the turn
-- over at the same time; "unknown" when there is no owner file (a holder that
-- has just made the folder, or one that is about to remove it).
local function holder(folder)
  if windows then
    local owner = folder .. "/owner"
    if os.remove(owner) then return "over" end
    return exists(owner) and "running" or "unknown"
  end
  local ok, names = pcall(pandoc.system.list_directory, folder)
  for _, name in ipairs(ok and names or {}) do
    local id = name:match("^owner%-(%d+)$")
    if id and pandoc_running(id) then return "running" end
    -- "owner" alone was left by apaquarto 7.3.4 or earlier
    if (id or name == "owner") and os.remove(folder .. "/" .. name) then
      return "over"
    end
  end
  return "unknown"
end

-- Takes this render's turn with the reference document, waiting for another
-- render's to be over. Kept by the module until pandoc closes it.
function M.take_turn()
  if M.turn_taken then return end
  local path = PANDOC_WRITER_OPTIONS.reference_doc
  if not path then return end
  M.turn_taken = true
  local folder = turn_folder(path)
  local start = os.time()
  local waited = false
  local unknown_since = nil
  local id = (not windows) and process_id() or nil
  local owner = folder .. "/owner" .. (id and "-" .. id or "")
  while true do
    if pcall(pandoc.system.make_directory, folder) then
      -- With no shell to ask its id of, it holds the folder alone, which the
      -- next render takes for one left behind.
      local f = (windows or id) and io.open(owner, "w")
      if f then
        -- On windows open until pandoc closes it; see above.
        if windows then M.owner_handle = f else f:close() end
      end
      if f or not (windows or id) then
        if waited then sleep(kGraceSeconds) end
        return
      end
      -- The folder was taken for one left behind before the file was in it
      pcall(pandoc.system.remove_directory, folder)
    end
    local state = holder(folder)
    if state == "over" then
      pcall(pandoc.system.remove_directory, folder)
      unknown_since = nil
    elseif state == "running" then
      waited = true
      unknown_since = nil
    else
      unknown_since = unknown_since or os.time()
      -- A folder left with no owner file for this long was left by a render
      -- that stopped between making the one and the other.
      if os.time() - unknown_since > 5 then
        pcall(pandoc.system.remove_directory, folder)
        unknown_since = nil
      end
    end
    if os.time() - start > kWaitSeconds then
      quarto.log.warning("Another render has held the reference document " ..
        path .. " for over " .. kWaitSeconds .. " seconds; going ahead without" ..
        " waiting for it, so either .docx may take the other's page settings.")
      return
    end
    if state ~= "over" then sleep(0.1) end
  end
end

-- The reference document as a zip archive, and its path; nil and a reason
-- when there is none or it cannot be read.
function M.read()
  local path = PANDOC_WRITER_OPTIONS.reference_doc
  if not path then return nil, "no reference document" end
  local f = io.open(path, "rb")
  if not f then return nil, "could not read " .. path end
  local data = f:read("a")
  f:close()
  local ok, archive = pcall(pandoc.zip.Archive, data)
  if not ok then return nil, "could not read " .. path .. " as a docx file" end
  return archive, path
end

-- The contents of one part of the reference document, such as
-- "word/document.xml", or nil.
function M.part(name)
  local archive = M.read()
  if not archive then return nil end
  for _, entry in ipairs(archive.entries) do
    if entry.path == name then return entry:contents() end
  end
  return nil
end

-- Writes the archive back over the reference document. False when the file
-- could not be written.
--
-- The new file is written beside the old one and then renamed over it, so
-- that another render reading the reference document at that moment finds
-- the old file or the new one, never one half written: writing in place
-- emptied the file first, and pandoc reading it then stopped with "error,
-- called at ... Data.Binary.Get". A filter cannot point pandoc at a copy of
-- its own instead (the writer reads the reference_doc it was given, whatever
-- a filter sets PANDOC_WRITER_OPTIONS.reference_doc to), so the file stays
-- shared, and two renders at once can still each find the other's changes in
-- it; they can no longer find it broken. On windows a rename does not replace
-- a file, so the old one is removed first, which leaves a moment with no file
-- rather than a broken one, and a sync client holding it is waited out
-- briefly. If the file cannot be replaced at all, it is written in place, as
-- it used to be.
local function write_in_place(path, bytes)
  local f = io.open(path, "wb")
  if not f then return false end
  f:write(bytes)
  f:close()
  return true
end

function M.write(archive)
  local path = PANDOC_WRITER_OPTIONS.reference_doc
  if not path then return false end
  local bytes = archive:bytestring()

  local tmp = path .. "." .. pandoc.utils.sha1(path .. os.clock() ..
    tostring({})):sub(1, 12) .. ".tmp"
  if not write_in_place(tmp, bytes) then return write_in_place(path, bytes) end

  for _ = 1, 20 do
    if os.rename(tmp, path) then return true end
    os.remove(path)
    if os.rename(tmp, path) then return true end
    -- About a tenth of a second, without a sleep in plain Lua
    local start = os.clock()
    while os.clock() - start < 0.1 do end
  end
  os.remove(tmp)
  return write_in_place(path, bytes)
end

-- Link colours -----------------------------------------------------------
--
-- The character style each colour field gives a link, written into
-- word/styles.xml by docxreferencedoc.lua and handed to the links by
-- docxlinkcolor.lua.
M.link_styles = {
  linkcolor = "ApaLinkColor",
  urlcolor  = "ApaUrlColor",
  citecolor = "ApaCiteColor",
  filecolor = "ApaFileColor",
}

-- field -> six hex digits, for the colour fields a document names.
function M.link_colours(meta)
  local utilsapa = require("utilsapa")
  local wanted = {}
  for field, _ in pairs(M.link_styles) do
    wanted[field] = utilsapa.colour_hex(meta[field])
  end
  return wanted
end

local marker_open = "<!-- apaquarto-link-styles -->"
local marker_close = "<!-- /apaquarto-link-styles -->"

local function strip_link_styles(xml)
  return (xml:gsub("<!%-%- apaquarto%-link%-styles %-%->.-<!%-%- /apaquarto%-link%-styles %-%->", ""))
end

local function style_xml(id, hex)
  return table.concat({
    '<w:style w:type="character" w:customStyle="1" w:styleId="', id, '">',
    '<w:name w:val="', id, '"/>',
    '<w:basedOn w:val="Hyperlink"/>',
    '<w:rPr><w:color w:val="', hex, '"/></w:rPr>',
    "</w:style>",
  })
end

-- word/styles.xml with a link style for each colour asked for. The styles are
-- added between markers and the marked block is taken out again first, so a
-- document that asks for no colour leaves the file as it shipped. Each is
-- based on Hyperlink, so a writer's own changes to it still come through.
function M.patch_link_styles(xml, wanted)
  local stripped = strip_link_styles(xml)
  local added = {}
  for field, id in pairs(M.link_styles) do
    if wanted[field] then added[#added + 1] = style_xml(id, wanted[field]) end
  end
  if #added == 0 then return stripped end
  table.sort(added)
  -- At the end, where the other styles are. A w:styles element has its
  -- docDefaults and its latentStyles before any w:style, and word calls a
  -- file that puts one of them first unreadable.
  local closing = "</w:styles>"
  local first = stripped:find(closing, 1, true)
  if not first then return stripped end
  return stripped:sub(1, first - 1) .. marker_open .. table.concat(added)
    .. marker_close .. stripped:sub(first)
end

-- The dash attribution under a block quotation --------------------------
--
-- The QuoteAttribution paragraph style apaquote.lua gives an attribution:
-- Block Text, so that it keeps the quotation's indents, set against the
-- right one with no first-line indent. Written between markers, and only for
-- a document that has an attribution, so the reference document is left as
-- it shipped otherwise. A reference document with a QuoteAttribution style of
-- its own keeps that one.
local attribution_open = "<!-- apaquarto-quote-attribution -->"
local attribution_close = "<!-- /apaquarto-quote-attribution -->"

local kAttributionStyle = table.concat({
  '<w:style w:type="paragraph" w:customStyle="1" w:styleId="QuoteAttribution">',
  '<w:name w:val="QuoteAttribution"/>',
  '<w:basedOn w:val="BlockText"/>',
  '<w:pPr><w:jc w:val="right"/><w:ind w:firstLine="0"/></w:pPr>',
  "</w:style>",
})

function M.patch_attribution_style(xml, wanted)
  local stripped = xml:gsub(
    "<!%-%- apaquarto%-quote%-attribution %-%->.-<!%-%- /apaquarto%-quote%-attribution %-%->", "")
  if not wanted or stripped:find('w:styleId="QuoteAttribution"', 1, true) then
    return stripped
  end
  local first = stripped:find("</w:styles>", 1, true)
  if not first then return stripped end
  return stripped:sub(1, first - 1) .. attribution_open .. kAttributionStyle
    .. attribution_close .. stripped:sub(first)
end

-- The style of the markers docxcontinued.lua puts at the start and end of a
-- table, which the page header's field looks for by name. They have no width
-- and look like nothing, so the style changes nothing. Written, between
-- markers, only for a document that has them.

local marker_open = "<!-- apaquarto-table-marker -->"
local marker_close = "<!-- /apaquarto-table-marker -->"

local kMarkerStyle = table.concat({
  '<w:style w:type="character" w:customStyle="1" w:styleId="ApaTableMarker">',
  '<w:name w:val="ApaTableMarker"/><w:rPr><w:noProof/></w:rPr></w:style>',
})

function M.patch_marker_style(xml, wanted)
  local stripped = xml:gsub(
    "<!%-%- apaquarto%-table%-marker %-%->.-<!%-%- /apaquarto%-table%-marker %-%->", "")
  local first = wanted and stripped:find("</w:styles>", 1, true)
  if not first then return stripped end
  return stripped:sub(1, first - 1) .. marker_open .. kMarkerStyle
    .. marker_close .. stripped:sub(first)
end

-- The title of a figure or table that begins the pages before or after a
-- landscape section break: FigureTitle without the blank line above it, which
-- Word keeps at the top of a page after a section break. Based on FigureTitle,
-- so that a reference document's own changes to that style are kept. Written,
-- between markers, only for a document that has such a title.

local top_open = "<!-- apaquarto-top-title -->"
local top_close = "<!-- /apaquarto-top-title -->"

M.kTopTitleStyle = "FigureTitleTop"

local kTopTitleStyleXml = table.concat({
  '<w:style w:type="paragraph" w:customStyle="1" w:styleId="FigureTitleTop">',
  '<w:name w:val="FigureTitleTop"/><w:basedOn w:val="FigureTitle"/>',
  '<w:pPr><w:spacing w:before="0"/></w:pPr></w:style>',
})

function M.patch_top_title_style(xml, wanted)
  local stripped = xml:gsub(
    "<!%-%- apaquarto%-top%-title %-%->.-<!%-%- /apaquarto%-top%-title %-%->", "")
  local first = wanted and stripped:find("</w:styles>", 1, true)
  if not first then return stripped end
  return stripped:sub(1, first - 1) .. top_open .. kTopTitleStyleXml
    .. top_close .. stripped:sub(first)
end

-- The table a numbered equation is set in (docxequation.lua) ---------------
--
-- No borders and no cell margins, the cells' contents centred down the row,
-- so that the number stands level with the middle of an equation of several
-- lines. The space around the equation is its paragraph's own, double spaced
-- as an unnumbered equation's is. Written, between markers, only for a document that
-- has a numbered equation, and taken out again by the next render; a
-- reference document that already defines ApaEquation keeps its own.

local equation_open = "<!-- apaquarto-equation-style -->"
local equation_close = "<!-- /apaquarto-equation-style -->"

local kEquationStyle = table.concat({
  '<w:style w:type="table" w:customStyle="1" w:styleId="ApaEquation">',
  '<w:name w:val="ApaEquation"/>',
  '<w:basedOn w:val="TableNormal"/>',
  '<w:pPr><w:spacing w:before="0" w:after="0"/><w:ind w:firstLine="0"/></w:pPr>',
  "<w:tblPr><w:tblBorders>",
  '<w:top w:val="nil"/><w:left w:val="nil"/><w:bottom w:val="nil"/>',
  '<w:right w:val="nil"/><w:insideH w:val="nil"/><w:insideV w:val="nil"/>',
  "</w:tblBorders><w:tblCellMar>",
  '<w:top w:w="0" w:type="dxa"/><w:left w:w="0" w:type="dxa"/>',
  '<w:bottom w:w="0" w:type="dxa"/><w:right w:w="0" w:type="dxa"/>',
  "</w:tblCellMar></w:tblPr>",
  '<w:tcPr><w:vAlign w:val="center"/></w:tcPr>',
  "</w:style>",
})

function M.patch_equation_style(xml, wanted)
  local stripped = xml:gsub(
    "<!%-%- apaquarto%-equation%-style %-%->.-<!%-%- /apaquarto%-equation%-style %-%->", "")
  if not wanted or stripped:find('w:styleId="ApaEquation"', 1, true) then
    return stripped
  end
  local first = stripped:find("</w:styles>", 1, true)
  if not first then return stripped end
  return stripped:sub(1, first - 1) .. equation_open .. kEquationStyle
    .. equation_close .. stripped:sub(first)
end

return M
