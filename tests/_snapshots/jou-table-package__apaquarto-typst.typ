// Simple numbering for non-book documents
#let equation-numbering = "(1)"
#let callout-numbering = "1"
#let subfloat-numbering(n-super, subfloat-idx) = {
  numbering("1a", n-super, subfloat-idx)
}

// Theorem configuration for theorion
// Simple numbering for non-book documents (no heading inheritance)
#let theorem-inherited-levels = 0

// Theorem numbering format (can be overridden by extensions for appendix support)
// This function returns the numbering pattern to use
#let theorem-numbering(loc) = "1.1"

// Default theorem render function
#let theorem-render(prefix: none, title: "", full-title: auto, body) = {
  if full-title != "" and full-title != auto and full-title != none {
    strong[#full-title.]
    h(0.5em)
  }
  body
}
// Some definitions presupposed by pandoc's typst output.
#let content-to-string(content) = {
  if content.has("text") {
    content.text
  } else if content.has("children") {
    content.children.map(content-to-string).join("")
  } else if content.has("body") {
    content-to-string(content.body)
  } else if content == [ ] {
    " "
  }
}

#let horizontalrule = line(start: (25%,0%), end: (75%,0%))

#let endnote(num, contents) = [
  #stack(dir: ltr, spacing: 3pt, super[#num], contents)
]

#show terms.item: it => block(breakable: false)[
  #text(weight: "bold")[#it.term]
  #block(inset: (left: 1.5em, top: -0.4em))[#it.description]
]

// Some quarto-specific definitions.

#show raw.where(block: true): set block(
    fill: luma(230),
    width: 100%,
    inset: 8pt,
    radius: 2pt
  )

#let block_with_new_content(old_block, new_content) = {
  let fields = old_block.fields()
  let _ = fields.remove("body")
  if fields.at("below", default: none) != none {
    // TODO: this is a hack because below is a "synthesized element"
    // according to the experts in the typst discord...
    fields.below = fields.below.abs
  }
  block.with(..fields)(new_content)
}

#let empty(v) = {
  if type(v) == str {
    // two dollar signs here because we're technically inside
    // a Pandoc template :grimace:
    v.matches(regex("^//s*$")).at(0, default: none) != none
  } else if type(v) == content {
    if v.at("text", default: none) != none {
      return empty(v.text)
    }
    for child in v.at("children", default: ()) {
      if not empty(child) {
        return false
      }
    }
    return true
  }

}

// Subfloats
// This is a technique that we adapted from https://github.com/tingerrr/subpar/
#let quartosubfloatcounter = counter("quartosubfloatcounter")

#let quarto_super(
  kind: str,
  caption: none,
  label: none,
  supplement: str,
  position: none,
  subcapnumbering: "(a)",
  body,
) = {
  context {
    let figcounter = counter(figure.where(kind: kind))
    let n-super = figcounter.get().first() + 1
    set figure.caption(position: position)
    [#figure(
      kind: kind,
      supplement: supplement,
      caption: caption,
      {
        show figure.where(kind: kind): set figure(numbering: _ => {
          let subfloat-idx = quartosubfloatcounter.get().first() + 1
          subfloat-numbering(n-super, subfloat-idx)
        })
        show figure.where(kind: kind): set figure.caption(position: position)
        show figure.where(kind: kind): set figure(outlined: false)

        show figure: it => {
          let num = numbering(subcapnumbering, n-super, quartosubfloatcounter.get().first() + 1)
          show figure.caption: it => block({
            num.slice(2) // I don't understand why the numbering contains output that it really shouldn't, but this fixes it shrug?
            [ ]
            it.body
          })

          quartosubfloatcounter.step()
          it
          counter(figure.where(kind: it.kind)).update(n => n - 1)
        }

        quartosubfloatcounter.update(0)
        body
      }
    )#label]
  }
}

// callout rendering
// this is a figure show rule because callouts are crossreferenceable
#show figure: it => {
  if type(it.kind) != str {
    return it
  }
  let kind_match = it.kind.matches(regex("^quarto-callout-(.*)")).at(0, default: none)
  if kind_match == none {
    return it
  }
  let kind = kind_match.captures.at(0, default: "other")
  kind = upper(kind.first()) + kind.slice(1)
  // now we pull apart the callout and reassemble it with the crossref name and counter

  // when we cleanup pandoc's emitted code to avoid spaces this will have to change
  let old_callout = it.body.children.at(1).body.children.at(1)
  let old_title_block = old_callout.body.children.at(0)
  let children = old_title_block.body.body.children
  let old_title = if children.len() == 1 {
    children.at(0)  // no icon: title at index 0
  } else {
    children.at(1)  // with icon: title at index 1
  }

  // TODO use custom separator if available
  // Use the figure's counter display which handles chapter-based numbering
  // (when numbering is a function that includes the heading counter)
  let callout_num = it.counter.display(it.numbering)
  let new_title = if empty(old_title) {
    [#kind #callout_num]
  } else {
    [#kind #callout_num: #old_title]
  }

  let new_title_block = block_with_new_content(
    old_title_block,
    block_with_new_content(
      old_title_block.body,
      if children.len() == 1 {
        new_title  // no icon: just the title
      } else {
        children.at(0) + new_title  // with icon: preserve icon block + new title
      }))

  align(left, block_with_new_content(old_callout,
    block(below: 0pt, new_title_block) +
    old_callout.body.children.at(1)))
}

// <date>: #fa-icon("fa-info") is not working, so we'll eval "#fa-info()" instead
#let callout(body: [], title: "Callout", background_color: rgb("#dddddd"), icon: none, icon_color: black, body_background_color: white) = {
  block(
    breakable: false,
    fill: background_color,
    stroke: (paint: icon_color, thickness: 0.5pt, cap: "round"),
    width: 100%,
    radius: 2pt,
    block(
      inset: 1pt,
      width: 100%,
      below: 0pt,
      block(
        fill: background_color,
        width: 100%,
        inset: 8pt)[#if icon != none [#text(icon_color, weight: 900)[#icon] ]#title]) +
      if(body != []){
        block(
          inset: 1pt,
          width: 100%,
          block(fill: body_background_color, width: 100%, inset: 8pt, body))
      }
    )
}



//#assert(sys.version.at(1) >= 11 or sys.version.at(0) > 0, message: "This template requires Typst Version 0.11.0 or higher. The version of Quarto you are using uses Typst version is " + str(sys.version.at(0)) + "." + str(sys.version.at(1)) + "." + str(sys.version.at(2)) + ". You will need to upgrade to Quarto 1.5 or higher to use apaquarto-typst.")

// counts how many appendixes there are
#let appendixcounter = counter("appendix")
// make latex logo
// https://github.com/typst/typst/discussions/1732#discussioncomment-11286036
#let TeX = {
  set text(font: "New Computer Modern",)
  let t = "T"
  let e = text(baseline: 0.22em, "E")
  let x = "X"
  box(t + h(-0.14em) + e + h(-0.14em) + x)
}

#let LaTeX = {
  set text(font: "New Computer Modern")
  let l = "L"
  let a = text(baseline: -0.35em, size: 0.66em, "A")
  box(l + h(-0.32em) + a + h(-0.13em) + TeX)
}

#let firstlineindent=0.5in
// The body first-line indent for the modes that do not use the manuscript's
// half inch. formattypst.lua names one of these when it has to restore the
// body indent after a block that suspends it, so the value lives in one place.
#let joufirstlineindent = 0.15in
#let docfirstlineindent = 0.25in

// A dissertation sets its body double spaced, but a block quotation and the
// entries of its reference list single spaced, all as the .pdf does. Typst
// counts leading from the bottom of one line to the top of the next, so a
// line stands its leading plus about 8pt (the height of a capital at 12pt)
// below the one above: 16pt sets the .pdf's 24pt double spacing, and 0.5em
// its 14pt single spacing (measured in tests/layout-thesis.qmd). They were
// 18pt and typst's own 0.65em, which set 26pt and 16pt.
#let thesissingleleading = 0.5em
#let thesisleading = 16pt

// The entries of a dissertation's reference list: single spaced within an
// entry, with a double space between one entry and the next, which is the
// space the body's own lines stand apart. formattypst.lua wraps the list in
// this rather than setting the spacing around it, so that the settings reach
// the entries and stop there --- an appendix follows the references and takes
// the body's spacing again.
#let thesisreferences(body) = {
  set par(leading: thesissingleleading, spacing: thesisleading)
  body
}

// A block that stays on the page with the start of the block after it, as a
// heading does: a figure's number and caption with its picture, and the
// picture with the first line of its note. sticky is Typst 0.12's; before
// that the block simply has nothing to hold it.
#let apasticky = if sys.version >= version(0, 12, 0) { (sticky: true) } else { (:) }

