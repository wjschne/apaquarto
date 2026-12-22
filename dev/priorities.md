# apaquarto Development Priorities

Working checklist for apaquarto development. Check items off (`- [x]`) as they are finished, and add new items under the right section. Keep finished items in place until the next release, then move them to the **Done** section (and to `changelog.qmd`).

Last reviewed: 2026-12-22

## Before the next release

7.2.1 is dated 2026-12-22. The next is 7.2.2 unless a change calls for 7.3.0 (CHG-5); start its changelog section with the first user-visible change.

- [ ] Review `dev/CONVENTIONS.md` against the code, and decide or fix its open inconsistencies (every release)
- [ ] Add a changelog entry for every user-visible change since 7.2.1: check `git log v7.2.1..main`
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

- [x] Journal mode: the render names each table taller than a page, whose end is lost (`\apatoolall`, `apatoolall`, `tests/jou-table-tall.qmd`, 2026-12-22)
- [x] Journal mode: such a table cut between its rows into floats a page tall, titled "(continued)" (`\apajoufitbegin`, `apacuttable`, `tests/jou-table-tall.qmd`, `tests/jou-table-uncut.qmd`)
- [ ] Journal mode: what still loses its end, and is named: a table with a cell over several rows, one a package writes in .pdf (flextable), and a row taller than the page
- [x] typst journal mode: a figure or table with `apa-twocolumn: true` in a `landscape` div renders (`tests/typst-jou-landscape-span.qmd`, 2026-12-22)

## Tutorial: from .docx or Google Docs to apaquarto

Requested 2026-12-22. A page of its own on the website, for someone with a paper already written in a word processor. "Convert an existing document" in `installation.qmd` only covers a document that is already a .qmd; link it here.

- [ ] Try the conversion on real papers first, and write the tutorial from what goes wrong: `quarto pandoc paper.docx -t markdown --extract-media=. -o paper.qmd` for Word, and for Google Docs both its .docx download and its own Markdown download, to see which keeps more
- [x] First trial, a dissertation proposal from Word (2026-12-22): headings, italics, links and all the body text came through clean; the title page, committee and copyright page were dropped without a warning; empty headings, "CHAPTER 1:" typed into headings and the typed reference list had to be taken out by hand
- [x] Citations took the most work, and 97 typed ones were turned into `@keys` by a script. Matching them to the list found works cited but not listed, listed but not cited, and years that disagreed, so the tutorial should have readers check for these. Records fetched by DOI need checking too: `&amp;` and `<em>` in titles, all-lowercase or capitalised titles, and authors that differ from the typed list
- [x] Second trial, a proposal with live Zotero citations (2026-12-22): `-f docx+citations` turned all 183 citations into `@keys` and wrote the .bib (`-s -t biblatex`), and 180 printed exactly as the text Zotero had stored for them. The keys are Zotero's numbers (`@46`), so the tutorial needs the small Lua filter that renames them to author and year. The Word reference list is left out, as it should be. The three that differ come from a work stored twice in Zotero, a stored author list that no longer matched the record, and a missing space. Seven had been edited by hand in Word, and such edits are not carried over
- [x] Tables came through whole, nine of them, but their typed titles ("Table 1. Interview Questions", set as headings) must become captions, and "Table 1" in the text `@tbl-` references. Appendix headings typed as two lines become one with `{#apx-a}`, and highlighting comes through as `{.mark}`
- [ ] Idea: do this in apa7maker, in the browser. Zotero's data is in the .docx, so R could read the citations and write the .bib; converting the text needs pandoc in the browser or a .docx reader of our own. Try pandoc's WebAssembly build first
- [x] Third trial, a made-up paper (2026-12-22): footnotes, equations, figures, quotations and merged cells come through; comments are dropped and tracked changes accepted, both without a warning
- [x] Draft written, `convert.qmd` with `readable-keys.lua` to download, linked from the installation page and the thesis tutorial; its commands were run as printed on the trial papers
- [ ] Still to try: a Google Doc, with typed citations and with Zotero ones moved over by "Switch word processors"; and typed citations replaced in Word with the Zotero plugin first
- [x] Say what survives (headings, emphasis, lists, footnotes, simple tables, images) and what must be done by hand: the title page into YAML (apa7maker), captions and notes into `#fig-`/`#tbl-` with `apa-note`, typed "Table 1" and "Figure 1" into cross-references, merged-cell tables, equations, and leftover page breaks and manual formatting
- [x] Citations: typed ones into `@keys` with a .bib file; live Zotero ones with pandoc's `docx+citations` reader, if it holds up when tried
- [x] Tracked changes and comments: accept or reject them first, or keep them with `--track-changes=all`
- [x] Add the page to `_quarto.yml` and link it from `installation.qmd` and the thesis tutorial

## Continued titles on long tables

`continued-titles`, on by default in `documentmode: thesis` (7.2.0).

- [x] Wording settled as "Table 1 (continued)": Temple's Graduate School asked for continued titles, and most of the continued tables in theses in Temple's library repository are titled that way. The handbook (revised 2025-11-11) says nothing of them, so the documentation does not call it a rule
- [ ] typst: a table a package writes itself, such as flextable's, gets no continued title

## Known gaps between formats

From the changelog wishlist and `tests/README.md`. Each is a departure from FMT-1.

## Structural debt

From [Known structural debt](../ARCHITECTURE.md#known-structural-debt) in `ARCHITECTURE.md`, which explains each one. Listed here only when there is a step to take.

## Infrastructure

- [ ] `quarto-versions.yml` failed once on the Quarto pre-release (2026-12-07): `appendix-illustration.qmd` did not render to .pdf, and passed on the next run (2026-12-08). If it fails again, read the run's `failure-quarto-pre-release` artifact for the LaTeX error.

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
