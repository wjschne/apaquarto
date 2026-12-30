# apaquarto Development Priorities

Working checklist for apaquarto development. Check items off (`- [x]`) as they are finished, and add new items under the right section. Keep finished items in place until the next release, then move them to the **Done** section (and to `changelog.qmd`).

Last reviewed: 2026-12-30

## Before the next release

7.3.3 is dated 2026-12-25. The next is 7.3.4 unless a change calls for 7.4.0 (CHG-5); start its changelog section with the first user-visible change.

- [ ] Review `dev/CONVENTIONS.md` against the code, and decide or fix its open inconsistencies (every release)
- [ ] Add a changelog entry for every user-visible change since 7.3.3: check `git log v7.3.3..main`
- [ ] `make test` passes locally, with no new known failures
- [ ] `make check-options` passes, and `known_gaps` and `known_language_gaps` in `tests/check-options.R` are empty
- [ ] apa7maker is in step with this release: `Rscript dev/check-options.R --apaquarto=<this checkout>` passes in `Dropbox\projects\apa7maker`, or each option it reports has been brought into the app and recorded with `--reviewed` (OPT-5)
- [ ] All three workflows pass: `test.yml`, `cross-platform.yml` (Windows, macOS, Linux), and `quarto-versions.yml` (oldest supported, release, pre-release).
- [ ] `quarto-required` in `_extension.yml` still matches the oldest Quarto in `quarto-versions.yml`
- [ ] `_extensions/apaquarto/apaquarto.docx` is not mid-patch (no `apaquarto-original-*` markers). Rendering `example.qmd` to .docx at the repository root leaves it patched; put it back with `git restore` afterwards.
- [ ] Render `example.qmd` in every format and mode (`make all`) and look at the pages, beside the same renders from the last release's tag (a `git worktree` of it). For 7.0.5 this found a link lost from the title page that no fixture caught.
- [ ] Check that `quarto use template wjschne/apaquarto` gives a new project only what `.quartoignore` intends
- [ ] Rebuild `README.md` from `README.qmd`, and the website (`options.qmd`, `changelog.qmd`) into `docs/`. If Dropbox holds `docs/`, `quarto render` empties it and stops: `git restore docs`, render in a copy of the repository elsewhere, and copy the changed files back.
- [ ] Bump `version` in `_extension.yml` and set the changelog heading and date
- [ ] Publish before pushing any change to `.github/workflows/`. If one is pushed first, `gh release create --target` stops with "workflow scope may be required": push the tag with git, then create the release with `--verify-tag`

## Bugs

- [ ] What still loses its end, and is named: a row taller than the page (journal mode, and in any mode of .pdf in a table a package writes), and in .pdf a tall table inside an environment other than threeparttable, center, flushleft and flushright
- [x] .pdf, man mode: a table's number and title can be left at the bottom of a page, with the table on the next. Found 2026-12-29 with 7.3.3 in a trial manuscript of apa7 tables (flextable, chunk with `tbl-cap` and `apa-note`): "Table 8" and its title ended page 9, though the whole table (four rows) fit on page 10. The .docx version kept them together. Fixed: the title asks for the height longtable measures for the head and first row, kept in the .aux file between runs (`tests/layout-table-keep-head.qmd`); reproduced with a flextable of two heading rows, not with the trial manuscript itself (2026-12-29)
- [x] .docx, `{.landscape}`: the page number stays where the right margin of a portrait page is, about 6.5 inches from the left margin, rather than at the right margin of the landscape page. The header's tab stop is probably the portrait one. The same manuscript, on both of its landscape pages. The .pdf version is right. Fixed: in a document with landscape pages the header's tab goes to the right margin (`tests/docx-landscape-header.qmd`); checked in Word, not in LibreOffice or Google Docs (2026-12-29)
- [x] .docx, `{.landscape}`: the first page after a landscape section starts with a blank line above the text (same manuscript, on both pages that follow one). Fixed: no space before what follows a float that ends the landscape pages (`tests/docx-landscape-header.qmd`) (2026-12-29), nor above a float's title that begins a page after a landscape break (2026-12-30)
- [x] .pdf, jou mode: a table that spans both columns can print over a one-column table above it. Found 2026-12-30 (new checks with e6b0185 and later) in the second trial manuscript of apa7 tables, page 4: "Table 7", at the foot of the page across both columns, covers the note of "Table 8" in the left column. A bottom float across both columns (`stfloats`) is probably involved; the cause is not confirmed, and there is no small example yet. Typst is right. Fixed: the one-column table is held in place, and the spanning tables set at the head and foot of its page left it too little room; one now goes on the page only if it leaves enough (`\apa@endheld` in `apalatex.tex`, `tests/latex-jou-held-float.qmd`); checked on that manuscript (2026-12-30)
- [ ] .pdf and typst, jou mode: the appendix can start before the paper's own tables have all been placed. In the fourth trial manuscript (13 tables, most of them wide, and little text) the appendix is on page 3 in .pdf and page 5 in typst, and most of the main tables follow it. Perhaps place all waiting floats before the appendix (2026-12-30)
- [ ] .pdf, jou mode: a wide table that a package writes (flextable, gt), without `apa-twocolumn: true`, stays in its column and prints over the next one, with no warning. A table pandoc writes is measured and spans both (`\apajoufitbegin`); measure a package's too, or at least warn. In the second trial manuscript Table 4, which spans both, runs past the right margin as well (2026-12-30)
- [ ] .docx: on macOS and Linux two renders that wait for the reference document can both take their turn: in `referencedoc.lua`'s `holder`, one that read a finished holder's id can delete the owner file of the render that has since taken over. Suspected, not shown, in a failure of `docx-equation-number.qmd` on Quarto 1.12.4 that a rerun did not repeat (2026-12-30)

