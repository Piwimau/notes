#import "@preview/codly:2.0.0" as codly
#import "@preview/lucide:0.1.0" as lucide

/// Renders a tag as a small pill.
///
/// - name (str, content): The name of the tag.
/// -> content
#let tag(name) = box(
  fill: luma(250),
  stroke: 0.5pt + luma(235),
  inset: (x: 4pt),
  outset: (y: 3pt),
  radius: 2pt,
  text(fill: luma(100), size: 9pt, name),
)

/// Renders a note with a header, body, and footer.
///
/// - author (array, content, str): The author of the note.
/// - date (datetime, none): The date of the note.
/// - tags (array): The tags of the note.
/// - title (content, none): The title of the note.
/// - body (content, none): The body of the note.
/// -> content, none
#let note(
  author: "Philipp Raschka",
  date: none,
  tags: (),
  title: none,
  body,
) = {
  set document(author: author, keywords: tags, title: title)
  set page(
    margin: (x: 2cm, y: 2.5cm),
    paper: "a4",
    header: context {
      if counter(page).get().first() > 1 {
        set text(fill: luma(100), size: 10pt)
        grid(
          columns: (1fr, auto),
          align: (left, right),
          title,
          {
            let headings = query(
              selector(heading.where(level: 1)).before(here()),
            )
            if headings.len() > 0 {
              headings.last().body
            }
          },
        )
        v(-0.25em)
        line(length: 100%, stroke: 0.5pt + luma(235))
      }
    },
    footer: context {
      set text(fill: luma(100), size: 10pt)
      line(length: 100%, stroke: 0.5pt + luma(235))
      v(-0.25em)
      align(right)[
        #counter(page).display() / #counter(page).final().first()
      ]
    },
  )
  set text(font: "Aptos", hyphenate: true, lang: "en", size: 11pt)
  set raw(tab-size: 4)
  show raw: set text(font: "JetBrainsMonoNL NFM", size: 9pt)
  show raw.where(block: false): box.with(
    fill: luma(250),
    stroke: 0.5pt + luma(235),
    inset: (x: 4pt),
    outset: (y: 3pt),
    radius: 2pt,
  )
  show: codly.theme("github-light")
  show: codly.set_(lang-position: none, padding: 4pt, radius: 0.5em)
  show: codly.line-set_(fill: luma(250), stroke: 0.5pt + luma(235))
  show raw.where(block: true): codly.new
  show std.title: it => {
    set text(size: 16pt)
    set block(below: 1em)
    it
  }
  show heading: set block(below: 1em)
  show heading.where(level: 1): set text(size: 14pt)
  show heading.where(level: 2): set text(size: 12pt)
  show heading.where(level: 3): set text(size: 11pt)
  set par(justify: true, leading: 0.75em)
  set list(indent: 1em)
  set enum(indent: 1em)
  set figure(gap: 1em)
  show figure: set block(spacing: 1.5em)
  show figure.caption: emph
  show figure.where(kind: table): set figure.caption(position: top)
  show link: it => {
    set text(fill: luma(100))
    underline(offset: 2pt)[#it]
  }
  v(-0.5cm)
  std.title()
  let meta = ()
  if date != none {
    meta.push(text(
      fill: luma(100),
      size: 10pt,
      date.display("[year]-[month]-[day]"),
    ))
  }
  if tags.len() > 0 {
    meta.push(tags.map(tag).join(h(0.25em)))
  }
  if meta.len() > 0 {
    meta.join(text(fill: luma(100), size: 10pt)[#h(0.5em)·#h(0.5em)])
  }
  line(length: 100%, stroke: 0.5pt + luma(235))
  body
}

/// Renders a callout with an icon, title, and body.
///
/// - color (color): The color of the callout.
/// - icon (text): The icon to display in the header of the callout.
/// - title (content, none): The title of the callout.
/// - body (content, none): The body of the callout.
/// -> content
#let callout(
  color: rgb("#52C8EE"),
  icon: lucide.lucide-icon("info"),
  title: none,
  body,
) = {
  set block(breakable: false)
  block(clip: true, radius: 0.5em, width: 100%)[
    #block(fill: color, inset: 0.75em, spacing: 0em, width: 100%)[
      #grid(
        columns: 2,
        column-gutter: 0.75em,
        align: horizon,
        box(
          fill: color.darken(15%),
          width: 1em,
          height: 1em,
          outset: 0.25em,
          radius: 100%,
        )[
          #align(center + horizon)[
            #text(fill: white)[#icon]
          ]
        ],
        text(fill: white)[*#title*],
      )
    ]
    #block(
      fill: color.lighten(85%),
      inset: 0.75em,
      spacing: 0em,
      width: 100%,
    )[
      #body
    ]
  ]
}

/// Renders an informational callout with an icon, title, and body.
///
/// - title (content, none): The title of the callout.
/// - body (content, none): The body of the callout.
/// -> content
#let info-callout(title: none, body) = callout(
  color: rgb("#52C8EE"),
  icon: lucide.lucide-icon("info"),
  title: title,
  body,
)

/// Renders a tip callout with an icon, title, and body.
///
/// - title (content, none): The title of the callout.
/// - body (content, none): The body of the callout.
/// -> content
#let tip-callout(title: none, body) = callout(
  color: rgb("#2ED474"),
  icon: lucide.lucide-icon("lightbulb"),
  title: title,
  body,
)

/// Renders a warning callout with an icon, title, and body.
///
/// - title (content, none): The title of the callout.
/// - body (content, none): The body of the callout.
/// -> content
#let warn-callout(title: none, body) = callout(
  color: rgb("#FD7255"),
  icon: lucide.lucide-icon("triangle-alert"),
  title: title,
  body,
)

/// Renders a caution callout with an icon, title, and body.
///
/// - title (content, none): The title of the callout.
/// - body (content, none): The body of the callout.
/// -> content
#let caution-callout(title: none, body) = callout(
  color: rgb("#E03348"),
  icon: lucide.lucide-icon("octagon-alert"),
  title: title,
  body,
)

/// Renders a code snippet.
///
/// - number-enabled (bool): Whether to display line numbers.
/// - body (content): A raw block containing the code.
/// -> content
#let snippet(number-enabled: true, body) = {
  show: codly.set_(number-enabled: number-enabled)
  body
}
