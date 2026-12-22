-- Sets a list written without blank lines between its items double spaced in
-- .docx, as the text around it is and as every list is in .pdf and typst.
-- .docx only.
--
-- Pandoc reads the items of such a list as Plain rather than Para, and its
-- .docx writer gives a Plain in a list the Compact style, which is single
-- spaced because it is also the style of a table's cells. So the items are
-- made Para here, as they are in a list with blank lines, and take the style
-- of the text they are in.
--
-- A list in a table's cell keeps Compact, like the rest of the cell, and one
-- in a footnote is left alone: a footnote is single spaced.
--
-- It runs at post-render, after quarto and the other filters have built their
-- tables, so that a list laid out in one is known to be.
-- (tests/docx-tight-list.qmd)

if FORMAT ~= "docx" then
  return
end

local function loosen(list)
  for _, item in ipairs(list.content) do
    for i, block in ipairs(item) do
      if block.t == "Plain" then
        item[i] = pandoc.Para(block.content)
      end
    end
  end
  return list
end

-- Neither the element nor anything in it is walked.
local function leave(element)
  return element, false
end

return {
  {
    traverse = "topdown",
    Table = leave,
    Note = leave,
    BulletList = loosen,
    OrderedList = loosen
  }
}
