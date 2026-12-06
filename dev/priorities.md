# apaquarto Development Priorities

Working checklist for apaquarto development. Check items off (`- [x]`) as they are finished, and add new items under the right section. Keep finished items in place until the next release, then move them to the **Done** section (and to `changelog.qmd`).

Last reviewed: 2026-12-05

## Before the next release

7.0.2 was released on 2026-12-04. The next is 7.0.3 unless a change calls for 7.1.0; its changelog section is started.

- [x] Review `dev/CONVENTIONS.md` against the code, and decide or fix its open inconsistencies (every release). Rows 1 to 3 resolved 2026-12-03; the rule-by-rule review done 2026-12-05, its findings fixed (listed under Open inconsistencies there).
- [x] Add a changelog entry for every user-visible change since 7.0.2: check `git log v7.0.2..main` (2026-12-05)
- [x] `make test` passes locally, with no new known failures (2026-12-05, 219/219)
- [x] `make check-options` passes, and `known_gaps` and `known_language_gaps` in `tests/check-options.R` are empty (2026-12-05)
- [ ] All three workflows pass: `test.yml`, `cross-platform.yml` (Windows, macOS, Linux), and `quarto-versions.yml` (oldest supported, release, pre-release). For 7.0.2 the Windows job of `cross-platform.yml` was blocked by its LaTeX install (see Infrastructure below) and a full local run on Windows stood in for it. 2026-12-05: `test.yml` passes; `cross-platform.yml` passes on ubuntu and macos, windows blocked as before; `quarto-versions.yml` passes on 1.9.38 and release, and on pre-release (1.12.3) failed only `docx-equation-number`, whose check named the bookmark `eq-line`: pandoc there writes bookmark names as hashes, and the references still link. The check now counts bookmarks and links instead; rerun the workflow after pushing.
- [x] `quarto-required` in `_extension.yml` still matches the oldest Quarto in `quarto-versions.yml` (2026-12-05: `>=1.9.0`, 1.9.38)
- [x] `_extensions/apaquarto/apaquarto.docx` is not mid-patch (no `apaquarto-original-*` markers) (2026-12-05; rendering `example.qmd` to .docx leaves it patched, so restore it with `git restore` after `make all`)
- [x] Render `example.qmd` in every format and mode (`make all`) and look at the pages (2026-12-05: a blank page before Figure 4 in .pdf manuscript mode, fixed in `apalatex.tex`; Appendix B prints a deprecation warning from `apa_chisq(table_width, font_size)` in every format)
- [x] Check that `quarto use template wjschne/apaquarto` gives a new project only what `.quartoignore` intends (2026-12-05, read against the tracked files)
- [ ] Rebuild `README.md` from `README.qmd`, and the website (`options.qmd`, `changelog.qmd`) into `docs/`
- [ ] Bump `version` in `_extension.yml` and set the changelog heading and date

## Known gaps between formats

From the changelog wishlist and `tests/README.md`. Each is a departure from FMT-1.

- [x] .docx: a multipanel figure whose panels carry their own labels sets the panels one under the other instead of side by side (fixed 2026-09-21 in `06c9662`, which took the `known_failure` flag off; `tests/README.md` still described it as open until 2026-12-03)
- [x] .pdf journal mode: make tables fit the column automatically (2026-12-05: a table too wide for its column spans both, and one too wide for the page is scaled down; tables a package writes are not fitted)
- [x] typst journal mode: the same tables stay in one column, and where their words do not fit the cells overrun each other ("M7Natend", a heading printed over the one beside it). Fit them as the .pdf does (2026-12-05: `apajoufit` in the typst template, `tests/typst-jou-table-fit.qmd`).
- [x] Landscape pages (Quarto's `.landscape` div) for tables and figures in every format (2026-12-05: journal mode turned pages in one column; .docx sections keep the running head, page numbers and paper size; `tests/landscape-floats.qmd`). Open: in .docx an unsized image is as wide as the upright page, so a figure with a note can be too tall for a turned page and the note runs onto the next; give it a `width` or `height`.
- [x] .docx: right-align equation numbers (2026-12-05: `docxequation.lua` sets a numbered equation in a borderless table, number flush right; checked in Word, sums and integrals stay displays)

## Structural debt

From [Known structural debt](../ARCHITECTURE.md#known-structural-debt) in `ARCHITECTURE.md`, which explains each one. Listed here only when there is a step to take.

- [x] Two docx renders at once against the same installed `apaquarto.docx` can race on it. Decide whether to copy the reference doc per render or to lock it. (Decided 2026-12-05: a per-render copy is not possible from a filter, so the file is now replaced whole rather than rewritten in place, and a render can no longer read it half written. Two renders at once can still take each other's changes; see ARCHITECTURE.md.)

## Infrastructure

- [ ] The Windows job of `cross-platform.yml` cannot install TeX Live packages: quarto's TinyTeX installer, and then `tlmgr install` after `r-lib/actions/setup-tinytex`, both stall unpacking on the runner (2026-12-03 and 2026-12-04). It now fails within its limits rather than hanging; ubuntu and macos pass. Last good run on windows: 2026-10-07.
- [x] Check against Quarto's source whether a stage's common filters run before each format's own (CONVENTIONS open inconsistency 3; done 2026-12-03: they do, in Quarto 1.10.18, recorded in ARCHITECTURE.md)

## Package quality

- [x] Decide the "Open inconsistencies" in `dev/CONVENTIONS.md` (done 2026-12-03: rows 1 to 3)
- [x] Add the missing header comments (CONVENTIONS open inconsistency 2; done 2026-12-03)

## Backlog

Ideas, in no particular order. Move an item up when it has an owner and a date.

- [ ] More thesis styles beyond Temple's handbook (only if someone asks for one)

## Done

Move finished items here at each release, and copy them to `changelog.qmd`.

- [x] `documentmode: thesis` for Temple dissertations and theses, custom floats such as Illustration, and `margin` in every format (7.0.0)
- [x] Figures and tables spaced the same in every format outside journal mode, and short .pdf tables kept whole (7.0.1)
- [x] Tables matched across formats with `table-spacing`, accessible PDFs (#157), appendix links (#176), dissertation fixes, and Quarto 1.12 pre-release support (7.0.2, 2026-12-04)
