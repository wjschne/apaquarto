-- readable-keys.lua: a pandoc filter for converting a Word document that has
-- live Zotero citations (https://wjschne.github.io/apaquarto/convert.html).
--
-- pandoc's docx+citations reader names each source with Zotero's internal
-- number, so a citation comes out as [@46]. This renames it to the first
-- author and year, [@austen1990], in the text and in the references alike. Two
-- sources that would share a name are told apart with a letter:
-- austen1990, austen1990b.
--
-- It is run by hand, once, and is no part of the apaquarto extension.

local str = pandoc.utils.stringify

-- Letters with accents, as the plain letters a key can be typed with.
local plain = {
  ["á"] = "a", ["à"] = "a", ["ä"] = "a", ["â"] = "a", ["ã"] = "a", ["å"] = "a",
  ["é"] = "e", ["è"] = "e", ["ë"] = "e", ["ê"] = "e", ["ę"] = "e", ["ě"] = "e",
  ["í"] = "i", ["ì"] = "i", ["ï"] = "i", ["î"] = "i", ["ı"] = "i",
  ["ó"] = "o", ["ò"] = "o", ["ö"] = "o", ["ô"] = "o", ["õ"] = "o", ["ø"] = "o",
  ["ú"] = "u", ["ù"] = "u", ["ü"] = "u", ["û"] = "u",
  ["ñ"] = "n", ["ń"] = "n", ["ç"] = "c", ["ć"] = "c", ["č"] = "c",
  ["š"] = "s", ["ś"] = "s", ["ş"] = "s", ["ž"] = "z", ["ż"] = "z",
  ["ł"] = "l", ["ğ"] = "g", ["ý"] = "y", ["ß"] = "ss", ["æ"] = "ae",
}

-- The name a source goes by: its first author, or else its first editor, or
-- else the first word of its title that is long enough to say something.
local function name_of(ref)
  local people = ref.author or ref.editor
  local first = people and people[1]
  local name = first and (first.family or first.literal)
  name = name and str(name)
  if not name or name == "" then
    name = str(ref.title or ""):match("%a%a%a%a+") or "source"
  end
  name = pandoc.text.lower(name)
  name = name:gsub("[\xC3-\xC5][\x80-\xBF]", plain):gsub("[^a-z]", "")
  return name ~= "" and name or "source"
end

function Pandoc(doc)
  local names, used = {}, {}
  for _, ref in ipairs(doc.meta.references or {}) do
    local year = str(ref.issued or ""):match("%d%d%d%d") or "nd"
    local base = name_of(ref) .. year
    local key, letter = base, string.byte("a")
    while used[key] do
      letter = letter + 1
      key = base .. string.char(letter)
    end
    used[key] = true
    names[str(ref.id)] = key
    ref.id = key
  end

  doc.blocks = doc.blocks:walk {
    Cite = function(cite)
      for _, citation in ipairs(cite.citations) do
        citation.id = names[citation.id] or citation.id
      end
      return cite
    end
  }
  return doc
end
