# A Guide for AI Assistants

This page is written for AI assistants that help people write papers with apaquarto. It is a short account of how apaquarto works, the mistakes that are easy to make, and a complete document to start from. People may find it a useful summary, too.

If you use an AI assistant, give it the address of this page, or paste its text into the conversation. Without help, assistants tend to mix up apaquarto with papaja, the apa7 $\LaTeX$ class, and plain Quarto. A plain-text index of this website is at <https://wjschne.github.io/apaquarto/llms.txt>.

# What apaquarto is

apaquarto is a Quarto extension, not an R package. It turns one `.qmd` file into an APA Style (7th edition) document in any of four formats:

| Format            | Makes      | Notes                                     |
|:------------------|:-----------|:------------------------------------------|
| `apaquarto-docx`  | Word       | What most journals and coauthors ask for  |
| `apaquarto-html`  | A web page | Quick to render while writing             |
| `apaquarto-typst` | .pdf       | Needs nothing but Quarto                  |
| `apaquarto-pdf`   | .pdf       | Needs $\LaTeX$ (`quarto install tinytex`) |

It needs Quarto 1.9 or later (`quarto --version`). To add it to a folder that already has a document, run this in that folder:

``` bash
quarto add wjschne/apaquarto
```

To start a new folder with a template, run `quarto use template wjschne/apaquarto` instead. Both ask whether to trust the extension. Let the person answer, or ask them before you add `--no-prompt`.