// The height of a page's text, and of a table set across it.
//
// apalongtable is the body of a table that may break over pages and has a
// note under it (formattypst.lua's keep_body). typst keeps the whole of a sticky block with
// what follows, so a table that takes no more than three quarters of a page,
// which leaves room for its title and the start of its note, stays with
// them. A taller one is let go: held, it went to the next page to be with its
// note and left its title on a page of its own.
#let apatableroom(body) = {
  let m = page.margin
  let side(key, axis) = if type(m) == dictionary {
    m.at(key, default: m.at(axis, default: m.at("rest", default: 1in)))
  } else if type(m) == length { m } else { 1in }
  let (width, height) = if page.flipped { (page.height, page.width) } else {
    (page.width, page.height)
  }
  let room = height - side("top", "y") - side("bottom", "y")
  let measure-width = width - side("left", "x") - side("right", "x")
  (room: room, height: measure(block(width: measure-width, body)).height)
}
#let apalongtable(body) = context {
  let (room, height) = apatableroom(body)
  let whole = height <= 0.75 * room
  block(breakable: true, ..if whole { apasticky } else { (:) }, body)
}

// The body of a table of few rows, which is kept whole unless its cells make
// it too tall to share a page with its title and the start of its note: about
// four double-spaced lines, and two more for the note. Held whole, a taller
// one left its title on a page of its own, and one taller than a page ran off
// the foot of it (tests/layout-table-tall.qmd).
#let apashorttable(note: false, body) = context {
  let (room, height) = apatableroom(body)
  let need = if note { 11em } else { 8em }
  if height + need.to-absolute() <= room {
    block(breakable: false, ..if note { apasticky } else { (:) }, body)
  } else {
    block(breakable: true, body)
  }
}

// The leading inside a table for each table-spacing, so that its rows stand
// 14.5pt, 18pt or 24pt apart at 12pt, as the .pdf sets them with setspace: a
// line stands its leading plus a capital's height, 0.66em, below the one
// before.
#let apatableleadings = (single: 0.54em, onehalf: 0.84em, double: 1.35em)

// The padding and rules of a table pandoc writes, which formattypst.lua hands
// each table as its inset and stroke with the table's rows and head rows
// counted, since a cell is told only its own column and row. As the .pdf
// sets them with booktabs: a cell's text sits where latex's strut puts it,
// 0.7 of the row above the baseline and 0.3 below, rather than centred; a
// rule has 0.65ex more below it and 0.4ex more above, booktabs' own
// /belowrulesep and /aboverulesep (0.29em and 0.18em in Times); and rules go
// over the table, under its head, and under its last row. The rules and the
// space by them had been laid down by row number alone, so a table without a
// head had a rule over its second row, and a rule stood as close to the text
// as the next row, 2.5pt from a capital at single spacing
// (tests/layout-table-rules.qmd).
//
// The rules are booktabs' weights: 0.08em over and under the table
// (/heavyrulewidth, about a point at 12pt) and 0.05em under the head
// (/lightrulewidth). Every rule had been half a point.
#let apatableheavyrule = 0.08em
#let apatablelightrule = 0.05em

// A float that spans both columns of a journal article is placed, and what is
// placed cannot break. A table taller than the page is cut between its rows
// instead, into floats no taller than the page (apacuttable), so that the
// article's text goes on around them: the first has the table's title, the
// others "Table 1 (continued)" and the table's head again, and the last its
// note. Whole, such a table ran off the foot of the page and lost its last
// rows. A table in one column breaks over columns and pages by itself.
// apalatex.tex's /apa@jou@cut does the same for the .pdf
// (tests/jou-table-tall.qmd).
//
// What is cut is the table inside the figure, and typst cannot look into a
// context, which apalongtable and apashorttable are. So in a journal article
// formattypst.lua sets the table by apajoutable, which leaves it in a
// metadata too, where apatablein finds it.
#let apajoutable(set-by, body) = [#metadata((apatable: body))#set-by(body)]

// The first content of a kind inside some content, or none
#let apafirst(it, wanted) = {
  if type(it) != content { return none }
  if wanted(it) { return it }
  let fields = it.fields()
  if it.func() == metadata {
    if type(it.value) != dictionary { return none }
    return apafirst(it.value.at("apatable", default: none), wanted)
  }
  for inner in ("body", "child") {
    let found = apafirst(fields.at(inner, default: none), wanted)
    if found != none { return found }
  }
  for child in fields.at("children", default: ()) {
    let found = apafirst(child, wanted)
    if found != none { return found }
  }
}
#let apatablein(it) = apafirst(it, el => el.func() == table)
#let apatablefigure(it) = apafirst(it, el => (
  el.func() == figure and el.at("kind", default: none) == "quarto-float-tbl"))

// "Table 1", or "Table A1" in an appendix, for the figure about to be set
#let apatablename(figure-el) = {
  let number = counter(figure.where(kind: figure-el.kind)).get().first() + 1
  let appendix = appendixcounter.get().first()
  (if appendix > 0 { numbering("A", appendix) } else { "" }) + str(number)
}

// What cannot be cut, a row taller than the page, still loses its end, and the render names it. Typst has no command for a
// warning, and its own reach the terminal, so the message is given as the
// name of a font: "unknown font family: ...". It is measured, not set, and
// leaves nothing in the document.
#let apatoolall(body) = {
  let fig = apatablefigure(body)
  if fig == none { return }
  let _ = measure(text(font: "(not a font, a warning from apaquarto) Table "
    + apatablename(fig) + " is taller than a page and its end is missing. It"
    + " could not be broken between its rows. Split it into two tables or use"
    + " another documentmode.")[x])
}

// The floats a table too tall for the page is cut into, or none if it cannot
// be. fit sets a float at its width (apajoufit); continued is the word after
// the title.
#let apacuttable(body, fit, continued) = {
  let fig = apatablefigure(body)
  if fig == none { return none }
  let whole = apatablein(fig.body)
  if whole == none { return none }
  let parts = fig.body.fields().at("children", default: (fig.body,))
  let place-of = parts.position(part => apatablein(part) != none)
  let before = parts.slice(0, place-of).join()
  let note = parts.slice(place-of + 1).join()

  let given = whole.fields()
  let children = given.remove("children")
  let _ = given.remove("label", default: none)
  let columns = given.at("columns", default: 1)
  let columns = if type(columns) == int { columns } else {
    calc.max(1, columns.len()) }
  // Where typst puts each cell that does not say: in the next column that no
  // cell from a row above reaches down into. Gives the cells with their rows
  // and columns, and what follows each row, its rules.
  let laid(children) = {
    let (cells, after, busy) = ((), ((),), (0,) * columns)
    let (row, col) = (0, 0)
    for child in children {
      if child.func() == table.hline or child.func() == table.vline {
        if child.at("y", default: auto) not in (auto, none) { return none }
        let above = if col == 0 and row > 0 { row - 1 } else { row }
        after.at(above).push(child)
        continue
      }
      let own = if child.func() == table.cell { child.fields() } else { (:) }
      if (own.at("x", default: auto) != auto
          or own.at("y", default: auto) != auto) { return none }
      let (wide, tall) = (own.at("colspan", default: 1),
        own.at("rowspan", default: 1))
      while busy.at(col) > row {
        col += 1
        if col == columns { (row, col) = (row + 1, 0); after.push(()) }
      }
      if col + wide > columns { return none }
      cells.push((row: row, col: col, tall: tall, own: own, cell: child))
      for c in range(col, col + wide) { busy.at(c) = row + tall }
      col += wide
      while col < columns and busy.at(col) > row { col += 1 }
      if col == columns { (row, col) = (row + 1, 0); after.push(()) }
    }
    let count = calc.max(0, ..busy)
    if busy.any(end => end != count) { return none }
    while after.len() < count { after.push(()) }
    (cells: cells, after: after, count: count)
  }
  // The head with the rule under it, the rows after it, and a foot of the
  // table's own, which goes under the last of them
  let (head, body-children, foot, headrows) = ((), (), (), 0)
  for child in children {
    let kind = child.func()
    if kind == table.header {
      let inside = laid(child.children)
      if inside == none { return none }
      head.push(child)
      headrows += inside.count
    } else if kind == table.footer or foot.len() > 0 {
      foot.push(child)
    } else if kind == table.hline and body-children.len() == 0 {
      if child.at("y", default: auto) not in (auto, none) { return none }
      head.push(child)
    } else {
      body-children.push(child)
    }
  }
  let rows = laid(body-children)
  if rows == none or rows.count == 0 { return none }
  let last = rows.count
  // Whether a cell reaches over the line above row b
  let joined(b) = rows.cells.any(c => c.row < b and c.row + c.tall > b)

  // The rows from a up to b. What the table gives by the row, its padding and
  // rules, is asked for by the row's place in the whole table, save that the
  // first row has the space over it that the first row under the head has. A
  // cell over more rows than these is cut with them, its text in the first.
  let cut(a, b) = {
    let shift(own) = if type(own) != function { own } else {
      (x, y) => if y < headrows { own(x, y) } else {
        let here = own(x, y + a)
        if y > headrows or a == 0 { here } else {
          let first = own(x, headrows)
          if (type(here) == dictionary and type(first) == dictionary
              and "bottom" in here) { first + (bottom: here.bottom) }
          else { here }
        }
      }
    }
    let own = given
    for key in ("inset", "stroke", "fill", "align") {
      if key in own { own.insert(key, shift(own.at(key))) }
    }
    let set-rows = for row in range(a, b) {
      let here = rows.cells.filter(c => (c.row == row
        or row == a and c.row < a and c.row + c.tall > a))
      for c in here.sorted(key: c => c.col) {
        let tall = calc.min(c.row + c.tall, b) - row
        if tall == c.tall { (c.cell,) } else {
          let own = c.own
          let text = own.remove("body")
          let _ = own.remove("label", default: none)
          // The rule under the table, if this is the cell's last part
          let stroke = given.at("stroke", default: none)
          if type(stroke) == function and "stroke" not in own {
            let line = stroke(c.col, headrows + c.row)
            if type(line) == dictionary {
              if c.row + c.tall > b { line.insert("bottom", none) }
              if c.row != row { line.insert("top", none) }
              own.insert("stroke", line)
            }
          }
          (table.cell(..own, rowspan: tall, if c.row == row { text }),)
        }
      }
      rows.after.at(row)
    }
    table(..own, ..head, ..set-rows, ..if b == last { foot })
  }
  let name = [#fig.supplement #apatablename(fig) #continued]
  let piece(a, b) = fit({
    let end = if b == last { note }
    if a == 0 {
      [#figure({ before; block(cut(a, b)); end }, caption: fig.caption,
        kind: fig.kind, supplement: fig.supplement)#fig.at("label",
        default: none)]
    } else {
      set align(left)
      block(above: 0pt, below: 0.65em, text(weight: "bold", name))
      block(cut(a, b))
      end
    }
  })
  let fits(a, b) = {
    let (room, height) = apatableroom(piece(a, b))
    height <= room
  }
  // As many rows to each float as fit, found by halving
  let (floats, a) = ((), 0)
  while a < last {
    let (low, high) = (a, last)
    while low < high {
      let middle = calc.ceil((low + high) / 2)
      if fits(a, middle) { low = middle } else { high = middle - 1 }
    }
    if low == a { return none }
    // Not through a cell over several rows, unless it is taller than the page
    let b = low
    while b > a and b < last and joined(b) { b -= 1 }
    if b == a { b = low }
    floats.push(piece(a, b))
    a = b
  }
  floats
}

