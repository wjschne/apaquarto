-- Takes the authors out of what a masked paper's file says about itself, in
-- every format.
--
-- With mask: true, frontmatter.lua leaves the authors off the title page, but
-- they stayed in the metadata, where pandoc's and quarto's templates write
-- them into the .pdf's properties and the .html's head for any reviewer to
-- read. Pandoc also writes every field that is plain text into a .docx's
-- custom properties, the author note's and nocite's among them. An .html float also keeps its apa-note as it was typed, in an
-- attribute, citation keys and all, and a key often holds an author's name.
--
-- A dissertation is passed over: its title page names its author and
-- committee whatever mask says.
--
-- Quarto writes the authors itself for citation and google-scholar, from the
-- yaml rather than from what the filters leave of it, so those get a warning.
--
-- A pointer to supplemental materials stays, since reviewers may need it, with
-- a warning that the address may say whose they are.
-- (tests/mask-supplemental.qmd)
--
-- It runs at post-render, once every filter that reads the authors, an
-- apa-note or nocite has done so, and before formatlatex.lua, which writes
-- the authors into the .pdf's metadata. (tests/mask-identity.qmd)

local utilsapa = require("utilsapa")

local author_fields = {
  "author", "authors", "author-meta", "by-author", "apaauthor",
  "affiliations", "by-affiliation", "institute",
  -- The author note, whose fields may be written at the top level too
  "author-note", "affiliation-change", "deceased", "study-registration",
  "data-sharing", "related-report", "conflict-of-interest",
  "financial-support", "gratitude", "authorship-agreements",
  -- The keys of masked works
  "nocite", "masked-citations"
}

local masked = false

local function drop_note(element)
  if masked and element.attributes["apa-note"] then
    element.attributes["apa-note"] = nil
    return element
  end
end

return {
  {
    Meta = function(meta)
      if not utilsapa.flag(meta, "mask") or utilsapa.mode(meta) == "thesis" then
        return nil
      end
      masked = true
      if utilsapa.meta_inlines(meta["supplemental-materials"])
          and not utilsapa.flag(meta, "suppress-supplemental-materials") then
        quarto.log.warning("mask is true, but supplemental-materials is " ..
          "still printed. Give reviewers an address that does not say who " ..
          "you are, such as a view-only link from OSF, or set " ..
          "suppress-supplemental-materials: true.")
      end
      if FORMAT:match("html") then
        for _, field in ipairs({ "citation", "google-scholar" }) do
          if utilsapa.flag(meta, field) then
            quarto.log.warning("mask is true, but " .. field ..
              " writes the authors' names into the .html. Take " .. field ..
              " out until the paper has been reviewed.")
          end
        end
      end
      for _, field in ipairs(author_fields) do
        meta[field] = nil
      end
      return meta
    end
  },
  FORMAT:match("html") and {
    Div = drop_note,
    Span = drop_note,
    Table = drop_note,
    Image = drop_note,
    Figure = drop_note
  } or {}
}
