# apaquarto architecture

How apaquarto turns a `.qmd` into an APA-style document, written so that a
maintainer or an AI assistant can find the right filter without reading all of
them. The run order below is the one in `_extensions/apaquarto/_extension.yml`;
when the two disagree, the yml is right and this file is stale.

## The shape of it

apaquarto is a Quarto extension made of Lua filters, three templates and a
reference `.docx`. It has no class or package of its own: every format is
ordinary Quarto output, reshaped by filters.

```
.qmd ─► knitr/jupyter ─► Pandoc parse
         ─► [pre-ast]      12 filters   raw markdown AST; floats are plain Div/Table/Figure
         ─► Quarto normalize            floats become FloatRefTarget custom nodes
         ─► [post-ast]      1 filter
         ─► [pre-quarto]    6 filters   title page is built here (frontmatter.lua)
         ─► Quarto crossref, layout     numbering, subfigure layout
         ─► [post-quarto]  11 filters   typst writer and docx styler run HERE
         ─► Quarto renders floats       FloatRefTarget → html Divs / docx table / typst #figure
         ─► [post-render]  29 filters   notes, captions, citeproc, then the LaTeX writer
         ─► Pandoc writer + template     typst-*.typ, apalatex.tex, apaquarto.docx, apa.scss
```

The formats are not finished at the same point, which matters more than
anything else here:

- **typst** is written by `typst/formattypst.lua` at post-quarto. It runs
  before every common post-render filter, so it never sees what `apanote`,
  `apacaption` or `citeprocr` add.
- **docx** styling starts at post-quarto (`docxstyler`, `docxlisting`) and
  finishes at post-render (`docxreferencedoc`, `docxcontents`,
  `docxlinkcolor`).
- **latex** is written by `formatlatex.lua` near the end of post-render, so
  it sees everything.
- **html** has no writer filter; `apa.css`/`apa.scss` style the classes the
  filters leave behind.
- **thesis** mode (`documentmode: thesis`) has its own front matter,
  `thesisfrontmatter.lua`, which runs last of all. `thesispages.lua` builds
  the pages once as a format-neutral list (gaps, rules, paragraphs, anchors,
  contents lines, prose), and `thesislatex`, `thesistypst`, `thesishtml` or
  `thesisdocx` sets that list in its format.

## Files

| Path | What it is |
|---|---|
| `_extensions/apaquarto/_extension.yml` | Formats, defaults, and the filter list in run order |
| `_extensions/apaquarto/*.lua` | The filters (below) |
| `_extensions/apaquarto/utilsapa.lua` | Shared helpers, loaded with `require("utilsapa")` |
| `_extensions/apaquarto/thesispages.lua` | Module that builds a dissertation's front-matter pages as a format-neutral list, for `thesisfrontmatter`; not a filter |
| `_extensions/apaquarto/thesislatex.lua`, `thesistypst.lua`, `thesishtml.lua`, `thesisdocx.lua` | One renderer each for those pages, chosen by `thesisfrontmatter`; not filters |
| `_extensions/apaquarto/thesistitle.lua`, `thesiscontents.lua` | Modules for the title lines and the contents entries, loaded by `thesispages` and `thesisfrontmatter`; not filters |
| `_extensions/apaquarto/referencedoc.lua` | Module that reads and writes the Word reference doc, and builds the link-colour styles, for `docxreferencedoc`, `docxlinkcolor`, `docxcontents` and `thesisdocx`; not a filter |
| `_extensions/apaquarto/floatrecord.lua` | Module that reads a float once (caption, content, note, columns, panels) for `floatlatex` and `formattypst`; not a filter |
| `_extensions/apaquarto/frontmatterlayout.lua` | Module that reads the front matter's shape for a journal or document layout (the journal split, spacing, list markers, ORCID lines, impact box), for `frontmatter`, `formatlatex` and `typstfrontmatter`; not a filter |
| `_extensions/apaquarto/typst/typstfrontmatter.lua` | Module `formattypst` runs first: lays the typst front matter out by mode, writes the list outlines and the link-colour rule; not a filter |
| `_extensions/apaquarto/typst/` | `formattypst.lua`, plus the `typst-show.typ` and `typst-template.typ` partials |
| `_extensions/apaquarto/apalatex.tex` | The LaTeX definitions `formatlatex.lua` writes against; Quarto's own pdf template is used unmodified |
| `_extensions/apaquarto/apaquarto.docx` | Reference doc; its styles are the docx half of the class vocabulary |
| `_extensions/apaquarto/apa.scss`, `apa.css`, `title-block.html` | html styling; `title-block.html` is deliberately empty |
| `_extensions/apanote/` | A second extension that only names `apaextractfigure`, `embednote` and `apanote` from its sibling, so a non-apaquarto document can have figure notes |
| `tests/` | Fixtures, `expectations.yml` and snapshots; see `tests/README.md` |
| `options.qmd`, `options.yml`, `options-helpers.R` | The options page of the website: `options.yml` holds every documented option and the R helper writes it into the page as definition lists; `tests/check-options.R` holds it to the fields the filters read |
| `.quartoignore` | What `quarto use template` leaves out of a new project. Quarto reads each line as a glob exactly as written (a comment on the same line breaks the pattern) and already leaves out dotfiles, `README.md`, `LICENSE` and `_extensions`, which it installs on its own |
| `JEP.pdf` | An article from the Journal of Educational Psychology, the measure journal mode's headings are set to; copyrighted, so kept at the repository root locally and in `.gitignore`, not committed |
| `quote.pdf` | An article from Group Dynamics, with a block quotation on its page 6: the measure journal mode's block quotations are set to; kept locally the same way |

## Shared helpers

`utilsapa.lua` holds what more than one filter needs. Use these rather than
writing another copy:

