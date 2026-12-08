# apaquarto Development Priorities

Working checklist for apaquarto development. Check items off (`- [x]`) as they are finished, and add new items under the right section. Keep finished items in place until the next release, then move them to the **Done** section (and to `changelog.qmd`).

Last reviewed: 2026-12-06

## Before the next release

7.0.4 is dated 2026-12-06. The next is 7.0.5 unless a change calls for 7.1.0; start its changelog section with the first user-visible change.

- [x] Review `dev/CONVENTIONS.md` against the code, and decide or fix its open inconsistencies (every release). Done for 7.0.5 on 2026-12-07 and 2026-12-08: seven FILT-1 headers added, and rows 4 to 6 fixed; none is open.
- [ ] Add a changelog entry for every user-visible change since 7.0.4: check `git log v7.0.4..main`
- [ ] `make test` passes locally, with no new known failures
- [ ] `make check-options` passes, and `known_gaps` and `known_language_gaps` in `tests/check-options.R` are empty
- [ ] All three workflows pass: `test.yml`, `cross-platform.yml` (Windows, macOS, Linux), and `quarto-versions.yml` (oldest supported, release, pre-release).
- [ ] `quarto-required` in `_extension.yml` still matches the oldest Quarto in `quarto-versions.yml`
- [ ] `_extensions/apaquarto/apaquarto.docx` is not mid-patch (no `apaquarto-original-*` markers). Rendering `example.qmd` to .docx at the repository root leaves it patched; put it back with `git restore` afterwards.
- [ ] Render `example.qmd` in every format and mode (`make all`) and look at the pages
- [ ] Check that `quarto use template wjschne/apaquarto` gives a new project only what `.quartoignore` intends
- [ ] Rebuild `README.md` from `README.qmd`, and the website (`options.qmd`, `changelog.qmd`) into `docs/`
- [ ] Bump `version` in `_extension.yml` and set the changelog heading and date

## Known gaps between formats

From the changelog wishlist and `tests/README.md`. Each is a departure from FMT-1.

- [ ] .pdf document mode: `documentmode: doc` sets `example.qmd` almost as a manuscript (a title page of its own, running head, 15 pages), where typst sets the compact article `options.yml` describes ("similar to default LaTeX articles", 12 pages). Found in the 7.0.5 release check; 7.0.4 is the same, so not a regression.
- [ ] Student mode: typst prints the Author Note on a student paper's title page (`example.qmd`, `documentmode: stu`), which APA's student papers leave out. Check .pdf and .docx, and decide whether a student paper should drop it. Found in the 7.0.5 release check; 7.0.4 is the same.

## Structural debt

From [Known structural debt](../ARCHITECTURE.md#known-structural-debt) in `ARCHITECTURE.md`, which explains each one. Listed here only when there is a step to take.

## Infrastructure

- [x] The Windows job of `cross-platform.yml` could not install TeX Live packages: `tlmgr` stalled unpacking on the runner from 2026-12-03, when it used MSYS2's `xz` and `lz4` from Rtools. `TEXLIVE_PREFER_OWN=1` makes it use TeX Live's own (2026-12-07; windows passes again).

## Package quality

- [x] A fixture for the blank page fixed in 7.0.3: text that overfills a page just before a table or figure set in the text flow, in .pdf. Only `example.qmd` reproduces it now, by where its pages happen to break. (2026-12-07: `tests/latex-keep-full-page.qmd`, 26 one-line paragraphs ending page 2 before a figure; it fails with the 7.0.2 macro. A table in the same place never left a blank page.)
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
