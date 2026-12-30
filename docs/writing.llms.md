# APA Style via Markdown

A good place to start learning about writing Quarto documents is [here](https://quarto.org/docs/get-started/authoring/rstudio.html). I will cover material needed to use apaquarto to write an APA Style document in Markdown text.

[Markdown](https://daringfireball.net/projects/markdown/) makes writing in a consistent style straightforward and easy. Its plain-text format was designed to be easy to read and easy to write, yet also flexible and specific enough that it could be converted automatically into fully formatted documents.

If you are used to writing with a word processor (e.g., MS Word, Google Docs), it might feel disconcerting to not see what the document will look like as you type. This feeling will pass, and the benefits of typing in a plain-text format will become evident. While writing in APA style, the plain-text Markdown approach prevents the introduction of many inconsistencies and makes it much easier to spot and fix any inconsistencies that are already present.

# Create a Quarto Document

To create a Quarto document in RStudio, in the menu (See [Figure 1](#fig-newquarto)), click *File → New File → Quarto Document*.

[![](img/newquartodocument.png)](img/newquartodocument.png "Figure 1: Create new Quarto document from the RStudio menu")

Figure 1

Create new Quarto document from the RStudio menu

The resulting file can be edited. Here is an annotated example of a short Quarto document:

``` default
---                                
title: My Title                       # <1>
author: W. Joel Schneider             # <1>
---                                

This is plain text.                   # <2>
A pair of asterisks makes *italics*.  # <2>
Two asterisks will **bold** text.     # <2> 

```{r}                                # <3>
x <- 5                                # <3>
```                                   # <3>
```

1.  The yaml between pairs of three hyphens (`---`) contains “metadata” (information about the document) such as the document’s title, author, format, and so forth. YAML (Yet Another Markup Language) has pairs of keys and values separated with colons. For example, `title: My Title` is has a key of `title` and a value of `My Title`.
2.  Markdown text below the yaml becomes part of the document’s content.
3.  Anything between pairs of three backticks (```` ``` ````) is code. The `r` between the curly braces (`{r}`) means to run the code in R rather than some other language (e.g., Python or Julia). In this example, `x <- 5` means “Define a new variable `x` and set it equal to 5.”

# Basic Styling

A comprehensive guide to Markdown conventions in Quarto is [here](https://quarto.org/docs/authoring/markdown-basics.html). Some highlights:

[TABLE]

# Headings in APA Style

APA Style differentiates between [headings at 5 levels](https://apastyle.apa.org/style-grammar-guidelines/paper-format/headings). All headings should be in title case according to [these rules and exceptions](https://apastyle.apa.org/style-grammar-guidelines/capitalization/title-case).

> **TIP:**
>
> Quarto works best when there is *at least one blank line above and below the heading*. If you forget to follow this advice, Quarto will try its best, but it might not parse the document correctly.

In markdown, a heading starts with the `#`, followed by a space, and then the text of the heading. The number of `#`s in a row determines the level of the heading:

    # Level 1 Heading

    ## Level 2 Heading

    ### Level 3 Heading

    #### Level 4 Heading

    ##### Level 5 Heading

## Level 1 Headings

APA Style reserves a small number of level-1 headings with standard names:

- Method
- Results
- Discussion
- References
- Appendices

There should be no level-1 heading for the introduction. The title acts as the heading for the introduction, and apaquarto places it there automatically.

## Levels 2–5

Readers are better able to follow your ideas if you differentiate long sections in your document with headings. I try limit my writing to just levels 1 and 2, but sometimes level 3 headings are needed. I am sparing to the point of stinginess with levels 4 and 5.

## What Can Follow a Heading

- Anything can follow immediately after headings at levels 1–3, including other headings.
- Headings at levels 4 and 5 must have text paragraphs below them. Why? When rendered, level-4 and level-5 headings appear on the same line as the paragraphs they summarize.

&nbsp;

    # Level 1 Heading

    This paragraph follows the level-1 heading.

    ## Level 2 Heading 

    ### This Level-3 Heading Directly Follows the Level-2 Heading.

    This paragraph follows the level-3 heading.

    #### Level 4 Heading

    This paragraph will appear on the same line as the level-4 heading.

    Subsequent paragraphs go on their own lines.

    ##### Level 5 Heading

    This paragraph will appear on the same line as the level-5 heading.

    Subsequent paragraphs go on their own lines.

# Level 1 Heading

This paragraph follows the level-1 heading.

## Level 2 Heading

### This Level-3 Heading Directly Follows the Level-2 Heading.

This paragraph follows the level-3 heading.

#### Level 4 Heading.

This paragraph will appear on the same line as the level-4 heading.

Subsequent paragraphs go on their own lines.

##### Level 5 Heading.

This paragraph will appear on the same line as the level-5 heading.

Subsequent paragraphs go on their own lines.

## Block Quotes and Suppressing Indentation

Sometimes you want to give a longer quote that needs to go in its own paragraph. Block quotes are on their own line starting with the `>` character. For example, Jane Austen’s ([1814/1990](#ref-austenMansfieldPark1990)) *Mansfield Park* has some memorable insights about the mind:

``` default
> If any one faculty of our nature may be called more wonderful than the rest, I do think it is memory. There seems something more speakingly incomprehensible in the powers, the failures, the inequalities of memory, than in any other of our intelligences. The memory is sometimes so retentive, so serviceable, so obedient; at others, so bewildered and so weak; and at others again, so tyrannic, so beyond control! We are, to be sure, a miracle every way; but our powers of recollecting and of forgetting do seem peculiarly past finding out. (p. 163)
```

If your quote has multiple paragraphs, like this passage from Brown ([2012](#ref-brownHowKilledPluto2012)), separate them with a lone `>` character between the lines:

    > In the entire field of astronomy, there is no word other than planet that has a precise, lawyerly definition, in which certain criteria are specifically enumerated. Why does planet have such a definition but star, galaxy, and giant molecular cloud do not? Because in astronomy, as in most sciences, scientists work by concepts rather than by definitions. The concept of a star is clear; a star is a collection of gas with fusion reactions in the interior giving off energy. A galaxy is a large, bound collection of stars. A giant molecular cloud is a giant cloud of molecules. The concept of a planet—in the eight-planet solar system—is equally simple to state. A planet is a one of a small number of bodies that dominate a planetary system. That is a concept, not a definition. How would you write that down in a precise definition?
    >
    > I wouldn’t. Once you write down a definition with lawyerly precision, you get the lawyers involved in deciding whether or not your objects are planets. Astronomers work in concepts. We rarely call in the attorneys for adjudication. (p. 242)

If the text after a quote is a new paragraph, you can create it in the usual fashion (i.e., plain text with an empty line between the block text and the new paragraph). However, if the text after a quote is part of the same paragraph, you can suppress the indentation by creating a div with the .NoIndent class. As an example:

    Initial paragraph

    > Block quote paragraph

    :::{.NoIndent}
    Because this sentence continues the initial paragraph, 
    the indentation is suppresed.
    :::

### Attributions

To end a quotation with a dash attribution, as an epigraph often is, make its last paragraph begin with an em dash. Typing three hyphens (`---`) gives one:

    > We are, to be sure, a miracle every way.
    >
    > --- Jane Austen, *Mansfield Park* [-@austenMansfieldPark1990]

The attribution is set against the right edge of the quotation with no first-line indent, in every format. It keeps its formatting, and a citation in it works as any other does. APA style cites a block quotation in parentheses after its final punctuation, as in the examples above, so an attribution is for when you want the other look.

A quotation whose last paragraph only happens to begin with a dash (the last line of a dialogue, say) is left as it is when you put it inside a `no-attribution` div:

    ::: no-attribution
    > --- Where are you going?
    >
    > --- Out.
    :::

# Figures

Plots for figures can be created via code chunks. A pre-existing figure can be imported directly via markdown.

## Figures in Code Chunks

[Code chunk](https://quarto.org/docs/computations/r.html) (also known as *code blocks*) are special sections of a Quarto document that run code. Quarto supports many programming languages, but I will focus on R.

An empty code chunk looks like this:

```` markdown
```{r}

```
````

Those are not single quotes (`'`) that fence in the code chunk. Those are backticks (`` ` ``), which are usually above the Tab key on most keyboards in the US.

[![](img/keyboardwithbacktick.jpeg)](img/keyboardwithbacktick.jpeg "Figure 2: Keyboard with backtick hightlighted")

Figure 2

Keyboard with backtick hightlighted

Directly typing the three backticks and the curly braces needed for a code chunk can be tedious. In RStudio, use the keyboard shortcut to create chunks. If keyboard shortcuts are hard to remember, there is a green button with a white “C” in RStudio’s toolbar that creates code chunks. ![Insert Code Chunk Button](img/insertchunk.png)

At a minimum, an APA-Style figure needs a unique label with the `fig-` prefix, a caption in [title case](https://apastyle.apa.org/style-grammar-guidelines/capitalization/title-case) specified with `fig-cap`, and code for the plot.

```` markdown
```{r}
#| label: fig-myplot
#| fig-cap: This Is the Figure Caption.
library(tidyverse)
tibble(x = seq(0, 8, .01),
       y = dlnorm(x)) %>% 
  ggplot(aes(x,y)) + 
  geom_area(fill = "royalblue", alpha = .5)
```
````

[![](writing_files/figure-html/fig-myplot-1.png)](writing_files/figure-html/fig-myplot-1.png "Figure 3: This Is the Figure Caption.")

Figure 3

This Is the Figure Caption.

[Code chunk options](https://quarto.org/docs/computations/r.html#chunk-options) like `label` and and `fig-cap` options are preceded by `#|`. They tell Quarto about how to run the code and present it the document.

## Graphics Devices

R draws each figure through a graphics device, and apaquarto names one for every format so that the same document draws the same way everywhere:

| Format            | Device     | R package  |
|-------------------|------------|------------|
| `apaquarto-html`  | `svglite`  | svglite    |
| `apaquarto-typst` | `svglite`  | svglite    |
| `apaquarto-docx`  | `ragg_png` | ragg       |
| `apaquarto-pdf`   | `pdf`      | (built in) |

So a document with R chunks needs the svglite and ragg packages:

``` r
install.packages(c("svglite", "ragg"))
```

These are chosen partly to keep clear of R’s own `svg()` and `png()` devices, which draw through cairo. On macOS cairo comes from XQuartz, and on a machine without it a render stops at the first chunk that draws anything:

    Error in dev.control(displaylist = if (record) "enable" else "inhibit") :
      dev.control() called without an open graphics device

followed by a long list of libraries it could not load from `/opt/X11`. If you see this, check that svglite and ragg are installed. A document in a plain Quarto format rather than an apaquarto one is on R’s cairo devices and can hit the same wall; naming a device in the document settles it:

``` yaml
knitr:
  opts_chunk:
    dev: svglite
```

## Notes below Figures and Tables

APA style distinguishes between three types of table notes, each of which need to be in separate paragraphs:

- *General Note.* Contains definitions, abbreviations, and other information needed to understand the table, as well as copyright information.
- *Specific Note.* These are notes about specific cells in the table, often in form of footnotes with lowercase letters as markers. Each footnote is in the same paragraph. The *APA Manual* recommends making the the footnote marker in superscript. The space that separates the marker from the the explanatory text should also be in superscript, hence the `^&nbsp;^` at the beginning of th footnote text.
- *Probability Note.* This note explains the meanings of probability markers (e.g., \* *p* \< .05; \*\* *p* \< .001; \*\*\* *p* \< .001).

You can add a general note below a figure or table with the chunk option `apa-note`. The note can have markdown formatting (e.g, bolding and italics).

```` markdown
```{r}
#| label: fig-myplot2
#| fig-cap: This Is the Figure Caption.
#| apa-note: This is the note below the figure.

library(tidyverse)
tibble(x = seq(0, 1, .001),
       y = dbeta(x,8,2)) %>% 
  ggplot(aes(x,y)) + 
  geom_area(fill = "royalblue", alpha = .5)
```
````

[![](writing_files/figure-html/fig-myplot2-1.png)](writing_files/figure-html/fig-myplot2-1.png "Figure 4: This Is the Figure Caption.")

Figure 4

This Is the Figure Caption.

*Note*. This is the note below the figure.

### Notes in Formats Outside of apaquarto Documents

A user might want a note below a figure in a document that is not otherwise in APA-style. The apaquarto extension has the `apanote` filter that can add table notes to a non-apaquarto Quarto document. For example:

``` yaml
---
title: "An ordinary document"
format: html
filters:
  - quarto
  - apanote
---
```

The `quarto` line is part of it. A filter named on its own runs before Quarto builds its figures and tables, so there would be nothing for a note to attach to; naming `quarto` first puts `apanote` after that work, which is where it belongs.

`apanote` is a small companion extension that is installed alongside apaquarto and names a few of its filters. Nothing else of apaquarto comes with them: no title page, no APA headings, no stylesheet. The note is written in place below its figure or table and takes whatever styling the document already has.

Notes on figures and tables written in code chunks, on markdown images, and on markdown tables are all read. Which of them survive depends on the format:

| Format | A figure | A table | A figure laid out in panels |
|----|----|----|----|
| `html`, `revealjs` | yes | yes | each panel’s own note, but not the note of the whole figure |
| `docx` | yes | yes | each panel’s own note, but not the note of the whole figure |
| `typst` | yes | no | no |
| `pdf` | no | no | no |
| `gfm` and other plain markdown | no | no | no |

The gaps are not arbitrary. A note belonging to a whole figure of panels, rather than to any one panel, is written by a filter that runs at a later point in the render than the ones `apanote` names, and `apanote` has no way of naming that point: an extension that lists its filters as plain paths, which is what every Quarto before 1.9 can read, gets to choose only between running before Quarto’s own work and after it. In typst a note on a markdown table is lost because Quarto’s typst writer has turned the table into typst before the filter runs, and a figure of panels is built by apaquarto’s own typst code, which is not part of `apanote`. In .pdf the notes are set by the LaTeX machinery that comes with `apaquarto-pdf`, and in plain markdown Quarto builds no figures or tables for a note to attach to.

All of these work in full in apaquarto’s own formats. `apanote` is for a document that is not otherwise in APA style; a document that is, should name an apaquarto format instead.

### Omit “Note” Prefix in apa-note

By default, the first paragraph of the `apa-note` has a prefix added (*Note.* ). If you wish to omit this prefix (i.e., for a specific note or a probability note), start the note with “NoNote” like so:

```` markdown
```{r}
#| label: fig-myplot4
#| fig-cap: This Is the Figure Caption.
#| apa-note: NoNote \\* *p* < .05; \\*\\* *p* < .01

library(tidyverse)
tibble(x = seq(0, 1, .001),
       y = dbeta(x,8,2)) %>% 
  ggplot(aes(x,y)) + 
  geom_area(fill = "royalblue", alpha = .5)
```
````

[![](writing_files/figure-html/fig-myplot4-1.png)](writing_files/figure-html/fig-myplot4-1.png "Figure 5: This Is the Figure Caption.")

Figure 5

This Is the Figure Caption.

\* *p* \< .05; \*\* *p* \< .01

### Multi-Paragraph Notes

If you need multiple paragraphs in the note, separate them with a yaml sequence.

```` markdown
```{r}
#| label: tbl-penguins
#| tbl-cap: Some Descriptives
#| apa-note: 
#|   - First paragraph.
#|   - Second paragraph.

library(flextable)

penguins %>% 
  select(-year, -island, -sex) %>% 
    rename_with(
    \(x) str_replace_all(x, c(len = "length", dep = "depth")) %>%
      snakecase::to_title_case()) %>% 
  na.omit() %>%
  summarizor(by = "Species") %>% 
  as_flextable()  %>% 
  theme_apa() %>% 
  valign(valign = "top") %>% 
  surround(i = ~ stat == "mean_sd",
           border.top = flextable::fp_border_default()) %>% 
  set_header_labels(variable = "Variable", stat = "Descriptive")
```
````

[TABLE]

Table 1

Some Descriptives

*Note*. First paragraph.

Second paragraph.

## Importing Figures with Markdown

Comprehensive details on importing and formatting figures with Markdown is [here](https://quarto.org/docs/authoring/figures.html).

The Markdown syntax for creating a figure is

`![caption](file){#fig-label}`

For example,

`![My Caption](myimage.png){#fig-myimage}`

Note that in this context the figure label must start with `#fig-`. Additional information can be inserted into the curly braces. Some common options:

- `fig-alt` An accessible description of the image. It is usually not immediately visible, but it is available to a screen reader.
- `width` Image width
- `apa-note` A note below the figure

For example, in the same same folder as my Quarto document, there is an image file `sampleimage.png`. We can display this image like so:

``` markdown
![A Simple Mediation Model](sampleimage.png){
  #fig-myimportedimage 
  width="5in" 
  fig-alt="A mediation model in which A causes B, and B causes C." 
  apa-note="Variable A indirectly causes Variable C."
  }
```

[![A path diagram in which A causes B, and B causes C.](sampleimage.png)](sampleimage.png "Figure 6: A Simple Mediation Model")

Figure 6

A Simple Mediation Model

*Note*. Variable A indirectly causes Variable C.

## Figure References

In APA style, we often refer to specific tables and figures by their order in the text (e.g., Figure 2, Table 4). Keeping track of which is which is a pain, especially if you decide to reorder them. In Quarto documents, we instead refer to their labels, which are converted to the right numbers later. To refer to the figure created by the code above, we would type `@fig-myplot`, which will be converted to [Figure 3](#fig-myplot).

# Tables

As with figures, we can create tables in code chunks or make them directly with Markdown.

## Tables in Code Chunks

The chunk label must begin with `tbl-` instead of `fig-`. The caption is set with `tbl-cap`. I like making tables with [flextable](https://ardata-fr.github.io/flextable-book/) because it ports to to the .docx format without hassle.

```` markdown
```{r}
#| label: tbl-mytable
#| tbl-cap: My Table
#| ft.align: left
#| apa-note: A note below table
library(tidyverse)
library(flextable)

tibble(Letters = c("A", "B", "C"), 
       Numbers = 1:3) %>% 
  flextable() %>% 
  theme_apa() 
```
````

| Letters | Numbers |
|---------|---------|
| A       | 1       |
| B       | 2       |
| C       | 3       |

Table 2

My Table

*Note*. A note below table

## Tables Made Directly with Markdown

You can create tables with Markdown in several ways. See [here](https://quarto.org/docs/authoring/tables.html#markdown-tables) for details. If you need to make a more complex table in Markdown, I suggest using [RStudio’s visual editor](https://quarto.org/docs/visual-editor/content.html#editing-tables). Here is an example of a simple table:

``` markdown

| Letters | Numbers |
|:-------:|:-------:|
| A       | 1       |
| B       | 2       |
| C       | 3       |

: My Caption {#tbl-mytable2 apa-note="Note below table" data-quarto-disable-processing="true"}
```

| Letters | Numbers |
|:-------:|:-------:|
|    A    |    1    |
|    B    |    2    |
|    C    |    3    |

Table 3

My Caption

*Note*. Note below table

## Tables and Figures Spanning Two Columns in Journal Mode (.pdf and Typst)

When creating tables and figures in journal mode, care must be taken not to make figures and tables wider than the columns, otherwise sometimes makes them disappear (and sometimes takes large swaths of text with it). Typst output handles wide floats more gracefully, but the same option applies.

In journal mode, a table taller than a page is divided between its rows, with the column headings repeated and the title *Table 1 (continued)* on each page after the first. (In Typst, a table that fits in one column continues in the next one without a title.) A cell that spans several rows is not divided unless it is taller than a page. Some tables cannot be divided, and their last rows are lost: a table with a single row taller than a page, and, in .pdf, a table whose LaTeX code puts it inside an environment that apaquarto does not know. The render prints a warning that names the table. Split it into two tables, or use another `documentmode`.

In the other modes, a table taller than a page also continues on the next with its column headings repeated, including one made with gt, tinytable or kableExtra. The same tables cannot be divided in .pdf, and the render names them. The later pages have the title *Table 1 (continued)* if [`continued-titles`](options.llms.md) is `true`, as it is by default in `documentmode: thesis`.

You can make figures and tables span the two columns by setting the `apa-twocolumn` chunk option to `true`. This affects .pdf and Typst documents when in journal mode (i.e., `documentmode: jou`). A table that is too wide for its column spans both by itself, and one wider than the page is scaled down to fit it. To keep a table in its column, set `apa-twocolumn` to `false`, and it is scaled down to the column if it has to be.

```` markdown
```{r}
#| label: fig-myplot3
#| fig-cap: A Figure that Will Span Two Columns in Journal Mode
#| apa-twocolumn: true

library(tidyverse)
tibble(x = seq(0, 1, .001),
       y = dbeta(x,2,8)) %>% 
  ggplot(aes(x,y)) + 
  geom_area(fill = "royalblue", alpha = .5)
```
````

[![](writing_files/figure-html/fig-myplot3-1.png)](writing_files/figure-html/fig-myplot3-1.png "Figure 7: A Figure that Will Span Two Columns in Journal Mode")

Figure 7

A Figure that Will Span Two Columns in Journal Mode

## Disable apaquarto processing (.pdf only)

If you want a long table to span multiple pages in .pdf format, the table might get cut off after the first page. Quarto makes .pdf tables using the longtable package, which allows for multi-page tables. Unfortunately, longtable does not always play nicely with the apa7 LaTeX package that aqaquarto uses to make .pdf documents. I have not yet found a fully satisfactory way get all of the features of apaquarto to be compatible with longtable’s multi-page tables. If you set `disable-apaquarto-processing` to `true` in the chunk or in markdown, you can get a multi-page table. The `apa-note` function, however, will not place a note below the table.

To disable apaquarto processing directly in markdown:

``` markdown
| Letters | Numbers |
|:-------:|:-------:|
|    A    |    1    |
|    B    |    2    |
|    C    |    3    |

: My Caption {#tbl-disabledprocessing1 disable-apaquarto-processing=true}
```

To disable processing within a code chunk:

```` markdown
```{r}
#| label: tbl-disabledprocessing2
#| tbl-cap: Table with apaquarto processing disabled (note does not appear below)
#| ft.align: left
#| disable-apaquarto-processing: true
tibble(Letters = c("A", "B", "C"), 
       Numbers = 1:3) %>% 
  flextable() %>% 
  theme_apa() 
```
````

| Letters | Numbers |
|---------|---------|
| A       | 1       |
| B       | 2       |
| C       | 3       |

Table 3

Table with apaquarto processing disabled (note does not appear below)

# Citations

See [here](https://quarto.org/docs/authoring/footnotes-and-citations.html) for instructions on setting up citations and references.

I recommend managing your citations in [Zotero](https://www.zotero.org/) and exporting them to a file automatically using the [BetterBibTex addon](https://retorque.re/zotero-better-bibtex/). [Installation instructions](https://retorque.re/zotero-better-bibtex/installation/).

The `apa.csl` file is already included in apaquarto so there is no need to supply a reference to it in your metadata.

## Parenthetical Citations

A parenthetical citation uses the reference label in square brackets and starts with `@` like so:

`A sentence that needs a citation [@CameronTrivedi2013].`

A sentence that needs a citation ([Cameron & Trivedi, 2013](#ref-CameronTrivedi2013)).

### With Multiple Citations

2 or more citations are separated by a semicolon: `[@CameronTrivedi2013; @cohen2003applied]` becomes ([Cameron & Trivedi, 2013](#ref-CameronTrivedi2013); [Cohen et al., 2003](#ref-cohen2003applied)).

### With Page Numbers

Page references (or any other suffixes) are placed after the reference. If you want a comma, you’ll need to insert it yourself: `[@CameronTrivedi2013, 35-41]` becomes ([Cameron & Trivedi, 2013, pp. 35–41](#ref-CameronTrivedi2013)).

### With Prefixes

- Prefixes (with or without a comma) are placed before the reference: `[e.g., @CameronTrivedi2013]` becomes (e.g., [Cameron & Trivedi, 2013](#ref-CameronTrivedi2013)).

- If you need a prefix at the beginning of 2 or more citations, you will have rearrange the citations so that the prefix accompanies the citation that is first alphabetically (e.g., [Cameron & Trivedi, 2013](#ref-CameronTrivedi2013); [Cohen et al., 2003](#ref-cohen2003applied)). That is, `[e.g., @CameronTrivedi2013; @cohen2003applied]`, not `[e.g., @cohen2003applied; @CameronTrivedi2013]`.

- Any prefixes or suffixes needing a literal semicolon will confuse Quarto (actually Pandoc). To make it clear that you need to print a semicolon, put a backslash before the semicolon: `First Outer Inner Last [FOIL\;@CameronTrivedi2013]` becomes First Outer Inner Last (FOIL; [Cameron & Trivedi, 2013](#ref-CameronTrivedi2013)).

> **WARNING:**
>
> This “escaped backslash in front of the semicolon trick” is a hack. When you switch to Visual Mode in RStudio or Positron, it thinks you made a mistake, and it removes the backslash. If the citation above looks wrong, it is because I forgot to fix it after switching to visual mode and back. I reported this bug to the RStudio/Positron developers at Posit. I hope the bug will be fixed soon.

### Suppressing Parenthetical Ampersands

Strict APA style uses ampersands in parenthetical citations with multiple authors. If you want the word “and” instead, add this field to your YAML header:

``` yaml
no-ampersand-parenthetical: true
```

If you are not writing in English, you can set “and” to whatever is appropriate. For example, “and” in Spanish is “y”, which can be set like so:

``` yaml
language:
  citation-last-author-separator: "y"
```

## Narrative (In-Text) Citations

Typically, a plain citation without any brackets works without any fuss:

`@CameronTrivedi2013 said some interesting things.`

Cameron and Trivedi ([2013](#ref-CameronTrivedi2013)) said some interesting things.

> **WARNING:**
>
> Outside of apaquarto, a limitation of the `.csl` format requires a special filter to change the separator for multiple authors from `&` to`and`. If you render your document in a different format, `@CameronTrivedi2013` will be “Cameron & Trivedi (2013).”

### With Page Numbers

If you need to include page references, use square brackets afterwards:

`@CameronTrivedi2013 [101-103] said some interesting things. So did @cohen2003applied [21].`

Cameron and Trivedi ([2013, pp. 101–103](#ref-CameronTrivedi2013)) said some interesting things. So did Cohen et al. ([2003, p. 21](#ref-cohen2003applied)).

You do not not need to add “p.” or “pp.” Quarto will get it right automatically. A hyphen (-) between two page numbers will automatically be converted to an en dash (–).

### Possessive Citations

A useful feature specific to apaquarto is automatic “possessive citations.”

`@CameronTrivedi2013 ['s] position` becomes Cameron and Trivedi’s ([2013](#ref-CameronTrivedi2013)) position.

You can add page numbers with possessive citations. `@CameronTrivedi2013 ['s, 35] idea was great. @CameronTrivedi2013 ['s, 124-125] other idea was good, too.` becomes Cameron and Trivedi’s ([2013, p. 35](#ref-CameronTrivedi2013)) idea was great. Cameron and Trivedi’s ([2013, pp. 124–125](#ref-CameronTrivedi2013)) other idea was good, too.

If you render your document in another format, you would need to supply the name in text like this: `Cameron and Trivedi's [-@CameronTrivedi2013] position`, which becomes Cameron and Trivedi’s ([2013](#ref-CameronTrivedi2013)) position. This works because putting a hyphen before the reference suppresses the author name. That is, `[-@CameronTrivedi2013]` becomes ([2013](#ref-CameronTrivedi2013)).

### Narritive Citations with Ampersands

If you have narrative citation in a table, APA Style encourages the use of ampersands to save space (Parenthetical citations already have ampersands.). To suppress the conversion of ampersands to “and”, place an ampersand in brackets after the citation:

`@CameronTrivedi2013 [&] said something` becomes Cameron & Trivedi ([2013](#ref-CameronTrivedi2013)) said something.

This works with possessive citations and/or page numbers:

`@CameronTrivedi2013 [&, 's] idea is interesting` becomes Cameron & Trivedi’s ([2013](#ref-CameronTrivedi2013)) idea is interesting.

The order of these tags is unimportant, but they must be separated by a space. The comma is optional.

`@CameronTrivedi2013 ['s &] idea is interesting` becomes Cameron & Trivedi’s ([2013](#ref-CameronTrivedi2013)) idea is interesting.

Put page numbers in the last position, separated by a space. The comma is optional.

`@CameronTrivedi2013 [&, 35--36] have an interesting idea` becomes Cameron & Trivedi ([2013, pp. 35–36](#ref-CameronTrivedi2013)) have an interesting idea.

`@CameronTrivedi2013 [&, 's, 35--36] idea is interesting` becomes Cameron & Trivedi’s ([2013, pp. 35–36](#ref-CameronTrivedi2013)) idea is interesting.

## Citations for Articles Included in a Meta-Analysis

In a meta-analytic study, all studies included in the meta-analysis should appear in the References section but ordinarily should not be cited in the text. Quarto allows references not cited in the text to appear in the References section when they are listed in the the `nocite` field in the metadata. All articles listed in the `nocite` field will be marked with an asterisk in the References section.

``` yaml
nocite: |
  @schneider2015intelligence, @schneider2012cattell
```

If marking `nocite` studies with an asterisk is unwanted, set the `meta-analysis` field to `false`,

``` yaml
meta-analysis: false
nocite: |
  @schneider2015intelligence, @schneider2012cattell
```

## Masked Citations for Anonymous Peer Review

Suppose you want to cite a previous reference of yours, but your anonymity is supposed to be protected in the review process. You can “mask” any citation you wish by setting the `mask` field in the metadata yaml to `true`. Then list all citations that need to be masked in the `masked-citations` field like so:

``` yaml
mask: true
masked-citations:
  - schneider2015intelligence
  - schneider2012cattell
```

If the `mask` field is set to `false`, the masked citations will print as usual. When `mask` is `true`, depending if they are narrative or parenthetical citations, they will be listed as “Masked Citations (n.d)” or “(Masked Citations, n.d)”. In parenthetical citations, it is possible to mix masked and unmasked citations.

Setting `mask` to `true` will also remove the authors, affiliations, and author notes from the title page, and the authors from the file’s metadata.

Words in the text itself that identify you, such as the name of your university, can be marked with the class `masked`:

``` markdown
Participants were recruited at [Temple University]{.masked}.
```

When `mask` is `true`, that sentence reads “Participants were recruited at \[masked\].” Otherwise it reads as you wrote it, so the same file serves for review and for publication. You can mark words in the title, abstract, headings, captions, notes, and image descriptions. To hide whole paragraphs, put them in a div:

``` markdown
::: {.masked}
This study was approved by the Temple University IRB.
:::
```

A figure or table with the class keeps its number, but its content, title, and note are hidden. Words you do not mark are not found for you, so read the masked paper through before you submit it.

The text for masked citations and masked words has these defaults:

``` yaml
language:
  citation-masked-author: "Masked Citation"
  citation-masked-date: "n.d."
  citation-masked-title: "Masked Title"
  masked-text: "[masked]"
```

They can be changed to another language or alternate text in English in your YAML header. For example:

``` yaml
language:
  citation-masked-author: "Author masked for review"
  citation-masked-date: "Date masked"
  citation-masked-title: "Title masked for review"
```

# Appendices

Appendices begin with level-1 headers after the references. The header should be in title case and should describe the content of the appendix. The identifier after the header should have a an `#apx-` prefix as shown here:

``` markdown
# Reliability Analysis of the Individual Differences Scale {#apx-myappendix}

The Individual Differences Scale's reliability coefficients can be seen in @tbl-idsrxx.

...
```

Then cite the appendix in your text with the identifier you have chosen like so: `See @apx-myappendix`.

There is no need to give the appendix a title of *Appendix*. the appropriate title will be inserted automatically—*Appendix* for a single appendix or *Appendix A*, *Appendix B*, and so forth for multiple appendixes. Tables and figures included in appendices will be given the appropriate prefixes automatically (e.g., Figure A1, Table B1, Table B2, and so forth).

If `lang` is set to a [supported language](https://quarto.org/docs/authoring/language.html), the Appendix heading will start with the word specified in the `crossref-apx-prefix` subfield of `language`. If you want to set it a word in a language that is not supported by Quarto or to any other word (e.g., *Addendum*), set the word for *Appendix* like so in the YAML header:

``` yaml
language:
  crossref-apx-prefix: "Addendum"
```

## References

Austen, J. (1990). *Mansfield Park*. Oxford University Press. (Original work published 1814)

Brown, M. (2012). *How I killed Pluto and why it had it coming*. Spiegel & Grau.

Cameron, A. C., & Trivedi, P. K. (2013). *Regression analysis of count data* (2nd ed.). Cambridge University Press. <https://doi.org/10.1017/CBO9781139013567>

Cohen, J., Cohen, P., West, S. G., & Aiken, L. S. (2003). *Applied multiple regression/correlation analysis for the behavioral sciences* (3rd ed.). Lawrence Erlbaum Associates.