// A float across both columns, or the floats it is cut into
#let apaplaced(body, fit, continued) = {
  let floats = (fit(body),)
  let (room, height) = apatableroom(floats.first())
  if height > room + 1pt {
    let cut = apacuttable(body, fit, continued)
    if cut == none { apatoolall(body) } else { floats = cut }
  }
  for float in floats {
    place(top, scope: "parent", float: true, clearance: 1.5em, float)
  }
}

// A float its author asked to span both columns (apatwocolumntypst.lua).
#let apawidefloat(continued: "(continued)", body) = context {
  apaplaced(body, it => it, continued)
}

// A journal article's table float, fitted to the page as the .pdf fits one
// (/apajoufitbegin in apalatex.tex). need is the width the table needs, worked
// out from its words by apatwocolumntypstcollect.lua; span is false when its
// author wrote apa-twocolumn: false. A table that fits its column stays in it.
// One too wide for its column spans both, as apa-twocolumn asks a float to;
// one too wide even for the page is set at the width it needs and scaled down
// to the page, so that its words stay whole. One that may not span is scaled
// down to its column. Typst had set every table in its column, and where the
// words did not fit, the cells ran over one another
// (tests/typst-jou-table-fit.qmd).
//
// The widths come from the page and its margins, a column being 0.48 of the
// text, typst's default gutter being 4% (jounotecolumn, below). Not from
// layout(): a parent-scoped float inside it stays in the column, and a table
// given the page's width there only ran on past the column's edge.
#let apajoufit(need: 0em, span: true, continued: "(continued)", body) = context {
  let m = page.margin
  let side(key) = if type(m) == dictionary {
    m.at(key, default: m.at("x", default: m.at("rest", default: 1in)))
  } else if type(m) == length {
    m
  } else {
    1in
  }
  let text-width = page.width - side("left") - side("right")
  let column-width = 0.48 * text-width
  let needed = need.to-absolute()
  // The table alone is scaled, as in the .pdf, so that the figure's number,
  // title and note keep their size; scaling the whole float shrank them too.
  let shrunk(room, body) = {
    let ratio = room / needed * 100%
    show table: t => scale(x: ratio, y: ratio, reflow: true,
      block(width: needed, t))
    body
  }
  if needed <= column-width + 1pt {
    body
  } else if span {
    apaplaced(body, it => if needed <= text-width + 1pt {
      block(width: 100%, it)
    } else {
      shrunk(text-width, it)
    }, continued)
  } else {
    shrunk(column-width, body)
  }
}
// ends holds the column and row of each cell over several rows that reaches the
// table's foot: typst asks for its rule by the row it starts in.
#let apatablecells(spacing, rows, head, ends: ()) = {
  let leading = apatableleadings.at(spacing, default: apatableleadings.double)
  let above = 0.7 * leading - 0.198em
  let below = 0.3 * leading + 0.198em
  let underrule(y) = y == 0 or (head > 0 and y == head)
  let overrule(y) = (head > 0 and y == head - 1) or y == rows - 1
  (
    inset: (x, y) => (
      x: 5pt,
      top: above + if underrule(y) { 0.29em } else { 0pt },
      bottom: below + if overrule(y) { 0.18em } else { 0pt },
    ),
    stroke: (x, y) => (
      top: if y == 0 { apatableheavyrule }
        else if head > 0 and y == head { apatablelightrule }
        else { none },
      bottom: if y == rows - 1 or (x, y) in ends { apatableheavyrule }
        else { none },
    ),
  )
}

