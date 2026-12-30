-- The width of a landscape div in .html, where there is no page to turn.
--
-- Its content was held to the width of the text, 6.5 inches, so a table made
-- for the 9 inches of a turned page had its right side out of sight until it
-- was scrolled. The div is given quarto's class column-page-right
-- (https://quarto.org/docs/authoring/article-layout.html#page-column): it
-- begins where the text begins and may run on over the right margin, as far as
-- the window has room. Where there is less room than the table needs, the
-- table still scrolls, and apa.css shades the side that has more.
--
-- A div that names a column of its own keeps it (tests/html-landscape.qmd).

if FORMAT ~= "html" then
  return
end

function Div(div)
  if not div.classes:includes("landscape") then return nil end
  for _, class in ipairs(div.classes) do
    if class:find("^column%-") then return nil end
  end
  div.classes:insert("column-page-right")
  return div
end