| Helper | What it gives |
|---|---|
| `lang(meta, key, fallback)` | A word from `meta.language`; always pass the English fallback, since the `apanote` extension runs without `apalanguage.lua` |
| `lang_inlines(meta, key, fallback)` | The same as Inlines, keeping a link or emphasis the document wrote into it, for a sentence set into a paragraph (the CRediT introduction, the correspondence note) |
| `mode(meta)` | `documentmode` as its short code, `man` when unset |
| `meta_inlines(value)` | A metadata field as Inlines, nil when absent or empty; a field written as a block (`|` in the yaml) runs its paragraphs on with their markup kept |
| `continued_titles(meta)`, `continued_marker(place)` | Whether tables are titled again on each page they run on to, and the zero-width marker of a .docx document's table in a given place |
| `flag(meta, key, default)` | A yes/no field: `default` (off if not given) when absent, off when `false` as a boolean or a quoted string, on otherwise |
| `attr_true(el, name)` | Whether an element's attribute says true, however it was written |
| `page_break(weak)` | A raw page break for docx, latex or typst; nil for html |
| `appendix_class`, `opens_appendix(block)` | The class `crossrefprefix` marks an appendix's heading with, and whether a block is that heading |
| `float_prefixes(meta)`, `is_float(id, prefixes)` | Every float kind, `fig`, `tbl` and the document's own such as `ill` |
| `possessive_mark`, `ampersand_mark` | The classes that carry a citation's `'s` and `&` suffixes from `citeprocr` to `apaandcite` |
| `caption_mark` | The class that marks a caption's words between `apacaptionmark` and `apacaption` |
| `table_notes(meta)` | The markdown notes of markdown tables, by identifier |
| `note_written`, `note_mark()`, `note_is_written(el)` | The `apa-note-written` attribute, the value that marks a note written for this document (a digest of its path), and whether a float carries that mark |
| `table_spacing(meta)`, `own_table_spacing(value)`, `table_own_spacing(tbl)`, `table_stretch` | The document's `table-spacing` (single in `jou` and `doc`, double otherwise); one table's, checked; one table's as `tablespacing` left it on the table; setspace's stretch for each |
| `make_note(text, prefix)`, `note_inlines(text)` | A note's blocks and inlines from its markdown |
| `link_fields`, `link_field(target)` | The four link colour fields, and which one a link asks for |
| `contents_headings(blocks, depth)` | The headings a table of contents lists |
| `colour_hex(value)`, `toc_depth(meta, fallback)` | A colour as six hex digits; the contents depth |
| `xml_escape`, `trim`, `upper`, `stringify` | Small string and inline helpers |
| `extension_file_typst(name)`, `extension_file_relative(name)` | A file shipped with the extension as raw typst reads it (from the root, forward slashes), and as a path from the document (the ORCID icon), which climbs out of a subfolder |
| `journal_title(meta)`, `journal_field(meta, name)`, `journal_issue_line(meta)`, `journal_copyright(meta)`, `has_journal_masthead(meta)` | A journal masthead's parts, under `journal:` or at the top level where older documents put them, and whether there is a masthead at all, for `formatlatex` and `typstfrontmatter` |
| `docx_runs(inlines, bold, italic, colour)`, `docx_bookmark_name(id)` | Inlines as Word runs for raw openxml; the bookmark name pandoc gives a heading, learned once a render by writing a small .docx and reading the names back, since pandoc releases name them differently |
| `word_ems(word)`, `longest_words(tbl)` | How wide a word is in Times, in ems; each column's longest word, for `docxcolumnwidths` and a journal's tables in `floatlatex` |
| `length_in_inches(value)`, `margin_sides(value, warn)` | A length (`in`, `cm`, `mm`, `pt`) as inches; the `margin` field, read the way typst reads it (one length, or `x`, `y`, `rest` and the sides), as inches per side |
| `geometry_sides(value)`, `asked_margins(meta, warn)` | The sides LaTeX geometry options name; the margins a document asks for in the format being written (`margin`, and in the .pdf `geometry` over it) |
| `thesis_margins`, `thesis_title_margins`, `thesis_body_margins(meta)`, `thesis_page_one_margins(meta)`, `thesis_measure(margins)`, `thesis_title_measure(margins)` | A dissertation's margins: the handbook's for the body and for the title page, the handbook's with the document's laid over them (every page but the title page), the title page's (`thesis: title-margin`), and the measure a set of margins leaves, the title page's by default for `thesis_title_measure` |

## Filters in run order

`all` means html, docx, latex and typst. A filter can be listed for all formats
and still return early; the formats column says where it does real work.

### pre-ast: before Quarto touches the AST

| Filter | Formats | Job |
|---|---|---|
| `documentmode.lua` | all | Turns journal/manuscript/document/student/dissertation into `jou`/`man`/`doc`/`stu`/`thesis`; thesis turns on `suppress-title-page` |
| `apalanguage.lua` | all | Fills `meta.language.*` from the document's `language:` or top-level key, then `crossref.*`, then Quarto's translation for `lang`, then its own English defaults. It holds the only list of those defaults; `_extension.yml` deliberately has no `language:` block, so no apaquarto default can override a Quarto translation |
| `apamaskbody.lua` | all | With `mask: true`, puts `language.masked-text` in place of whatever has the class `masked`, in the body, the metadata and attribute strings (`apa-note`, `fig-alt`), and makes such a heading's identifier again; without it, takes the class away. Runs again at post-render, before `apamasked`, for text parsed since |
| `abstractsection.lua` | all | Moves an `# Abstract` / `# Impact Statement` section into `meta.abstract` / `meta["impact-statement"]` |
| `introductionheading.lua` | all | Removes a leading level-1 "Introduction" heading (not in thesis mode) |
| `markdowntable.lua` | all | Parses a markdown table caption's `{#tbl-x ...}` into id, classes and attributes, and keeps its `apa-note` as written in `meta["apa-table-notes"]`, before Quarto flattens the caption |
| `crossrefprefix.lua` | all | The one appendix detector. Letters appendices and numbers figures, tables and custom floats (`ill-`) per appendix; writes `prefix`, `fignum`/`tblnum`/`floatnum`, `hassubfigs`, `appendixtitle`; inserts an "Appendix X" heading with class `apa-appendix`; publishes `apa-appendix-count` and `apa-float-labels`; calls a lone appendix "Appendix" |
| `apafloatstoend.lua` | all | With `floatsintext: false`, moves floats before the first appendix (a `.landscape` div whole, with the tables or the figures by its first float, unless it is in an appendix); page breaks before appendices, or in journal mode, which has none, the floats still waiting for a page placed first (`\apajouplacefloats` in `apalatex.tex`, which turns the page until none waits; `#place.flush()`) |
| `apatwocolumntypstcollect.lua` | typst jou | Puts `// apaquarto-wide-float:<id>` before a block marked `apa-twocolumn`, and `// apaquarto-fit-float:<id>:<ems>:<span>` before any other table float pandoc writes, with the width it needs worked out from its words |
| `apapapersize.lua` | latex | Reduces `papersize` to the name LaTeX's class option expects |
| `apaciteappendix.lua` | all | `@sec-`/`@apx-` references to appendices become "Appendix A" links (every appendix reference, in every format) |
| `apaomitrefsdiv.lua` | all | Adds a References heading and `#refs` div if missing; one appendix is "Appendix", not "Appendix A" |

### post-ast

| Filter | Formats | Job |
|---|---|---|
| `apamasked.lua` | all | With `mask: true`, replaces the ids of `masked-citations` with `maskedreference`; runs again at post-render, before `citeprocr`, for citations made from `apa-note` text |

### pre-quarto

| Filter | Formats | Job |
|---|---|---|
| `apaheader.lua` | all | Periods after level-4/5 headings; in docx marks them `apa-runin` for `docxcontents` to write |
| `apastriptitle.lua` | all | Copies title/author/date/abstract to `apa*` keys and builds `apaauthordisplay`; in docx clears the originals |
| `wordcount.lua` | all | `apa-word-count` for the title page |
| `frontmatter.lua` | all | Title page, byline, author note, abstract, impact statement, keywords and list markers, as classed blocks for every format, one function per part. For latex and typst wraps the front matter in `Div.apa-frontmatter` for the writer to lay out |
| `apaquote.lua` | all | A block quote's last paragraph that begins with an em dash becomes a `quote-attribution` div (unless inside a `no-attribution` div); in docx, `NextBlockText` for the paragraphs after the first |
| `apafigtblappendix.lua` | html, docx, typst | `@fig-`/`@tbl-`/`@ill-` become "Figure A1" links, from `meta["apa-float-labels"]`, which it then removes |

### post-quarto

| Filter | Formats | Job |
|---|---|---|
| `tablespacing.lua` | all | Carries one table's own `table-spacing`, from its chunk's cell or its markdown caption's float, down onto the tables pandoc writes inside it, checked and in one spelling, for each format to read with `utilsapa.table_own_spacing` |
| `floatwithsubfigure.lua` | html, docx, latex | Laid-out figures: "Panel A" labels, whole-figure note inside the float, explicit layout matrix |
| `floatnote.lua` | html, docx | Every other float's note inside the float, from `floatrecord`; each panel's note inside the panel as `SubPanelNote`; copies a code cell's note down to its one float |
| `thesisfloats.lua` | thesis | Records every float in `meta["apathesis-floats"]` for the thesis lists |
| `apacaptionmark.lua` | html, docx | Marks the words of each float's caption, before Quarto numbers it, for `apacaption` to split at; after `thesisfloats`, which copies captions unmarked |
| `floatlatex.lua` | latex | Each figure and table as a complete APA float in raw LaTeX |
| `apaoneauthoraffiliation.lua` | all | Stops the render when there are no authors, an author has no affiliation, or no author is corresponding |
| `apatinytablehtml.lua` | html | Aligns tinytable tables by `tbl-align` |
| `docxstyler.lua` | docx | Copies a Div's or Span's first class into `custom-style` when it is on its list. Of the filters' own blocks only `Author`, `Abstract` and `AbstractFirstParagraph` reach it; the rest of the list serves divs authors write themselves, such as `::: {.NoIndent}` |
| `docxlisting.lua` | docx | Code listings flush left |
| `typst/formattypst.lua` | typst | The typst writer: the front matter by mode (through `typstfrontmatter`), fonts, float notes, panel `#grid`, `NoIndent`, hanging references, line numbers |

