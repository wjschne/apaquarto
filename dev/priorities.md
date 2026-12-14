# apaquarto Development Priorities

Working checklist for apaquarto development. Check items off (`- [x]`) as they are finished, and add new items under the right section. Keep finished items in place until the next release, then move them to the **Done** section (and to `changelog.qmd`).

Last reviewed: 2026-12-08

## Before the next release

7.0.5 is dated 2026-12-08. The next is 7.1.0 (CHG-5): a student paper now leaves out its author note by default, and .pdf document mode is set as a continuous article. Its changelog section is started.

- [x] Review `dev/CONVENTIONS.md` against the code, and decide or fix its open inconsistencies (every release)
- [x] Add a changelog entry for every user-visible change since 7.0.5: check `git log v7.0.5..main`
- [ ] `make test` passes locally, with no new known failures
- [x] `make check-options` passes, and `known_gaps` and `known_language_gaps` in `tests/check-options.R` are empty
- [x] apa7maker is in step with this release: `Rscript dev/check-options.R --apaquarto=<this checkout>` passes in `Dropbox\projects\apa7maker`, or each option it reports has been brought into the app and recorded with `--reviewed` (OPT-5)
- [ ] All three workflows pass: `test.yml`, `cross-platform.yml` (Windows, macOS, Linux), and `quarto-versions.yml` (oldest supported, release, pre-release).
- [ ] `quarto-required` in `_extension.yml` still matches the oldest Quarto in `quarto-versions.yml`
- [ ] `_extensions/apaquarto/apaquarto.docx` is not mid-patch (no `apaquarto-original-*` markers). Rendering `example.qmd` to .docx at the repository root leaves it patched; put it back with `git restore` afterwards.
- [ ] Render `example.qmd` in every format and mode (`make all`) and look at the pages, beside the same renders from the last release's tag (a `git worktree` of it). For 7.0.5 this found a link lost from the title page that no fixture caught.
- [ ] Check that `quarto use template wjschne/apaquarto` gives a new project only what `.quartoignore` intends
- [ ] Rebuild `README.md` from `README.qmd`, and the website (`options.qmd`, `changelog.qmd`) into `docs/`
- [ ] Bump `version` in `_extension.yml` and set the changelog heading and date

## Known gaps between formats

From the changelog wishlist and `tests/README.md`. Each is a departure from FMT-1.

