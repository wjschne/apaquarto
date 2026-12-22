# apaquarto Development Priorities

Working checklist for apaquarto development. Check items off (`- [x]`) as they are finished, and add new items under the right section. Keep finished items in place until the next release, then move them to the **Done** section (and to `changelog.qmd`).

Last reviewed: 2026-12-22

## Before the next release

7.1.1 is dated 2026-12-22. The next is 7.2.0 (CHG-5): `continued-titles` is a new option, and a dissertation prints them by default. Its changelog section is started.

- [x] Review `dev/CONVENTIONS.md` against the code, and decide or fix its open inconsistencies (every release)
- [x] Add a changelog entry for every user-visible change since 7.1.1: check `git log v7.1.1..main`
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

## Masking words in the body

- [x] Identifying words in the text are hidden with `mask: true` where they are marked, `[Temple University]{.masked}` (`apamaskbody.lua`, `masked-text`, `tests/mask-body.qmd`, 2026-12-22)

## Continued titles on long tables

`continued-titles`, on by default in `documentmode: thesis` (2026-12-22).

- [x] Print "Table 1 (continued)" over the repeated headings in .pdf and typst, and at the foot of the page header in .docx, where Word cannot vary a repeated row (`docxcontinued.lua`; checked in Word 16)
- [x] Words for it in `apalanguage.lua` (`table-continued`), fixtures (`tests/continued-titles-*.qmd`), and the list of tables naming each table once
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
