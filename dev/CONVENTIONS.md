# apaquarto Conventions

The rules apaquarto follows, so that new filters and options look and behave
like the existing ones. Each rule has an ID (e.g., FILT-3) that commits,
changelog entries, and reviews can refer to.

This file says what to do. `ARCHITECTURE.md` says how apaquarto works: the
filter run order, the markers filters pass to each other, the shared helpers,
and how each format sets the page. A rule here that depends on one of those
facts links to it rather than repeating it, so that each fact has one home.

**Keeping this document current**

* A change that sets or changes a convention updates this file in the same
  commit. A change to how apaquarto works (a filter moved, a new marker, a new
  helper) updates `ARCHITECTURE.md` instead.
* Rules marked *Checked* are enforced by `make test` (`tests/run-tests.R`,
  `tests/check-options.R`). Others rely on review. Prefer adding a check over
  adding prose.
* Before each release, review this file against the code (see
  `dev/priorities.md`).
* Known departures from a rule are listed under [Open
  inconsistencies](#open-inconsistencies) until they are fixed or accepted as
  exceptions.

## New-feature checklist

For a new filter, option, or change to what a format writes:

- [ ] A fixture in `tests/` that fails before the change and passes after it, with an entry in `tests/expectations.yml` ([TEST](#tests))
- [ ] Every format the feature applies to handles it, or the gap is recorded ([FMT-1](#formats))
- [ ] A new filter is listed in `_extension.yml` at the right stage, starts with a header comment, and has a row in ARCHITECTURE.md's run-order table ([FILT](#filters))
- [ ] A new marker passed between filters has a row in ARCHITECTURE.md's contracts table ([FILT-4](#filters))
- [ ] A new option has an entry in `options.yml` ([OPT-1](#options-and-metadata)); a changed one has its entry changed to match ([OPT-5](#options-and-metadata))
- [ ] New words have English fallbacks and an entry in `apalanguage.lua`'s defaults ([LANG](#language))
- [ ] A changelog entry ([CHG](#changelog-and-commits))
- [ ] `make test` passes, and the reference doc is not left mid-patch ([TEST-5](#tests))

---

## Filters

**FILT-1: A filter does one job and says what it is at the top.**
A filter starts with a comment saying what it does, which formats it works
in, why it runs at its stage, and which filters before or after it it relies
on (see `floatnote.lua`). *Why:* the run order is what makes most bugs here,
and the reason for a filter's place is not visible in its code.

**FILT-2: A filter that does nothing in a format returns at the top.**
Test `FORMAT` (`if FORMAT ~= "docx" then return end`) before any `require`,
so the filter costs nothing elsewhere. Exception (decided 2026-12-03): a
filter that also runs in the `apanote` extension (`apaextractfigure`,
`embednote`, `apanote`) uses `quarto.doc.is_format()` where it needs a whole
family of formats, since outside apaquarto `is_format("html")` also matches
writers such as `revealjs` that `FORMAT == "html"` misses (as in
`apanote.lua`'s note spacing). An exact writer test still uses `FORMAT`.
A filter listed for all formats that
does real work in only some says so in its header and in ARCHITECTURE.md's
Formats column.

**FILT-3: Shared work goes through `utilsapa.lua` or a module.**
Before writing a helper, look in ARCHITECTURE.md's
[Shared helpers](../ARCHITECTURE.md#shared-helpers) table. Logic that two
filters need goes into `utilsapa.lua`, or into a module (`local M = {}` …
`return M`, loaded with `require`) when it belongs to one area, such as
`floatrecord.lua` or `referencedoc.lua`. A module is not listed as a filter in
`_extension.yml`.

**FILT-4: State between filters travels in named markers, recorded in
ARCHITECTURE.md.** A new attribute, class, `meta` key, or raw-output comment
that one filter writes and another reads gets a row in the
[contracts table](../ARCHITECTURE.md#contracts-between-filters) in the same
commit. Internal `meta` keys start with `apa` (e.g., `apa-float-labels`) and
are removed by their last reader when they should not reach the output.
*Why:* renaming a marker or moving a filter across a stage breaks a reader
that may be far away.

**FILT-5: One writer per thing.** A float's note is written inside the float
at post-quarto by the format's float writer (`floatnote`, `floatlatex`,
`formattypst`, `floatwithsubfigure`); `apanote` writes only what those cannot
see. The reference doc is written only by `docxreferencedoc`, through
`referencedoc.lua`, once per render. Appendices are detected only by
`crossrefprefix`. Do not add a second writer; extend the one there is.

**FILT-6: Reading Quarto's internals is a last resort, and guarded.** A
filter that depends on an undocumented Quarto or Pandoc shape adds it to
[Dependencies on Quarto internals](../ARCHITECTURE.md#dependencies-on-quarto-internals)
and, when the break would otherwise go unnoticed, a guard fixture that fails
when the shape changes (as `caption-shape.qmd` and `caption-delim.qmd` do).

**FILT-7: Stop the render only for a document that cannot be set; warn
otherwise.** Use `error()` with a message that names the field and how to fix
it (as `apaoneauthoraffiliation.lua` does for missing affiliations). For a
value apaquarto can work around, use `quarto.log.warning()`, say what was
used instead, and carry on (e.g., `blank-lines-above-author-note` that is
not a number).

## Formats

**FMT-1: A feature works in every format it applies to: .pdf (LaTeX), typst,
.docx, and .html.** When one format cannot do it yet, the gap goes in the
changelog wishlist and `dev/priorities.md`, not silently. A change described
as "in .pdf" is checked in typst too, since the two are meant to set the same
page.

**FMT-2: Layout is measured on the page, not judged from the source.**
Spacing, margins, and sizes match across .pdf, typst, and .docx to within a
point, as measured by `layout` checks. A change to page layout re-measures
the fixtures listed under
[Page layout across formats](../ARCHITECTURE.md#page-layout-across-formats).
*Why:* the source can stay the same while the page changes under it (Typst
0.12 moved paragraph spacing). *Checked* for the measured fixtures.

**FMT-3: The documented measure is the reference.** APA's 7th-edition rules
come first; where APA is silent, journal mode follows `JEP.pdf` (headings)
and `quote.pdf` (block quotations), and thesis mode follows the Temple
Graduate School handbook. Comments that set a number say where it comes from.

**FMT-4: Each document mode is handled by its short code.** Read the mode
with `utilsapa.mode(meta)` (`man`, `jou`, `doc`, `stu`, `thesis`), never from
the long name. A new mode-specific behavior is tested in every mode it
affects.

**FMT-5: Writer code stays with its writer.** LaTeX definitions go in
`apalatex.tex`, typst layout in `typst/typst-template.typ`, html styling in
`apa.scss`/`apa.css`, and Word styles in `apaquarto.docx` or
`docxreferencedoc`. A class a filter leaves for a writer must be understood
by every writer it reaches (see the class vocabulary in ARCHITECTURE.md).
Thesis pages keep their own renderers (`thesis*.lua`), not the format
writers.

## Options and metadata

**OPT-1: Every option a filter reads is documented in `options.yml`.**
`options.qmd` is written from it. Fields read on purpose but not for users
(internal markers, Quarto's own) go on the lists at the top of
`tests/check-options.R`, each list saying what it is for. *Checked*
(`make check-options` fails on a documented option no one reads, an
undocumented field that is read, and a stale list entry).

**OPT-2: Option names are kebab-case, as in Quarto** (`table-spacing`,
`blank-lines-above-title`). A per-element setting uses the document's option
name, as a chunk option or an attribute (`table-spacing` on one table).
Exceptions (recorded 2026-12-05): `shorttitle`, `floatsintext` and
`documentmode` keep the single-word names they came with from the apa7 LaTeX
class, and the fields Pandoc and Quarto name themselves (`mainfont`,
`papersize`, `linkcolor` and the like) keep theirs. A new name is kebab-case.

**OPT-3: Yes/no options are read with `utilsapa.flag(meta, key)`**: off when
absent or `false`, on otherwise. An option that is on unless turned off
passes its default, `utilsapa.flag(meta, key, true)` (as `ref-hyperlink`
is read). Either way `false` is off whether yaml reads it as a boolean or the
writer quotes it as a string, which a test of `meta[key] == false` misses
(`tests/flag-string-false.qmd`). Lengths are read with
`utilsapa.length_in_inches`, which accepts `in`, `cm`, `mm`, and `pt`. When
an option has a typst shape (e.g., `margin`), the other formats read the same
shape.

**OPT-4: Renaming an option keeps the old name working.** The old spelling is
still read (as `section-title-appendixes` is), the new one wins when both are
given, and the changelog says so.

**OPT-5: A change to what an option does, or to its default, changes its
entry in `options.yml`.** The entry says what the option now does, including
a default that differs by mode (as `suppress-author-note`'s does for a
student paper). apa7maker, the app that writes an apaquarto YAML header,
keeps a fingerprint of every option's entry and its default in
`_extension.yml` as they stood when the app last caught up with it
(`dev/options-reviewed.yml` there), and its weekly check fails when one
changes. A change that leaves the entry as it was is one the app never
hears about. *Checked* from apa7maker's side (`dev/check-options.R`), for
the options it offers.

## Language

**LANG-1: No user-visible word is hard-coded.** Read it with
`utilsapa.lang(meta, key, fallback)`, always passing the English fallback,
since the `apanote` extension runs without `apalanguage.lua`. A sentence that
may carry a link or emphasis, such as the CRediT introduction, is read with
`utilsapa.lang_inlines`, which keeps them; `lang` returns plain text.

**LANG-2: `apalanguage.lua` holds the only list of English defaults.**
`_extension.yml` has no `language:` block, so that no apaquarto default
overrides a Quarto translation. A new key is added there and documented in
`options.yml`'s language groups. *Checked* (language keys, by
`check-options.R`).

## Tests

**TEST-1: Every fix and feature gets a fixture.** The smallest `.qmd` that
shows the problem, with a comment at the top saying what should happen and
what used to happen. Fixtures for a GitHub issue name it (e.g.,
`issue-158-subfigure-notes.qmd`). See `tests/README.md`.

**TEST-2: Assert what the fixture is for.** A check that restates what a
renderer happens to write today breaks on every harmless change. Prefer
`contains`/`absent`/`order` on output text, and `layout` for anything about
the page. Made-up words (Alphaone, Headone) keep each target unique; words
measured with `rule-*` or `space-below` have no descenders.

**TEST-3: Snapshots are accepted on purpose.** Read the diff before
`make test-update`. Snapshots record what the Quarto pinned in `test.yml`
writes; raising that pin and updating snapshots go in the same commit.

**TEST-4: A known failure carries `known_failure:` with a reason.** A job that
passes while flagged fails, so the flag comes off when the problem is fixed.

**TEST-5: Check cadence.** `make check-options` and the fixtures for the area
after each change (`--filter`); the full `make test` before a push. Never
commit `_extensions/apaquarto/apaquarto.docx` straight after a docx render:
it may be mid-patch. *Checked* (`check_reference_doc()` in `run-tests.R`).

## Code

**CODE-1: Lua style.** Two-space indentation, `local` for everything that is
not a module's export, `snake_case` names for new functions and variables.
Comments say why, in plain sentences.

**CODE-2: Raw output goes through the writer's vocabulary.** Prefer emitting
a class or attribute the writer understands, or a command defined in
`apalatex.tex` or the typst template, over long raw strings built in a
filter. Escape text placed in raw XML with `utilsapa.xml_escape`.

**CODE-3: The extension ships only what it uses.** Every file in
`_extensions/apaquarto/` is a filter in `_extension.yml`, a module, a
template, or an asset the formats name. Scratch files stay out of it and out
of git.

**CODE-4: What a new project gets is set by `.quartoignore`.** A file added at
the repository root for development or the website is added there, one glob
per line, comments on lines of their own.

## Changelog and commits

**CHG-1: Every user-visible change gets an entry in `changelog.qmd`** under
the version being worked on, newest version first, with the date on the
first line.

**CHG-2: An entry is one sentence** that names the format(s) and mode it
applies to and says what now happens (and, for a fix, what happened before).
An issue is linked at the start of its entry
(`[#171](https://github.com/wjschne/apaquarto/issues/171)`). The reasoning
goes in the commit message, not the changelog.

**CHG-3: A commit's subject says what changed; its body says why** and how
each format handles it, and names the fixture that tests it. Stage files by
path; others may be editing the repository at the same time.

**CHG-4: Versions follow `_extension.yml`'s `version`**, which is what users
see in `quarto add`. Bump it with the changelog heading.

**CHG-5: The version says what an existing document will notice.** Compare
the release with the one before it, and take the largest that applies:

- **Major** (8.0.0): a document that rendered may now fail or need editing.
  Examples: an option removed or renamed, an option's meaning changed, the
  oldest supported Quarto (`quarto-required`) raised, the LaTeX class or
  engine replaced.
- **Minor** (7.1.0): an unedited document still renders, but prints
  something it would not have printed before, beyond a fix. Examples: a new
  option, mode or format feature; a default changed; a mode's layout redone.
- **Patch** (7.0.6): output moves closer to APA, to the other formats, or to
  what the docs already say. No new option and no default changed.

A fix that changes every page, such as spacing, is still a patch. A changed
default is minor even when it follows APA, because a document that did not
set the option prints differently.

---

## Open inconsistencies

Each needs a decision: fix it, or record it as an exception to the rule.
Started 2026-12-03. Reviewed against the code rule by rule on 2026-12-05,
which fixed what it found rather than listing it:

- FILT-1: header comments for `apamasked.lua`, `apastriptitle.lua` and
  `apaextractfigure.lua`.
- FILT-3, CODE-2: `docxreferencedoc.lua` uses `utilsapa.xml_escape` and
  `apastriptitle.lua` `utilsapa.trim` instead of copies of their own; the
  appendix heading test is `utilsapa.opens_appendix`, not three copies.
- FILT-4: the internal fields `wordn`, `jou-running-authors` and
  `affiliationsdifferent` are `apa-word-count`, `apa-running-authors` and
  `apa-affiliations-different`, each with a contracts row; `zerocitations`,
  which nothing read, is gone.
- OPT-3, FMT-4, LANG-1: `mask` and `floatsintext` are read with
  `utilsapa.flag`, a student paper with `utilsapa.mode`, and the Abstract,
  Impact Statement and Keywords headings with `utilsapa.lang`.
- OPT-2: the older single-word names recorded as an exception.
- CODE-3: the empty `apaquarto.md` and `styles.css` taken out of the
  extension.
- TEST-1: comments saying what should happen in `csl-length-compat.qmd` and
  `longtable-pagebreak.qmd`.

Reviewed again for 7.0.5 on 2026-12-07. Fixed: FILT-1 header comments,
saying formats and stage, for `apaafternote.lua`, `apacaption.lua`,
`apafloat.lua`, `apaheader.lua`, `apanote.lua`,
`apaoneauthoraffiliation.lua` and `docxstyler.lua`. Row 4 was fixed on
2026-12-08: `utilsapa.flag` takes a default, and every yes/no option is read
with it (OPT-3). Row 5 was fixed the same day: every word the filters
print is read with `utilsapa.lang`, including two that row 5 had missed
(the Email label and the word between the last two authors) and
`utilsapa.lua`'s own copy of it for journal labels
(`tests/frontmatter-words.qmd`). Row 6 was fixed the same day: the ten
writer tests that matched a pattern (`FORMAT:match 'docx'`) in
`frontmatter.lua`, `thesisfrontmatter.lua` and `utilsapa.page_break` test
`FORMAT ==`, as FILT-2 asks.

Resolved on 2026-12-03: 1 (`quarto.doc.is_format()` in `apanote.lua`, an
exception recorded under FILT-2), 2 (header comments added to
`floatwithsubfigure.lua`, `wordcount.lua`, `typst/formattypst.lua`, and
`utilsapa.lua`), and 3 (the common filters of a stage run before a format's
own, checked in Quarto's source and recorded in ARCHITECTURE.md). New rows
take the next number, 8, so that references to old rows stay valid.

Reviewed for 7.1.0 on 2026-12-14, against the code changed since 7.0.5.
Fixed: TEST-1 comments for the tall displays in `layout-equation.qmd` and
the lists in `layout-journal.qmd` and `layout-thesis.qmd`; FILT-4, the
`author-note` heading id that `formatlatex` and `typstfrontmatter` find
the note by, recorded in ARCHITECTURE.md; CHG-2, the format named in the
`suppress-author-note` entry. One row is open.

Reviewed for 7.1.1 on 2026-12-22, against the code changed since 7.1.0.
Fixed: FILT-2, `apamaskmetadata.lua` tests `FORMAT == "html"`; CODE-4,
`example-html.html` added to `.quartoignore`. Row 7 is still open.

Reviewed for 7.3.5 on 2026-12-30, against the code changed since 7.3.4.
Fixed: FILT-1, the header comments of `apafloatstoend.lua` and `floatlatex.lua`
say what they do before an appendix and with a package's wide table. No row is
open.

Reviewed for 7.3.4 on 2026-12-30, against the code changed since 7.3.3.
Fixed: FILT-1, the header comments of `docxreferencedoc.lua` and
`apaafternote.lua` say what they do for landscape pages, and that of
`frontmatterlayout.lua` names the filters that use it. No row is open.

Row 7 fixed on 2026-12-25, after 7.3.3: FILT-3, one `is_spacing` in
`frontmatterlayout.lua`, which `formatlatex` and `typstfrontmatter` both
use. No row is open.

Reviewed for 7.3.3 on 2026-12-25, against the code changed since 7.3.2.
Fixed: TEST-3, the snapshots of the renamed `citation-suffixes.qmd` renamed
with it. Row 7 is still open.

Reviewed for 7.3.2 on 2026-12-23, against the code changed since 7.3.1.
Fixed: TEST-2, `run-tests.R` reads a count written as `text` and `times`,
which it had passed over. Row 7 is still open.

Reviewed for 7.3.1 on 2026-12-23, against the code changed since 7.3.0.
Fixed: FILT-1, the header comment of `floatlatex.lua` says that it marks a
package's table for where it may be cut. Row 7 is still open.

Reviewed for 7.3.0 on 2026-12-22, against the code changed since 7.2.2:
nothing to fix. Row 7 is still open.

Reviewed for 7.2.2 on 2026-12-22, against the code changed since 7.2.1.
Fixed: FILT-1, the header comment of `floatlatex.lua` says that it gives a
journal's table the title of the floats it is cut into.

Reviewed for 7.2.1 on 2026-12-22, against the code changed since 7.2.0:
nothing to fix.

Reviewed for 7.2.0 on 2026-12-22, against the code changed since 7.1.1.
Fixed: FILT-1, the header comments of `floatlatex.lua`, `formattypst.lua`
and `docxreferencedoc.lua` say what they do for `continued-titles`. Row 7 is
still open.

| # | Rule | Departure | Suggested resolution |
|---|---|---|---|