- [x] .pdf document mode: `documentmode: doc` sets `example.qmd` almost as a manuscript (a title page of its own, running head, 15 pages), where typst sets the compact article `options.yml` describes ("similar to default LaTeX articles", 12 pages). Found in the 7.0.5 release check; 7.0.4 is the same, so not a regression. (2026-12-13: `formatlatex.lua` lays the front matter out as typst does and `\apadocument` sets the page; `example.qmd` is 13 pages. `tests/layout-document.qmd`, `tests/layout-document-front.qmd`, `tests/typst-doc-frontmatter.qmd`.)
- [x] typst document mode sets a block quotation, a displayed equation and each reference entry 16pt under the line above, less than its own 22pt line; the .pdf sets them a line under, as a manuscript does in both. typst's `spacing: 8pt` in the `doc` preset is the likely cause. Found 2026-12-13. (2026-12-13: it was. The `doc` preset's `spacing` is now `docleading`, as every other mode's is its leading, which sets lists 22pt from the text too. The front matter keeps 8pt (`docfrontspacing`, set and undone in `typstfrontmatter.lua`): at 14pt the byline dropped 6pt and the author note lost two lines to page 2. Figure notes match the .pdf to a point. `tests/layout-document.qmd` gains a reference list.)
- [x] .pdf document mode: a bulleted list stands 35pt from the text above and below it, LaTeX's list `topsep` on top of the 22pt line, where typst sets it a line. Manuscript and student modes not yet measured. Found 2026-12-13. (2026-12-14: in manuscript and student papers too, 37pt against 24, and a loose list's items 34pt apart. `\apalists` sets enumitem's list spacing to 0 in those three modes; `tests/layout-manuscript.qmd` and `tests/layout-document.qmd` now carry a tight and a loose list.)
- [x] .pdf: a list is indented, its bullet about 19pt and its text about 29pt in from the margin, where typst sets the bullet at the margin and the text 10pt in. Found 2026-12-14. (2026-12-14: no two formats agreed: the .docx set the marker at a quarter inch and the text at half an inch, as Word does, the .pdf 14-19pt and 29pt, the .html the text at 2em, and typst 0 and 10pt. The APA manual says to use the word processor's list function, which indents the list, so the .pdf (`\apalistindent`), typst and .html now follow the .docx, in every mode; the layout fixtures check the indents in four modes.)
- [x] .pdf journal mode sets a list about 10pt further from the text than typst does (22pt against 12), and a loose list's items 19pt apart against 12. A dissertation's lists are not yet measured. Found 2026-12-14. (2026-12-14: a dissertation too, 35pt against typst's 24 and a loose list's items 33pt apart. `\apalists` is now included in every mode; `tests/layout-journal.qmd` and `tests/layout-thesis.qmd` check the spacing.)
- [x] typst document mode writes the Abstract heading as plain text, flush left and not bold, in `tests/layout-document-front.qmd` (an abstract and no impact statement); `example.qmd`, which has both, gets a heading. Found 2026-12-13. (2026-12-13: not the impact statement and not document mode. Quarto moves every typst heading up a level when the source has no level-one heading, which turned the title, Author Note and Abstract headings apaquarto adds into level 0, a plain paragraph, in every mode; `example.qmd` has `#` headings. `_extension.yml` sets `shift-heading-level-by: 0` for typst, so a `##` heading also stays level 2 as in the other formats; `tests/typst-no-level-one.qmd`.)
- [x] .pdf, every mode: a numbered equation (`{#eq-…}`) is written as a paragraph of its own, which opens with an empty line, so it stands a line further below the text than an unnumbered one (44pt against 22 in document mode, against typst's 19). Found 2026-12-13. (2026-12-13: unnumbered ones too, since amsmath makes `\[` an `equation*`, and in every mode: 48pt above and 34pt below in a manuscript, against typst's 25 and 26. `apalatex.tex` takes back the empty line a display opens between paragraphs and drops the display skips, so an equation is a line from the text in every mode; `tests/layout-equation.qmd`, `tests/layout-equation-document.qmd`.)
- [x] .pdf: a display taller than a line (a fraction over a sum) is kept 1pt clear of the text above and below, TeX's `\lineskip`, where typst keeps it about half a line clear. Raising `\lineskip` and `\lineskiplimit` moved headings and figures in `example.qmd` too, so the fix has to reach displays alone. Found 2026-12-13. (2026-12-14: `\lineskip` is raised inside the display alone and the line after it set clear by `\prevdepth`, so a tall display stands as clear as a short one; headings and figures stay put.)
- [x] .pdf manuscript and student modes: a block quotation takes LaTeX's list `topsep` above and below it, about a third of a line more than typst's one line (`tests/layout-manuscript.qmd` checks typst only). Document mode no longer does (`\apadocquote`). Found 2026-12-13. (2026-12-13: it stood 37pt from the text on either side, against typst's 24. `\apaquote` sets `\topsep` and `\partopsep` to 0, as `\apadocquote` did, which it replaces; `tests/layout-manuscript.qmd` now measures the .pdf too.)
- [x] Student mode: typst prints the Author Note on a student paper's title page (`example.qmd`, `documentmode: stu`), which APA's student papers leave out. Check .pdf and .docx, and decide whether a student paper should drop it. Found in the 7.0.5 release check; 7.0.4 is the same. (2026-12-13: every format printed it. `frontmatter.lua` now leaves the note out of a student paper unless `suppress-author-note: false`, and the option suppresses the whole note; `tests/student-author-note-kept.qmd`, `tests/suppress-author-note.qmd`, `tests/student-fields.qmd`.)

## Structural debt

From [Known structural debt](../ARCHITECTURE.md#known-structural-debt) in `ARCHITECTURE.md`, which explains each one. Listed here only when there is a step to take.

## Infrastructure

- [x] Local test runs on Windows stall in `tlmgr` the same way the CI job did, when Rtools' `xz` and `lz4` come first on the PATH. Setting `TEXLIVE_PREFER_OWN=1` fixes it, but only `cross-platform.yml` sets it. Say so in `tests/README.md`, or set it in `tests/run-tests.R`. (2026-12-14: `tests/run-tests.R` sets it on Windows, for every worker and render.)
- [x] `test.yml` failed on renders that had nothing wrong with them: every .pdf on 41fa73f (2026-12-13) and `abstract-section` on ec4a450 (2026-12-14, lualatex: "module 'expl3' not found" on the first line). It left the fixtures' missing LaTeX packages for each render to install, and four renders at once ran tlmgr together. (2026-12-14: it now installs them before the fixtures, as `quarto-versions.yml` and `cross-platform.yml` already did, adding German hyphenation, `hyphen-german`, which the renders had also installed.)
- [ ] `quarto-versions.yml` failed once on the Quarto pre-release (2026-12-07): `appendix-illustration.qmd` did not render to .pdf, and passed on the next run (2026-12-08). If it fails again, read the run's `failure-quarto-pre-release` artifact for the LaTeX error.
- [x] Dropbox syncs this folder, `.git` included, between two machines, and on 2026-12-07 it left stale files over newer commits and four conflicted copies in `_extensions/apaquarto/` (`apaextractfigure`, `apafloatstoend`, `apastriptitle`, `frontmatter`). Compare each copy with its tracked file and delete it; move code between machines with `git push` and `git pull` only. (2026-12-14: the four copies are gone from `_extensions/apaquarto/`.)

## Package quality

- [ ] `example.qmd` hides a deprecation warning from `apa_chisq(table_width, font_size)` with `warning: false`. Once apa7's new `apa_chisq()` is on CRAN, pipe it to `apa_flextable(table_width = .45, font_size = 10, note = TRUE)` and drop the option.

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
