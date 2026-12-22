-- Masks the citations of the author's own work, in every format: with
-- mask: true, a citation of any key listed in masked-citations becomes a
-- citation of maskedreference, and a group of citations with several masked
-- keys keeps only one of them, so the masked work is cited once.
--
-- It runs twice. First at post-ast, once the citations are parsed and before
-- a filter copies any of them elsewhere, such as into the abstract or a list
-- of figures. Then at post-render, just before citeprocr.lua looks the
-- citations up, for those the note filters have made since from the text of
-- an apa-note, an embedded figure's among them. A citation masked the first
-- time is left as it is the second. (tests/mask-identity.qmd,
-- tests/mask-embed.qmd)

local utilsapa = require("utilsapa")

-- The keys to mask
local maskedcitations = pandoc.List()

--Retrieves citations from metadata
local function getmasked(meta)
  if meta["masked-citations"] and utilsapa.flag(meta, "mask") then
    local maskedstrings = meta["masked-citations"]
    for i, v in pairs(maskedstrings) do
      maskedcitations:insert(pandoc.utils.stringify(v))
    end
  end
end

--Finds citations to be masked and converts them to masked citations
local function maskcite(cite)
  local k = 0
  local km = 0
  local maskid = "maskedreference"

  for i, v in pairs(cite.citations) do
    if maskedcitations:includes(v.id) then
      v.id = maskid
      v.suffix = nil
      k = k + 1
    end
  end

  if k > 0 then
    for i = #cite.citations, 1, -1 do
      if cite.citations[i].id == maskid then
        km = km + 1
        if km ~= k then
          cite.citations:remove(i)
        end
      end
    end
    return cite
  end
end


return {
  { Meta = getmasked },
  { Cite = maskcite }
}