### post-render

| Filter | Formats | Job |
|---|---|---|
| `apaextractfigure.lua` | docx | Unwraps the one-cell table Quarto puts around docx floats |
| `embednote.lua` | html, docx, typst | Recovers the `apa-note` of an `{{< embed >}}` float from its notebook |
| `apanote.lua` | all | Writes the notes no earlier filter could: a figure embedded from a notebook (its note recovered by `embednote`), a div that is not a float, a cell holding several floats. Skips anything carrying this document's `apa-note-written` mark |
| `apafloat.lua` | all | `FigureWithNote` / `FigureWithoutNote` on top-level floats |
| `apacaption.lua` | html, docx | Splits Quarto's `Figure 1: caption` into `FigureTitle` and `Caption` at the mark `apacaptionmark` left, and takes every mark away |
| `apaafternote.lua` | all | `AfterWithoutNote` on the paragraph after a float with no note |
| `docxlayout.lua` | docx | Rebuilds multipanel figures as one table, panel captions above; only a layout grid (one holding images or tables) takes `FigureLayout`, and data tables keep the reference doc's `Table` rules |
| `apatwocolumntypst.lua` | typst jou | Wraps the block after a wide-float marker in `#place(top, scope: "parent")`, and the block after a fit marker in `#apajoufit(need:, span:)` (typst-template.typ); sets Quarto's landscape pages in one column |
| `citeprocr.lua` | all | Runs citeproc itself (the yml sets `citeproc: false`), meta-analysis asterisks, masked references |
| `apamaskmetadata.lua` | all | With `mask: true`, takes the authors, author note and masked keys out of the metadata, and `apa-note` attributes out of html; not in thesis mode |
| `apaandcite.lua` | all | "&" to "and" in narrative citations, possessives, strips meta-analysis asterisks |
| `crossreflink.lua` | latex | The whole "Figure 1" is the link |
| `formatlatex.lua` | latex | The LaTeX writer: sets the page by mode (`geometry`: the mode's options, then the document's `margin`, then its own `geometry`; see Page layout across formats), lays out the front matter by mode (the journal masthead and its parts, from `frontmatterlayout`; in `doc` the title, inset abstract and an author note raised as an unmarked footnote, as `typstfrontmatter.lua` lays them out), then wraps the class vocabulary in `apalatex.tex` commands; in `jou`, sets Quarto's landscape pages in one column |
| `apapdfstandard.lua` | latex | Warns when a PDF standard needs tagging and flextable is in use |
| `thesisfrontmatter.lua` | thesis | Dissertation front matter for every format; last so nothing downstream rewrites it |
| `htmlcontents.lua` | html | Fills the `list-of-contents` marker |
| `htmllinkcolor.lua` | html | Link colours as scoped CSS |
| `htmltablespacing.lua` | html | A single or one-and-a-half `table-spacing` as a stylesheet in the head (1.2 or 1.5 lines); `apa.css` sets double |
| `htmllandscape.lua` | html | Quarto's class `column-page-right` on a `.landscape` div that names no column of its own, so that it runs on over the right margin; `apa.css` shades the side of a table that has more to scroll to (`tests/html-landscape.qmd`) |
| `docxformatlatexsymbol.lua` | docx | `\LaTeX` and `\TeX` math as plain text |
| `docxtightlist.lua` | docx | Makes the items of a list without blank lines between them `Para` rather than `Plain`, so pandoc gives them the text's double-spaced style rather than `Compact`; passes over lists in tables and footnotes |
| `docxequation.lua` | docx | A numbered equation that is a paragraph to itself becomes a borderless three-column table (`ApaEquation`): the equation centred, alone in its paragraph so Word keeps it a display, and its number flush right, taken out of Quarto's `\qquad(1)`; sets `meta["apa-equation-numbers"]` |
| `docxcontinued.lua` | docx | With `continued-titles` (`utilsapa.continued_titles`), puts zero-width markers in the `ApaTableMarker` style before each table's number and in its last row, which a `STYLEREF` field in the page header reads to say "Table 1 (continued)" on the pages the table runs on to; sets `meta["apa-continued-titles"]` |
| `docxreferencedoc.lua` | docx | The one writer of the reference doc, once a render: fonts, paper size, margins (thesis, then the document's `margin`), line numbers, running head, the fields that title a continued table, link-colour styles; gives Quarto's landscape section breaks the document's own section properties, and an unsized image on a turned page a height that fits it |
| `docxcolumnwidths.lua` | docx | Widens a column of a fixed-width table too narrow for its longest word, which Word would break, taking the room from the others (see Page layout across formats) |
| `docxcontents.lua` | docx | Table of contents and lists of figures/tables as openxml fields, and the run-in level-4/5 headings (`apa-runin`) with their formatting and bookmarks; after `docxreferencedoc`, whose page size it measures |
| `docxlinkcolor.lua` | docx | Gives each link the character style for its kind (the styles are written by `docxreferencedoc`) |

The yml lists the common filters and each format's own filters separately.
Within one stage the common ones run first, then the format's own, each in
the order the yml lists them. Checked in Quarto 1.10.18's source on
2026-12-03: the extension loader merges `common` into each format with
`mergeConfigs`, which concatenates the common `filters` ahead of the
format's; `inject_user_filters_at_entry_points` (`share/filters/main.lua`)
then inserts each filter before its stage's marker, keeping that order. The
merge also drops a repeated filter and keeps its first place, so a filter
listed both in `common` and under a format runs at its `common` place.

## Contracts between filters

These names carry state from one filter to another. Renaming one, or moving a
filter across a stage boundary, breaks a consumer that may be far away.

| Marker | Written by | Read by |
|---|---|---|
| `documentmode` short codes | `documentmode.lua` | nearly every filter; typst uses the code as a template function name |
| `meta.language.*` | `apalanguage.lua` | nearly every filter |
| `prefix`, `fignum`, `tblnum`, `floatnum` attributes | `crossrefprefix` | `apafloatstoend` (`prefix == ""` means in the body), `floatlatex`, `thesisfloats`, `apacaption` |
| `meta["apa-float-labels"]` (id → "A1") | `crossrefprefix` | `apafigtblappendix`, which removes it |
| `apa-appendix` class on the heading that opens an appendix | `crossrefprefix` (its inserted "Appendix X", and an old-style "# Appendix A") | `apafloatstoend`, `apaomitrefsdiv`, `formattypst`, through `utilsapa.opens_appendix` |
| `meta["apa-appendix-count"]` | `crossrefprefix` | `apaciteappendix`, `apaomitrefsdiv` |
| `appendixtitle` attribute | `crossrefprefix` | `apaciteappendix`, `thesiscontents` |
| `hassubfigs` attribute | `crossrefprefix` | `floatwithsubfigure` |
| `meta["apa-table-notes"]` | `markdowntable` | `apanote`, `floatlatex`, `formattypst`, through `utilsapa.table_notes` |
| `apa-note-written` attribute | `floatwithsubfigure`, `floatnote`, `apanote`, all with `utilsapa.note_mark()` (a digest of this document's path) | `apanote`, `floatnote`, `floatlatex` |
| `// apaquarto-wide-float:<id>` raw typst | `apatwocolumntypstcollect` | `apatwocolumntypst` (wraps the next block; the id is not checked) |
| `// apaquarto-fit-float:<id>:<ems>:<span>` raw typst | `apatwocolumntypstcollect` | `apatwocolumntypst` (wraps the next block in `#apajoufit`; the id is not checked) |
| `apatitle`, `apatitledisplay`, `apaauthor`, `apaabstract`, `by-author[].apaauthordisplay` | `apastriptitle` | `frontmatter`, `thesisfrontmatter`, `typst-show.typ` |
| `apa-word-count` | `wordcount` | `frontmatter` |
| `meta.description` (running head) | `frontmatter` | `docxreferencedoc` |
| `apa-running-authors` | `frontmatter` | `typst-show.typ`, `formatlatex` |
| `apa-affiliations-different` | `apastriptitle` | `frontmatter` |
| `.list-of-contents`, `.list-of-figures`, `.list-of-tables` Divs | `frontmatter` | `htmlcontents`, `docxcontents`, `formatlatex`, `typstfrontmatter` |
| `Div.apa-frontmatter` (latex, typst) | `frontmatter` | `formatlatex` and `typstfrontmatter`, which lay it out and remove it |
| Header id `author-note` (its class, `AuthorNote`, is shared with the Abstract and Impact Statement headings) | `frontmatter` | `formatlatex` (document mode) and `typstfrontmatter`, which take the note from under it to the foot of the first page |
| `FigureNote`, `NoIndent` | `utilsapa.make_note` (via `apanote`, `floatwithsubfigure`, `floatlatex`, `formattypst`) | `formatlatex`, css, reference doc, `docxlayout`, `apatwocolumntypst` |
| Table custom-style `ApaEquation`, `meta["apa-equation-numbers"]` | `docxequation` | `docxreferencedoc` (writes the `ApaEquation` table style, through `referencedoc.patch_equation_style`, only when the field is set), `docxcolumnwidths` (passes such a table over) |
| Character style `ApaTableMarker`, `meta["apa-continued-titles"]` | `docxcontinued` | `docxreferencedoc` (writes the header's fields, whose codes come from the same `utilsapa.continued_marker`, and the style, through `referencedoc.patch_marker_style`; removes the field) |
| `quote-attribution` div (custom-style `QuoteAttribution`), `meta["apa-quote-attribution"]` | `apaquote` | `formatlatex` (`apaquoteattribution` environment), `formattypst` (right-aligned), `apa.css`, `docxreferencedoc` (writes the `QuoteAttribution` style, through `referencedoc.patch_attribution_style`, only when the field is set) |
| Span class `utilsapa.caption_mark` (`apa-caption-text`) round a caption's words | `apacaptionmark` | `apacaption`, which removes it |
| `FigureTitle`, `Caption` | `apacaption` | `docxlayout`, `docxcontents`, css, reference doc |
| `FigureWithNote`, `FigureWithoutNote` | `apafloat` | `apaafternote`, `docxlayout` |
| Span classes `utilsapa.possessive_mark` (`apa-cite-possessive`) and `utilsapa.ampersand_mark` (`apa-cite-ampersand`) round a narrative citation | `citeprocr` | `apaandcite`, which puts the citation in the Span's place |
| `meta["apathesis-floats"]` | `thesisfloats` | `thesisfrontmatter` |

The class vocabulary each writer understands:

- **latex** (`formatlatex`): Header `.title` (ids `title`, `firstheader`),
  Header `.AuthorNote` (id `author-note`), Div `.Author`, `.AbstractFirstParagraph`,
  `.list-of-*`, `.FigureNote`, and `Div.apa-frontmatter`, which it sorts
  itself into `.JournalMasthead`, `.JournalWide`, `.JournalNarrow` and
  `.JournalNote` in journal mode.
- **typst** (`formattypst`): Div `.Author`, `.NoIndent`, `#refs`, float
  attributes `apa-note` and `layout-*`, `meta["apa-table-notes"]`.
- **docx**: `custom-style` values set by the producers themselves
  (`FigureTitle`, `Caption`, `FigureNote`, `SubPanelNote`, `FigureWithNote`,
  `FigureWithoutNote`, `AfterWithoutNote`, `NextBlockText`,
  `ApaUnlistedHeadingN`, `Apa*Color`), plus whatever `docxstyler` maps from
  a first class (`Author`, `Abstract`, `AbstractFirstParagraph`, and
  author-written divs such as `NoIndent`). Each must exist as a style in
  `apaquarto.docx` or be added by `docxreferencedoc`.
- **html**: the same class names, styled in `apa.css`.

## A figure with an apa-note, by format

All formats share the pre-ast steps: `markdowntable` (for
markdown tables), `crossrefprefix`, `apafloatstoend`, then `apafigtblappendix`
at pre-quarto.

- **html**: `floatwithsubfigure` (laid-out figures) → `floatnote` writes
  the note inside the float → Quarto renders → `apafloat` → `apacaption`
  splits the rendered caption → `apaafternote` → css.
- **docx**: `floatwithsubfigure` → `floatnote` → `docxstyler` → Quarto
  renders a one-cell table → `apaextractfigure` unwraps it → `apafloat` →
  `apacaption` → `apaafternote` → `docxlayout` → `docxcontents` lists it.
- **latex**: `floatwithsubfigure` → `floatlatex` writes the whole float,
  note included, as raw LaTeX → the common post-render float filters run but
  find nothing → `formatlatex` turns `FigureNote` into `apafloatnote`.
  A code chunk's `apa-note` (and `apa-twocolumn`) sits on the cell Div, not
  the float; `floatlatex` copies it down to the cell's one float first, then
  clears it from the cell once written (`tests/layout-chunk-note.qmd`).
  A table outside journal mode is set in the text flow, not a float, and
  longtable breaks the page ahead of itself when its head and first row do
  not fit; so its label, title, caption and list-of-tables line are boxed
  between `\apatablekeep` and `\apatablekeepend`, which ends the page first
  unless the box and three lines more fit (`tests/layout-table-keep.qmd`), or
  the head and first row where they are taller. Their height is what longtable
  works out in `\LT@start`, after the title is set, so it goes through the
  .aux file to the next run (`\apa@recordneed`;
  `tests/layout-table-keep-head.qmd`).
  A figure asked to stay in place (`floatsintext`, outside `jou`) is set in
  the flow too, not an `[H]` float: its title, caption and picture are boxed
  the same way and kept with the note's first two lines (`\apafigurekeepend`),
  and a long note runs on to the next page instead of being cut off at the
  foot of an unbreakable float (#171, `tests/layout-figure-note-break.qmd`).
  When the page is already overfull as the box arrives, it allows a break
  rather than forcing one, which fired twice and left a blank page
  (`tests/latex-keep-full-page.qmd`).
  A short table (`short_table`: one pandoc-written table of 15 rows or fewer,
  no package's own latex) is set as a tabular with `\apalongtableastabular`,
  boxed whole with its title and caption and kept with its note the same way,
  so it moves to the next page whole rather than breaking after a row; a
  longer one stays a longtable (`tests/layout-table-whole.qmd`). So does a
  short one too tall to share a page with its title: the table is written
  twice in the .tex, the first time in a box that only measures it
  (`\apameasuretable`), and typst's `apashorttable` measures it the same way
  (`tests/layout-table-tall.qmd`).
- **typst**: `floatwithsubfigure` skips typst → `formattypst` writes the note
  inside the float, whether it was given on the float, its image or a chunk's
  cell (a cell holding one float hands its note down and is marked written),
  and its own panel `#grid`, wrapping the picture, table or grid in an
  unbreakable block that is `sticky` (via `apasticky`) when a note follows →
  Quarto renders `#figure`, which the template lets break
  (`show figure: set block(breakable: true)`), its number and caption a sticky
  block of their own, so a long note runs on to the next page (#171). A long
  table's block may break (`long_table`: more than
  `floatrecord.short_table_rows`, the .pdf's 15, or a package's own typst
  table), between rows only (`set table.cell(breakable: false)` in the
  template), so typst keeps tables whole or breaks them as the .pdf does
  (`tests/layout-table-whole.qmd`) → `apanote` writes any note
  `formattypst` left (a cell drawing several figures) → `apatwocolumntypst`
  in journal mode.

So every format writes a float's note inside the float at post-quarto, from
`floatrecord`: `floatnote` (html, docx), `floatlatex`, `formattypst`, and
`floatwithsubfigure` for the whole-figure note of a laid-out float. `apanote`
writes only what those cannot see. Panels are laid out three ways (LaTeX
minipages, typst `#grid`, docx table merging), and two filters parse Quarto's
rendered output back apart (`apacaption`, `apaextractfigure`).

## Citations

1. `citeproc: false` in the yml stops Quarto running citeproc after the
   filters.
2. `apamasked` (post-ast) swaps masked ids for `maskedreference` before
   anything resolves them.
3. Note filters (post-quarto and post-render) parse `apa-note` text, which
   can create new `Cite` elements. This is why citeproc has to run late.
   `apamasked` runs again just before `citeprocr` to mask those.
4. `citeprocr` (post-render) removes the `'s` and `&` suffix tokens, records
   them as the classes of a Span round the citation, adds the references, and calls
   `pandoc.utils.citeproc`. In typst it also sets `citeproc = true` and drops
   `csl`.
5. `apaandcite` reads that Span to write "and" and possessives, strips the
   meta-analysis asterisk, and in typst unwraps the `Cite`.

## Dependencies on Quarto internals

These break silently when Quarto changes. Look here first after a Quarto
upgrade. The one that would otherwise go unnoticed, the shape of a caption,
has guard fixtures, `tests/caption-shape.qmd` and `tests/caption-delim.qmd`,
which fail when the shape changes.

- `quarto._quarto.ast.custom_node_data` and `__quarto_custom_id`:
  `floatrecord.float_behind`, the one place that reads them.
- Quarto rebuilding a markdown table's attributes from its caption, which
  is why `markdowntable` keeps the note in the metadata.
- The `QUARTO_FILTER_PARAMS` environment variable: `apalanguage`.
- Quarto writing a float's name, a non-breaking space and the number before
  the caption's words, in html and docx, and leaving a Span round those words
  in place: `apacaption` (guarded by `caption-shape.qmd` and
  `caption-delim.qmd`).
- The docx one-cell wrapper table and per-panel tables: `apaextractfigure`,
  `docxlayout`.
- LaTeX `Word~\ref{...}`: `crossreflink`.
- How pandoc names a heading's bookmark in .docx: `docxcontents` and
  `thesisdocx` write links, `PAGEREF` fields and some bookmarks themselves,
  and must use pandoc's names. Up to Quarto 1.10 a name is the identifier
  (hashed past 40 characters); the 1.12 pre-release puts `_` before every
  name and hashes one with a hyphen. `utilsapa.docx_bookmark_name` asks the
  pandoc in use, and `run-tests.R` fails any .docx with a link to a bookmark
  it does not have.
- How pandoc writes the XML of a .docx part it takes from the reference doc
  (attribute order, `/>` spacing): `run-tests.R` puts docx-xml and
  docx-styles checks in one form before comparing.
- Classes `cell`, `quarto-layout-cell`, `quarto-layout-cell-subref`,
  `quarto-layout-panel`, `quarto-embed-nb-cell`, attribute `ref-parent`:
  `apanote`, `embednote`.
- Quarto's landscape mode (`post-landscape-div`, after post-quarto and
  before post-render) and the raw blocks it writes: `\begin{landscape}` and
  `\end{landscape}` (`formatlatex`), `#set page(flipped: true)` and
  `#set page(flipped: false)` (`apatwocolumntypst`), and in .docx an empty
  `<w:sectPr>` and one holding only an A4 `pgSz` (`docxreferencedoc`). A
  change to any of them leaves it unrecognised and the page as Quarto sets
  it (guarded by `landscape-floats.qmd`).
- `PANDOC_WRITER_OPTIONS.reference_doc`: `docxreferencedoc` rewrites that
  file on disk (through `referencedoc.lua`), which is usually the installed
  `_extensions/apaquarto/apaquarto.docx`. Never commit it straight after a
  docx render; `make test` checks for this.

## Known structural debt

Recorded so a change does not make it worse. Roughly in order of payoff.

1. **Captions in html and docx.** `apacaption` splits the caption Quarto has
   rendered into a title and a caption. This cannot move to post-quarto:
   Quarto writes that caption after the last filter point, and writes a
   "Figure 1" of its own even for a float whose caption has been emptied.
   Where the words begin is no longer guessed from the float's name and a
   colon: `apacaptionmark` marks them at post-quarto. What is left is that the
   number is found after the non-breaking space Quarto puts before it;
   `tests/caption-shape.qmd` and `tests/caption-delim.qmd` fail if that
   changes.
2. **The reference doc is patched in place.** This is deliberate:
   Pandoc reads `PANDOC_WRITER_OPTIONS.reference_doc` after the filters run,
   so there is nowhere else to put fonts, page size, line numbers and link
   colours. The original values are kept in `apaquarto-original-*` comments
   and the next render restores them, and `check_reference_doc()` in
   `tests/run-tests.R` stops a mid-patch file from being committed. Every
   read and write goes through `referencedoc.lua`, and only
   `docxreferencedoc` writes, once a render. A per-render copy is not
   possible from a filter: setting `PANDOC_WRITER_OPTIONS.reference_doc` in
   a filter is accepted and reads back, but the writer uses the path it was
   given (checked with pandoc 3.10 on 2026-12-05); only a custom writer
   could choose another, and filters would then no longer see `FORMAT` as
   `docx`. So the file stays shared. `referencedoc.write` replaces it with a
   finished file (written beside it, then renamed over it) rather than
   emptying and rewriting it, so a render reading it at that moment no
   longer finds it half written; it writes nothing when a render changes
   nothing. Two renders at once no longer take each other's changes:
   `referencedoc.take_turn()` gives each a turn with the file, from before
   `docxreferencedoc` reads it until the render's writer has read it (a
   folder in the system's temporary folder, taken over once the pandoc
   holding it is over), so `run-tests.R` runs docx renders alongside one
   another. What is left: the file in the extension is still changed by a
   render, which is why `check_reference_doc()` stays.
3. **Two front-matter systems**: `frontmatter.lua` and `thesisfrontmatter.lua`
   each lay out a first page. In thesis mode `frontmatter.lua` now builds
   only the title and the running head (both still needed) and skips the
   rest of the title page. The thesis pages are kept apart from the format
   writers on purpose: their markup (page geometry, leader-dot contents
   lines, Word sections) is used by nothing else, so it lives in the four
   `thesis*` renderers rather than in `formatlatex` or `formattypst`.

## Page layout across formats

The .pdf and typst are meant to set the same page, and .docx the same
margins. What each format reads, and where:

- **Margins.** One field, `margin` (typst's shape), in every format.
  - typst reads it itself, after each mode's layout in `typst-template.typ`, so it wins.
  - `formatlatex.lua` writes the mode's geometry, then `margin` as geometry options, then the document's own `geometry`, which wins where both name a side.
  - `docxreferencedoc.lua` writes it into the reference doc's section.
  - `utilsapa.asked_margins` is the one reading of what a document asked for.
- **Dissertations.** `thesispages.lua` sets every page but the title page on `utilsapa.thesis_body_margins` (the handbook's 1.5in left and 1in elsewhere, with the document's sides over them), and the title page on `thesis_page_one_margins` (1.5in at the sides and bottom and 1in at the top, or `thesis: title-margin`). The title's line breaks, the committee indent and the rule width (5.5in or the measure, whichever is narrower) follow from the title page's measure, worked out per document in `set_geometry`.
- **Typst spacing.** In `apa-layout`, `leading` is the space between lines (16pt in manuscript and student mode, which is 24pt baseline to baseline, the .pdf's double spacing) and, since `set par(spacing: leading)`, between paragraphs too; `spacing` is the space around blocks (quotations, equations, lists, reference entries, figures), equal to `leading` in every mode but `jou`, so that a block stands a line from the text. Document mode's front matter keeps a closer 8pt (`docfrontspacing`), which `typstfrontmatter.lua` sets at its head and undoes at its end; at the body's spacing the byline dropped and the author note lost lines to page 2 (`tests/layout-document.qmd`, `tests/layout-equation-document.qmd`). Typst 0.12 moved paragraph spacing from `block` to `par`, which is why a `set block` rule alone no longer reaches it.
- **A table's row spacing.** Double by default (single in journal and doc modes, whose body is not double spaced), or `table-spacing: single | onehalf | double`, read once in `utilsapa.table_spacing`. Each format's own default is double, so a default render changes nothing. The .pdf sets a table pandoc writes in a group with `\apatablespacing` (setspace's stretch 1, 1.25 or 1.667: 14.5, 18 or 24pt rows; `formatlatex.lua` writes the stretch when it is not 1.667); typst's `tablespacing` (handed over as `apa-table-spacing`) gives a table pandoc writes its padding (`apatablecells`) and, unless single, its wrapped lines' leading in a scope `rule_table` wraps it in, so rows and wrapped lines match the .pdf, while the template sets every other table's wrapped lines single (a package writes no leading in typst, and its .docx and .html are single) and pads a package's cells that ask for no inset of their own by half the table leading (`tests/layout-table-package.qmd`); .docx sets the `Table` style's top and bottom cell margins (138 twips in `apaquarto.docx`, the head row two points more; 0 or 69 patched per render in `docxreferencedoc.lua` with a marker, which a double-spaced render removes), since pandoc styles every cell paragraph `Compact`, which a tight list shares (a wrapped cell stays single spaced); .html sets the cells' line height (2 in `apa.css`, 1.2 or 1.5 from `htmltablespacing.lua`). Tables a package writes keep their own. One table's own `table-spacing`, a chunk option (on the cell) or an attribute on a markdown table's caption (on the float), is carried onto the tables inside by `tablespacing.lua` (post-quarto, checked by `utilsapa.own_table_spacing`) and read off the table by `utilsapa.table_own_spacing`: the .pdf sets it in a group of its own with `\setstretch` (`floatlatex.lua` for a float's table, `formatlatex.lua` for one outside a float); typst hands it to `apatablecells` and wraps the table in a scope setting its leading; .html gives the table an `apa-table-*` class (`apa.css`); .docx gives it a style of its own, `TableSingle`, `TableOnehalf` or `TableDouble`, the `Table` style at that spacing, which `docxreferencedoc.lua` writes between `apaquarto-table-spacings` markers for the spacings asked for and names as the table's `custom-style` (pandoc writes it as `w:tblStyle`). `tests/layout-table-spacing.qmd`, `-single`, `-journal` and `-own`.
- **A table's rules.** The .pdf's booktabs is the measure: a cell's text sits where latex's strut puts it (0.7 of the row above the baseline, 0.3 below), with `\belowrulesep` (0.65ex) more under a rule and `\aboverulesep` (0.4ex) more over one. typst matches it with `apatablecells(spacing, rows, head)` in the template, which `formattypst.lua` hands every pandoc table as its `typst:inset` and `typst:stroke` with the rows and head rows counted, since a typst cell knows only its own column and row; that also draws rules only over the table, under the head and under the last row, at booktabs' weights (`apatableheavyrule` 0.08em over and under, `apatablelightrule` 0.05em under the head; `rule-weight-above`/`-below` in `run-tests.R` read them at 600dpi). .docx sets the head row's own margins (`tcMar` in the `Table` style, per spacing in `docxreferencedoc.lua`); a body row's cannot, as pandoc marks no table as having a last row. In the .pdf the caption is spaced from its baseline (`\vskip-\prevdepth` after it), `\LTpre` is 16pt, the tabular a short table becomes ignores the space after it (`\@ignoretrue`, or a full-width table gained an empty line), and `\apatablenotegap` is -0.5pt, so the caption stands 15.75pt over the top rule and the note's capitals 15.5pt under the bottom one in every table, as in typst; `FigureNote`'s 13pt before does the same in .docx. All measured in the ink: `rule-above`/`rule-below` in `run-tests.R` read the rendered page, since latex's text boxes reach 2pt further below a baseline than typst's. `tests/layout-table-rules.qmd`.
- **Continued titles.** A table that runs onto another page is titled again there, by default in thesis mode (`continued-titles`). In .pdf `\apacontinuedtitle` puts the title on longtable's repeating head when the table starts, after giving its first page the head as it stood. In typst it is a row of its own at the top of the head (`apacontinuedtitle`), empty on the page of the label in the table's first row, and `apacontinuedcells` moves the padding and rules down a row. A table a package writes in typst (flextable, tinytable) is taken apart and put together again with that row by a show rule (`apacontinuedtable`); one that styles its cells by row number in a show rule of its own, other than tinytable's, goes without. Word repeats a heading row with its fields' first results, so in .docx it is in the page header (`docxcontinued.lua`); no test can see which pages show it, so look at `tests/continued-titles-thesis.qmd` in Word after a change.
- **Where a cell's text sits.** Head cells at the foot of their row, body cells at the top, as pandoc's latex sets them (the head in `minipage[b]`, the body in `p` columns). .docx: the `Table` style's `vAlign` is top, and its `firstRow` conditional's bottom. typst: pandoc writes the table's `align` itself and a second would be an error, so `bottom_align_head` in `formattypst.lua` wraps each head cell's content in `#align(bottom + h)`, `h` the cell's or its column's horizontal alignment. `tests/layout-table-valign.qmd`.
- **A figure under its caption.** 20pt from the caption's baseline to the picture in every format. The .pdf's `\apafigureskip` (1.2em) first takes the caption's depth back (`\vskip-\prevdepth`), as tables do, so descenders no longer move the picture; .docx's `Caption` style has no space after, its picture paragraph standing a double-spaced caption line's depth below. `space-below` in `run-tests.R` measures across the page, since typst centres a picture. `tests/layout-figure-space.qmd`.
- **A .docx table's column widths.** A table with a cell too long for a source line gets relative widths from its dashes, which pandoc writes to Word as a fixed layout; Word takes its cell margins out of a column and breaks a word too wide for what is left, where latex and typst let it run over. `docxcolumnwidths.lua` measures each column's longest word (Times metrics at 12pt, 8% to spare, pictures' alt text left out) against its share of a 6in text, widens a column that is short to its need, takes the room from the others in proportion, and leaves Word to size a table whose words cannot all fit. A table without widths is Word's to size already. `tests/docx-column-widths.qmd`.
- **Space around a figure or table.** Outside journal mode, a blank line of the text's spacing above and below, as APA asks of a manuscript and a student paper: the .pdf's in-flow group adds `\addvspace{\baselineskip}` on either side, for figures as for tables; typst's `floatspace` defaults to `spacing + leading + 0.66em` (a line is its leading plus a capital's height) and is used above and below; .docx sets it all as space before, 552 twips (a Word double-spaced line): before `FigureTitle`, and before whatever follows a float, as `apaafternote.lua` arranges it — `AfterWithoutNote` on a paragraph, a one-point spacer paragraph before a heading or list (Word drops space before at the top of a page, so the spacer leaves no gap there), nothing before another float, and quarto's empty paragraph after a float taken out. Never as space after a note or picture, because Word adds space after to the next paragraph's space before, and two floats in a row stood two blank lines apart; .html gives `.FigureWithNote, .FigureWithoutNote` a 2em margin. Journal mode sets its own 9pt. A .pdf table in the flow is set flush left (`\LTleft` 0) with no `\LTpost` or `\apatablenotegap`, so its note is the next line under its rule. Its top rule stands 15pt under the caption's letters in every paged format: a fixed `\LTpre` of 15.5pt in the .pdf (a short table's tabular takes it less `\lineskip`), typst's own block spacing, and in .docx a table's caption in `Table Caption` (no space after; `apacaption.lua`), where a figure's keeps `Caption`. `tests/layout-float-space.qmd`.
- **A journal article's table taller than the page.** A float cannot break, so the table is cut between its rows into floats no taller than the page, titled "Table 1 (continued)", and the text goes on around them. In .pdf `\apajoufitbegin` (`apalatex.tex`) keeps the tabular's rows in a box of their own and `\vsplit` takes a page's worth at a time (`\apa@jou@pieces`). In typst, where only a float placed across both columns is at risk, `apacuttable` (`typst-template.typ`) rebuilds the table from as many of its cells as fit; typst cannot look inside a `context`, so `formattypst.lua` sets a journal's table by `apajoutable`, which leaves a copy in a `metadata`. No cut goes through a cell over several rows unless it would fill a page: in .pdf `\multirow` says how many rows it covers and the end of each row counts them down (`\apa@rowend`); typst's `laid` works out where each cell stands. A `longtable` a package writes (flextable, kableExtra) is cut in .pdf too, but not fitted to the column (`package_longtable` in `floatlatex.lua`). So is a tabular, tabular\* or tabularx (gt, kableExtra) or a tabularray table (tinytable): `package_tabular` marks where its head ends and which rows stay together, and `\apajoupackbegin` sets it with what is around it as the float would have, and cuts it only when that is taller than the page. tabularray has no way to give its rows one by one, so `\apa_tblr_rows:` uses its internal functions, and does nothing when one of them is missing. kableExtra's threeparttable holds the table's notes in the same box, so `\apajounotesbegin` keeps them as well, for under the last piece, and its ThreePartTable, a longtable's, is made a threeparttable first (`as_threeparttable`). A center, flushleft or flushright around the table is taken for the command that does the same (`without_placing`, `tests/latex-man-table-center.qmd`). What cannot be cut (a row taller than the page, a table inside any other environment in .pdf) still loses its end, and the render names it. In .pdf `\apatoolall` (`apalatex.tex`), added to `\@endfloatbox`, compares every table float with `\textheight` and writes to the terminal under `\scrollmode`, since quarto runs latex in batchmode and deletes its log. Typst has no way to print a warning, so `apatoolall` (`typst-template.typ`) gives the message as the name of a font to a text that is measured and never set. `tests/jou-table-tall.qmd`, `tests/jou-table-uncut.qmd`, `tests/jou-table-package.qmd`, `tests/latex-jou-table-groups.qmd`, `tests/latex-jou-table-tabular.qmd`, `tests/latex-jou-table-parts.qmd`.
- **A held float beside waiting ones, in the .pdf's journal mode.** With `floatsintext` a one-column table or figure is an `[H]` float, a box in the text that latex makes no room for: when it began a page, the spanning floats waiting for that page (`stfloats` puts them at its foot too) could leave it less room than it needed, and it was printed over the one at the foot. `apalatex.tex` replaces float's `\float@endH` with `\apa@endheld`, which keeps the box's height in `\apa@heldht` while the box goes on the page; latex turns the page then and there if it does not fit, and `\@addtodblcol` and `\@addtonextcol` leave a float waiting that would take the room. A box taller than the page's columns floats instead, and so does the next one to begin a page after two pages running have had no spanning float for this reason (`\apa@passes`), so that a run of held tables does not keep the spanning ones back to the end. `tests/latex-jou-held-float.qmd`.
- **A journal article's table and its width.** In the .pdf's two columns a table pandoc writes is fitted by `floatlatex.lua` and `\apajoufitbegin` (`apalatex.tex`): the table is set in a box before its float begins, and the float chosen for it. A table of natural widths (short source lines, `l`/`r` columns) is set and measured: wider than its column, it spans both (`table*`), and wider than the page it is scaled down to the page. A table of shares (a source line over 72 characters, `p` columns that pandoc sizes as shares of `\linewidth`) never overflows but wraps, and broke its words in a column; `floatlatex.lua` works out the line it needs for every column to hold its longest word (`utilsapa.longest_words`, in ems, plus `2(n-1)\tabcolsep`), and a table needing more than its column spans both, set against the page's width, or against the line it needs and then scaled down when even the page is too narrow. `apa-twocolumn: true` spans as before, without measuring; `apa-twocolumn: false` keeps the table in its column, scaled down to it. Panel grids are left alone. `tests/latex-jou-table-fit.qmd`. A table a package writes keeps the width it asks for and is judged by it: a longtable (flextable) in the box `\apajoufitbegin` sets it in, and any other (gt, kableExtra, tinytable) in one it is set in once before, only to be measured (`\apajoupackmeasure`), gt's `tabular*` as a `tabular`, since it is as long as its line whatever is in it. One wider than its column by more than an eighth (`\apa@jou@near`) spans both. One by less is scaled down to the column without a warning: flextable adds the cells' padding to the widths it is given, so a table sized to the column comes out a few points wider. `tests/latex-jou-table-wide.qmd`. Typst does the same with a needed width worked out for both kinds of table, since it cannot measure a table apart from its figure (a caption measures as one unwrapped line): `apatwocolumntypstcollect.lua` works it out at pre-ast from the words (`utilsapa.word_ems`; a table of shares as above, one of natural widths as its widest cells side by side, each with its 5pt insets), and `apajoufit` in `typst-template.typ` compares it with the column, worked out from the page and its margins in `context`: a parent-scoped float inside `layout()` stays in the column. Only the table is scaled (a `show table` rule), so the figure's number, title and note keep their size. `tests/typst-jou-table-fit.qmd`.
- **Landscape pages.** Quarto turns the pages of a `.landscape` div itself; apaquarto only mends what it gets wrong. In `jou` the turned page is set in one column and the pages after it in two again (`formatlatex.lua`, `apatwocolumntypst.lua`); without that it kept both columns. In .docx Quarto's two section breaks carry no headers (the first section has none to inherit, so the running head and page numbers went until the turned pages ended) and an A4 page; `docxreferencedoc.lua` gives both the body section's properties, the turned one with its width and height and its margins turned (a dissertation's binding margin goes to the top), and in a thesis moves the body's `w:start="1"` to the first of them. Pandoc narrows an unsized image to the upright text width, which is most of a turned page's height, so `docxreferencedoc.lua` gives one on a turned page a height no greater than the page leaves once its title, caption and note are counted in lines (`tests/docx-landscape-image.qmd`). In a document with turned pages, the tab before the page number in the header is a `w:ptab` to the right margin, since the header's tab stop is at the upright page's; and `apaafternote.lua` gives no space to what follows a float that ends the turned pages, which begins a page. A float's title that begins a page after either break takes the style `FigureTitleTop`, `FigureTitle` without its space above, which `referencedoc.lua` writes for a document that has one (`tests/docx-landscape-header.qmd`; `utilsapa.landscape_break` knows Quarto's breaks). The .pdf keeps the running head on the paper's long edge (pdflscape turns only the text block), where typst and Word put it at the top of the turned page. `tests/landscape-floats.qmd`.
- **A package's table in the text (.pdf).** Outside journal mode a table is in the text, where a longtable breaks over pages by itself, but the tabular of gt and kableExtra and tinytable's tabularray do not: a tall one lost its last rows with no warning, since `\apatoolall` sees only floats. `package_tabular` marks these as it does a journal's, and `\apaflowpackbegin` (`apalatex.tex`) boxes the title and the table. One that fits a page is kept whole with its title. A taller one is cut by the journal's code (`\apa@jou@pieces`), but the first piece is as tall as the room left on the page (`\apa@jou@pageroom`), and each later one starts after `\clearpage`, titled only where `continued-titles` asks. A threeparttable round a longtable, and tabularray's longtblr, break by themselves and are left alone. `\apa@flow@tootall` gives the warning. Any other table with a tabular in it is set in a box and measured by `\apaflowmeasured`, and named if a part that cannot break is taller than the page (`measurable` in `floatlatex.lua` leaves out what breaks pages by itself). `tests/latex-man-table-package.qmd`, `tests/latex-man-table-uncut.qmd`.
- **Displayed equations.** A line from the text above and below, numbered or not, in every mode, as typst sets them. Pandoc writes every display as a paragraph of its own (amsmath's `equation`, or `\[`, which amsmath makes `equation*`), and a display started between paragraphs opens an empty line first; `apalatex.tex` takes that line back (`\apadisplaystart`, wrapped round amsmath's displays at `\begin{document}`, not in a box, under a list item's label or after a run-in heading) and sets the display skips to nothing in `\normalsize`. A display taller than a line stands as clear of the text as a short one: `\lineskip` is raised inside the display alone (to the line spacing less a capital's height and a descender's depth, `\apadisplayclear`), and `\apadisplayafter`, on amsmath's `env/<display>/after` hook, ends the paragraph the display leaves open and sets `\prevdepth` so the next line stands as far below. Raising `\lineskip` everywhere moved headings and figures. `tests/layout-equation.qmd`, `tests/layout-equation-document.qmd`.
- **Headings outside journal mode.** No space above or below any level, in the .pdf as in typst: a heading takes one line in the text's own spacing, as APA asks. The .pdf's `\titlespacing` "before" is 0pt; it was `\baselineskip`, which titlesec adds on top of the line spacing, so every heading had a blank line above it. `tests/layout-manuscript.qmd` measures body line to body line across a heading (48pt), since pdftools boxes bold a point or two taller than roman.
- **Heading levels in typst.** A heading keeps the level it is written at. Quarto moves every typst heading up a level when the source has no level-one heading, deciding from the source before `frontmatter.lua` adds the title, Author Note and Abstract headings, which became level 0, a plain paragraph. `_extension.yml` sets `shift-heading-level-by: 0` for typst, which stops it; the .pdf, .docx and .html never shifted. `tests/typst-no-level-one.qmd`.
- **Journal headings.** Levels 1 to 3 match between the .pdf and typst and follow `JEP.pdf`: a point larger than the body, 26pt baseline to baseline above, 18pt below, lines a point deeper than the body's. The .pdf sets them in `\apajouheadings` (`apalatex.tex`); typst with `headinggrow`, `headingabove` and `headingspace` in the `jou` layout. The two use different numbers for the same page because titlesec adds space to a line while typst measures from the edge of the text: measure the page, not the source.
- **Block quotations.** Indented on the left only, in every format and mode: 0.5in, and 16pt in `jou`, as the Group Dynamics article in `quote.pdf` sets one. The .pdf sets them in `\apaquote`, `\apajouquote` and `\apathesisquote`, each with `\parsep` at 0 so that a quotation's paragraphs and its attribution are spaced like its lines. `\apaquote` (manuscript, student, document) also sets `\topsep` and `\partopsep` to 0, so a quotation stands a line from the text above and below, as in typst (`tests/layout-manuscript.qmd`); typst with `quoteinset` and `quoteinsetright` (0 by default); .docx in the reference doc's Block Text and `QuoteAttribution` styles; .html in `apa.css`. Typst's own `quote` keeps a right inset that a `set pad` rule does not reach, so block quotes are shown in a `pad` of apaquarto's own. A dissertation's quotation (`\apathesisquote`, typst's `thesisleading` and `thesissingleleading`) is single spaced at 14pt and stands a double space (24pt) from the body on either side in both, measured in `tests/layout-thesis.qmd`. In typst, `apaparindent` says `all` outright from Typst 0.13: a bare length set inside something set `all: true` keeps that `all: true`, which had indented the first paragraph of a journal's quotation.
- **Lists in the .pdf.** `\apalists` (every mode) loads `enumitem` and sets `topsep`, `partopsep`, `itemsep` and `parsep` to 0 for itemize, enumerate and description, so a list stands a line from the text and its items a line apart, loose or tight, as in typst (the manuscript, document, journal and thesis layout fixtures). It goes through `enumitem` rather than `\@listi`, which every trivlist-based environment (center, verbatim, theorems) reads too.
- **List indents.** APA asks for a list made with the word processor's list function, so every format indents one as Word does, and as the .docx's numbering already did: the marker a quarter inch in, flush left, and the text, and its runover, at half an inch, each level nested half an inch further, in every mode (`tests/layout-manuscript.qmd`, and the journal, thesis and document layout fixtures). The .pdf sets it in `\apalistindent` (enumitem, itemize and enumerate only, included in every mode); typst in `typst-template.typ`, where a list's marker, and an enum's number, is set in a box a quarter inch wide, an enum through a show rule that rebuilds it once, because pandoc writes a lettered list's numbering pattern in a set rule of its own; .html in `apa.css`, scoped to `#quarto-document-content` so the table of contents is left alone, which places the text and leaves the marker where the browser puts it.
- **The spacer before a first paragraph.** In every mode but `jou`, `formattypst.lua` puts an invisible paragraph before the first paragraph after a heading or other block, so that it takes its first-line indent, and takes the space it brought back with `v(-par.spacing)`. That was a fixed `-18pt`, wrong in any mode not spaced at 18pt.

`tests/layout-journal.qmd`, `layout-journal-quote.qmd`, `layout-manuscript.qmd`,
`layout-document.qmd` and the `margins*.qmd` fixtures measure all of this on
the rendered page. Re-measure after any
change to these files, and after a Quarto, Typst or LaTeX upgrade.

## Testing

`make test` renders every fixture in `tests/` against a fresh copy of the
extension and checks the output against `tests/expectations.yml` and the
`.tex`/`.typ` snapshots. It needs `Rscript` on the PATH. It renders up to
four fixtures at a time (`--jobs 1` for one at a time); a run prints how
many jobs it has, and for 7.0.5 the 225 took about 17 minutes on Windows.
Docx renders run alongside the rest: each takes its turn with the shared
`apaquarto.docx` inside the render (`referencedoc.take_turn()`, structural
debt 2), so `run-tests.R` no longer has to. Run it before and after any change
to a filter. See `tests/README.md` for adding a fixture.

A snapshot catches a change to the source a format writes; it cannot tell
whether the page still looks the same. `layout` checks measure the rendered
.pdf (spacing, margins, sizes, to within a point) for that.

`options.qmd` is written from `options.yml` by `options-helpers.R` when the
site renders. `tests/check-options.R` (`make check-options`, and first in
`make test`) fails when `options.yml` and the fields the filters read
disagree.
