# apaquarto Development Priorities

Working checklist for apaquarto development. Check items off (`- [x]`) as they are finished, and add new items under the right section. Keep finished items in place until the next release, then move them to the **Done** section (and to `changelog.qmd`).

Last reviewed: 2026-12-03

## Before the next release

The release is 7.0.2 unless a change calls for 7.1.0. Its changelog section is already started (dated 2026-10-07; update the date on release).

- [ ] Review `dev/CONVENTIONS.md` against the code, and decide or fix its open inconsistencies (every release). Started 2026-12-03; rows 1 to 3 were resolved the same day and none is open, but the rule-by-rule review against the code is still to do.
- [ ] Add a changelog entry for every user-visible change since 7.0.1: check `git log` (e.g., the appendix link anchors from #176, the thesis title page and copyright-page fixes, the per-table `table-spacing`)
- [ ] `make test` passes locally, with no new known failures
- [ ] `make check-options` passes, and `known_gaps` and `known_language_gaps` in `tests/check-options.R` are empty
- [ ] All three workflows pass: `test.yml`, `cross-platform.yml` (Windows, macOS, Linux), and `quarto-versions.yml` (oldest supported, release, pre-release)
- [ ] `quarto-required` in `_extension.yml` still matches the oldest Quarto in `quarto-versions.yml`
- [ ] `_extensions/apaquarto/apaquarto.docx` is not mid-patch (no `apaquarto-original-*` markers)
- [ ] Render `example.qmd` in every format and mode (`make all`) and look at the pages
- [ ] Check that `quarto use template wjschne/apaquarto` gives a new project only what `.quartoignore` intends
- [ ] Rebuild `README.md` from `README.qmd`, and the website (`options.qmd`, `changelog.qmd`) into `docs/`
- [ ] Bump `version` in `_extension.yml` and set the changelog heading and date

## Known gaps between formats

From the changelog wishlist and `tests/README.md`. Each is a departure from FMT-1.

- [x] .docx: a multipanel figure whose panels carry their own labels sets the panels one under the other instead of side by side (fixed 2026-09-21 in `06c9662`, which took the `known_failure` flag off; `tests/README.md` still described it as open until 2026-12-03)
- [ ] .pdf journal mode: make tables fit the column automatically
- [ ] .docx: right-align equation numbers

## Structural debt

From [Known structural debt](../ARCHITECTURE.md#known-structural-debt) in `ARCHITECTURE.md`, which explains each one. Listed here only when there is a step to take.

- [ ] Two docx renders at once against the same installed `apaquarto.docx` can race on it. Decide whether to copy the reference doc per render or to lock it.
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