// The title of a table on each page it runs on to, "Table 1 (continued)"
// (formattypst.lua). It is a row of its own at the top of the table's head,
// which typst repeats: empty on the page the table starts on, where start, a
// label in its first row, is, and the title on the pages after. The title is
// placed rather than set, so that a table narrower than it is not widened,
// its baseline as far over the rule as the caption's is.
#let apacontinuedtitle(start, title) = context {
  if here().page() > locate(start).page() {
    block(width: 0pt, inset: (bottom: 15.75pt), box(width: 0pt, height: 0.7em,
      place(bottom + left, box(width: page.width, align(left, text(
        weight: "bold", top-edge: "cap-height", bottom-edge: "baseline",
        title))))))
  }
}
// The inset or stroke of a table given that row: none for the row, and for
// the others what they had before it was put on top of them.
#let apacontinuedcells(cells, own) = (x, y) => {
  if y == 0 { own } else if type(cells) == function { cells(x, y - 1) }
  else if type(cells) == array {
    if cells.len() > 0 { cells.at(calc.rem(x, cells.len())) }
  } else { cells }
}
// The same for a table a package writes in typst of its own, such as
// flextable's, whose rows formattypst.lua cannot add to: the table is taken
// apart and put together again with the title over its head, or for a head if
// it has none, and with every row it names by number a row further down. The
// table put together is a table too, and is known by its label
// (tests/continued-titles-package.qmd).
#let apacontinuedtable(start, title, body) = {
  let down(child, ..keys) = {
    let own = child.fields()
    let changed = false
    for key in keys.pos() {
      if type(own.at(key, default: auto)) == int {
        own.insert(key, own.at(key) + 1)
        changed = true
      }
    }
    if child.func() == table.vline and own.at("start", default: 0) in (0, none) {
      own.insert("start", 1)
      changed = true
    }
    if not changed { return child }
    let _ = own.remove("label", default: none)
    if child.func() != table.cell { return child.func()(..own) }
    let text = own.remove("body")
    table.cell(..own, text)
  }
  let moved(child) = {
    if child.func() == table.vline { down(child, "start", "end") }
    else { down(child, "y") }
  }
  show table: it => {
    if it.at("label", default: none) == <apa-continued-table> { return it }
    let own = it.fields()
    let children = own.remove("children")
    let _ = own.remove("label", default: none)
    let count = if type(own.columns) == array { calc.max(1, own.columns.len()) }
      else { own.columns }
    for (key, first) in (inset: 0pt, stroke: none, fill: none, align: left) {
      own.insert(key, apacontinuedcells(own.at(key), first))
    }
    for (key, first) in (rows: auto, row-gutter: 0pt) {
      let given = own.at(key)
      if type(given) == array and given.len() > 0 {
        own.insert(key, (first, ..given))
      }
    }
    let top = table.cell(colspan: count, apacontinuedtitle(start, title))
    // Rules written ahead of the head go under the title with it
    let (over, rest, head, marked) = ((), (), none, false)
    for child in children {
      let kind = child.func()
      if kind == table.header and head == none {
        let fields = child.fields()
        let inside = fields.remove("children").map(moved)
        fields.insert("repeat", true)
        head = table.header(..fields, top, ..over, ..inside)
      } else if kind == table.header or kind == table.footer {
        let fields = child.fields()
        let inside = fields.remove("children").map(moved)
        rest.push(kind(..fields, ..inside))
      } else if kind == table.cell and not marked {
        marked = true
        let cell = moved(child).fields()
        let text = cell.remove("body")
        let _ = cell.remove("label", default: none)
        rest.push(table.cell(..cell, [#metadata(none)#start#text]))
      } else if head == none and not marked { over.push(moved(child)) }
      else { rest.push(moved(child)) }
    }
    if head == none { head = table.header(top, ..over) }
    [#table(..own, head, ..rest)<apa-continued-table>]
  }
  body
}

// first-line-indent takes a plain length before typst 0.13 and accepts a
// dictionary from 0.13 on, where all: true indents the paragraph that opens a
// section as well as the ones that follow. Everything that sets the indent
// goes through here so the two forms stay in one place.
//
// From 0.13 on, all: false is said in so many words rather than left to a
// plain length. A plain length set inside something whose surroundings say
// all: true changes only the amount and keeps that all: true, so a journal's
// block quotation, whose body indents every paragraph, had its first
// paragraph indented whenever it had a second one, an attribution included.
#let apaparindent(amount, all: false) = if sys.version >= version(0, 13, 0) {
  (amount: amount, all: all)
} else {
  amount
}

// Masthead metrics for journal mode, following what apa7 does there. apa7 jou
// loads article at a 10pt base, so its size commands come out as: title
// /LARGE = 17.28pt, the byline /large = 12pt, affiliations /normalsize = 10pt,
// and the abstract /small = 9pt. apa7 sets the abstract in a 4.6875in parbox,
// which is why the abstract and impact statement are narrower than the
// masthead around them. frontmatter.lua reads these when it builds the jou
// masthead.
#let joutitlesize = 17.28pt
#let jouauthorsize = 12pt
#let jouaffiliationsize = 10pt
// apa7 jou sets 10pt text on a 12pt baseline. Typst's leading is the gap
// between lines rather than the baseline-to-baseline distance, so the 11pt
// this once said produced about 17.5pt of line spacing, half again what a
// journal article uses; 5.5pt measures as the 12pt apa7 gives. Named because
// the block quotations run their paragraphs on at exactly this spacing.
#let jouleading = 5.5pt
#let jouabstractsize = 9pt
// The masthead of a published article, following the Journal of Educational
// Psychology: the journal's name set larger than the body at the right of the
// page, the logo opposite it, a rule under both, and the issue and the
// copyright in small type on either side beneath. Measured off that journal,
// whose own page is narrower than letter: a 12pt name over 6pt metadata on an
// 8pt body. The metadata is set at the 8pt this template already gives the
// running head rather than at 6pt, which is smaller than anything else here
// and hard to read on the wider page.
#let joujournalsize = 12pt
#let joumastheadsize = 8pt
// A band the logo is fitted to, whatever its proportions.
#let joulogoheight = 0.5in

// A journal sets its masthead high on the page, above where the text of the
// page begins. The masthead is lifted into the top margin by half of it, which
// puts the head of the first page about where the journals put it. Lifting it
// rather than giving the document a shorter margin leaves every page after the
// first as the mode set it, running head and all. Half of whatever the margin
// is, so that a document setting its own margin is followed rather than
// overruled.
#let joumastheadlift() = context {
  let m = page.margin
  let top = if type(m) == dictionary {
    m.at("top", default: m.at("y", default: 1in))
  } else {
    m
  }
  v(-top / 2)
}
#let jouabstractwidth = 4.6875in

// --- documentmode: doc ------------------------------------------------------
// A plain document has no title page, so the title is marked out by its size
// rather than by weight: apa7 sets it large and unemphasised there, and a bold
// title in a continuous document reads as a heading over the paragraph under
// it. 1.44x the body text, which is the size the journal title takes too.
#let doctitlesize = 17.28pt

// The abstract is inset from both margins. Set at the full measure it reads as
// one more body paragraph; apa7 insets it by about an eighth of the text block
// on each side, which is what this comes to.
#let docabstractwidth = 77%


// The line spacing of document mode, named so that the space after the
// abstract can be two lines of it rather than a number that has to be kept in
// step by hand.
#let docleading = 14pt

// The space around a block in document mode's front matter: the byline, the
// abstract and the author note at the foot of the first page. Closer than the
// body's line, as the .pdf sets them; at the body's spacing the byline stood
// 6pt further under the title and the author note lost two lines to the
// second page. typstfrontmatter.lua sets it at the head of the front matter
// and puts the body's back where the front matter ends.
#let docfrontspacing = 8pt

#let apadoctitle(body) = {
  set align(center)
  text(size: doctitlesize, weight: "regular")[#body]
}

#let apadocabstract(body) = {
  set align(center)
  block(width: docabstractwidth)[#align(left)[#body]]
}

// Two lines clear of the abstract before the body starts.
#let apadocabstractgap() = v(2 * docleading, weak: true)

// How much the author note is stepped down from the body. Applied on top of
// the size typst already gives a footnote, which together come to about the
// size apa7 sets the note at. It is not only a matter of looks: a note set
// larger than this takes enough lines out of the foot of the first page that
// typst moves the paragraph carrying its mark to the second page, and the note
// goes with it.
#let docauthornotesize = 0.83em

// The rule that sets the author note apart from the body above it. A third of
// the measure, which is what typst draws for a footnote by default and close to
// what latex draws for one.
#let docauthornoterule = line(length: 33%, stroke: 0.5pt)

// A footnote rather than a floating placement at the foot of the page.
//
// A float goes to the foot of the page if it fits and to the next page if it
// does not, and the first page of a document with a long abstract has no room
// left: the note came out at the foot of page two. A footnote is tied to the
// page its mark is on, so it stays on the first page whatever else is there.
//
// The mark itself is numbered to nothing, so neither the empty superscript in
// the front matter nor a number in front of the note is shown; APA's author
// note carries no footnote number.
#let apadocauthornote(body) = footnote(
  numbering: _ => "",
)[#text(size: docauthornotesize)[#body]]
// Kept in em so it tracks the smaller abstract text at the same ratio the jou
// body uses. Measures as the 11pt baseline apa7 gives its /small abstract.
#let jouabstractleading = 0.55em

// The byline and the affiliation lines under it are single spaced, the way
// apa7 stacks them, rather than taking the space the body puts between
// paragraphs.
#let joubylinepar = (leading: 0.55em, spacing: 0.55em, first-line-indent: 0pt)

// Paragraph settings for the journal-mode author note: every paragraph
// indented, and separated by nothing more than the line spacing, so the note
// reads as continuous text. Typst only gained the dictionary form of
// first-line-indent, which indents the opening paragraph as well, in 0.13, so
// the plain length is kept as a fallback and the whole set is spread into the
// set rule. (Journal mode already needs 0.12 for place(scope: "parent").)
#let jounotepar = if sys.version >= version(0, 13, 0) {
  (leading: 0.55em, spacing: 0.55em,
   first-line-indent: (amount: joufirstlineindent, all: true))
} else {
  (leading: 0.55em, spacing: 0.55em, first-line-indent: joufirstlineindent)
}

// The journal-mode author note. apa7 sets it at the foot of the first column,
// under a thin rule, and that is where a note of ordinary length goes here.
// A long note fills that column and leaves the article with nowhere to start:
// the body text is pushed into what little is left above it while the second
// column stands empty. Past a third of the column the note runs across the
// foot of the page in two columns instead, which is what the journals
// themselves do with a long note. cols overrides that reading: 1 keeps the
// note in one column however long it runs, 2 sends it across the page however
// short it is, and auto measures it.
//
// The two-column block is given half the height the note takes in one column.
// Both columns are that same width, so the note breaks into the same lines
// either way and half its height is what each column needs; naming that
// height is also what makes typst fill the first column and carry the rest
// into the second, since columns of automatic height put everything in the
// first.
//
// Half of a height is rarely a whole number of lines, though, and the line the
// first column cannot fit has to go somewhere: too little height does not clip
// the note, it spills it up across the rule. That rounding is a line or so
// however long the note is, which against the fifteen lines or more it takes
// to reach two columns on its own comes out in the wash, but against the four
// or five lines of a short note somebody has asked for in two columns is the
// difference between setting and spilling. So a short note is given two lines
// to round into and a long one is left to balance exactly.
#let jounotethreshold = 1 / 3

// One column as a share of the width of the text, with the 4% gutter typst
// puts between columns by default.
#let jounotecolumn = 0.48

