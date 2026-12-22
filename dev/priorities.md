# apaquarto Development Priorities

Working checklist for apaquarto development. Check items off (`- [x]`) as they are finished, and add new items under the right section. Keep finished items in place until the next release, then move them to the **Done** section (and to `changelog.qmd`).

Last reviewed: 2026-12-22

## Before the next release

7.1.0 is dated 2026-12-14. The next is 7.1.1 unless a change calls for 7.2.0 (CHG-5); start its changelog section with the first user-visible change.

- [x] Review `dev/CONVENTIONS.md` against the code, and decide or fix its open inconsistencies (every release)
- [x] Add a changelog entry for every user-visible change since 7.1.0: check `git log v7.1.0..main`
- [x] `make test` passes locally, with no new known failures
- [x] `make check-options` passes, and `known_gaps` and `known_language_gaps` in `tests/check-options.R` are empty
- [x] apa7maker is in step with this release: `Rscript dev/check-options.R --apaquarto=<this checkout>` passes in `Dropbox\projects\apa7maker`, or each option it reports has been brought into the app and recorded with `--reviewed` (OPT-5)
- [ ] All three workflows pass: `test.yml`, `cross-platform.yml` (Windows, macOS, Linux), and `quarto-versions.yml` (oldest supported, release, pre-release).
- [x] `quarto-required` in `_extension.yml` still matches the oldest Quarto in `quarto-versions.yml`
- [x] `_extensions/apaquarto/apaquarto.docx` is not mid-patch (no `apaquarto-original-*` markers). Rendering `example.qmd` to .docx at the repository root leaves it patched; put it back with `git restore` afterwards.
- [x] Render `example.qmd` in every format and mode (`make all`) and look at the pages, beside the same renders from the last release's tag (a `git worktree` of it). For 7.0.5 this found a link lost from the title page that no fixture caught.
- [x] Check that `quarto use template wjschne/apaquarto` gives a new project only what `.quartoignore` intends
- [x] Rebuild `README.md` from `README.qmd`, and the website (`options.qmd`, `changelog.qmd`) into `docs/`. If Dropbox holds `docs/`, `quarto render` empties it and stops: `git restore docs`, render in a copy of the repository elsewhere, and copy the changed files back.
- [x] Bump `version` in `_extension.yml` and set the changelog heading and date

## Next feature: complete masking for peer review

`mask: true` leaves the author's identity in the file. Found 2026-12-22 by rendering a masked paper in all four formats.

- [x] Leave the authors out of the file's metadata in .pdf and typst, and out of the page's `<meta name="author">` in .html (.docx already does, but its custom properties kept `nocite` keys and author note fields written at the top level)
- [x] Mask `masked-citations` cited in an `apa-note`, in every format; the note names the author and the work stays in the reference list. Check figures and embedded notebooks as well as tables.
- [x] A fixture that searches all four outputs for the author's name, affiliation, email and masked references
- [ ] Optional: a way to mask identifying words in the body, such as `[Temple University]{.masked}` (a new option, so 7.2.0 by CHG-5)

## Next feature: continued titles on long thesis tables

In `documentmode: thesis` a table that runs onto another page needs a continued title at the top of each following page. Rendered 2026-12-22 with a 70-row markdown table: .pdf, typst and .docx repeat the column headings there, but no table number or title.

- [ ] Settle the wording and placement. The Graduate School handbook (revised 2025-11-11) says nothing of continued tables, so ask the Graduate School, or whoever asked for it, for an example.
- [ ] Print the continued title over the repeated headings in .pdf, typst and .docx (Word has no field for it, so look first at what .docx can do); .html has no pages
- [ ] Words for it in `apalanguage.lua` (LANG), a fixture, and the lists of tables still naming each table once

## Documentation website

- [x] A list on `resources.qmd` of tutorials and tools made for or covering apaquarto, a line on each saying what it is for. apaTables is there already, among the APA helper functions. All six answered on 2026-12-22 and mention apaquarto:
  - Tutorials: [Creating an APA7 Manuscript in Quarto](https://nrdowling.com/d2mr/resources/guides/quarto-apa.html) (D2MR) and [Writing APA-format papers](https://experimentology.io/102-rmarkdown.html#writing-apa-format-papers) (*Experimentology*, Appendix C)
  - R packages: [apa7](https://cran.r-project.org/web/packages/apa7/vignettes/apa7.html), [apaTables](https://dstanley4.github.io/apaTables/), and [apabayes](https://www.gfrischkorn.org/apabayes/) (Bayesian and structural equation models)
  - Claude skill: [format-apa-report](https://www.skillsdirectory.com/skills/pjt222-format-apa-report-39575fa8)

## Known gaps between formats

From the changelog wishlist and `tests/README.md`. Each is a departure from FMT-1.

## Structural debt

From [Known structural debt](../ARCHITECTURE.md#known-structural-debt) in `ARCHITECTURE.md`, which explains each one. Listed here only when there is a step to take.

## Infrastructure

- [ ] `quarto-versions.yml` failed once on the Quarto pre-release (2026-12-07): `appendix-illustration.qmd` did not render to .pdf, and passed on the next run (2026-12-08). If it fails again, read the run's `failure-quarto-pre-release` artifact for the LaTeX error.

## Package quality

- [x] `example.qmd` hides a deprecation warning from `apa_chisq(table_width, font_size)` with `warning: false`. Once apa7's new `apa_chisq()` is on CRAN, pipe it to `apa_flextable(table_width = .45, font_size = 10, note = TRUE)` and drop the option.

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
