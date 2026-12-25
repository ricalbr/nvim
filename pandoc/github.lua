-- pandoc filter: GitHub look for the PDF of markdown files, used in lua/runner.lua

local style = [==[
#let border = rgb("#d1d9e0")
#let muted = rgb("#59636e")
#let gray = rgb("#f6f8fa")

#set par(justify: false, leading: 0.75em, spacing: 1.2em)
#set text(fill: rgb("#1f2328"))
#show link: set text(fill: rgb("#0969da"))

// headings: the first two levels are underlined
#show heading: set text(weight: 600)
#show heading: set block(above: 1.6em, below: 1em)
#show heading.where(level: 1): set text(size: 1.43em)
#show heading.where(level: 2): set text(size: 1.25em)
#show heading.where(level: 3): set text(size: 1.25em)
#show heading.where(level: 6): set text(fill: muted)
#let underlined(it) = block(width: 100%, stroke: (bottom: 0.75pt + border), inset: (bottom: 0.4em), it)
#show heading.where(level: 1): underlined
#show heading.where(level: 2): underlined
#let horizontalrule = block(above: 1.8em, below: 1.8em, line(length: 100%, stroke: 3pt + border))

// code
#show raw: set text(font: ("Noto Sans Mono", "DejaVu Sans Mono"), size: 1.06em)
#show raw.where(block: false): it => box(fill: rgb("#818b981f"), inset: (x: 0.35em), outset: (y: 0.3em), radius: 4pt, it)
#show raw.where(block: true): it => block(fill: gray, width: 100%, inset: 12pt, radius: 5pt, it)

// tables: on the left, with all the borders and striped rows
#set table(stroke: 0.75pt + border, inset: (x: 10pt, y: 6pt), fill: (_, y) => if y > 0 and calc.even(y) { gray })
#set table.hline(stroke: 0.75pt + border)
#show table.cell.where(y: 0): set text(weight: 600)
#show figure.where(kind: table): set block(breakable: true)
#show figure.where(kind: table): it => align(left, it.body.body)

// quotes and alerts: a bar on the left
#let bar(color, it) = block(stroke: (left: 3pt + color), inset: (left: 12pt, y: 4pt), it)
#show quote.where(block: true): it => bar(border, text(fill: muted, it.body))
#let alert(color, title, it) = bar(color, { block(text(fill: color, weight: 500, title)); it })

// lists and task lists
#set list(indent: 1em)
#set enum(indent: 1em)
#show "☐": box(width: 0.8em, height: 0.8em, radius: 2pt, stroke: 0.75pt + muted, baseline: 0.1em)
#show "☒": box(width: 0.8em, height: 0.8em, radius: 2pt, fill: rgb("#0969da"), baseline: 0.1em,
  align(center + horizon, text(fill: white, size: 0.7em, font: "DejaVu Sans", "✓")))
]==]

local alerts = {
    note = '#0969da', tip = '#1a7f37', important = '#8250df', warning = '#9a6700', caution = '#d1242f',
}

local function typst(text) return pandoc.RawBlock('typst', text) end

function Div(div)
    local kind = div.classes[1]
    if not alerts[kind] then return end
    local title = pandoc.utils.stringify(div.content[1])
    div.content:remove(1)
    div.content:insert(1, typst(('#alert(rgb("%s"), "%s")['):format(alerts[kind], title)))
    div.content:insert(typst ']')
    return div.content
end

-- no bullets in the task lists; the others set them again, they can be nested in a task
function BulletList(list)
    local set = 'marker: none, body-indent: 0pt'
    for _, item in ipairs(list.content) do
        local text = item[1] and pandoc.utils.stringify(item[1]) or ''
        if not (text:find '^☐' or text:find '^☒') then set = 'marker: ([•], [◦], [▪]), body-indent: 0.5em' end
    end
    return { typst('#[#set list(' .. set .. ')'), list, typst ']' }
end

function Pandoc(doc)
    doc.blocks:insert(1, typst(style))
    doc.meta.mainfont = 'Noto Sans'
    doc.meta.fontsize = '10.5pt'
    doc.meta.papersize = 'a4'
    doc.meta.margin = { x = '2cm', y = '2cm' }
    return doc
end
