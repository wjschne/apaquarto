# Convert a Word or Google Docs Paper

This tutorial is for people who already have a paper, thesis, or proposal in Microsoft Word or Google Docs and want to finish it in apaquarto. One command does most of the work: it turns your document into a `.qmd` file. Then you tidy up a few things by hand.

Most of your time will go to tables, figures, and (if you typed them yourself) citations. Your original file is never changed, so you can start over as often as you like.

> **TIP:**
>
> [apa7maker](https://wjschne.github.io/apa7maker/), a free web page, can do Steps 2, 3, and much of 4 and 6 for you, with nothing to install:
>
> 1.  Get your document ready ([Step 1](#step-1)).
> 2.  In apa7maker, choose your file under **Start from a Word Paper**. It fills in the title, abstract, and keywords it finds. Tables and figures that are titled in APA style get their titles, notes, and labels, and “see Table 1” in the text becomes a link. Your paper is converted in your browser and is not sent anywhere.
> 3.  Fill in your authors and anything else that is missing.
> 4.  Click **Make Document** in the side menu, then **Update**, then **Download .zip**.
> 5.  Unzip the download into your project folder. It has your paper, its references and pictures, and a list of what is left to do.
>
> Then go on from [Step 5](#step-5).

> **NOTE:**
>
> You need Quarto, a project folder, and apaquarto installed in that folder. If you do not have them, follow Steps 1 to 6 of the [thesis tutorial](thesis-tutorial.llms.md), which work for any kind of paper, or see the [installation page](installation.llms.md).

# What Carries Over and What Does Not

| In your document | What happens |
|:---|:---|
| Text, italics, bold, links | Carried over |
| Headings made with Word’s heading styles | Carried over |
| Headings that are only bold text | Become bold paragraphs ([Step 5](#step-5)) |
| Lists, block quotations, footnotes, equations | Carried over |
| Citations made with Zotero’s Word plugin | Become working citations, with a reference list |
| Citations typed by hand | Stay as plain text, unless you give apa7maker a `.bib` file ([Step 7](#step-7)) |
| Tables | Carried over, but their titles and notes need work ([Step 6](#step-6)) |
| Images | Saved in a folder called `media`; their titles and notes need work ([Step 6](#step-6)) |
| “Table 1” and “Figure 1” in sentences | Stay as plain text ([Step 6](#step-6)) |
| **Title page** | **Mostly left out, without a warning** ([Step 4](#step-4)) |
| **Comments** | **Left out, without a warning** |
| **Tracked changes** | **Accepted, without a warning** |
| Table of contents, page numbers, running head | Left out, because apaquarto makes its own |
| Fonts, spacing, margins | Left out, because apaquarto sets them |

What happens to each part of a document {.caption-top .table}

# Step 1: Get Your Document Ready

## From Word

1.  Make a copy of your document, and work with the copy.
2.  Read any **comments** and deal with them. They will not be in the converted file.
3.  Accept or reject every **tracked change** (*Review → Accept* or *Reject*). Any that are left will be accepted for you.
4.  If you used Zotero, click **Refresh** on Word’s *Zotero* tab, so that the citations are up to date. Do **not** click *Unlink Citations*: the links are what make the conversion work.
5.  Save the copy with a short name and no spaces, such as `paper.docx`, in your project folder. Close it.

> **WARNING:**
>
> If you changed the wording of a Zotero citation by typing over it in Word, your edit is lost. The citation goes back to what Zotero would write. Make a note of any you changed.

## From Google Docs

1.  Resolve any comments and suggestions.
2.  If you typed your citations by hand, choose *File → Download → Microsoft Word (.docx)*. Save the file as `paper.docx` in your project folder, and go on to [Step 2](#step-2).
3.  If you used **Zotero** in Google Docs, downloading the document directly turns your citations into plain web links. Follow [Zotero’s instructions for moving a document to another word processor](https://www.zotero.org/support/kb/moving_documents_between_word_processors) instead. In short: make a copy, choose *Zotero → Switch word processors…*, download the copy as a Word file, open it in Word, and click **Refresh** on the *Zotero* tab. Then save it as `paper.docx` in your project folder.

# Step 2: Get the Key Renamer

Skip this step if you did not use Zotero.

Every source you cite needs a **citation key**, a short name such as `austen1990`. The conversion names your sources with Zotero’s internal numbers, so you would be left with citations like `[@46]`. This small file gives them readable names instead.

Right-click [readable-keys.lua](readable-keys.lua), choose *Save link as…*, and save it in your project folder, next to `paper.docx`. Make sure your browser does not add `.txt` to the end of its name.

# Step 3: Convert It

Open your project in RStudio, and click the **Terminal** tab. The tool that does the converting is called pandoc. It comes with Quarto, so there is nothing to install.

> **WARNING:**
>
> The commands below write `paper.qmd` and `references.bib`. If you already have files with those names in the folder, they will be replaced. That matters most if you come back and run the commands again after you have started tidying up.

## If you used Zotero

Run these two commands, one at a time. The first makes your document. The second makes your list of sources.

``` bash
quarto pandoc paper.docx -f docx+citations -t markdown --wrap=none --extract-media=. -L readable-keys.lua -o paper.qmd
```

``` bash
quarto pandoc paper.docx -f docx+citations -s -t biblatex -L readable-keys.lua -o references.bib
```

## If you typed your citations

Run this one command:

``` bash
quarto pandoc paper.docx -t markdown --wrap=none --extract-media=. -o paper.qmd
```

> **TIP:**
>
> Add `--track-changes=all` to the first command, and they are written into the `.qmd` file with the reviewer’s name. This is useful for looking something up, but the file is hard to read. Use a different name for it, such as `-o comments.qmd`.

## How will I know it worked?

You have a new file, `paper.qmd`. Click it in the **Files** pane to open it, and you should see your paper as plain text. If you used Zotero, look for a citation: it should look like `[@austen1990]`. Do not worry if the beginning looks wrong or your title is missing. That is next.

# Step 4: Add the Title Page

apaquarto builds the title page from settings at the top of the file, called the **YAML**. The easiest way to write them is with [apa7maker](https://wjschne.github.io/apa7maker/), a free web page:

1.  Fill in your title, authors, abstract, and the rest.
2.  Click **Make Document** in the side menu, and then **Update**.
3.  Copy the settings: everything from the first line of three dashes (`---`) to the second one, including both.
4.  Paste them at the very top of `paper.qmd`.

If you would rather type them yourself, this is enough to begin with:

``` yaml
---
title: "My Title"
shorttitle: "My Short Title"
author:
  - name: Ana Example
    corresponding: true
    email: ana@example.edu
    affiliations:
      - name: Example University
abstract: "This is my abstract."
bibliography: references.bib
format:
  apaquarto-docx: default
  apaquarto-typst: default
---
```

If you used Zotero, make sure the `bibliography: references.bib` line is there. For a thesis, add `documentmode: thesis` and see the [thesis tutorial](thesis-tutorial.llms.md#step-8).

Now **delete the old front matter** from the text below the settings: whatever is left of your title page, the abstract (it is in the settings now), and the *Table of Contents*, *List of Tables*, and *List of Figures* headings with anything under them.

# Step 5: Fix the Headings

A heading is a line that begins with `#`. A main heading has one, a heading under it has two, and so on.

- **Delete empty headings.** A line with `#` and nothing after it was a blank line in Word that had a heading style.
- **Turn bold text into headings.** If you made headings by hand, a line like `**Participants**` should be `## Participants`.
- **Delete typed chapter numbers.** In a thesis, `# CHAPTER 1: INTRODUCTION` should be `# Introduction`. If the number and the title are two headings, keep the title. apaquarto numbers the chapters and sets them in capitals.
- **Join the two lines of an appendix heading**, and give it a label. Change this:

``` markdown
# APPENDIX A

# INTERVIEW QUESTIONS
```

to this:

``` markdown
# Interview Questions {#apx-interview}
```

apaquarto adds “Appendix A” for you. Appendices go after the references. See [Appendices](writing.llms.md#appendices).

This is a good time to **render** the file for the first time. Click **Render**, or use the terminal:

``` bash
quarto render paper.qmd --to apaquarto-docx
```

Then render again after each kind of fix. If something goes wrong, you will know which change caused it.

# Step 6: Fix the Tables and Figures

Your tables and images are there, but apaquarto does not know yet which title and note belong to which. You tell it by putting each one in a block that starts and ends with three colons.

## Tables

A converted table looks something like this:

``` markdown
**Table 1**

*Descriptive Statistics*

  Measure      *M*   *SD*
  --------- ------ ------
  Sleep        7.2    1.1
  Recall      14.8    3.2

*Note.* *N* = 120.
```

Change it to this:

``` markdown
::: {#tbl-descriptives apa-note="*N* = 120."}

  Measure      *M*   *SD*
  --------- ------ ------
  Sleep        7.2    1.1
  Recall      14.8    3.2

Descriptive Statistics
:::
```

1.  **Label it.** Make up a short label that starts with `tbl-`.
2.  **Move the note** into `apa-note`, without the word “Note.”
3.  **Move the title** to the last line inside the block, without “Table 1” and without asterisks. Leave a blank line above it.
4.  **Leave the table itself alone.** Its spacing is what makes it a table.

If you made the title with Word’s *Insert Caption*, you will find it under the table on a line that starts with a colon, such as `: Table 1. Descriptive Statistics`. Move it the same way, without the colon.

## Figures

A converted figure looks something like this:

``` markdown
**Figure 1**

*Sleep and Recall*

![](./media/image1.png){width="3.0in" height="2.1in"}

*Note.* Error bars are standard errors.
```

All of it becomes one line. The title goes in the square brackets, and the label and note go in the curly brackets:

``` markdown
![Sleep and Recall](./media/image1.png){#fig-sleep width="3.0in" apa-note="Error bars are standard errors."}
```

A chart you made in Word itself is not an image, so it is left out. In Word, copy the chart, paste it back as a picture, and save that picture in your project folder.

## Mentions in the text

Replace each typed “Table 1” or “Figure 1” in your sentences with `@` and the label. Do not type the word “Table” or “Figure”; apaquarto adds it.

``` markdown
Sleep predicted recall (see @tbl-descriptives and @fig-sleep).
```

The numbers are now worked out for you, even if you move things around.

## Equations

Equations come through as they are. If your text refers to a numbered one, give it a label that starts with `eq-`, and write `@eq-se` in the sentence:

``` markdown
$$SE = \frac{s}{\sqrt{n}}$$ {#eq-se}
```

# Step 7: Fix the Citations

## If you used Zotero

Your citations already work. Delete the old **References** list if any of it is still there, and end the document like this. Appendices, if you have them, come after it.

``` markdown
# References

::: {#refs}
:::
```

Then check these:

- **A letter you did not expect**, as in *Austen, 2019a* and *Austen, 2019b*, can mean that the same source is in your Zotero library twice. Look for both in `references.bib`. In the text, change one key to the other.
- **Any citation you edited by hand** in Word needs your edit again. See [citations](writing.llms.md#citations) for prefixes, page numbers, and other patterns.

> **NOTE:**
>
> `references.bib` is a snapshot. It does not change when you change something in Zotero. That is fine for finishing a paper.
>
> If you will be adding many more sources, you may want a file that keeps itself up to date, as [Step 11 of the thesis tutorial](thesis-tutorial.llms.md#step-11) describes. The keys in that file will be different from the ones in your converted paper, so list both files, and use the new file for the sources you add:
>
> ``` yaml
> bibliography:
>   - references.bib
>   - references.yaml
> ```
>
> Cite each source from only one of the two files, or it will be in your reference list twice.

## If you typed your citations

Typed citations such as `(Austen, 1990)` have to be replaced with citation keys. [apa7maker](https://wjschne.github.io/apa7maker/) can do most of them for you, once your sources are in a `.bib` file.

1.  **Put your sources in Zotero.** Copy the DOIs from your reference list, click the magic wand (*Add Item(s) by Identifier*), and paste them in, one to a line. Zotero looks them all up. Add the ones without a DOI yourself. [Step 11 of the thesis tutorial](thesis-tutorial.llms.md#step-11) explains how, and how to export them to your project folder.
2.  **Check what Zotero found.** Look for titles in odd capitals, bits of code such as `&amp;` or `<em>`, and missing authors.
3.  **Let apa7maker replace the citations.** Under **Start from a Word Paper**, choose your Word file and your `.bib` file. A citation is replaced when its authors and year agree with exactly one source. The others stay as you typed them, and you get a list of them with what seems to be wrong, such as a year that differs. Often the mistake is in the paper. Correct the paper or the `.bib` file, and choose it again.
4.  **Replace the rest by hand**, or all of them if you are not using apa7maker:

| Typed                                  | Becomes                       |
|:---------------------------------------|:------------------------------|
| `(Austen, 1990)`                       | `[@austen1990]`               |
| `(Austen, 1990, p. 7)`                 | `[@austen1990, p. 7]`         |
| `(Austen, 1990; Bentley et al., 1929)` | `[@austen1990; @bentley1929]` |
| `Austen (1990)`                        | `@austen1990`                 |

Typed citations and what to replace them with {.caption-top .table}

5.  **Delete your typed reference list**, and put this in its place. If apa7maker replaced your citations, it has already done this, or has put it above your old list so that you can compare the two:

``` markdown
# References

::: {#refs}
:::
```

Keep your old list open next to the new one, and compare them. A source that is in the old list but not in the new one was never cited, or you have not replaced its citation yet.

> **TIP:**
>
> It can be, if you are comfortable with Zotero in Word. Replace each typed citation in Word using the Zotero plugin, and then start this tutorial at Step 1. It is the same amount of replacing, but you do it by searching for an author’s name, and the conversion does the rest.

# Step 8: Check It Against the Original

Render to .docx or .pdf, and put the new version next to the old one.

The title page, abstract, and keywords are right.

Every heading is there, at the right level.

Every table has all of its rows, its title, and its note.

Every figure is there, with its title and note.

No typed “Table 1” or “Figure 1” is left. Search `paper.qmd` for `Table` and `Figure`.

No typed citations are left. Search for `(19` and `(20`, and for `19` and `20` followed by `)`.

No citation shows up as `@something` or as a key with a question mark. That means its key is not in your references file.

The reference list has the sources you expect.

The last paragraph of the original is in the new version.

Once it all matches, put the Word file away and work only in the `.qmd` file. If your coauthors or advisor need a Word file to comment on, render one for them. Just remember to make the changes in the `.qmd` file, not in the Word file.

# If Something Goes Wrong

| What you see | What to try |
|:---|:---|
| `paper.docx: withBinaryFile: does not exist` | The Terminal is in a different folder from your document. Open your project in RStudio first, and check the file’s name. |
| `cannot open readable-keys.lua` | The file from [Step 2](#step-2) is not in the folder, or it was saved as `readable-keys.lua.txt`. |
| Citations are plain text, but you used Zotero | The citations were unlinked, or the document came straight from Google Docs. See [Step 1](#step-1). |
| `references.bib` is empty | Your document has no live Zotero citations. Follow the directions for typed citations. |
| A table is missing its lines or columns | Its spacing was changed. Convert the document again *to a different name*, and copy the table from there. |
| An image does not appear | Check that the `media` folder is next to `paper.qmd`. |

Common problems when converting {.caption-top .table}

Found something confusing on this page, or something your document has that this page does not cover? Please [tell us](https://github.com/wjschne/apaquarto/issues). Leave out anything private when you do.