#let jouauthornote(body, cols: auto) = context {
  let m = page.margin
  let mx = if type(m) == dictionary { m.at("x", default: 1in) } else { m }
  let my = if type(m) == dictionary { m.at("y", default: 1in) } else { m }
  let textwidth = page.width - 2 * mx
  let textheight = page.height - 2 * my
  let columnwidth = jounotecolumn * textwidth

  // The note as it is set: smaller than the body, its paragraphs indented and
  // run on. The styling goes inside the measured content, so that the height
  // measured is the height the note will take.
  let note = {
    set text(size: 9pt)
    set par(..jounotepar)
    set block(spacing: 0.55em)
    body
  }

  let ruled(content) = block(
    width: 100%, above: 0.5em, below: 0.8em,
    // 3pt more than the 0.4em the note used to sit under, which put the
    // ascenders of its first line very nearly on the rule.
    inset: (top: 0.4em + 3pt), stroke: (top: 0.5pt),
    content
  )

  let height = measure(block(width: columnwidth, note)).height
  let line = measure(block(width: columnwidth, {
    set text(size: 9pt)
    [X]
  })).height

  // Long enough to fill a column on its own, which is both what sends a note
  // across the page when nobody has said otherwise and what makes its halves
  // round cleanly.
  let long = height > textheight * jounotethreshold
  let twocolumn = if cols == auto { long } else { cols == 2 }
  let slack = if long { 0pt } else { 2 * line }

  if twocolumn {
    // scope: "parent" spans the page rather than the column. It only works
    // from the flow itself, so this is written inside context and never
    // inside layout, which would tie the float back to its column.
    // place(bottom, ..) hands its alignment down to what it holds, which
    // would settle both columns against the foot of the block and leave the
    // shorter of the two starting lower than the other. The columns are
    // pinned to the top so that they begin level, whatever slack is left at
    // the foot of the second.
    place(bottom, scope: "parent", float: true,
      ruled(block(width: 100%, height: height / 2 + slack,
        align(top, columns(2, gutter: 4%, note)))))
  } else {
    place(bottom, float: true, ruled(note))
  }
}

// How far the blank paragraph that formattypst.lua puts before a first
// paragraph is pulled back up. It cancels the height of that blank
// paragraph, so it follows the leading, and journal mode resets it.
// The face the line numbers take when numbered-lines asks for them.
//
// apa7 numbers with lineno, which sets its numbers in a sans face. Typst
// bundles exactly one sans -- DejaVu Sans Mono -- and naming any family it
// cannot find draws a warning for that family on every render, whether or not
// a later name in the list resolves. There is no way to quiet that warning in
// typst 0.14: there is no allow(), no flag on typst compile, and quarto's own
// --quiet would hide real errors along with it. So the default names only the
// family typst is certain to have, which is silent on every machine and sets
// the same numbers everywhere.
//
// Monospaced digits are no loss in a margin, where the numbers are set flush
// right and a fixed width lines them up.
//
// linenumber-font names another, for a writer who knows the machine has it:
//
//   linenumber-font: Helvetica
//   linenumber-font: [Helvetica, Arial]
#let linenumberfont = ("DejaVu Sans Mono",)