## Tutorial: from .docx or Google Docs to apaquarto

Requested 2026-12-22. A page of its own on the website, for someone with a paper already written in a word processor. "Convert an existing document" in `installation.qmd` only covers a document that is already a .qmd; link it here.

- [ ] Try the conversion on real papers first, and write the tutorial from what goes wrong: `quarto pandoc paper.docx -t markdown --extract-media=. -o paper.qmd` for Word, and for Google Docs both its .docx download and its own Markdown download, to see which keeps more
- [x] First trial, a dissertation proposal from Word (2026-12-22): headings, italics, links and all the body text came through clean; the title page, committee and copyright page were dropped without a warning; empty headings, "CHAPTER 1:" typed into headings and the typed reference list had to be taken out by hand
- [x] Citations took the most work, and 97 typed ones were turned into `@keys` by a script. Matching them to the list found works cited but not listed, listed but not cited, and years that disagreed, so the tutorial should have readers check for these. Records fetched by DOI need checking too: `&amp;` and `<em>` in titles, all-lowercase or capitalised titles, and authors that differ from the typed list
- [x] Second trial, a proposal with live Zotero citations (2026-12-22): `-f docx+citations` turned all 183 citations into `@keys` and wrote the .bib (`-s -t biblatex`), and 180 printed exactly as the text Zotero had stored for them. The keys are Zotero's numbers (`@46`), so the tutorial needs the small Lua filter that renames them to author and year. The Word reference list is left out, as it should be. The three that differ come from a work stored twice in Zotero, a stored author list that no longer matched the record, and a missing space. Seven had been edited by hand in Word, and such edits are not carried over
- [x] Tables came through whole, nine of them, but their typed titles ("Table 1. Interview Questions", set as headings) must become captions, and "Table 1" in the text `@tbl-` references. Appendix headings typed as two lines become one with `{#apx-a}`, and highlighting comes through as `{.mark}`
- [ ] In apa7maker: "Start from a Word Paper" converts in the browser with pandoc's WebAssembly build. Live since 2026-12-23, tested in Edge; still to try in Firefox and Safari. Tables and figures titled in APA style get their titles, notes and labels, and mentions of them become links (`converter/word-floats.lua`). Typed citations are matched to a .bib file the writer chooses (`converter/word-citations.lua`)
- [x] Third trial, a made-up paper (2026-12-22): footnotes, equations, figures, quotations and merged cells come through; comments are dropped and tracked changes accepted, both without a warning
- [ ] Still to try: a Google Doc, with typed citations and with Zotero ones moved over by "Switch word processors"; and typed citations replaced in Word with the Zotero plugin first

## Known gaps between formats

From the changelog wishlist and `tests/README.md`. Each is a departure from FMT-1.

- [x] .html: a table made for a landscape page (`apa7-width: landscape`, 9 inches) is wider than the text, so its right side is out of sight until the reader scrolls it (`.cell-output-display` has `overflow-x: auto`), with nothing to say that there is more. Nothing is lost. Perhaps let a `{.landscape}` div be wider than the text in .html (found 2026-12-29, 7.3.3). Done: `htmllandscape.lua` gives the div quarto's `column-page-right`, and `apa.css` shades the side of a table that has more to scroll to (`tests/html-landscape.qmd`; 2026-12-30)

## Structural debt

