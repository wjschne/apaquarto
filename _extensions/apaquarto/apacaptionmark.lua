-- Marks the words of a float's caption, so that apacaption.lua can tell them
-- from the number quarto puts in front of them. .html and .docx only:
-- floatlatex.lua and formattypst.lua write the .pdf's and typst's captions
-- themselves.
--
-- Quarto writes "Figure 1: " into the caption when it renders the float,
-- after the last point a float can be read as one, so the number cannot be
-- set apart here. Marking the caption's words here instead leaves nothing to
-- guess afterwards: what stands before the mark is quarto's, whatever the
-- delimiter (crossref.title-delim) and whatever the float is called.
--
-- At post-quarto, after thesisfloats.lua, which copies captions for a
-- dissertation's lists and should copy them unmarked. The mark is a Span of
-- the class utilsapa.caption_mark, and apacaption.lua takes every one away.

if FORMAT ~= "html" and FORMAT ~= "docx" then
  return
end

local utilsapa = require("utilsapa")
local floatrecord = require("floatrecord")

local function mark(block)
  if (block.t == "Plain" or block.t == "Para") and #block.content > 0 then
    block.content = pandoc.Inlines({
      pandoc.Span(block.content, pandoc.Attr("", { utilsapa.caption_mark }))
    })
  end
  return block
end

return {
  {
    FloatRefTarget = function(float)
      if float.caption_long == nil then return nil end
      if pandoc.utils.type(float.caption_long) == "Block" then
        float.caption_long = mark(float.caption_long)
      else
        float.caption_long =
          floatrecord.as_blocks(float.caption_long):map(mark)
      end
      return float
    end
  }
}