// Shared APA layout for every document mode. man/jou/doc/stu (defined below the
// function) are thin presets that override only the parameters that differ —
// spacing, column count, justification, body font — while this function holds
// everything they have in common.
#let apa-layout(
  title: none,
  authors: (),
  keywords: (),
  runninghead: none,
  // Surnames for the journal even-page running head, already assembled by
  // frontmatter.lua. none falls back to the short title on those pages.
  runningauthors: none,
  // Size of the running head. none follows the body.
  headersize: none,
  // Size of the page number, which a journal sets larger than the running head
  // beside it. none follows the running head.
  pagenumsize: none,
  // How far the header is raised off the top of the text block, either as a
  // share of the top margin or as an absolute length. 0% sits it at the foot of
  // the margin, just above the text.
  headerascent: 50%,
  // How far the footer is set below the text block. Only journal mode has one.
  footerdescent: 11pt,
  margin: (x: 1in, y: 1in),
  paper: "us-letter",
  font: ("Times", "Times New Roman"),
  // typst's own default monospace font
  monofont: ("DejaVu Sans Mono",),
  fontsize: 12pt,
  // Double spacing: 24pt from one baseline to the next at 12pt, which is the
  // .pdf's. Typst counts leading from the bottom of one line to the top of the
  // next, so 16pt here is the 24pt on the page (measured in
  // tests/layout-manuscript.qmd). It was 18pt, which set 26pt.
  leading: 16pt,
  spacing: 16pt,
  firstlineindent: 0.5in,
  // Indent the paragraph that opens a section too, not just the ones after
  // another paragraph. Journal mode wants every body paragraph indented.
  indentall: false,
  // Size of the level 1 to 3 section headings, and the space above and below
  // them. none means follow the body: fontsize and leading.
  headingsize: none,
  // How much larger than the body a heading is when headingsize is none, so
  // that a mode can keep its headings a step above whatever size the body is
  // set at.
  headinggrow: 0pt,
  headingspace: none,
  // The space above them alone, where a mode wants more there than below.
  // none means headingspace.
  headingabove: none,
  quoteinset: 0.5in,
  // How far a block quotation stands in from the right margin: not at all,
  // in every mode but a dissertation, as in the .pdf, .docx and .html. none
  // means quoteinset, the same as from the left.
  quoteinsetright: 0pt,
  // Block quotations. none follows the body: its size, its line spacing, its
  // space above and below a block, and its rule about whether the paragraph
  // that opens a block is indented. quoteparspace is the exception: none
  // leaves the space between the paragraphs of a quotation to typst rather
  // than setting it to anything of ours.
  quotesize: none,
  quoteleading: none,
  quoteparspace: none,
  quotespace: none,
  quoteindentall: none,
  // Numbered notes. none leaves a footnote as typst sets one: its number in a
  // box of its own at the head of the entry, and the entries a little apart.
  // noteindent is how far in a note's first line begins, its turned lines
  // running to the margin; notegap is the space between one note and the next.
  noteindent: none,
  notegap: none,
  // Space above and below a figure or table, ahead of its "Figure 1" /
  // "Table 1" title and after its note. none is a blank line of the body's
  // spacing, as APA asks of a manuscript. Typst takes the larger of
  // this and whatever the element above asks for below itself, so a float
  // after a section heading keeps the heading's space.
  floatspace: none,
  // The line spacing of a table's rows: "single", "onehalf" or "double",
  // from table-spacing. See the table rules below.
  tablespacing: "double",
  toc: false,
  lang: "en",
  cols: 1,
  justify: false,
  headerstyle: "running",
  pagenumbering: none,
  numbersections: false,
  numberdepth: 3,
  first-page: 1,
  suppresstitlepage: false,
  updatepagecounter: false,
  doc,
) = {

  // Document metadata for pdf accessibility. A pdf has no title without
  // this, which is one of the things pdf/ua conformance asks for.
  set document(title: title, keywords: keywords)
  set document(author: authors.map(content-to-string)) if authors != ()

  // Manuscript modes set the first page via the front-matter page break; journal
  // and document modes have no such break, so honor first-page directly here.
  if suppresstitlepage or updatepagecounter {counter(page).update(first-page)}

  // code blocks and inline code
  show raw: set text(font: monofont)

   show raw.where(block: true): set par(
    spacing: 6pt,
    leading: 6pt
  )

  show raw.where(block: true): set text(
    size: 10pt
  )

  // Page header per mode: running head (man), page number only (stu), running
  // head suppressed on the first page (jou), or none (doc, which numbers pages
  // at the foot instead).
  let pageheader = if headerstyle == "pagenum" {
    align(right)[#context counter(page).display()]
  } else if headerstyle == "jou" {
    // A published article carries the short title on odd pages and the author
    // surnames on even ones, centered and in caps, with the page number in the
    // outer corner: left on even (verso) pages, right on odd (recto) ones. The
    // opening page carries none of it.
    context {
      let pg = counter(page).get().at(0)
      if pg > first-page {
        let verso = calc.even(pg)
        let middle = if verso and runningauthors != none {
          runningauthors
        } else {
          runninghead
        }
        let hs = if headersize == none { fontsize } else { headersize }
        let num = text(size: if pagenumsize == none { hs } else { pagenumsize })[
          #counter(page).display()
        ]
        set text(size: hs)
        grid(
          columns: (1fr, auto, 1fr),
          // The three cells sit on a common baseline, so the larger page
          // number lines up with the running head rather than riding above it.
          align(bottom + left)[#if verso [#num]],
          align(bottom + center)[#upper[#middle]],
          align(bottom + right)[#if not verso [#num]],
        )
      }
    }
  } else if headerstyle == "none" {
    none
  } else {
    grid(
      columns: (9fr, 1fr),
      align(left)[#upper[#runninghead]],
      align(right)[#context counter(page).display()],
    )
  }

  // The opening page of a published article carries its number at the centre
  // of the bottom margin, where the running head has not started yet. Every
  // journal APA prints does this; the Journal of Educational Psychology, which
  // the rest of this mode is measured against, sets it at the running head's
  // own size rather than the larger size it gives the number in the head.
  //
  // The opening page only. From the second page on the number is in the head,
  // in the outer corner, and a second one at the foot would be one too many.
  let pagefooter = if headerstyle == "jou" {
    context {
      let pg = counter(page).get().at(0)
      if pg <= first-page {
        set text(size: if headersize == none { fontsize } else { headersize })
        align(center)[#counter(page).display()]
      }
    }
  } else {
    // auto, not none. A page told outright that it has no footer shows no
    // page number either, whatever its numbering says, so pagenumbering did
    // nothing at all in the modes that set one: doc numbered no page, and
    // neither did thesis. auto leaves typst to draw the number it was asked
    // for, at the centre of the foot, and shows nothing where the numbering
    // is none.
    auto
  }

  set page(
    margin: margin,
    paper: paper,
    columns: cols,
    numbering: pagenumbering,
    header-ascent: headerascent,
    header: pageheader,
    footer: pagefooter,
    // The number sits a line or so under the text block, which is where the
    // Journal of Educational Psychology puts it: eleven points under, against
    // the three typst leaves of its own accord.
    footer-descent: footerdescent,
  )






  // A table's rows stand as far apart as lines at the table spacing
  // (apatableleadings; tests/layout-table-spacing.qmd). A table pandoc writes
  // is given its padding and rules by formattypst.lua (apatablecells), and
  // the leading of a cell that wraps there too, so that it is spaced as its
  // rows are; these are for one a package writes in typst of its own: the
  // cell padded above and below by half the leading, unless the package pads
  // it itself, and a cell that wraps single spaced, as in the .docx and
  // .html the package writes, since the package writes no leading of its
  // own. The rows had Typst's own five points of padding, 18pt apart, and a
  // cell that wrapped took the body's double spacing, and then the table
  // spacing, whatever apa_flextable(line_spacing = 1) asked
  // (tests/layout-table-package.qmd).
  let tableleading = apatableleadings.at(tablespacing,
    default: apatableleadings.double)
  set table(
    stroke: (x, y) => (
        top: if y <= 1 { 0.5pt } else { 0pt },
        bottom: .5pt,
      ),
    inset: (x: 5pt, y: tableleading / 2),
  )
  show table: set par(leading: apatableleadings.single,
    spacing: apatableleadings.single)

  // The space between two paragraphs is the space between two lines, so
  // that a double-spaced manuscript is double spaced throughout and a journal
  // page marks a new paragraph by its indent alone. Since Typst 0.12 that
  // space is par's spacing, which a set block rule does not reach; left
  // unset it was Typst's own 1.2em, 2pt short of double spacing in a
  // manuscript, 7pt of extra air between the paragraphs of a journal, and
  // deaf to a document's own leading.
  set par(
    justify: justify,
    leading: leading,
    spacing: leading,
    first-line-indent: apaparindent(firstlineindent, all: indentall)
  )

  // A cell takes the alignment of its column and nothing else. set par reaches
  // inside a table as it does everywhere, so in the modes whose body is
  // justified -- jou and doc -- a cell long enough to wrap was justified too,
  // and a column the writer had asked to be left aligned came out with its
  // gaps stretched to the column edge. APA sets no table that way.
  show table: set par(justify: false)

  // A table that breaks over pages breaks between its rows, as a longtable
  // does in the .pdf: typst split a row whose cells wrapped, and set the
  // rest of its lines under the repeated head on the next page.
  set table.cell(breakable: false)

  // The space above and below a block: a quotation, a list, a figure, code.
  // Not the space between paragraphs, which is par's (above).
  set block(spacing: spacing, above: spacing, below: spacing)

  // A note, where a mode asks for measurements of its own. Gathered and spread
  // rather than named one by one: naming either at typst's own value is not
  // the same as leaving it alone, since typst works both out from the size a
  // note is set at, and a set rule written inside an if reaches only as far as
  // that block.
  let noteargs = (:)
  if noteindent != none { noteargs.insert("indent", noteindent) }
  if notegap != none { noteargs.insert("gap", notegap) }
  set footnote.entry(..noteargs)

  set text(
    font: font,
    size: fontsize,
    lang: lang
  )

  show link: set text(blue)
  show "al.'s": "al./u{2019}s"

  // A block quotation takes the body's measurements unless a mode overrides
  // them. quotespace is the space that sets the quotation off from the text
  // around it; the paragraphs inside it are separated by their own leading
  // and nothing more, so a quotation of several paragraphs reads as one
  // passage rather than as a run of separate blocks.
  let qsize = if quotesize == none { fontsize } else { quotesize }
  let qleading = if quoteleading == none { leading } else { quoteleading }
  let qspace = if quotespace == none { spacing } else { quotespace }
  let qindentall = if quoteindentall == none { indentall } else { quoteindentall }
  // A blank line between a figure or table and the text above and below it,
  // as APA asks of a manuscript: "If text appears on the same page as a table
  // or figure, add a double-spaced blank line between the text and the table
  // or figure." That is the space between two paragraphs and a line more.
  // Typst sets a line its leading plus the height of a capital (about 0.66em
  // in Times) below the one before, so in a manuscript this is 40pt, which
  // stands the float 48pt from the text, as the .pdf's /addvspace does
  // (tests/layout-float-space.qmd). It had been the paragraph spacing alone,
  // a line and no blank line. Journal mode gives its own.
  let fspace = if floatspace == none { spacing + leading + 0.66em } else { floatspace }

  let qright = if quoteinsetright == none { quoteinset } else { quoteinsetright }
  // A block quotation is set in a pad of apaquarto's own rather than in the
  // one typst's quote brings. A set rule on pad reached the left of that one,
  // but typst kept an inset of its own on the right, so a quotation could not
  // run to the margin the way a journal's does.
  show quote.where(block: true): it => block(width: 100%,
    pad(left: quoteinset, right: qright, it.body))
  show quote: set text(size: qsize)
  // The gap between two paragraphs is par's spacing, not block's: a paragraph
  // is not a block, so a set block rule never reaches it. Setting spacing to
  // the leading is what runs the paragraphs of a quotation on, the way the
  // author note is run on in journal mode. It is only set at all when a mode
  // asks for it, because naming it at the body's value is not the same as
  // leaving it alone: typst's own default is 1.2em, which is what a quotation
  // takes when nothing here says otherwise.
  let qpar = (
    leading: qleading,
    first-line-indent: apaparindent(firstlineindent, all: qindentall)
  )
  let qpar = if quoteparspace == none { qpar } else {
    qpar + (spacing: quoteparspace)
  }
  show quote: set par(..qpar)
  show quote: set block(spacing: qspace, above: qspace, below: qspace)
  // show LaTeX
  show "TeX": TeX
  show "LaTeX": LaTeX

  // Lists are indented as a word processor's list function indents them, which
  // is what APA asks for: the bullet or number a quarter inch in, flush left,
  // and the text, and any line it runs on to, at half an inch, each level
  // nested half an inch further, as in the .docx, in every mode
  // (tests/layout-manuscript.qmd). Typst's own set the marker at the margin
  // and the text 10pt in. The marker is set in a box a quarter inch wide, so
  // the text starts at the same place whatever the marker's width ("1." or
  // "10."). Pandoc writes a lettered list's numbering pattern in a set rule
  // of its own, so the pattern is wrapped in the box by a show rule rather
  // than replaced; the rule rebuilds the list once, and the rebuilt list's
  // body-indent of 0pt is what stops it there.
  let listbox(marker) = box(width: 0.25in, align(start, marker))
  set list(indent: 0.25in, body-indent: 0pt,
    marker: level => listbox(([•], [‣], [–]).at(calc.rem(level, 3))))
  show enum: it => if it.body-indent == 0pt { it } else {
    let fields = it.fields()
    let items = fields.remove("children")
    let pattern = it.numbering
    fields.insert("numbering", if type(pattern) == function { pattern } else {
      (..n) => listbox(numbering(pattern, ..n))
    })
    fields.insert("indent", 0.25in)
    fields.insert("body-indent", 0pt)
    fields.insert("number-align", start + top)
    enum(..fields, ..items)
  }

  // How a float is set: its number on a line of its own, the caption under it
  // in italics, and the float itself below that. APA sets a figure and a table
  // this way and so does every other kind of float a document declares for
  // itself under crossref.custom --- an Illustration is the one apaquarto
  // ships. A table is set flush left throughout; everything else centres what
  // it holds.
  //
  // One rule for all of them, dispatching on the kind, rather than a rule per
  // kind: a rule per kind would have to name every kind a document might
  // declare, and the ones it did not name would fall back on typst's own
  // caption, which runs the number and the caption together on one line.
  //
  // A sub-figure inside a multipanel float has its numbering set to a
  // function, and is left alone: quarto keeps the count on the panels and
  // apaquarto labels them itself.
  let apafloatlabel(it) = {
    if int(appendixcounter.display().at(0)) > 0 {
      heading(level: 2, outlined: false, numbering: none)[#it.supplement #appendixcounter.display("A")#it.counter.display()]
    } else {
      heading(level: 2, outlined: false, numbering: none)[#it.supplement #it.counter.display()]
    }
  }

  // The float may break across pages; what may not be parted is held
  // together inside it. The number and caption are one block that stays with
  // the start of the body. formattypst.lua sets the body's picture or table in
  // a block that cannot break, and, when a note follows, stays with the
  // note's first line, while the note itself may run on to the next page. A
  // float that could not break at all had a note too long for the rest of a
  // page set past the foot of it and cut off (wjschne/apaquarto#171,
  // tests/layout-figure-note-break.qmd).
  //
  // A figure is laid out inside a block of its own, around whatever the rule
  // below returns, and that block cannot break unless it is told it can: with
  // the inner block breakable and nothing else changed, the note still went
  // over to the next page whole.
  show figure: set block(breakable: true)
  show figure: it => {
    if (type(it.numbering) == function or type(it.kind) != str or
        not it.kind.starts-with("quarto-float-")) {
      it
    } else if it.kind == "quarto-float-tbl" {
      block(width: 100%, breakable: true, above: fspace, below: fspace)[#align(left)[
        #block(breakable: false, ..apasticky)[
          #apafloatlabel(it)
          #par(first-line-indent: 0pt)[#emph[#it.caption.body]]
        ]
        #block[#it.body]
      ]]
    } else {
      block(width: 100%, breakable: true, above: fspace, below: fspace)[
        #block(breakable: false, ..apasticky)[
          #apafloatlabel(it)
          #align(left)[#par(first-line-indent: 0pt)[#emph[#it.caption.body]]]
        ]
        #align(center)[#it.body]
      ]
    }
  }

    set heading(numbering: "1.1")

    show heading: set text(size: fontsize)

  // Section headings may be set larger than the body and given their own space
  // above and below. Only headings that are outlined get it: the float labels
  // ("Figure 1", "Table 1") and the masthead headings are level 1 to 3 headings
  // too, but they are not outlined, and they carry sizes of their own that
  // frontmatter.lua sets. The size goes in a set rule on the heading rather
  // than inside the block below, because a set rule inside the block would be
  // the innermost one and would override those.
  let hsize = if headingsize == none { fontsize + headinggrow } else { headingsize }
  let headspace = it => if it.outlined {
    if headingspace == none { leading } else { headingspace }
  } else { leading }
  let headabove = it => if it.outlined and headingabove != none {
    headingabove
  } else { headspace(it) }

  show heading.where(level: 1, outlined: true): set text(size: hsize)
  show heading.where(level: 2, outlined: true): set text(size: hsize)
  show heading.where(level: 3, outlined: true): set text(size: hsize)


 // Redefine headings up to level 5
  // Levels 1 to 3 are set ragged right with hyphenation off, even where the
  // body is justified. Stretching a two-line heading to the column edge, or
  // breaking a word in it, is not something a journal does.
  show heading.where(
    level: 1
  ): it => block(width: 100%, below: headspace(it), above: headabove(it))[
    #set align(center)
    #set par(justify: false)
    #set text(hyphenate: false)
    #if(numbersections and it.outlined and numberdepth > 0 and counter(heading).get().at(0) > 0) [#counter(heading).display()] #it.body
  ]

  show heading.where(
    level: 2
  ): it => block(width: 100%, below: headspace(it), above: headabove(it))[
    #set align(left)
    #set par(justify: false)
    #set text(hyphenate: false)
    #if(numbersections and it.outlined and numberdepth > 1 and counter(heading).get().at(0) > 0) [#counter(heading).display()] #it.body
  ]

  show heading.where(
    level: 3
  ): it => block(width: 100%, below: headspace(it), above: headabove(it))[
    #set align(left)
    #set par(justify: false)
    #set text(hyphenate: false, style: "italic")
    #if(numbersections and it.outlined and numberdepth > 2 and counter(heading).get().at(0) > 0) [#counter(heading).display()] #it.body
  ]

  show heading.where(
    level: 4
  ): it => text(
    weight: "bold",
    it.body
  )

  show heading.where(
    level: 5
  ): it => text(
    weight: "bold",
    style: "italic",
    it.body
  )



  // Column layout is set at the page level (set page(columns: ...)) rather than
  // with the columns() container, because the title page and abstract use
  // pagebreaks, which are not permitted inside a container.
  doc
}

// documentmode: man — APA manuscript: double-spaced, single column. This is the
// default mode and uses apa-layout's defaults unchanged.
#let man(..args) = apa-layout(..args)

// documentmode: jou — APA published-article style: two columns, justified,
// single-spaced, smaller body font, tighter margins. The running head is
// suppressed on the first page. The full-width title/abstract masthead (so it
// spans both columns) is assembled in frontmatter.lua.
#let jou(..args) = apa-layout(
  margin: (x: 0.75in, y: 1in),
  // 10pt body text, against the 12pt the other modes take from apa-layout.
  fontsize: 10pt,
  leading: jouleading,
  spacing: 5pt,
  firstlineindent: joufirstlineindent,
  // Every body paragraph is indented in a journal article, including the one
  // that opens a section.
  indentall: true,
  // Levels one to three the way the Journal of Educational Psychology sets
  // them (measured from its pages; JEP.pdf at the repository root): a point
  // larger than the body, so 11pt over the 10pt body, with 26pt from the
  // baseline above to the heading's and 18pt from the heading's to the first
  // line under it. apalatex.tex's /apajouheadings sets the same for the .pdf.
  // Typst measures a block's space from the edge of the text rather than its
  // baseline: above from the top of the heading's capitals (26pt less 7pt)
  // and below to the top of the next line's (18pt less 7.5pt), as measured on
  // the page.
  headinggrow: 1pt,
  headingabove: 19pt,
  headingspace: 10.5pt,
  // A journal indents a block quotation on the left only; it runs to the
  // column edge on the right. apalatex.tex's /apajouquote does the same.
  quoteinset: 16pt,
  quoteinsetright: 0pt,
  // apa7 sets a block quotation smaller than the text around it. The
  // paragraph that opens the quotation runs flush left and the ones after it
  // are indented, the way a quoted passage is set, and they are separated by
  // nothing more than the line spacing so the passage reads as one quotation.
  // The quotation as a whole is given 9 points of air above and below.
  quotesize: 9pt,
  quoteparspace: jouleading,
  quotespace: 9pt,
  quoteindentall: false,
  // A figure or table title stands off the text above it by the same 9 points
  // the block quotations get, rather than by the body's tighter space between
  // paragraphs.
  floatspace: 9pt,
  cols: 2,
  justify: true,
  headerstyle: "jou",
  headersize: 8pt,
  pagenumsize: 10pt,
  // Sit the running head in the top margin, 12pt clear of the text block.
  headerascent: 12pt,
  updatepagecounter: true,
  ..args,
)

// documentmode: doc — a plain, continuous one-column document: justified, no
// title page or running head, page numbers at the foot. For notes and reports
// that do not need full manuscript formatting.
#let doc(..args) = apa-layout(
  leading: docleading,
  // The space around a block -- a quotation, an equation, a list, each
  // reference entry -- is a line, as in every other mode and in the .pdf.
  // It was 8pt, which set them 16pt from the text above, short of the 22pt
  // line (tests/layout-document.qmd, tests/layout-equation-document.qmd).
  spacing: docleading,
  firstlineindent: docfirstlineindent,
  justify: true,
  headerstyle: "none",
  pagenumbering: "1",
  updatepagecounter: true,
  ..args,
)

// documentmode: thesis — a Temple University dissertation or thesis.
// Manuscript layout, with the margins the Graduate School asks for: 1.5" at
// the left, where the work is bound, and 1" elsewhere. The front matter --
// the title page first -- is built in thesisfrontmatter.lua, the same way for
// all four formats.
#let thesis(..args) = apa-layout(
  margin: (left: 1.5in, right: 1in, top: 1in, bottom: 1in),
  // No running head: the Graduate School asks for the page number and nothing
  // else. Numbered in lower-case roman, which is what the front matter takes;
  // the body begins again at 1 in arabic, set where the front matter ends.
  headerstyle: "none",
  pagenumbering: "i",
  leading: thesisleading,
  // A block quotation is single spaced and indented half an inch on the left,
  // as in every mode, which quoteinset already is, and on the right as well,
  // which the Graduate School asks for though APA does not.
  quoteleading: thesissingleleading,
  quoteinsetright: none,
  // A note's first line begins half an inch in, its turned lines running to
  // the margin, and a double space stands between one note and the next. A
  // note is set smaller than the body, so what reads as a double space there
  // is not the body's leading: typst measures a gap from the depth of one entry
  // to the cap height of the next, and 17.25pt is what leaves the first line
  // of a note two of its own lines below the last line of the one above it.
  noteindent: 0.5in,
  notegap: 17.25pt,
  ..args,
)

// documentmode: stu — student paper. Manuscript page layout, but the header is
// the page number only (no running head); student-specific title-page fields
// (course, professor, due date, note) are added in the front matter.
#let stu(..args) = apa-layout(
  headerstyle: "pagenum",
  ..args,
)

#let brand-color = (:)
#let brand-color-background = (:)
#let brand-logo = (:)

#set page(
  paper: "us-letter",
  margin: (x: 1.25in, y: 1.25in),
  numbering: "1",
  columns: 1,
)

#show: document => jou(
  title: [Tables a Package Writes],
  authors: ([A B],),
  runninghead: "PACKAGE TABLES",
  runningauthors: "B",
  font: (<fonts>),
  tablespacing: "single",
  numberdepth: 3,
  document,
)

