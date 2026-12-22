-- Hides the words a paper marks as identifying, in every format: with
-- mask: true, [Temple University]{.masked} prints as "[masked]", or as the
-- words in the language field masked-text. Without mask the words print as
-- they are and only the mark goes, so that nothing shows they had one.
--
-- The class works on a span, a div, an image, a link, code and a heading. A
-- figure or table that is masked whole keeps its number, since other figures
-- are counted from it and the text refers to it.
--
-- Two things say the words again without holding the marked text:
--   * a heading's identifier, which pandoc makes out of its words and which
--     becomes an anchor or a bookmark. It is made again from what is left,
--     and links to it follow. One the author wrote, sec-something, stays.
--   * an attribute, such as apa-note or fig-alt, which is a string that
--     pandoc has not read, so the mark is looked for in its text.
--
-- It runs twice, as apamasked.lua does. First at pre-ast, before any filter
-- or quarto copies a heading, a caption or the title elsewhere. Then at
-- post-render, beside apamasked.lua, for marked words in text that is only
-- read later. (tests/mask-body.qmd, tests/mask-body-off.qmd)

local utilsapa = require("utilsapa")

local masked = false
local words = "[masked]"
local float_prefixes = {}

local mark = "(%b[]){[^{}]*%.masked%f[^%w_%-][^{}]*}"

local function mask_string(text)
  if not text:find(".masked", 1, true) then return text end
  return (text:gsub(mark, function(inside)
    if masked then return words end
    return mask_string(inside:sub(2, -2))
  end))
end

local function is_marked(element)
  return element.classes ~= nil and element.classes:includes("masked")
end

local function stand_in()
  return pandoc.Inlines(words)
end

-- What the class leaves behind when the words are to be printed. A span or
-- div with nothing else to it goes altogether.
local function unmark(element)
  element.classes = element.classes:filter(function(class)
    return class ~= "masked"
  end)
  if (element.t == "Span" or element.t == "Div") and element.identifier == ""
      and #element.classes == 0 and #element.attributes == 0 then
    return element.content
  end
  return element
end

local function inline(element)
  if not is_marked(element) then return nil end
  if masked then return stand_in() end
  return unmark(element)
end

-- A float in place of a masked one: its number, with the words for its
-- content and its title.
local function masked_float(identifier)
  return pandoc.Div({ pandoc.Para(stand_in()), pandoc.Para(stand_in()) },
    pandoc.Attr(identifier))
end

local function div(element)
  if not is_marked(element) then return nil end
  if not masked then return unmark(element) end
  if utilsapa.is_float(element.identifier, float_prefixes) then
    return masked_float(element.identifier)
  end
  return pandoc.Para(stand_in())
end

-- An image that is a paragraph to itself is a figure, whose caption is
-- beside the image rather than in it.
local function figure(element)
  if not masked then return nil end
  local identifier, found = element.identifier, false
  element:walk {
    Image = function(image)
      if is_marked(image) then
        found = true
        if identifier == "" then identifier = image.identifier end
      end
    end
  }
  if not found then return nil end
  if utilsapa.is_float(identifier, float_prefixes) then
    return masked_float(identifier)
  end
  return pandoc.Para(stand_in())
end

local function has_mark(header)
  local found = is_marked(header)
  local look = function(element)
    if is_marked(element) then found = true end
  end
  header:walk { Span = look, Link = look, Image = look, Code = look }
  return found
end

local renamed = {}
local taken = {}

-- The identifier pandoc gives a heading of these words.
local function identifier_of(content)
  local text = pandoc.write(
    pandoc.Pandoc({ pandoc.Header(1, content) }), "markdown")
  local block = pandoc.read(text, "markdown").blocks[1]
  local base = block and block.identifier or ""
  if base == "" then base = "section" end
  local identifier, count = base, 0
  while taken[identifier] do
    count = count + 1
    identifier = base .. "-" .. count
  end
  taken[identifier] = true
  return identifier
end

local inlines = { Span = inline, Link = inline, Image = inline, Code = inline }

local function header(element)
  if not has_mark(element) then return nil end
  local whole = is_marked(element)
  element.classes = element.classes:filter(function(class)
    return class ~= "masked"
  end)
  if not masked then return element end
  if whole then
    element.content = stand_in()
  else
    element = element:walk(inlines)
  end
  if not element.identifier:find("^sec%-") then
    local new = identifier_of(element.content)
    if element.identifier ~= "" then renamed[element.identifier] = new end
    element.identifier = new
  end
  return element
end

-- Every attribute of every element that has them, and alt text among them.
local function attributes(element)
  local changed = false
  for key, value in pairs(element.attributes) do
    local new = mask_string(value)
    if new ~= value then
      element.attributes[key] = new
      changed = true
    end
  end
  return changed and element or nil
end

local with_attributes = {}
for _, tag in ipairs({ "Span", "Div", "Image", "Link", "Code", "CodeBlock",
  "Header", "Table", "Figure" }) do
  with_attributes[tag] = attributes
end

local marks = {
  Header = header,
  Figure = figure,
  Div = div,
  CodeBlock = function(element)
    if not is_marked(element) then return nil end
    return masked and pandoc.Para(stand_in()) or unmark(element)
  end,
  Span = inline, Link = inline, Image = inline, Code = inline
}

local function mask_blocks(blocks)
  -- Headings, and what is masked whole, before the words inside them.
  return blocks:walk({ traverse = "topdown", Header = marks.Header,
    Figure = marks.Figure, Div = marks.Div })
    :walk(marks):walk(with_attributes)
end

-- The metadata, the title and abstract among it, some of it read as text
-- with markup and some of it left as strings.
local function mask_meta(value)
  local kind = pandoc.utils.type(value)
  if kind == "string" then return mask_string(value) end
  if kind == "Inlines" then
    return mask_blocks(pandoc.Blocks({ pandoc.Plain(value) }))[1].content
  end
  if kind == "Blocks" then return mask_blocks(value) end
  if kind == "table" or kind == "List" then
    for key, item in pairs(value) do value[key] = mask_meta(item) end
  end
  return value
end

return {
  {
    Pandoc = function(doc)
      masked = utilsapa.flag(doc.meta, "mask")
      words = utilsapa.lang(doc.meta, "masked-text", words)
      float_prefixes = utilsapa.float_prefixes(doc.meta)
      doc.blocks:walk {
        Header = function(element) taken[element.identifier] = true end
      }
      for key, value in pairs(doc.meta) do
        doc.meta[key] = mask_meta(value)
      end
      doc.blocks = mask_blocks(doc.blocks)
      if next(renamed) then
        doc.blocks = doc.blocks:walk {
          Link = function(link)
            local new = renamed[link.target:match("^#(.+)$") or ""]
            if new then
              link.target = "#" .. new
              return link
            end
          end
        }
      end
      return doc
    end
  }
}
