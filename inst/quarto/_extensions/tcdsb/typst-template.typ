#let tcdsb_colors = (
  grey: rgb("#6D6E71"),
  board_maroon: rgb("#951B1E"),
  dark_maroon: rgb("#2D0026"),
  med_maroon: rgb("#BA7D6B"),
  aqua: rgb("#016567"),
)

// The whole report. typst-show.typ calls it with the settings in the document's header. Paths start at the project folder: Quarto 2
// needs that.
#let tcdsb(
  title: none,
  subtitle: none,
  season: none,
  author: none,
  date: none,
  dept: none,
  lang: "en",
  region: "US",
  font: "Century Gothic",
  fontsize: 11pt,
  section-numbering: none,
  toc: false,
  toc-title: auto,
  toc-depth: 3,
  doc,
) = {
  let three_lines = image("/_extensions/tcdsb/assets/mysp_three_lines.png", width: 100%)

  set document(title: title)
  set text(lang: lang, region: region, font: font, size: fontsize)
  set par(leading: 0.8em)
  set table(align: left, inset: 7pt, stroke: (x: none, y: 0.5pt))

  // Cover page: the logo at the top, the title block in the middle, who and when at the bottom
  if title != none {
    page(header: none, footer: none, margin: (x: 0.5in, top: 0.25in, bottom: 0.5in), {
      set par(leading: 0.55em)
      move(dx: -0.25in, image("/_extensions/tcdsb/assets/r_a_logo.png", width: 2in, alt: "TCDSB Research & Analytics"))
      v(1.5in)
      text(size: 18pt, season)

      // The gaps shrink as the title grows, so a long title does not run into the subtitle.
      v(1.2fr)
      block(width: 75%, text(size: 44pt, weight: 700, title))
      v(0.25in)
      v(1fr)
      block(width: 75%, text(size: 30pt, subtitle))
      v(1.6fr)

      pdf.artifact(three_lines)
      set text(size: 14pt)
      text(fill: tcdsb_colors.board_maroon, dept)
      linebreak()
      if author not in (none, []) [Produced by #author \ ]
      date
    })
    counter(page).update(1)
  }

  // Every other page. Quarto has set the paper size and the margins.
  let small_grey = text.with(size: 10pt, weight: 300, fill: tcdsb_colors.grey)
  set page(
    numbering: none,
    header: align(right, small_grey(title)),
    footer: small_grey(grid(
      columns: (66.66%, 33.33%),
      align: (left, right),
      grid.cell(colspan: 2, three_lines),
      [TCDSB | Research & Analytics],
      context counter(page).display("1/1", both: true),
    )),
  )

  set heading(numbering: section-numbering)
  show heading: set block(width: 100%, below: 1em)
  show heading.where(level: 1): set align(center)
  show heading.where(level: 1): set text(size: 20pt, weight: 400, fill: tcdsb_colors.board_maroon)
  show heading.where(level: 1): smallcaps
  show heading.where(level: 2): set text(size: 16pt, weight: 700, fill: tcdsb_colors.dark_maroon)
  show heading.where(level: 2): upper
  show heading.where(level: 3): set text(size: 14pt, weight: 700, style: "italic", fill: tcdsb_colors.med_maroon)
  show heading.where(level: 3): upper

  show link: set text(fill: tcdsb_colors.aqua)
  show link: underline.with(stroke: 1pt, offset: 2pt)

  if toc {
    outline(title: toc-title, depth: toc-depth)
    pagebreak()
  }

  doc
}