#place(top, scope: "parent", float: true, clearance: 1.5em)[
#block(width: 100%)[
#show heading.where(level: 1): set text(size: joutitlesize, weight: "regular")
#heading(level: 1, outlined: false, numbering: none)[Tables a Package Writes]
<title>
#set align(center)
#block[
#set par(..joubylinepar)
#set block(spacing: 0.55em)
/
#set text(size: jouauthorsize)
A B

#set text(size: jouaffiliationsize)
X

]
#set align(left)
]
#align(center)[
#block(width: jouabstractwidth, above: 1em, below: 0.6em)[
#set align(left)
#set text(size: jouabstractsize)
#set par(leading: jouabstractleading, first-line-indent: 0pt)
#show heading.where(level: 1): set text(size: jouabstractsize)
#block[
A package's table taller than the page is cut between its rows.

]
]
]
]
#jouauthornote(cols: auto)[
Correspondence concerning this article should be addressed to A B, X

]
A flextable is a longtable in /.pdf, set in a journal's float as one box, and one taller than the page lost its last rows, its foot and its note. It is cut as a table pandoc writes is. In typst only one that spans both columns lost them (#link(<tbl-span>)[Table~2], #link(<tbl-foot>)[Table~4]); #link(<tbl-column>)[Table~3] breaks there by itself. #link(<tbl-fits>)[Table~1] fits, and stays whole.

