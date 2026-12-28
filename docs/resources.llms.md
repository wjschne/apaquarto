# Resources

## Working With apaquarto

These tutorials and tools are about apaquarto or were made to work with it.

### Tutorials

- [Creating an APA7 Manuscript in Quarto](https://nrdowling.com/d2mr/resources/guides/quarto-apa.html): A step-by-step guide for students, from installing Quarto to writing the paper in RStudio.
- [Quarto (and R Markdown)](https://experimentology.io/102-rmarkdown.html#writing-apa-format-papers): An appendix of the open textbook *Experimentology* that introduces Markdown, code, and citations in Quarto, and ends with writing an APA-format paper with apaquarto.

### R Packages

- [apa7](https://cran.r-project.org/web/packages/apa7/vignettes/apa7.html): Makes APA-style tables from fitted models and data frames, and formats statistics for text. It was designed to work with apaquarto.
- [apaTables](https://dstanley4.github.io/apaTables/): Makes complete APA-style tables from the output of an analysis, for Word and for Quarto. Its setup functions install its own copy of apaquarto, which differs a little from the standard release.
- [apabayes](https://www.gfrischkorn.org/apabayes/): Reports Bayesian models (brms, bmm) and structural equation models (lavaan, blavaan) in APA style, in text and in tables. It is still in development.
- [ggdiagram](https://wjschne.github.io/ggdiagram/): Draws path models, flowcharts, and other diagrams with ggplot2. The diagrams go in a document as any other figure does.

### Templates Built on apaquarto

- [apaquasi](https://github.com/DominiqueMakowski/apaquasi): Styles the first page of a .pdf as a preprint, with open science badges, a DOI, and links to materials, and leaves the rest to apaquarto. It is a prototype.

### AI Assistance

- [A Guide for AI Assistants](ai-guide.llms.md): A short page to give an AI assistant that is helping you write with apaquarto.
- [A Guide for AI Assistants (apa7)](https://wjschne.github.io/apa7/articles/ai-guide.html): The same kind of page for the apa7 package, for papers with tables and statistics made in R.
- [A Guide for AI Assistants (ggdiagram)](https://wjschne.github.io/ggdiagram/articles/ai-guide.html): The same kind of page for the ggdiagram package, for papers with path models, flowcharts, and other diagrams made in R.
- [format-apa-report](https://www.skillsdirectory.com/skills/pjt222-format-apa-report-39575fa8): Instructions that help Claude and other AI agents format a report with apaquarto or papaja. apaquarto is a Quarto extension, not an R package, so [install it as described here](installation.llms.md) rather than as the skill says.

## APA-Style Online

- [APA Style (apa.org)](https://apastyle.apa.org/)
- [APA Style Blog](https://apastyle.apa.org/blog)

## APA-Style Books

- American Psychological Association (2020). *Publication manual of the American Psychological Association* (7th ed.). Author. <https://doi.org/10.1037/0000173-000>
- American Psychological Association (2020). *Concise guide to APA Style: The official APA Style guide for students (7th ed.).* Author. <https://doi.org/10.1037/0000173-000>
- American Psychological Association (2021). *Mastering APA Style student workbook.* Author. <https://doi.org/10.1037/0000271-000>

## APA-Style Helper Functions in R

Many packages have helper functions for reporting statistics in and creating tables and figures in APA Style. Here are a few:

- [rempsyc](https://rempsyc.remi-theriault.com/index.html)
- [papaja](https://frederikaust.com/papaja_man/reporting.html)
- [apa](https://github.com/dgromer/apa)
- [apaTables](https://dstanley4.github.io/apaTables/)

## Alternatives to apaquarto

To my knowledge, there is no working quarto extension other than apaquarto that takes a comprehensive approach to APA style with output options in .docx, .html, and .pdf. However, there are other ways to automate the production of APA-style documents.

### APA style with knitr and $\LaTeX$

The ability to automate APA style via $\LaTeX$ has been around for some time—first via [apa](https://ctan.org/pkg/apa) (APA Style, 5th Edition), then via [apa6](https://ctan.org/pkg/apa6) (APA Style, 6th Edition), and now via [apa7](https://ctan.org/pkg/apa7) (APA Style, 7th Edition). To intermingle R code and $\LaTeX$ code in the same document, R-users could write in an .Rnw file using [sweave or knitr](https://support.posit.co/hc/en-us/articles/200552056-Using-Sweave-and-knitr). I still do so when I need the full flexibility of $\LaTeX$.

### APA style with Rmarkdown and papaja

Unfortunately, most psychology journals require submissions in MS Word (and most collaborators do as well). Learning $\LaTeX$ is fun for some people (e.g., me), but most will not bother. With the arrival of Rmarkdown, it became possible to automate document production with a system that takes just a few minutes to learn.

The [papaja](https://github.com/crsh/papaja) package by Frederick Aust uses Rmarkdown syntax and does a fantastic job of creating APA-style (6th Edition) documents in .pdf and [gets close to perfect .docx output](https://frederikaust.com/papaja_man/limitations.html#microsoft-word-documents). With a bit of tweaking, [papaja can do most of APA Style (7th Edition)](https://github.com/crsh/papaja/issues/342) for .pdf documents.
