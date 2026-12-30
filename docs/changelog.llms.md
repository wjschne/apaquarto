# Changelog

# Future Version Wishlist

# Version 7.3.5

- 2026-12-30
- In .pdf journal mode, a table made with flextable, gt, kableExtra or tinytable that is wider than its column spans both columns, without `apa-twocolumn: true`; it had been printed over the next column. One only a little too wide is scaled down to its column, and one wider than the page is scaled down to the page, where it had run past the right margin.
- In .pdf and Typst journal mode, tables and figures still waiting for a page are placed before an appendix begins; an article with many tables and little text could have its appendix ahead of most of them.
- On macOS and Linux, two or more .docx documents rendered at the same time no longer have a small chance of taking each other’s fonts, page settings or running head.

# Version 7.3.4

- 2026-12-30
- New page, [A Guide for AI Assistants](ai-guide.llms.md): a short page to give an AI assistant that is helping you write with apaquarto, with a complete document to start from, mistakes that are easy to make, and what to leave to the author. The website also has a plain-text index, [llms.txt](https://wjschne.github.io/apaquarto/llms.txt), and a Markdown copy of each page.
- A document that is not in an apaquarto format and lists the caption filters itself needs `apacaptionmark.lua`, at `post-quarto`, as well as `apacaption.lua`. This has been so since 7.3.3; without it, a figure or table’s number and title are left together on one line in .html and .docx.
- In .pdf outside journal mode, a table’s number and title move to the next page with the table when its headings take several lines, as with two heading rows or headings that wrap; they had been left alone at the bottom of the page.
- In .docx, the page number on a landscape page stands at the page’s right margin; it had been 2.5 inches short of it.
- In .docx, a landscape page that starts with a figure or table, and the page after one, start at the top; each had started with a blank line.
- In .html, a landscape section runs on over the right margin, so a wide table is seen whole when the window has room for it, and a table that has to be scrolled is shaded on the side with more to see.
- In .pdf journal mode, a table or figure in one column is no longer printed over a table that spans both columns, or past the foot of the page, when the two do not fit one page; one of them waits for a page with room.

# Version 7.3.3

- 2026-12-25
- In .html and .docx, a figure or table’s number stands on its own line above its caption, in APA style, when `crossref: title-delim` is not a colon; the two had been left together on one line, and an appendix figure had lost its letter.
- A .pdf table taller than a page inside a LaTeX `center`, `flushleft` or `flushright` environment continues on the next page with its headings repeated; it had lost its last rows.

# Version 7.3.2

- 2026-12-23
- In journal mode, a .pdf table taller than a page made with kableExtra’s `footnote(threeparttable = TRUE)` continues on the next page with its notes under its last rows; it had lost its last rows and its notes.
- In journal mode, a .pdf with a kableExtra `longtable` that has such notes renders; it had stopped with an error.
- In every other mode, a .pdf table taller than a page made with gt, tinytable or kableExtra continues on the next page with its headings repeated; it had lost its last rows without a warning.
- Outside journal mode, a .pdf table made with gt, tinytable or kableExtra is no longer indented, stands clear of its title and note, and stays on the same page as its title.
- Outside journal mode, a .pdf names a table taller than a page that it cannot divide in a warning, as journal mode does; its last rows had been lost without one.
- In a .pdf, the footnote of a tall tinytable table stays with its last row; it could go to the next page alone.

# Version 7.3.1

- 2026-12-23
- In journal mode, a .pdf table taller than a page made with gt, tinytable or kableExtra continues on the next page with its headings repeated; it had lost its last rows.
- In journal mode, a .pdf table that fits a page but not the shorter columns under the article’s title goes to the next page; it had run over the foot of the first.
- In journal mode, the `apa-note` under a .pdf table made with tinytable or kableExtra is at the left; it had been centered.

# Version 7.3.0

- 2026-12-23
- In typst `continued-titles` works for tables made with flextable and tinytable, so in a dissertation their later pages are titled *Table 1 (continued)* too.
- In journal mode, a .pdf or typst table taller than a page with a cell spanning several rows continues on the next page, as does a flextable in .pdf; each had lost its last rows.
- In a typst journal article a figure or flextable from a code chunk with an `apa-note` keeps its place straight after a figure or table that spans both columns; it had been set across both columns too, or lost.
- In typst the rule at the foot of a table runs under a merged cell in its last rows; it had stopped short of it.
- In journal mode, a .pdf with a kableExtra `longtable` whose header repeats renders; it had stopped with an error.

# Version 7.2.2

- 2026-12-22
- In journal mode, a .pdf or typst table taller than a page continues on the next page with its headings repeated; it had lost its last rows.
- In journal mode, a table that cannot be divided this way, such as one with a cell spanning several rows, is named in a warning.
- A typst journal article with `apa-twocolumn: true` on a figure or table in a landscape section renders; it had stopped with an error.

# Version 7.2.1

- 2026-12-22
- In .pdf and typst a table of 15 rows or fewer that is too tall to share a page with its title breaks over pages; its last rows had run off the foot of the page, or its title had been left on a page by itself.

# Version 7.2.0

- 2026-12-22
- In .docx, .pdf and typst a dissertation’s table that runs onto another page is titled *Table 1 (continued)* there, and `continued-titles: true` does the same in manuscripts and student papers. Thanks [Davood Tofighi](https://github.com/Data-Wise) for suggesting it for manuscripts!
- With `mask: true` words marked in the text, as in `[Temple University]{.masked}`, print as *\[masked\]* in every format, headings, captions, notes and image descriptions included.
- In typst the title of a long table with an `apa-note` stays with its table; it had been left on a page by itself.

# Version 7.1.1

- 2026-12-22
- Two documents rendered to .docx at the same time in one project each keep their own page size, margins, fonts and running head; one had come out with the other’s.
- In every format, math with braces in it, such as `$a_{1}$`, is set as math in the `apa-note` of a markdown table; it had been printed as its source, and a fraction had stopped the .pdf. Thanks [Davood Tofighi](https://github.com/Data-Wise)!
- In every format `keywords` written as one string, `keywords: "One, two"`, has a space after its label. Thanks [Davood Tofighi](https://github.com/Data-Wise)!
- In .pdf manuscripts, student papers, document mode and dissertations `fontsize: 11pt` and `fontsize: 10pt` are followed; the text had stayed at 12pt. Thanks [Davood Tofighi](https://github.com/Data-Wise)!
- In .docx a list written without blank lines between its items is double spaced, as in .pdf and typst; it had been single spaced. Thanks [Davood Tofighi](https://github.com/Data-Wise)!
- With `mask: true` the authors are left out of the file’s metadata in every format; the .pdf’s properties and the .html’s head had named them.
- With `mask: true` a work in `masked-citations` is masked in an `apa-note` too, in every format; it had been cited by name there and listed in the references.
- In every format `nocite: "@*"` no longer adds a “Masked Author” entry to the references of a paper that is not masked.
- With `mask: true` a paper that prints `supplemental-materials` gives a warning, since the link may say who the authors are. Thanks [Dominique Makowski](https://github.com/DominiqueMakowski)!
- In every format an author note field written as a block of text, such as `gratitude: |`, is printed; it had taken its whole paragraph of the author note away with it, without a warning. Thanks [Dominique Makowski](https://github.com/DominiqueMakowski)!
- A project made with `quarto use template wjschne/apaquarto` no longer gets a stray `example-html.html`.

# Version 7.1.0

- 2026-12-14
- A student paper (`documentmode: stu`) leaves out the author note in every format, as APA’s student papers do; set `suppress-author-note: false` to keep it.
- In every format, `suppress-author-note: true` leaves out the whole author note; the ORCID lines, CRediT statement and correspondence paragraph had still been printed without its heading.
- In .pdf document mode (`documentmode: doc`) the paper is set as typst sets it, a continuous article with the title, inset abstract and author note on the first page and the page number at the foot; it had been set as a manuscript without page breaks.
- In .pdf a displayed equation stands a line from the text above and below it in every mode, as in typst; it had stood two lines down.
- In typst, a paper whose body has no `#` heading keeps its title, Author Note and Abstract headings, which had been printed as plain text, and its `##` headings stay level 2, as in the other formats, rather than being promoted to level 1.
- In .pdf manuscripts and student papers, a block quotation stands a line from the text above and below it, as in typst; it had stood about half a line further.
- In typst document mode, a block quotation, a displayed equation, a list and each reference entry stand a line from the text around them, as in the .pdf; they had stood 16pt off, short of the 22pt line.
- In .pdf, a bulleted or numbered list stands a line from the text above and below it and its items a line apart, in every mode, as in typst; the list had stood about half a line further off, and a loose list’s items too.
- In .pdf, typst and .html, a list is indented as a word processor’s list function indents it, as APA asks and as the .docx already did: the bullet or number a quarter inch in and the text half an inch, each level nested half an inch further.
- In .pdf a displayed equation taller than a line, such as a fraction over a sum, stands as clear of the text above and below it as a short one, as in typst; it had stood only a point from the text.

# Version 7.0.5

- 2026-12-08
- In every format `ref-hyperlink: "false"` and `meta-analysis: "false"`, written in quotes, turn the option off as `false` does; they had been read as on, leaving appendix and float references as links and printing the sentence about references marked with an asterisk.

# Version 7.0.4

- 2026-12-06
- In .docx a picture given no size on a landscape page is made short enough for the page to hold it with its title, caption and note; it had been as wide as the upright page, and its note, or the picture itself, ran onto the next page.
- [\#178](https://github.com/wjschne/apaquarto/issues/178) In typst an image figure given both `fig-alt` and `apa-note` prints its note once; under Quarto 1.11 the note was printed a second time after the figure.

# Version 7.0.3

- 2026-12-05
- In .pdf journal mode a table too wide for its column spans both columns, and one too wide even for the page is scaled down to fit it; a table had run past its column, or broken its words to fit inside it.
- In typst journal mode tables are fitted to the page the same way; a table too wide for its column had kept to it, its cells running over one another.
- In .docx a numbered equation is centred with its number flush right on the same line, as in .pdf and typst; the number had been set inside the equation, a short gap after it.
- Tables and figures in a [landscape](https://quarto.org/docs/authoring/article-layout.html#landscape-mode) div are set on turned pages in every format: journal mode sets those pages in one column, and in .docx the pages before and on them keep the running head and page numbers and are the document’s paper size rather than A4.
- In .pdf a table or figure set in the text no longer leaves a blank page before it when the text above it has just filled a page.
- In .docx two renders at once no longer stop with a “Data.Binary.Get” error from finding the reference document half written.

# Version 7.0.2

- 2026-12-04
- In thesis mode no logo is drawn, so a `_brand.yml` logo no longer appears behind every page in typst.
- In thesis mode each member of the examining committee on the title page is a paragraph with a hanging indent, so a long entry turns under itself, in .pdf, typst, .docx and .html.
- [\#157](https://github.com/wjschne/apaquarto/issues/157) In .pdf the title and authors are written into the file’s metadata, so `pdf-standard: ua-2` no longer fails for a missing `dc:title`.
- [\#157](https://github.com/wjschne/apaquarto/issues/157) In .pdf a character missing from the text face, such as a check mark, is taken from Latin Modern Math or DejaVu Sans, so the file holds no `.notdef` glyph for `pdf-standard: ua-2` to refuse.
- [\#173](https://github.com/wjschne/apaquarto/issues/173) In .html, a note written by the `apanote` filter in a document outside the apaquarto formats is followed by a blank line, as in .docx and .pdf.
- In .docx a table laid out in panels sets its panels side by side in one grid; every panel after the first was set under the grid.
- In .docx a figure or table followed directly by another stands one blank line from it, not two.
- A table’s top rule stands the same distance under its caption in .pdf, typst and .docx; .docx had six points more, and the .pdf’s distance stretched with the page.
- A table’s rows are spaced alike in every format, double by default (single in journal and doc modes), and the new `table-spacing` option sets them single, one-and-a-half or double spaced.
- `table-spacing` can be given to one table, as a chunk option or on a markdown table’s caption, to space it apart from the document’s other tables; given to a flextable or other package’s table, which sets its own spacing, it warns that it has no effect.
- In typst a cell that wraps in a flextable or other package’s table is single spaced, as in .docx and .html, where it had taken the document’s table spacing.
- In typst a long table breaks over pages, between its rows, as in .pdf; every table had been held whole, so a long one went to the next page without its title, and one taller than a page ran off its foot.
- In typst a table’s rules stand as far from its text as booktabs sets them in .pdf, where they had stood as close as the next row, and a table without a header row no longer has a rule over its second row.
- In typst a table’s rules are as heavy as in .pdf, about a point above and below the table and 0.6 points under its header, where all three had been half a point.
- A table’s or figure’s note stands the same distance under it in .pdf, typst and .docx; .docx had 10 points less, and in .pdf it varied by a point or two with the table’s columns and the caption’s letters.
- In .docx and typst a table’s header cells sit at the foot of their row and its body cells at the top of theirs, as in .pdf; .docx had centred every cell in its row, and typst had set the header cells at the top.
- A figure’s picture stands the same distance under its caption in .pdf, typst and .docx; .docx had six points more, and in .pdf a caption ending in a line with a descender stood two points further off.
- In .docx a table column too narrow for its longest word is widened, so that Word no longer breaks a short heading such as “Num” across two lines.
- In .docx a heading or list that directly follows a table without a note stands a blank line below it, where it had no space above it at all.
- [\#172](https://github.com/wjschne/apaquarto/pull/172) In .pdf a ragged-right line ends short rather than in a hyphenated word, as APA asks.
- [\#176](https://github.com/wjschne/apaquarto/pull/176) In .pdf a link to a table or figure in an appendix (Table A2) goes to that float, not to the body’s float with the same number (Table 2).
- In a dissertation every kind of link is black unless the document names a colour for it.
- In a dissertation a block quotation is indented half an inch on the right as well as the left, as the Graduate School asks.
- In a dissertation the examining committee stands at the foot of the title page however many members it names, and a long committee no longer runs onto the next page.
- In a dissertation’s contents a title too long for one line turns over before the column of page numbers, the labels CHAPTER and APPENDICES stand apart from the entries above them, and in .docx every entry’s page number is flush right however deeply the entry is indented.
- In a dissertation the copyright notice is set as a centred block, with its reservation of rights under a rule.
- In typst a markdown table with an identifier in its caption no longer stops the render under the Quarto 1.12 pre-release with a label that “occurs multiple times in the document”.
- In .docx the links and page numbers of the table of contents, the lists of figures and tables, a dissertation’s contents, and links to run-in headings find their headings under the Quarto 1.12 pre-release, whose pandoc names Word bookmarks differently.

# Version 7.0.1

- 2026-10-07
- Outside journal mode a figure or table stands a double-spaced blank line clear of the text above and below it, in .pdf, typst, .docx and .html alike, as APA asks.
- In .pdf a table is set flush left, as in the other formats, rather than centred.
- In .pdf a table’s note is set on the line under the table, not a line and a half below it.
- In .pdf a short markdown or kable table is no longer broken across two pages; it moves to the next page whole with its title.
- [\#171](https://github.com/wjschne/apaquarto/issues/171) A figure whose note is too long for the rest of its page no longer has the end of the note cut off at the foot of the page in .pdf and typst; the note runs on to the next page.
- In typst a figure’s `apa-note` given on its image or on a code chunk is written inside the figure, so a page break no longer parts the two.
- In .pdf a heading no longer has a blank line above it; like typst, and as APA asks, it takes one line in the spacing of the text around it.
- In typst a dissertation is double spaced at 24pt, and its block quotations and reference entries single spaced at 14pt, as in the .pdf; they were 26pt and 16pt.
- In a dissertation a block quotation stands a double space from the body above and below it in the .pdf, and is no longer indented on the right in the .docx.

# Version 7.0.0

- 2026-10-06
- `documentmode: thesis` sets a Temple University dissertation or thesis, so far the title page, the copyright page, the abstract, the dedication, the acknowledgments, the table of contents, a list for every kind of float the document holds, and the page numbering: the title in capitals in an inverted pyramid apaquarto works out for you, the front matter in lower-case roman with the title page counted but unnumbered, the body beginning again at 1, and the margins the Graduate School asks for, in all four formats.
- A float a document declares for itself under `crossref.custom` — an Illustration is the one apaquarto ships — is set the way a figure is, with its number on a line of its own and its caption under it, in all four formats.
- The `apa-note` of such a float is written and styled the way a figure’s is.
- Such a float in an appendix is numbered with the appendix letter (Illustration A1), in its caption and in references to it, and moves to the end with the figures when `floatsintext: false`.
- The `apa-note` of a plain markdown table keeps its emphasis, bold and code in .html, .docx and .pdf, as it already did in typst.
- `ref-hyperlink: false` applies to references to appendices as well.
- A document with cross-references but no citations no longer gets stray reference-list spacing in typst.
- `numbered-lines` is read the same way in .docx as in .pdf and typst: anything but `false` turns it on.
- In typst, a paper whose title begins with the word “Appendix” no longer numbers the figures in its body as though they were in an appendix.
- In .html and .docx a figure’s or table’s note is written inside the float, as it already was in .pdf and typst, so the two always travel together.
- A figure with sub-figures and no layout no longer prints its note twice in .html and .docx.
- In .docx a panel’s own note is centred under its panel (the SubPanelNote style), as in .html.
- A title that ends in emphasis or code, with a subtitle, no longer stops the render.
- `blank-lines-above-title` is honoured, and a `blank-lines-above-author-note` that is not a number falls back to 2 with a warning instead of stopping the render.
- In .docx a level-four or level-five heading keeps its italics and bold, and a cross-reference to it links to it rather than printing `?@sec-`.
- Appendices written the older way (`# Appendix A` over a title of its own) are lettered once, so their figures and tables are A1, B1, and “Appendix A” is no longer printed twice.
- In .pdf `suppress-short-title` leaves the running head empty, as it does in .docx and typst.
- A note on a plain div is no longer lost when a figure or table carries a note with the same words.
- In typst journal mode a note written under a plain div, a markdown image or a code-chunk table is no longer indented.
- The table of contents and the lists of figures and tables take their headings from the document’s language, and an Illustration is listed with the figures in .docx and typst as it is in .pdf.
- In .pdf journal mode the ORCID lines of the author note are set flush left and unjustified, as they are in typst.
- `margin` sets the margins in every mode of the .pdf, the .docx and typst alike, with typst’s keys (`x`, `y`, `left`, `right`, `top`, `bottom`); in the .pdf `geometry` still works and wins where both name a side.
- The word count’s label takes `title-word-count` from the `language` field, as documented; it had always read *Word Count*.
- apaquarto reads Quarto’s `section-title-appendices` (it had spelled it `section-title-appendixes`, which still works), and a dissertation’s contents labels its appendices with it.
- The heading of a dissertation’s list of tables is named by `thesis-list-of-tables`, after the `list-of-tables` field, and every word of the front matter is listed on the options page.
- In typst the space between paragraphs is the line spacing (`leading`), so a manuscript is evenly double spaced and a journal article’s paragraphs are no longer set apart by extra space.
- In journal mode, .pdf and typst alike, level one to three headings are set the way the Journal of Educational Psychology sets them: a point larger than the body, with 26pt from the line above and 18pt to the line below.
- A typst manuscript is double spaced at 24pt, as the .pdf is; it was 26pt.
- A block quotation is indented on the left only, in every format and mode: half an inch, and 16pt in journal mode as the APA journals set one.
- In typst journal mode the first paragraph of a block quotation with a second paragraph or an attribution is no longer indented.
- In typst the first paragraph after a heading is spaced like any other in every mode; in document mode it had been 4pt too close.
- A block quotation whose last paragraph begins with an em dash (`---`) ends with an attribution, set against the quotation’s right edge a line below it in every format.
- In a dissertation the document’s own margins reach the front matter as well as the body, and `thesis: title-margin` sets the title page’s.
- [\#170](https://github.com/wjschne/apaquarto/issues/170) In .pdf a table’s title and caption are no longer left alone at the foot of a page with the table on the next.
- [\#168](https://github.com/wjschne/apaquarto/issues/168) In .docx a captioned markdown table keeps the APA rules of the reference document’s Table style; it had been set with none.
- [\#169](https://github.com/wjschne/apaquarto/issues/169) In .pdf the `apa-note` of a figure drawn by a code chunk is written inside the figure, so a page break or a floating figure no longer parts the two.

# Version 6.0.1

- 2026-09-26
- [\#166](https://github.com/wjschne/apaquarto/issues/166) `documentmode: stu` puts the course, the instructor and the due date on the title page, and drops the running head, in .pdf, .docx and .html as well as typst.
- In apaquarto-pdf each appendix begins a page of its own again, as it does in .docx and typst. The apa7 class had been opening the page, and 6.0.0 stopped building the pdf with that class without taking the work over, so an appendix ran on from whatever came before it. An appendix written the older way — `# Appendix A` over a title of its own — no longer leaves a blank page before it, which it had been doing in .docx.
- In apaquarto-typst, `documentmode: doc` numbers its pages again. The layout told the page it had no footer, which stopped the number it had asked for from being drawn at all.
- Made both journal modes (apauarto-pdf and apaquarto-typst) fully justified in their body text but not in markdown table text.
- Added support for list of tables and list of figures in .docx, .typst, and .pdf.
- Table of contents for .docx can be added setting `list-of-contents: true`. A message letting the user know how to update the page fields is displayed.
- `list-of-contents: true` gives a table of contents in every format: typst and the .pdf build one of their own, .docx is built by hand, and .html lists the headings as links, since it has no pages to number.
- In .html a contents is added only when Quarto’s own is not already in the margin, so `toc: false` is needed alongside `list-of-contents: true` there. A list of figures or of tables is not built for .html at all, which has no pages to find.
- An entry in any of the lists reads `Figure 1. The Figure Caption`, in .docx, typst and .pdf alike.
- The apa7 class options `donotrepeattitle`, `draftfirst`, `draftall` and `nocorrespondence` have done nothing since 6.0.0, when the .pdf stopped using that class. `suppress-title-introduction` and `suppress-corresponding-paragraph` do the first and the last of them, in every format.
- Footnotes in .docx are single spaced, as recommended at [apastyle.apa.org](https://apastyle.apa.org/style-grammar-guidelines/paper-format/line-spacing)
- Every format is responsive to Quarto’s `linkcolor`, `filecolor`, `citecolor`, `urlcolor` and `toccolor`, journal mode included, and `xcolor`’s table resolves a color’s name so that `green` is the same green in all four.

# Version 6.0.0

- 2026-09-12
- apaquarto-pdf is no longer built with the apa7 class (credit to Claude).
- `numbered-lines` numbers the lines in apaquarto-pdf and in apaquarto-typst, in every document mode. The typst numbers are set in DejaVu Sans Mono, which is the one sans face typst bundles. It is possible to name a different font for the line numbers via the `linenumber-font` option (credit to Claude).
- A heading reading *Introduction* at the start of the body is taken out. APA does not label the introduction — the title of the paper stands at the top of the first page of text and the introduction runs on underneath it — so such a heading is a style error, and an easy one to make now that the abstract can be written as a section, since something has to mark where the abstract ends. Only the first heading of the body, and only at level one: a heading of that name inside an appendix is left alone, as is one at any other level. The word is `section-title-introduction` in the `language` field. Set `keep-introduction-heading: true` to keep it (credit to Claude).
- The abstract and the impact statement can be written in the document, as sections, instead of in the yaml. A heading called Abstract or Impact Statement is taken out of the body and its text is set on the title page exactly as a yaml field would have been. A long abstract is awkward to write in yaml — quoted or indented under a block scalar, stopped by an apostrophe in the wrong place, and left out of the spell check and the word count that the rest of the prose gets. The section is found by its identifier, so `# Abstract` needs nothing added to it, and by its heading text against `section-title-abstract` and `title-impact-statement`, so a document written in another language is matched too. Written in both places, the section is used and the render says so. This follows [pandoc-ext/abstract-section](https://github.com/pandoc-ext/abstract-section), which does the same for the abstract alone. While it was being added, an impact statement of more than one paragraph was found to render as nothing in every format, and an abstract of more than one paragraph to work only when written as a yaml line block; both shapes are read now (credit to Claude).
- An `apa-note` on a panel written as a plain markdown image is printed, in .html, .docx, typst and apaquarto-pdf. Such a panel is neither a float nor a cell — it keeps the note on the image itself, and nothing looked there — so the panel labels came out right and both panel notes were dropped. In typst the note of the first panel then reappeared on its own after the whole figure, because `apanote.lua` lifts an image’s note onto the div around it and for a panel that div is the scaffold Quarto wraps the whole grid in. The note is now lifted onto the panel, which is the shape the rest of apaquarto already reads, and the panel’s caption follows its **Panel A** label rather than sitting under the picture as a figure caption of its own (credit to Claude).
- apaquarto requires Quarto 1.9 or greater.
- `quarto add wjschne/apaquarto` fails with a message that says what is wrong, rather than with a page of YAML validation errors (credit to Claude).
- The note of a panel in a multipanel figure is given a SubPanelNote style rather than FigureNote, so that it can be centred under the panel it belongs to while the note of the whole figure stays flush left under the whole figure. A panel is told from a table or a figure holding one thing by the layout the float asks for, so a table’s own note keeps FigureNote (credit to Claude).
- In .docx a multipanel figure is set the APA way: its number and title above the figure rather than after it, no rule drawn under the panels or the note, the note of the whole figure in the FigureNote style below the panels, and each panel’s caption above its panel. Word has no way of putting panels side by side except a table, and the table was taking the reference document’s Table style, whose bottom rule belongs to APA tables and to no figure; it is given a FigureLayout style of its own now. A panel’s caption is written as Word markup so that it can go above the picture, which pandoc will not do on its own (credit to Claude).
- In apaquarto-pdf the panels of a multipanel figure are set side by side rather than one under the other, and their captions and notes take the document’s line spacing. Quarto builds a figure environment for every panel, which inside apaquarto’s own figure is a figure within a figure and is set one under the other whatever the layout asked for, so the row is built here out of minipages. A minipage works its baseline skip out from the font as it stands, which left the captions and notes single spaced in a document set double (credit to Claude).
- The panels of a multipanel figure are labelled the APA way — **Panel A**, **Panel B**, with the panel’s own caption after the label — in .html, .docx, typst and apaquarto-pdf. Quarto labelled a panel that had a label of its own “(A)” and left a panel written as a plain code chunk unlabelled altogether; both are relabelled now, and the count Quarto puts its “(A)” in front of is taken away so that it does not label them twice. A reference to a panel still reads Figure 1B. The word is `figure-panel` in the `language` field. (credit to Claude).
- In typst, the `apa-note` of a multipanel figure runs the full width of the figure, and the panels are labelled the APA way: **Panel A**, **Panel B**, above each panel, with the panel’s own caption after the label. Quarto built the grid out of everything the float held, one cell per block, so a note left inside it was only as wide as a column. It could not be widened from outside either: an explicit layout matrix, which is how the full-width row is arranged for .html and .pdf, makes Quarto’s typst writer drop the figure; a note returned beside the float loses the label and typst stops with `label <fig-x> does not exist in the document`; and `grid.cell(colspan:)` counts only as a direct child of the grid. So apaquarto writes the grid itself for typst, which is also why the panel labels are now its own. The word is `figure-panel` in the `language` field (credit to Claude).
- An `apa-note` on a multipanel figure is written in every format. A layout was only recognised as one when its panels carried labels of their own, so a figure whose panels are plain code chunks — a `fig-cap` and no `label` — lost its note in .html, .docx and .pdf, and brought the typst render down altogether with `Block, list of Blocks, or compatible element expected`. The layout attributes are now read alongside the label mark; typst no longer chokes on a float whose content is a list of panels rather than a single block; and in .docx the note follows the float rather than going inside it, since Word takes only as many cells as the layout asked for and dropped the note otherwise (credit to Claude).
- [\#162](https://github.com/wjschne/apaquarto/pull/162) `documentmode` now works in apaquarto-typst, with all four modes: `man`, `jou` (two columns, with column-spanning floats), `doc`, and `stu`. `documentmode` now accepts the modes spelled out in full, in both apaquarto-pdf and apaquarto-typst: `journal`, `manuscript`, `document`, and `student` are aliases for `jou`, `man`, `doc`, and `stu`. Thanks [David Hagmann](https://github.com/wjschne/apaquarto/pull/162)
- apaquarto-typst draws R figures with svglite, as apaquarto-html already did (credit to Claude).
- In a manuscript project, a figure’s note is written under the figure and above the “Source:” link that the notebook view puts beneath it, rather than under the link. The note now goes inside the cell instead of after it, which settles the order for both ways Quarto writes that link: as a block at the foot of the cell in .docx and .pdf, and as an anchor appended to the cell’s HTML after the filters have run (credit to Claude).
- [\#158](https://github.com/wjschne/apaquarto/issues/158) The `apa-note` of a figure embedded from a notebook is written in the article (credit to Claude).
- [\#158](https://github.com/wjschne/apaquarto/issues/158) `apa-note` can be used in a document that is not in an apaquarto format. Adding `filters:` with `quarto` and then `apanote` under it to an ordinary document brings in the filters that read a note and write it below its figure or table, and nothing else of apaquarto — no title page, no APA headings, no stylesheet. `apanote` is a small companion extension that installs alongside apaquarto and names a few of its filters, so `quarto add wjschne/apaquarto` brings both. In .html, revealjs and .docx it writes the note of a figure, of a table, and of each panel of a figure laid out in panels; the note belonging to such a figure as a whole is written later in the render than `apanote` is able to name, so that one does not arrive. In typst it covers a figure only. .pdf still needs `apaquarto-pdf`, whose notes are built by the LaTeX template. All of them work in full in apaquarto’s own formats. A document in an apaquarto format that names the filters as well now prints each note once rather than twice (credit to Claude).
- A `bibliography` or `csl` field left without a file name no longer stops the render with `File not found in resource path`. Pandoc reads an empty value as the name of a file to open, and the traceback pointed at `citeprocr.lua`, so a typo in the YAML looked like a fault in apaquarto — plain Quarto stops on the same document in the same way. An empty `bibliography` entry is now dropped, an empty `csl` falls back to apaquarto’s own `apa.csl`, and each says which field to look at (credit to Claude).
- Figure and table notes are built about ten times faster. The markdown of a note was read with `quarto.utils.string_to_inlines`, which runs Quarto’s whole AST normalization pipeline over the result and so costs about 9 ms per note whatever the note says — an empty one costs the same. Notes are now read with pandoc directly, which costs about a tenth of a millisecond and gives the same inlines, since Quarto reads a note with pandoc’s markdown reader too; a note carrying syntax Quarto adds on top of markdown, a shortcode or a fenced div, still takes the old path. On `example.qmd` this takes `apanote.lua` from 77 ms to 8 ms. Output is unchanged (credit to Claude).
- [\#163](https://github.com/wjschne/apaquarto/issues/163) The `apa-note` of a figure or table pulled in with `{{< embed other.qmd#fig-x >}}` is written out in .docx, .html and typst. Quarto has two ways of placing an embed: it either brings the cell across, note attribute and all, or it brings only the cell’s output — which is what a manuscript project does, the one that builds a notebook view and puts a “Source:” link under the embed. In the second, `apa-note` is a cell option Quarto knows nothing about and does not carry into the output it keeps, so the note was gone before any apaquarto filter ran and there was nothing left to print. The embed does record which notebook and which cell it came from, so the note is now read back out of the notebook itself. Works for a notebook written as .qmd or as .ipynb. .pdf was never affected.
- [\#163](https://github.com/wjschne/apaquarto/issues/163) A figure or table pulled in with `{{< embed other.qmd#fig-x >}}` is styled in .docx as one that has a note, when it has one. An embed wraps the cell in a div of its own, which put the `apa-note` a level deeper than the style was looked for, so an embedded figure with a note was given the style for a figure without one: 12 points of space under the figure, and no `keepNext` holding the note on the page with it, which let Word break between a figure and its note and leave the note stranded at the top of the next page. The note itself was always written; where it landed is what changes. The paragraph after such a figure is no longer given the extra space that belongs after a figure with no note.
- [\#164](https://github.com/wjschne/apaquarto/issues/164) A .pdf no longer fails to build on a table whose first cell opens with a parenthesis, such as the term name `(Intercept)` that model summaries produce. booktabs’ rules take an optional trim argument written `\midrule(rl)` and look for it by peeking at the character after the rule; inside a longtable that peek read the `(` as the start of a trim spec, tried to parse the letters of `Intercept` as trim sides, and brought the build down with “Undefined control sequence”. `\@BLTrule` is given an empty trim spec of its own so that it stops peeking, which costs the trim argument inside longtables and nothing else. Pandoc’s own tables were never affected, since pandoc writes `\noalign{}` after every rule; a table written as latex, such as `kable(format = "latex", booktabs = TRUE, longtable = TRUE)`, was. Traced and fixed by [112345brian](https://github.com/wjschne/apaquarto/issues/164).
- The typst jou masthead follows the journals: the journal’s name at the right of the page with its logo opposite, a rule under both, and the issue at the right beneath it with the copyright at the left, after the Journal of Educational Psychology. `journal` takes `logo`, `year`, `issue`, `pages`, `url`, `issn`, `copyrightnotice` and `copyrighttext` alongside `title` and `volume`, with `logo: default` giving the apaquarto logo that the extension ships with, and assembles the issue line out of `year`, `volume`, `issue` and `pages` rather than leaving it to be written by hand. A `volume` given on its own is still printed exactly as it was written, so a document that carries the whole line there is unchanged. Any of the fields may be written at the top level instead of under `journal`. The words “Vol.” and “No.” are `journal-volume` and `journal-issue` in the `language` field.
- apaquarto-pdf composes the journal’s issue line out of the same `year`, `volume`, `issue` and `pages` the typst masthead uses, so the two formats print the same line.
- [\#149](https://github.com/wjschne/apaquarto/issues/149) Cross-referenced code listings are set flush left in .docx rather than centered.
- New `author-note-columns` option for apaquarto-typst. `1` keeps the author note in one column however long it runs, `2` sends it across the foot of the page however short it is, and `auto`, the default, decides by the length of the note. Journal mode only; the other document modes do not float the author note.
- [\#104](https://github.com/wjschne/apaquarto/issues/104) `numbered-lines: true` no longer takes the running head out of a .docx. Line numbering is now written into the reference document’s own section properties, next to the page size, so the running head, the margins and the numbered lines all belong to one section.
- [\#104](https://github.com/wjschne/apaquarto/issues/104) The running head is written into the .docx header as text, so it shows in viewers that do not resolve data bindings.
- [\#160](https://github.com/wjschne/apaquarto/pull/160) Fixed apaquarto-pdf crashing on a subfigure layout whose panels carry an `apa-note` (“Block, list of Blocks, or compatible element expected, got table”). A sub-figure is no longer wrapped in a `figure` environment of its own, which latex does not allow inside another one, and the outer float splices its content as `Blocks` rather than nesting a list where a single block was expected. Thanks [David Hagmann](https://github.com/wjschne/apaquarto/pull/160).
- A subfigure layout in .pdf keeps the grid `layout-ncol` asks for when its panels carry notes; the panels used to come out stacked one per row.
- A note on a subfigure layout div is printed once, below the grid, instead of once under every panel.
- A note belonging to a whole subfigure layout spans the full width of the figure in .pdf and .html instead of sitting in one column of the grid. The note is a cell of the layout like the panels are, so `floatwithsubfigure.lua` now writes the grid out as an explicit `layout` matrix with a full-width row at the end, padding a part-filled row with a blank cell so every panel keeps the width it had. Quarto’s typst writer reads `layout-ncol` and falls back to a single column for a matrix, so typst and .docx are left as they were.
- A subfigure layout with no caption text of its own is numbered in .pdf and can be cross-referenced. Quarto writes no `\caption` for such a float, and the `\label` goes with it, so the figure came out unnumbered and every reference to it rendered as “Figure ??”.
- apaquarto-html no longer builds standalone preview pages for documents pulled in with `{{< embed >}}`. Quarto resolved this format’s theme against its temporary embed directory rather than the project, so every render with an embed warned `Theme file not found` and produced a preview page with none of the apaquarto styling. The embedded figure or table itself was never affected. Set `notebook-view: true` to get the “Source:” link and its preview page back.
- `mainfont`, `monofont`, and `papersize` now work with docx via the `docxreferencedoc.lua` filter (credit to Claude)
- Fixed .docx 4th and 5th level headers with ampersands (credit to Claude).
- apaquarto-pdf uses lualatex (the new Quarto default engine).
- [\#157](https://github.com/wjschne/apaquarto/issues/157) Because of the switch to the lualatex engine, users can specify screen reader accessibility via [`pdf-standard: ua-2`](https://quarto.org/docs/output-formats/pdf-basics.html#pdf-accessibility-standards) in their apaquarto-pdf options. Unfortunately, flextable tables are not yet ua-2 compliant and will result in a compilation error if ua-2 standards are enforced. Thanks [Issac Petersen](https://github.com/wjschne/apaquarto/issues/157)
- Make tinytable output left-aligned by default.
- Typst documents with citations no longer fail on a bibliography style path that Typst cannot resolve.
- `floatsintext: false` is no longer ignored.
- Plain markdown table captions now accept a full attribute block, not just `{#tbl-...}`.
- In jou mode, appendices run continuously instead of each starting on a new page.
- Fixed table notes appearing twice in typst jou mode.
- In typst jou mode, every body paragraph is now indented, including the one that opens a section, and appendix paragraphs use the same indent as the body. References take a hanging indent the size of the body indent rather than the manuscript’s half inch, and the ORCID lines of the author note are set flush left and unindented. Figure and table captions stay flush left.
- Fixed the body first-line indent being reset to the manuscript’s half inch after a reference list or a figure or table note in the typst jou and doc modes, which use a smaller indent.
- Typst jou mode now follows apa7’s journal masthead closely: 0.75 inch margins and 10 point body text, against the 12 point the other modes use; 11 point section headings with 9 points of space above and below them; a `\LARGE` roman (not bold) title; a byline larger than the affiliations below it, the two single spaced; an ORCID icon sized to the cap height of the text beside it, so it no longer stretches the line it sits on; no heading above the abstract; the abstract and impact statement set smaller and in a narrower block, as apa7 sets them in a 4.6875 inch parbox; and the author note at the foot of the first column under a rule, with no heading, its paragraphs indented and run on without extra space between them. Line spacing in jou mode was also about half again too large, because the `leading` the template asked for is the gap between lines in typst rather than the baseline-to-baseline distance; 10 point text now sits on the 12 point baseline apa7 uses.
- Fixed apaquarto-pdf hanging in `documentmode: jou`. This also appears to be the cause of the longstanding jou-mode bug in which sections of the document went missing.
- The journal name is now given as `journal: {title: "..."}`, because Quarto reserves `journal` as an object.
- New `supplemental-materials` option. Its value is printed on the line below the keywords, after an italicized *Supplemental materials:*, in every format and document mode. The prefix can be changed with `title-supplemental-materials` in the `language` field, and the line can be turned off with `suppress-supplemental-materials: true`.
- Fixed `apa-twocolumn` tables losing their two-column span in apaquarto-pdf jou mode, where they overprinted the column text beside them.

# Version 5.0.18

- 2026-03-25
- Multiple pull requests from [Michael Zehetleitner](https://github.com/michaelzehetleitner) to make the extension more robust.

# Version 5.0.17

- 2026-03-25
- [\#152](https://github.com/wjschne/apaquarto/issues/152) Fix .pdf longtable problem Thanks [drfurtado](https://github.com/drfurtado) for identifing the problem and [Michael Zehetleitner](https://github.com/michaelzehetleitner) posting a solution.
- Allow 4th and 5th level headings to end with an exclamation point (credit to Claude)
- Fixed minor coding bugs in Typst and Lua (credit to Claude)
- Fixed minor documentation errors (credit to Claude)

# Version 5.0.16

- 2026-03-25
- [\#152](https://github.com/wjschne/apaquarto/issues/152) Fix .pdf journal mode line numbers Thanks [Ana Neves](https://github.com/AnafNeves)

# Version 5.0.15

- 2026-03-11
- [\#150](https://github.com/wjschne/apaquarto/issues/150) Fix .pdf hanging indent for manuscript references. Thanks [Jillian Reynolds](https://github.com/jillianwreynolds)

# Version 5.0.14

- 2026-01-07
- [\#149](https://github.com/wjschne/apaquarto/issues/149) Make source code single spaced. Thanks [jgeller112](https://github.com/jgeller112)!

# Version 5.0.13

- 2025-11-19
- [\#143](https://github.com/wjschne/apaquarto/issues/143) Allow `fontsize` to be set for .pdf. Options are `10pt`, `11pt`, and `12pt`. Thanks [Matthew Warburton](https://github.com/mwarb) for bringing this to my attention.

# Version 5.0.12

- 2025-10-17
- [\#139](https://github.com/wjschne/apaquarto/issues/139) Fixed `apa-note` problem with Typst. Thanks [lalamilalami](https://github.com/lalamilalami), [jgeller112](https://github.com/jgeller112), and [RDutschke](https://github.com/RDutschke)!
- [\#142](https://github.com/wjschne/apaquarto/issues/142) Fixed bug where `apa-note` was sometimes being incorrectly interpreted as a list instead of a paragraph. Thanks [RDutschke](https://github.com/RDutschke)!

# Version 5.0.11

- 2025-08-21
- Added support for the `note` field for pdf in `stu` mode. Thanks [choc96208](https://github.com/choc96208)!

# Version 5.0.10

- 2025-08-18
- Fixed spelling errors and a minor bug

# Version 5.0.9

- 2025-08-16
- Fixed bug in citeprocr.lua to allow nocite field to be specified but empty

# Version 5.0.8

- 2025-08-13
- Fixed bug in nocite meta-analytic references with corporate authors.

# Version 5.0.7

- 2025-08-11
- [\#137](https://github.com/wjschne/apaquarto/issues/137) Fixed error for when user does not supply a document mode for apaquarto-pdf documents. Thanks [Clemens Brunner](https://github.com/cbrnr)!

# Version 5.0.6

- 2025-08-05
- added keep ampersands for narrative citations
- Inserts references if References Header and refs div are omitted

# Version 5.0.5

- 2025-08-02
- [136](https://github.com/wjschne/apaquarto/issues/136). Meta-analytic references incorrectly had asterisks if they were also cited in text. This problem is fixed. Also, if a reference header was omitted and there are references, one will added at the end. Thanks [lalamilalami](https://github.com/lalamilalami) for pointing out the problem!
- Paragraph indentation in pdf journal mode was fixed.

# Version 5.0.4

- 2025-06-26
- The `apa-note` code chunk can produce multiple paragraphs using yaml sequences.
- For .pdf and typst, the `first-page` option can set the first page to a different value.

# Version 5.0.3

- 2025-06-09
- [\#28](https://github.com/wjschne/apaquarto/issues/28). Allow section numbering with Quarto’s `number-section` (and `number-depth`) fields. Thanks [juho7](https://github.com/juho7) for the feature request and to [Ladislas Nalborczyk](https://github.com/lnalborczyk) for the solution to the longstanding problem.

# Version 5.0.2

- 2025-05-17
- [\#130](https://github.com/wjschne/apaquarto/issues/130). Implement word count feature. Thanks [k-jens](https://github.com/k-jens)

# Version 5.0.1

- 2025-05-11
- New style of [specifying appendices with the `#apx-` prefix](https://wjschne.github.io/apaquarto/writing.html#appendices).
- Older style of making appendices will still work but is deprecated.

# Version 5.0.0

- 2025-05-06
- [\#75](https://github.com/wjschne/apaquarto/issues/75) Set caption width for tables correctly so text fits in column in two-column mode. Thanks [Matti Vuorre](https://github.com/mvuorre)!

# Version 4.4.3

- 2025-05-05
- [\#129](https://github.com/wjschne/apaquarto/issues/129) Make it possible to cite appendices. Thanks [Robert Esposito](https://github.com/RobertEspo)!

# Version 4.4.2

- 2025-05-04
- Allow markdown formatting in `apa-note` for .pdf documents.

# Version 4.4.1

- 2025-05-03
- [\#128](https://github.com/wjschne/apaquarto/issues/128) Table and figure notes using `apa-note` now translate to the other languages in the .pdf format. Thanks [Guilherme Pinto](https://github.com/ggpinto)
- Fixed .html level 4 heading bolding problem.
- Upgraded to latest apa.csl format

# Version 4.4.0

- 2025-03-31
- [\#124](https://github.com/wjschne/apaquarto/issues/124) Cross-referencing now works for markdown tables outside of fenced divs. Thanks [Clemens Brunner](https://github.com/cbrnr)!
- [\#121](https://github.com/wjschne/apaquarto/issues/121) Adding support for subfigures. Thanks [Clemens Brunner](https://github.com/cbrnr) for the suggestion!

# Version 4.3.16

- 2025-03-30
- [\#71](https://github.com/wjschne/apaquarto/issues/71) Workaround implemented for getting .pdf to allow multi-page tables. Thanks [Florian Kohrt](https://github.com/fkohrt)!

# Version 4.3.15

- 2025-03-29
- [\#123](https://github.com/wjschne/apaquarto/issues/123) Fixed bug that omitted affiliations in docx, html, and typst output. Thanks [Stefany Coxe](https://github.com/stefanycoxe)!

# Version 4.3.14

- 2025-03-16)
- [\#120](https://github.com/wjschne/apaquarto/issues/120) When a table or figure reference is not found, a more informative error is displayed. Thanks [Steffen Aasen](https://github.com/a-asen)!

# Version 4.3.13

- 2025-03-15
- [\#118](https://github.com/wjschne/apaquarto/issues/118) Email in correspondence note is displayed as a link. HTML format has additional blank lines before and after Abstract. Thanks [Clemens Brunner](https://github.com/cbrnr)!
- [\#119](https://github.com/wjschne/apaquarto/issues/119) Allow use of `beforenotespace` code chunk option in .pdf `jou` mode. Thanks [Ovande Furtado](https://github.com/drfurtado)!

# Version 4.3.12

- 2025-03-07
- [\#116](https://github.com/wjschne/apaquarto/issues/116) Orcid links now work in all formats. Thanks [Clemens Brunner](https://github.com/cbrnr)!
- [\#113](https://github.com/wjschne/apaquarto/issues/113) The `blank-lines-above-author-note` should work when `author-note` is omitted. Thanks [Clemens Brunner](https://github.com/cbrnr)!

# Version 4.3.11

- 2025-03-06
- [\#113](https://github.com/wjschne/apaquarto/issues/113) Author note will show author correspondence information if author-note is absent. Thanks [Clemens Brunner](https://github.com/cbrnr)!
- [\#115](https://github.com/wjschne/apaquarto/issues/115) The `title-block-role-introduction` field now works in apaquarto-pdf. Thanks [Clemens Brunner](https://github.com/cbrnr)!
- [\#117](https://github.com/wjschne/apaquarto/issues/117) The `papersize` field now works in apaquarto-typst. Thanks [Clemens Brunner](https://github.com/cbrnr)!

# Version 4.3.10

- 2025-01-26
- [\#109](https://github.com/wjschne/apaquarto/pull/109) Make ORCID have https link instead of http. Thanks [Kilian Sander!](https://github.com/KilianSander)!
- [\#107](https://github.com/wjschne/apaquarto/issues/107) added table of contents, list of figures, and list of tables to apaquarto-typst. Thanks [bsgallih12](https://github.com/bsgallih12)!
- Implemented Impact Statement. Thanks [franfrutos](https://github.com/franfrutos)!

# Version 4.3.9

- 2024-12-14
- Removed an unnecessary keyword print command used to debug 4.3.8.
- Made html blockquote text the same color as body text.

# Version 4.3.8

- 2024-12-14
- [\#102](https://github.com/wjschne/apaquarto/issues/102) Let `keywords` field be a string instead of an array

# Version 4.3.7

- 2024-12-14
- [\#101](https://github.com/wjschne/apaquarto/issues/101) Removed indentation from .docx abstract’s first paragraph

# Version 4.3.6

- 2024-11-22
- [\#98](https://github.com/wjschne/apaquarto/issues/98) The `mainfont` option now works for apaquarto-html.

# Version 4.3.5

- 2024-11-22
- [\#97](https://github.com/wjschne/apaquarto/issues/97) Added a `draft-date` option.

# Version 4.3.4

- 2024-09-01
- [\#85](https://github.com/wjschne/apaquarto/issues/85) Fixed longtable counter problem.

# Version 4.3.3

- 2024-07-04
- Fixed `lang` option for abstract. Documented language options that are likely to be used in apaquarto.

# Version 4.3.2

- 2024-06-19
- [\#76](https://github.com/wjschne/apaquarto/issues/76) Fixed bug that failed to account for user-specified terms in `crossref`

# Version 4.3.1

- 2024-05-28
- [\#72](https://github.com/wjschne/apaquarto/issues/72) Fix bug while loading flextable in pdf.
- [\#73](https://github.com/wjschne/apaquarto/issues/73) Fix bug for figure labels with underscores in them.

# Version 4.3.0

- 2024-05-22
- [\#69](https://github.com/wjschne/apaquarto/issues/69) Allow users to set custom margins using Quarto’s `geometry` options.

# Version 4.2.0

- 2024-05-16
- [\#67](https://github.com/wjschne/apaquarto/issues/67) Setting `no-ampersand-parenthetical: true` will replace the ampersand in both parenthetical and narrative (in text) citations.
- Make `link-citations: true` the default. Can be set to `link-citations: false` in YAML.

# Version 4.1.0

- 2024-05-13
- [\#68](https://github.com/wjschne/apaquarto/issues/68) Enable selective suppression of most elements of the title page and abstract page.

# Version 4.0.3

- 2024-05-11
- For apaquarto-typst to run correctly, Quarto 1.5 or greater is required [\#54](https://github.com/wjschne/apaquarto/issues/54). An error message now prompts the user to update Typst.
- Fixed link-citations for pdf [\#64](https://github.com/wjschne/apaquarto/issues/64).
- Fixed rendering of stylized $\LaTeX$ symbol in docx.
- Updated to most recent version of [apa.cls](https://github.com/citation-style-language/styles/commit/fab696b6f365a770547df90b84a54691462b7c21)
- Enable codelisting [\#62](https://github.com/wjschne/apaquarto/issues/62)

# Version 4.0.2

- 2024-05-01
- For apaquarto-typst to run correctly, Typst version 0.11.0 or greater is required [\#54](https://github.com/wjschne/apaquarto/issues/54). An error message now prompts the user to update Typst.

# Version 4.0.1

- 2024-05-01
- Improvements for typst
  - Render LaTeX logo correctly
  - Implemented NoIndent feature for typst
  - Proper indenting for multi-paragraph abstracts
  - Fixed numbering of tables in appendices
  - Block quote indenting corrected
  - Color links blue
- Fixed bug that reversed `floatsintext` to the opposite of expectations.
- On the remote chance that anyone needs more than 26 appendices, subsequent appendices are AA, AB, AC, …, BA, BB, BC, … AAA, AAB, …

# Version 4.0.0

- 2024-05-01
- Building on [mvuorre](https://github.com/mvuorre)’s typst template, typst-apaquarto is working. More to come.

# Version 3.5.4

- 2024-04-30
- Fixed many bugs.
- [mvuorre](https://github.com/mvuorre) contributed a typst template for apaquarto! Not all features are working yet, but typst opens up many possibilities.

# Version 3.5.3

- 2024-04-23
- Abstract in .docx and .html no longer indented

# Version 3.5.2

- 2024-04-20
- Added xpatch package to .pdf to fix appendix bug
- Fixed bug that inserted meta-analysis explanation when nocite was empty
- Fixed placement of references when refs div is omitted.

# Version 3.5.1

- 2024-04-19
- Fixed bug that failed to move all float to the end of the document in .docx and .html

# Version 3.5.0

- 2024-04-12
- Added table of contents for pdf documents [\#45](https://github.com/wjschne/apaquarto/issues/45)

# Version 3.4.9

- 2024-04-09
- At mvuorre’s suggestion [\#41](https://github.com/wjschne/apaquarto/issues/41):
  - I moved the example/documentation text out of the template and into a file called `example.qmd`. The new template contains what used to be called `minimal.qmd`.
  - I removed the `apaquarto.Rproj` file, `references.bib`, and `img` folder from being included by the `quarto use template` command.
- Fixed mainfont problem not loading fontspec package in time for .pdf [\#40](https://github.com/wjschne/apaquarto/issues/40)
- Fixed bug associated with [\#41](https://github.com/wjschne/apaquarto/issues/41)
- Fixed bug that occurs when no author note is included.
- Fixed figure numbering bug for markdown figures.

# Version 3.4.8

- 2024-03-30
- Allow the correspondence note to be overridden by setting the `correspondence-note` subfield of the `author-note` field.
- The `meta-analysis` field is now set to `true` by default (and thus does not need to appear in the metadata). If marking studies in the `nocite` field with asterisks is not desired, set the `meta-analysis` field to `false`.

# Version 3.4.7

- 2024-03-29
- Studies included in a meta-analysis are not usually cited in the text but are [included in the References section and flagged with an asterisk](https://apastyle.apa.org/style-grammar-guidelines/references/meta-analysis-references). When the `meta-analysis` field is set to `true`, citations listed in `nocite` are flagged with an asterisk in References section and a note to that effect is inserted below the References header.

# Version 3.4.6

- 2024-03-22
- Figures and Tables in appendices have prefixes of A, B, C, etc.
- Appendices appear after figures and tables when figures and tables appear at the end of the document.

# Version 3.4.5

- 2024-03-16
- Indent abstract with multiple paragraphs properly
- Title on first page of text is no longer numbered when `number-sections` is `true`
- Remove indent from level 3 headers in .html output

# Version 3.4.4

- 2024-03-10
- `suppress-title-page` option to suppress title page
- Fix author names when specified by given, family, or literal fields
- Fix author subscripts in pdf when affiliations are identical

# Version 3.4.3

- 2024-03-08
- Allow for fonts other than Times in pdf documents.
- Removed the `notimes` and `notxfonts` options for pdf documents. If `mainfont` is not selected, then the [`newtx` package](https://ctan.org/pkg/newtx) will be used.
- Fixed balance of two columns in journal mode for pdf.

# Version 3.4.2

- 2024-03-06
- Fixed .pdf bug when only one author or one affiliation

# Version 3.4.1

- 2024-03-05
- Added “possessive” citations such that `@schneider2024 ['s]` will render as “Schneider’s - 2024)”

# Version 3.4.0

- 2024-03-04
- Implemented [language options](https://wjschne.github.io/apaquarto/options.html#language-options) for internationalization and customization.
- Figures in `jou` mode fit to column width automatically. Can be overridden with `fig-width` or `out-width`.

# Version 3.3.0

- 2024-02-29
- Added better documentation of [apaquarto template options](https://wjschne.github.io/apaquarto/)
- If mask option is true, remove author names, author affiliations, and author notes from title page.
- Fixed blank spaces above title and author note in .docx
- Numbered lines for .docx
- Support for multiline abstracts
- Many minor fixes

# Version 3.2.3

- 2024-02-19
- Add support for callout boxes in .pdf
- Fixed .pdf line number problem that crept back in somehow yet again [\#34](https://github.com/wjschne/apaquarto/issues/34)
- Fixed problem with curly single quote in .docx running header

# Version 3.2.2

- 2024-02-15
- Fixed bug so that tables and figures appear in correct order when `floatsintext` is true.

# Version 3.2.1

- 2024-02-14
- Fixed error when no citations are present [\#33](https://github.com/wjschne/apaquarto/issues/33)
- Fixed .pdf line number problem that crept back in somehow [\#34](https://github.com/wjschne/apaquarto/issues/34)

# Version 3.2.0

- 2024-02-13
- Added support for masked references. [\#27](https://github.com/wjschne/apaquarto/issues/27)

# Version 3.1.0

- 2024-02-09
- The `floatsintext` option now works in docx and html. Setting it to `true`, intermingles text, figures, and tables. Setting it to `false` moves all figures and tables to the end of the document.

# Version 3.0.0

- 2024-01-20

The main goal for version 3 was to do everything with lua filters instead of R. It was quite a journey, but apaquarto is now completely independent of R, which should help folks working with other languages.

## Breaking changes

- The `apafg-` and `apatb-` prefixes are no longer used for figures and tables. Use the standard Quarto prefixes (`fig-` and `tbl-`), as well as the standard quarto referencing syntax (e.g., `@fig-myplot` will reference the `fig-myplot` chunk.).
- The include statement below the metadata is no longer used and must be deleted. An informative error will provide instruction if the include statement remains.

## Improvements

### .docx

- The title page and abstract page are now processed using lua filters instead of R.
- The officer package is no longer required to create a new reference document every time the document is rendered [\#5](https://github.com/wjschne/apaquarto/issues/5) [\#29](https://github.com/wjschne/apaquarto/issues/29). Now, a lua filter looks for the `shorttitle` field in your yaml. If that is not found, the `title` and `subtitle` fields are used instead. The running header is assigned to the `description` field in the quarto metadata. This value will show up in the `Comments` field in the rendered .docx file, which is then inserted into the field box in the header.
- The .docx running header is set with a lua filter and a docx field that draws from the .docx metadata.

### .pdf

- Can number lines [\#25](https://github.com/wjschne/apaquarto/issues/25)
- Fixed tightlist error [\#31](https://github.com/wjschne/apaquarto/issues/31)
- The jou (journal) mode in .pdf is better supported. There are a few hacky solutions that need a bit of work. [\#2](https://github.com/wjschne/apaquarto/issues/2) [\#27](https://github.com/wjschne/apaquarto/issues/27)

# Version 2.0.0

- 2023-11-10
- Many small fixes [\#15](https://github.com/wjschne/apaquarto/issues/15)
- Support for markdown tables [\#9](https://github.com/wjschne/apaquarto/issues/9) [\#21](https://github.com/wjschne/apaquarto/issues/21)
- Support for .html and .pdf became more solid. [\#22](https://github.com/wjschne/apaquarto/issues/22)
- CReditT taxonomy added for author roles. [\#3](https://github.com/wjschne/apaquarto/issues/3)

# Version 1.0.0

- 2023-03-05

Initial release. Basic functions worked, but relied on many hacks that I always intended to fix. Mostly just for .docx, but .html and .pdf supported to some degree.

- Most of the title page information was processed in R because I did not understand lua. UPDATE: As of version 3.0.0, all of the R code that used to be inserted, is not longer used. The lua filters take care of everything in the .html and .docx formats.
- Because I did not yet understand lua and Quarto, I processed figures and tables differently in a non-standard way. I wrestled with Quarto, but I could not stop it from formatting the captions the way it wanted to. Finally I gave up and processed them with non-standard syntax and knitr hooks. UPDATE: This was always intended to be a temporary solution. As of version 3.0.0, all non-standard syntax is gone.
- The ability to put simple markdown notes below figures and tables was important to me. The tricky part was to get them to travel with the figures and tables when they were part of floats or when they moved to the end of the document. Many headaches later, it works using the `apa-note` chunk option or `apa-note` as a custom attribute of a fenced div.
- APA level 4 and 5 headings should remain as true headings that appear in the navigation tab in MS Word. Yet they appear as if they are in the same paragraph with subsequent text. This feature was implemented with apaquarto.lua filter that inserts openxml tags in the headers:

&nbsp;

    ```openxml
    <w:vanish/><w:specVanish/>
    ```

This creates a *Style Separator* character that you can see in MS Word by clicking the Show/Hide ¶ button. BTW, the CTRL+ALT+Enter keyboard shortcut in Word will insert a style separator. See https://www.cadmanediting.com/the-style-separator-a-hidden-gem-in-ms-word