[apa7](https://wjschne.github.io/apa7/) is a separate R package that makes APA-style tables and formats statistics. It works well with apaquarto, but apaquarto does not need it. If the paper has tables or statistics made in R, read its [guide for AI assistants](https://wjschne.github.io/apa7/articles/ai-guide.html), too.

[ggdiagram](https://wjschne.github.io/ggdiagram/) is a separate R package, too. It draws diagrams (e.g., path models, flowcharts, and causal diagrams) with ggplot2. If the paper needs one, read its [guide for AI assistants](https://wjschne.github.io/ggdiagram/articles/ai-guide.html). For plots of data, use ggplot2 itself.

# How to work

1.  Check that the `_extensions` folder with apaquarto in it is next to the document.
2.  Write the document in Markdown. Leave the formatting to apaquarto: the title page, running head, page numbers, headings, spacing, and reference list are made for you.
3.  Render it to every format the person needs (e.g., `quarto render paper.qmd --to apaquarto-docx`).
4.  Read the warnings. A citation or cross-reference that cannot be found is a warning in most formats, not an error.
5.  Look at the output, if you can. A field that apaquarto does not know is ignored without a warning, so a successful render does not mean that every setting worked.

Do not guess the name of a field. They are all on the [options page](options.llms.md).

# A complete document

This document has the parts that most papers need. It uses the R packages ggplot2 and apa7. The names, the ORCID, and the text are placeholders.

```` default
---
title: "Supplement Type and Tooth Growth"
shorttitle: "Supplements and Tooth Growth"
author:
  - name: Jane Doe
    corresponding: true
    orcid: 0000-0000-0000-0001
    email: jane@example.edu
    affiliations:
      - id: example
        name: Example University
        department: Department of Psychology
        city: Philadelphia
        region: PA
  - name: John Roe
    affiliations:
      - ref: example
author-note:
  disclosures:
    conflict-of-interest: "The authors have no conflicts of interest to disclose."
abstract: "One paragraph that summarizes the paper."
keywords: [supplements, tooth growth]
bibliography: references.bib
format:
  apaquarto-docx: default
  apaquarto-typst:
    documentmode: manuscript
---

```{r}
#| label: setup
#| include: false
library(ggplot2)
library(apa7)

growth <- ToothGrowth
growth$supp <- factor(
  growth$supp,
  levels = c("OJ", "VC"),
  labels = c("Orange juice", "Ascorbic acid")
)

test <- t.test(len ~ supp, data = growth)

# APA style omits the zero before a decimal that cannot exceed 1
p_value <- sub("^0", "", sprintf("%.3f", test$p.value))
```

The introduction starts here, without a heading. @cohen2003applied described
methods for comparing groups. Others can be cited in parentheses
[e.g., @cohen2003applied, 35-41].

# Method

## Participants

The sample was 60 guinea pigs. The materials are listed at the end
(see @apx-materials).

# Results

Growth by supplement is in @tbl-growth and @fig-growth. The difference was not
statistically significant, *t*(`r sprintf("%.2f", test$parameter)`) =
`r sprintf("%.2f", test$statistic)`, *p* = `r p_value`.

```{r}
#| label: tbl-growth
#| tbl-cap: Tooth Growth by Supplement
#| apa-note: Growth is in the units of the original data.
growth_table <- data.frame(
  Supplement = levels(growth$supp),
  n = as.vector(table(growth$supp)),
  M = as.vector(tapply(growth$len, growth$supp, mean)),
  SD = as.vector(tapply(growth$len, growth$supp, sd))
)

apa_flextable(growth_table)
```

```{r}
#| label: fig-growth
#| fig-cap: Distribution of Tooth Growth by Supplement
#| fig-alt: Two box plots. The median is higher for orange juice than for ascorbic acid, and the boxes overlap.
#| apa-note: The line in each box is the median.
#| fig-height: 4
ggplot(growth, aes(supp, len)) +
  geom_boxplot() +
  labs(x = "Supplement", y = "Growth") +
  theme_classic()
```

# Discussion

The discussion goes here.

# References

::: {#refs}
:::

# Study Materials {#apx-materials}

The appendix goes here.
````

It needs a file called `references.bib` in the same folder:

``` bibtex
@book{cohen2003applied,
  title     = {Applied multiple regression/correlation analysis for the behavioral sciences},
  author    = {Cohen, Jacob and Cohen, Patricia and West, Stephen G. and Aiken, Leona S.},
  year      = {2003},
  edition   = {3rd},
  publisher = {Lawrence Erlbaum Associates}
}
```

The other statements that go under `disclosures` are `study-registration`, `data-sharing`, `related-report`, `financial-support`, `gratitude`, and `authorship-agreements`. Each is a full sentence. They print in the author note, in the order that APA Style sets.

# What to use

| To do this | Use |
|:---|:---|
| Cite in parentheses | `[@key]`, `[@key1; @key2]`, `[@key, 35-41]` |
| Cite in a sentence | `@key`, or `@key [35]` with a page |
| Cite with a possessive | `@key ['s] theory` |
| Mention a table, figure, or appendix | `@tbl-id`, `@fig-id`, `@apx-id` |
| Add a note below a table or figure | `apa-note`, as a chunk option or an attribute |
| Write a note without the word *Note* | Begin the `apa-note` with `NoNote` |
| Explain significance stars in a note | `^\*^*p* < .05. ^\*\*^*p* < .01.` |
| Insert an image | `![Title](file.png){#fig-id fig-alt="Description" apa-note="Note"}` |
| Title a Markdown table | `: Title {#tbl-id apa-note="Note"}` below the table |
| Add an appendix | `# Descriptive Title {#apx-id}` after the references |
| Continue a paragraph after a block quotation | A `::: {.NoIndent}` div |
| Choose a layout in .pdf | `documentmode`: `manuscript`, `journal`, `document`, or `student` |
| Write a student paper | `documentmode: student` with `course`, `professor`, and `duedate` |
| Write a Temple University thesis or dissertation | `documentmode: thesis` (see the [tutorial](thesis-tutorial.llms.md)) |
| Span both columns in journal mode | The chunk option `apa-twocolumn: true` |
| Put tables and figures at the end | `floatsintext: false` |
| Number the lines | `numbered-lines: true` |
| Hide the authors for peer review | `mask: true`, `masked-citations`, and `[words]{.masked}` ([more](#masked-review)) |
| Mark studies in a meta-analysis | List them in `nocite` |

Details are in [APA Markdown](writing.llms.md) and [Options](options.llms.md). To convert a Word document, see [Convert](convert.llms.md).

## Masked review

`[Example University]{.masked}` prints as “\[masked\]” when `mask` is `true`. That suits a name, but “\[masked\] earlier work” tells reviewers that the work is the authors’ own. Where the words around it would give the authors away, write both versions:

``` markdown
This study builds on [our earlier study]{.content-visible unless-meta="mask"}[an
earlier study]{.content-visible when-meta="mask"} [@reyes2020].
```

After acceptance, set `mask: false`, and the same file prints everything.

## Converting from papaja

| papaja | apaquarto |
|:---|:---|
| `output: papaja::apa6_pdf` | `format:` with `apaquarto-docx`, `apaquarto-typst`, or `apaquarto-pdf` |
| `classoption: "man"` | `documentmode: manuscript` |
| `affiliation:` with `id` and `institution` | `affiliations:` under each author, with `id`, `name`, and `ref` |
| `role:` | `roles:`, in the words of the [CRediT roles](options.llms.md#author-roles) |
| `authornote:` | The fields of `author-note: disclosures:` |
| `linenumbers: yes` | `numbered-lines: true` |
| `floatsintext: no` | `floatsintext: false` |
| `\@ref(fig:plot)`, `\@ref(tab:desc)` | `@fig-plot`, `@tbl-desc`, without typing “Figure” or “Table” |
| `fig.cap = "Title. More text."` | `fig-cap: Title`, with the rest in `apa-note` |
| `apa_table(d, caption, note)` | `apa7::apa_flextable(d)`, with `tbl-cap` and `apa-note` |
| `apa_print()` | Inline code, or keep it, which means that papaja must stay installed |
| `appendix: "appendix.Rmd"` | The text itself, after the references, under `# Title {#apx-id}` |

# Mistakes that are easy to make

| Mistake | What happens | Instead |
|:---|:---|:---|
| `format: docx` or `format: pdf` | Plain Quarto, not APA Style | `apaquarto-docx`, `apaquarto-pdf` |
| Options from papaja or the apa7 class (e.g., `class: man`, `donotrepeattitle`) | Ignored without a warning | The names on the [options page](options.llms.md) |
| `conflict of interest:` with spaces | The disclosure is left out without a warning | `conflict-of-interest:` |
| Typing “Table 1” or “(Cohen et al., 2003)” | Nothing updates, links, or reaches the reference list | `@tbl-id`, `[@key]` |
| A label without its prefix (e.g., `label: growth`) | No number and no APA title | `label: fig-growth` or `label: tbl-growth` |
| Typing “*Note.*” under a table | The note is not part of the table | `apa-note` |
| Stars as `\**p* < .05` in the `apa-note` of a code chunk | The note prints as garbled bold text | `^\*^*p* < .05` |
| Titling an appendix “Appendix A” | The word *Appendix* is there twice | A descriptive title with `{#apx-id}` |
| Typing the reference list | It does not follow the citations | `bibliography` and the `refs` div |
| Setting a `csl`, font, or margin to get APA Style | It is not needed | Leave them out |
| `apaquarto-pdf` and `apaquarto-typst` in one document | Both write the same .pdf file, so one replaces the other | Choose one, or give one an `output-file` |
| A citation key that is not in the `.bib` file | A warning in most formats, but an error in `apaquarto-typst` | Check every key |

More to keep in mind:

- Give every author an affiliation, and mark one author with `corresponding: true`. Otherwise the render prints an error message, even though it finishes.
- A heading that says *Introduction* at the start of the paper is not APA Style. apaquarto removes it.
- Headings (at every level) and table and figure titles are in title case.
- Code is hidden by default (`echo: false`).
- Put quotation marks around a title or abstract that has a colon in it.
- Not every table package works the same way in every format. apa7, flextable, and Markdown tables are a safe start.
- `apa_flextable()` formats the names in a column called `Variable` for display, so “mpg” becomes “Mpg”. Write labels that readers will understand (e.g., “Miles per gallon”).
- Do not edit the files in `_extensions`. An update replaces them.

# What to leave to the author

A paper is a scholarly record, so some things must not be filled in to make it look complete.

- **Do not invent references.** Cite only sources that the person gave you or that you have looked up, and check each entry in the `.bib` file, including its DOI. Say so if you could not check one. If you remember a source but cannot look it up, do not cite it in the paper. Write **\[citation needed\]** there, and suggest the source in your reply for the person to check.
- **Do not invent results.** Compute statistics in code, as the example does, rather than typing them. Do not make up data unless the person asks for simulated data, and then say in the paper that they are simulated.
- **Do not invent facts about the authors or the study.** ORCIDs, author roles, funding, conflicts of interest, preregistration, and ethics approval must come from the person. Leave a field out and tell them about it rather than guessing.
- **Remind the person to check the rules on AI use.** Journals, instructors, and graduate schools differ in what they allow and in how they want it disclosed.
- **Be careful with confidential material.** Do not ask for data that identify participants or students. Column names or simulated data are usually enough to write the code.

# Before you finish

- The document renders in every format that the person needs.
- There are no warnings about citations or cross-references.
- Every field in the YAML is on the options page or is a Quarto option.
- The title page, notes, and appendices look right in the output.
- The person has a list of the placeholders that are left and of anything you could not check.