From [Known structural debt](../ARCHITECTURE.md#known-structural-debt) in `ARCHITECTURE.md`, which explains each one. Listed here only when there is a step to take.

## Infrastructure

- [x] `run-tests.R` wrote a snapshot that was missing and passed, in CI too, so a renamed fixture lost its comparison without a word (`citation-suffixes.qmd`, 7.3.3). A missing snapshot now fails unless `--update-snapshots` or `--no-snapshots` is given (2026-12-25)
- [x] "Could not undump": lualatex could not read its format file in `quarto-versions.yml` on the Quarto pre-release (`appendix-illustration.qmd`, 2026-12-23, and likely 2026-12-07) and in `cross-platform.yml` on Windows (`table-note-markdown.qmd`, 2026-12-22). On 2026-12-23 `translated-note.qmd` was installing hyphen-german at that moment, which rebuilds the format files; both workflows now install it before the fixtures render, as `test.yml` does.
- [ ] The macOS job of `cross-platform.yml` is sometimes cancelled before it starts, when GitHub has no Mac free: rerun it.

## Backlog

Ideas, in no particular order. Move an item up when it has an owner and a date.

- [ ] More thesis styles beyond Temple's handbook (only if someone asks for one)

## Done

Move finished items here at each release, and copy them to `changelog.qmd`.

- [x] `documentmode: thesis` for Temple dissertations and theses, custom floats such as Illustration, and `margin` in every format (7.0.0)
- [x] Figures and tables spaced the same in every format outside journal mode, and short .pdf tables kept whole (7.0.1)
- [x] Tables matched across formats with `table-spacing`, accessible PDFs (#157), appendix links (#176), dissertation fixes, and Quarto 1.12 pre-release support (7.0.2, 2026-12-04)
- [x] Journal-mode tables fitted to the column or page in .pdf and typst, landscape pages in every format, .docx equation numbers flush right, the reference-doc race narrowed, and a CONVENTIONS review (7.0.3, 2026-12-05)
- [x] Unsized images fitted to .docx landscape pages, image notes printed once in typst when the image has alt text (#178), and the snapshots and CI pin moved to Quarto 1.11.9 (7.0.4, 2026-12-06)
- [x] Quoted `"false"` read as off for every yes/no option, the title page's words read through `utilsapa.lang` with their markup kept, the Windows CI LaTeX install fixed, a fixture for the 7.0.3 blank page, and CONVENTIONS rows 4 to 6 closed (7.0.5, 2026-12-08)
- [x] A student paper's author note left out by default and `suppress-author-note` covering all of it, .pdf document mode set as typst's continuous article, .pdf equations (tall ones too), block quotations and lists a line from the text, lists indented as a word processor indents them, typst heading levels kept, a versioning rule (CHG-5), and CI's LaTeX installs and retries for clashing workers (7.1.0, 2026-12-14)
- [x] Masked papers no longer name their authors in the file's metadata or notes, author note fields written as blocks printed, math in table notes, string `keywords`, `fontsize` in .pdf, tight .docx lists, .docx renders taking turns with the reference doc, `apa_chisq()` piped to `apa_flextable()` in `example.qmd`, and a list of resources on the website (7.1.1, 2026-12-22)
- [x] Long tables titled again on each page they run on to (`continued-titles`, `table-continued`), words in the body masked with `{.masked}` (`masked-text`), a long typst table kept with its title, and the main test on Quarto 1.11.10 (7.2.0, 2026-12-22)
- [x] Tables of few rows too tall for a page broken over pages in .pdf and typst, with none of their rows lost (`tests/layout-table-tall.qmd`; 7.2.1, 2026-12-22)
- [x] A journal's table taller than a page continued on the next, in .pdf and typst, and one that cannot be cut named in a warning (`tests/jou-table-tall.qmd`, `tests/jou-table-uncut.qmd`), a typst journal's spanning float in a landscape section, and the tutorial on converting a Word or Google Docs paper (`convert.qmd`) (7.2.2, 2026-12-22)
- [x] Continued titles on a table a package writes in typst (flextable, tinytable), a journal's tall tables with merged cells and packages' longtables cut over pages, a float straight after a typst journal's spanning one kept, the foot rule under a merged cell in typst, and flextable's font left out of the test snapshots. "Table 1 (continued)" is the wording Temple's Graduate School asked for; its handbook says nothing of it, so the documentation calls it no rule (`tests/continued-titles-package.qmd`, `tests/jou-table-package.qmd`, `tests/latex-jou-table-groups.qmd`, `tests/typst-jou-adjacent-floats.qmd`, `tests/table-merged-end.qmd`; 7.3.0, 2026-12-23)
- [x] A journal's tall table from gt, tinytable or kableExtra cut over pages in .pdf, one that fits a page but not the columns under the article's title sent to the next, and the note under a centered one at the left (`tests/latex-jou-table-tabular.qmd`; 7.3.1, 2026-12-23)
- [x] A tall table from gt, tinytable or kableExtra cut over pages in the text of a .pdf in every other mode (`tests/latex-man-table-package.qmd`), one there that cannot be cut named in a warning (`tests/latex-man-table-uncut.qmd`), and one with kableExtra's threeparttable notes in journal mode (`tests/latex-jou-table-parts.qmd`; 7.3.2, 2026-12-23)
- [x] Captions in .html and .docx split at a mark rather than a colon, so any `crossref: title-delim` works (`tests/caption-delim.qmd`), a citation's `'s` and `&` suffixes carried in a Span rather than pandoc's `hash` field (`tests/citation-suffixes.qmd`), and a tall table in a center environment continued on the next page in .pdf (`tests/latex-man-table-center.qmd`; 7.3.3, 2026-12-25)
