-- A numbered equation in .docx, with its number flush right, for .docx only.
--
-- Quarto numbers a display equation in .docx by appending "\qquad(1)" to the
-- formula itself, so the number is part of the equation: it is centred along
-- with it, a short gap after it, rather than standing at the right margin as
-- it does in the .pdf and typst and as APA sets it.
--
-- Word puts an equation on the same line as anything else, a tab or a
-- number, in its inline mode, which sets the limits of a sum or an integral
-- beside the operator rather than above and below it. So the equation and its
-- number go in a borderless table of three columns instead, as pandoc-crossref
-- does with tableEqns: an empty one, the equation centred and alone in its
-- paragraph, where Word keeps it a display, and the number flush right. The
-- outer columns are the same width, so the equation is centred on the text
-- block. The table takes the ApaEquation style, which docxreferencedoc.lua
-- writes into the reference document only for a document that has such a
-- table (meta["apa-equation-numbers"], set here), and which
-- docxcolumnwidths.lua passes over. The span Quarto put around the equation,
-- which carries its identifier, stays around it, so a reference to it still
-- finds its bookmark.
--
-- Only an equation that is a paragraph to itself is taken. One written in the
-- middle of a paragraph keeps Quarto's number, since taking it out of the
-- paragraph would break the sentence it is in.
--
-- It runs at post-render, after Quarto's crossref has numbered the equations,
-- and before docxreferencedoc.lua, which reads the metadata it sets.
-- (tests/docx-equation-number.qmd)

if FORMAT ~= "docx" then
  return
end

local kStyle = "ApaEquation"
-- The outer columns' share of the width, each; the equation has the rest
local kSide = 0.15

-- The formula and its number, from an equation Quarto has numbered, or nil
local function split_number(text)
  local formula, number = text:match("^(.-)%s*\\qquad%((.-)%)%s*$")
  if not formula or formula == "" then return nil end
  return formula, number
end

-- The span Quarto writes around a numbered display equation, and the
-- formula and number inside it, when the paragraph holds that alone
local function numbered_equation(para)
  local content = pandoc.List(para.content):filter(function(el)
    return el.t ~= "Space" and el.t ~= "SoftBreak"
  end)
  if #content ~= 1 or content[1].t ~= "Span" then return nil end
  local span = content[1]
  if not span.identifier:match("^eq%-") or #span.content ~= 1 then return nil end
  local math = span.content[1]
  if math.t ~= "Math" or math.mathtype ~= "DisplayMath" then return nil end
  local formula, number = split_number(math.text)
  if not formula then return nil end
  return span, formula, number
end

local function equation_table(span, formula, number)
  local equation = pandoc.Span({ pandoc.Math("DisplayMath", formula) }, span.attr)
  -- Para rather than Plain: pandoc gives a Para in a cell the Normal style,
  -- double spaced like the body, so a numbered equation stands as far from
  -- the text around it as an unnumbered one does. A Plain took Compact,
  -- single spaced, and the text below came up against the equation.
  local row = pandoc.Row({
    pandoc.Cell({}, "AlignLeft"),
    pandoc.Cell({ pandoc.Para({ equation }) }, "AlignCenter"),
    pandoc.Cell({ pandoc.Para({ pandoc.Str("(" .. number .. ")") }) }, "AlignRight"),
  })
  return pandoc.Table(
    pandoc.Caption(),
    { { "AlignLeft", kSide }, { "AlignCenter", 1 - 2 * kSide }, { "AlignRight", kSide } },
    pandoc.TableHead(),
    { { attr = pandoc.Attr(), body = { row }, head = {}, row_head_columns = 0 } },
    pandoc.TableFoot(),
    pandoc.Attr("", {}, { { "custom-style", kStyle } })
  )
end

function Pandoc(doc)
  local found = false
  doc.blocks = doc.blocks:walk({
    Para = function(para)
      local span, formula, number = numbered_equation(para)
      if not span then return nil end
      found = true
      return equation_table(span, formula, number)
    end,
  })
  if found then doc.meta["apa-equation-numbers"] = true end
  return doc
end