#figure([
#apajoutable(apalongtable)[
#[
#set par(justify: false)
#align(center)[
#table(
  columns: (0.75in, 0.75in),
  stroke: none,
  table.header(
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: 1.5pt + rgb("666666"), bottom: 1.5pt + rgb("666666"), left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Item]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: 1.5pt + rgb("666666"), bottom: 1.5pt + rgb("666666"), left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Value]],
  ),
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Fit1]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[1]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Fit2]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[2]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Fit3]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[3]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Fit4]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[4]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: 1.5pt + rgb("666666"), left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Fit5]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: 1.5pt + rgb("666666"), left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[5]],
)
]
]
]
#align(left)[
#block[
#set par(first-line-indent: 0mm)
#block[
#emph[Note]. Fitnote.
]
#set par(first-line-indent: apaparindent(joufirstlineindent, all: true))
]
]
], caption: figure.caption(
position: top,
[
Fits
]),
kind: "quarto-float-tbl",
supplement: "Table",
)
<tbl-fits>


#apawidefloat[
#figure([
#apajoutable(apalongtable)[
#[
#set par(justify: false)
#align(center)[
#table(
  columns: (0.75in, 0.75in),
  stroke: none,
  table.header(
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: 1.5pt + rgb("666666"), bottom: 1.5pt + rgb("666666"), left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Item]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: 1.5pt + rgb("666666"), bottom: 1.5pt + rgb("666666"), left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Value]],
  ),
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Span1]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[1]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Span2]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[2]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Span3]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[3]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Span4]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[4]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Span5]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[5]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Span6]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[6]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Span7]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[7]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Span8]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[8]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Span9]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[9]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Span10]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[10]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Span11]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[11]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Span12]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[12]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Span13]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[13]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Span14]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[14]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Span15]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[15]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Span16]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[16]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Span17]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[17]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Span18]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[18]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Span19]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[19]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Span20]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[20]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Span21]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[21]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Span22]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[22]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Span23]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[23]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Span24]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[24]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Span25]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[25]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Span26]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[26]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Span27]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[27]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Span28]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[28]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Span29]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[29]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Span30]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[30]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Span31]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[31]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Span32]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[32]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Span33]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[33]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Span34]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[34]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Span35]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[35]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Span36]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[36]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Span37]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[37]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Span38]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[38]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Span39]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[39]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Span40]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[40]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Span41]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[41]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Span42]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[42]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Span43]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[43]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Span44]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[44]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Span45]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[45]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Span46]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[46]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Span47]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[47]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Span48]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[48]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Span49]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[49]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Span50]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[50]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Span51]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[51]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Span52]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[52]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Span53]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[53]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Span54]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[54]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Span55]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[55]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Span56]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[56]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Span57]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[57]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Span58]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[58]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Span59]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[59]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: 1.5pt + rgb("666666"), left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Span60]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: 1.5pt + rgb("666666"), left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[60]],
)
]
]
]
#align(left)[
#block[
#set par(first-line-indent: 0mm)
#block[
#emph[Note]. Spannote.
]
#set par(first-line-indent: apaparindent(joufirstlineindent, all: true))
]
]
], caption: figure.caption(
position: top,
[
Asked to Span
]),
kind: "quarto-float-tbl",
supplement: "Table",
)
<tbl-span>


]
#figure([
#apajoutable(apalongtable)[
#[
#set par(justify: false)
#align(center)[
#table(
  columns: (0.75in, 0.75in),
  stroke: none,
  table.header(
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: 1.5pt + rgb("666666"), bottom: 1.5pt + rgb("666666"), left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Item]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: 1.5pt + rgb("666666"), bottom: 1.5pt + rgb("666666"), left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Value]],
  ),
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Col1]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[1]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Col2]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[2]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Col3]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[3]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Col4]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[4]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Col5]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[5]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Col6]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[6]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Col7]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[7]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Col8]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[8]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Col9]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[9]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Col10]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[10]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Col11]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[11]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Col12]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[12]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Col13]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[13]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Col14]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[14]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Col15]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[15]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Col16]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[16]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Col17]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[17]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Col18]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[18]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Col19]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[19]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Col20]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[20]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Col21]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[21]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Col22]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[22]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Col23]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[23]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Col24]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[24]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Col25]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[25]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Col26]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[26]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Col27]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[27]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Col28]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[28]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Col29]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[29]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Col30]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[30]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Col31]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[31]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Col32]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[32]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Col33]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[33]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Col34]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[34]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Col35]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[35]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Col36]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[36]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Col37]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[37]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Col38]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[38]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Col39]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[39]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Col40]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[40]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Col41]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[41]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Col42]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[42]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Col43]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[43]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Col44]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[44]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Col45]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[45]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Col46]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[46]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Col47]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[47]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Col48]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[48]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Col49]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[49]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Col50]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[50]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Col51]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[51]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Col52]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[52]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Col53]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[53]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Col54]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[54]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Col55]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[55]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Col56]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[56]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Col57]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[57]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Col58]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[58]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Col59]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[59]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: 1.5pt + rgb("666666"), left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Col60]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: 1.5pt + rgb("666666"), left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[60]],
)
]
]
]
#align(left)[
#block[
#set par(first-line-indent: 0mm)
#block[
#emph[Note]. Colnote.
]
#set par(first-line-indent: apaparindent(joufirstlineindent, all: true))
]
]
], caption: figure.caption(
position: top,
[
In a Column
]),
kind: "quarto-float-tbl",
supplement: "Table",
)
<tbl-column>


#apawidefloat[
#figure([
#block(breakable: true)[
#[
#set par(justify: false)
#align(center)[
#table(
  columns: (0.75in, 0.75in),
  stroke: none,
  table.header(
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: 1.5pt + rgb("666666"), bottom: 1.5pt + rgb("666666"), left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Item]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: 1.5pt + rgb("666666"), bottom: 1.5pt + rgb("666666"), left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Value]],
  ),
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Foot1]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[1]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Foot2]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[2]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Foot3]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[3]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Foot4]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[4]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Foot5]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[5]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Foot6]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[6]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Foot7]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[7]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Foot8]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[8]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Foot9]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[9]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Foot10]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[10]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Foot11]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[11]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Foot12]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[12]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Foot13]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[13]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Foot14]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[14]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Foot15]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[15]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Foot16]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[16]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Foot17]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[17]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Foot18]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[18]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Foot19]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[19]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Foot20]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[20]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Foot21]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[21]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Foot22]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[22]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Foot23]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[23]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Foot24]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[24]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Foot25]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[25]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Foot26]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[26]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Foot27]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[27]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Foot28]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[28]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Foot29]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[29]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Foot30]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[30]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Foot31]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[31]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Foot32]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[32]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Foot33]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[33]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Foot34]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[34]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Foot35]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[35]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Foot36]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[36]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Foot37]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[37]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Foot38]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[38]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Foot39]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[39]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Foot40]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[40]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Foot41]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[41]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Foot42]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[42]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Foot43]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[43]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Foot44]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[44]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Foot45]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[45]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Foot46]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[46]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Foot47]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[47]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Foot48]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[48]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Foot49]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[49]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Foot50]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[50]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Foot51]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[51]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Foot52]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[52]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Foot53]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[53]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Foot54]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[54]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Foot55]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[55]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Foot56]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[56]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Foot57]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[57]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Foot58]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[58]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Foot59]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[59]],
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: 1.5pt + rgb("666666"), left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Foot60]],
  table.cell(align: right + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: 1.5pt + rgb("666666"), left: none, right: none))[#text(size: 11pt, fill: rgb("000000"), font: <font>)[60]],
  table.footer(
  repeat: false,
  table.cell(align: left + horizon, inset: (left: 5pt, right: 5pt, top: 5pt, bottom: 5pt), stroke: (top: none, bottom: none, left: none, right: none), colspan: 2)[#text(size: 11pt, fill: rgb("000000"), font: <font>)[Footline/.]],
  ),
)
]
]
]
], caption: figure.caption(
position: top,
[
With a Foot
]),
kind: "quarto-float-tbl",
supplement: "Table",
)
<tbl-foot>


]
Lastword.
