#import "@preview/cetz:0.3.4": canvas, draw
#import "@preview/cetz-plot:0.1.1": plot, chart

#let load-platform(path) = csv(path).slice(1).map(r => (
  platform: r.at(0),
  period: float(r.at(1)),
  setup: float(r.at(2)),
  power: float(r.at(3)),
  area: float(r.at(4)),
))

#let load-period(path) = csv(path).slice(1).map(r => (
  period: float(r.at(0)),
  setup: float(r.at(1)),
  power: float(r.at(2)),
  area: float(r.at(3)),
))

#let with-fmax(rows) = rows.map(r => r + (
  fmax: 1 / (r.period - r.setup) * 1000,
))

#let params = (
  (key: "setup", label: [Worst setup slack, ns], color: blue,   sci: false, slack: true),
  (key: "power", label: [Total power, W],       color: red,    sci: true,  slack: false),
  (key: "area",  label: [Area, um^2],            color: orange, sci: false, slack: false),
  (key: "fmax",  label: [Max frequency, MGz],    color: purple, sci: false, slack: false),
)

#let pad = (l: 3, b: 0.5, r: 0.5, t: 0.5)
#let fixed-bounds(w, h) = draw.rect(
  (-pad.l, -pad.b), (w + pad.r, h + pad.t), stroke: none,
)

#let platform-chart(rows, p, w: 14, h: 7) = {
  let vals = rows.map(r => r.at(p.key))
  text(size: 8pt, canvas({
    fixed-bounds(w, h)
    chart.columnchart(
      rows.map(r => (r.platform, r.at(p.key))),
      size: (w, h),
      y-label: p.label,
      y-format: if p.sci { "sci" } else { auto },
      y-tick-step: none,
      y-ticks: vals,
      bar-width: 0.6,
    )
  }))
}

#let period-chart(rows, p, w: 7, h: 5) = {
  let vals = rows.map(r => r.at(p.key))
  text(size: 8pt, canvas({
    fixed-bounds(w, h)
    plot.plot(
      size: (w, h),
      x-label: [Clock period, ns],
      y-label: p.label,
      x-tick-step: none,
      x-ticks: rows.map(r => r.period),
      y-format: if p.sci { "sci" } else { auto },
      y-tick-step: none,
      y-ticks: vals,
      {
        plot.add(rows.map(r => (r.period, r.at(p.key))),
          mark: "o", style: (stroke: p.color + 1.2pt))
        if p.slack {
          plot.add-hline(0, style: (stroke: (paint: gray, dash: "dashed")))
        }
      },
    )
  }))
}

#let data-table(rows, first-key, first-title, caption) = {
  let num(v) = str(calc.round(v, digits: 2))
  let sci(v) = {
    let e = calc.floor(calc.log(calc.abs(v), base: 10))
    let m = calc.round(v / calc.pow(10.0, e), digits: 2)
    [#m $dot 10^#e$]
  }

  let cell(p, r) = if p.sci { sci(r.at(p.key)) } else { num(r.at(p.key)) }

  figure(
    table(
      columns: params.len() + 1,
      align: center,
      table.header([*#first-title*], ..params.map(p => [*#p.label*])),
      ..rows.map(r => (
        if type(r.at(first-key)) == str { r.at(first-key) } else { num(r.at(first-key)) },
        ..params.map(p => cell(p, r)),
      )).flatten(),
    ),
    kind: table,
    caption: caption,
    supplement: none
  )
}

#let platform-figures(path) = {
  let rows = with-fmax(load-platform(path))
  for p in params {
    figure(platform-chart(rows, p), caption: [#p.label], supplement: none)
  }
}

#let period-figures(path) = {
  let rows = with-fmax(load-period(path))
  grid(
    columns: 2,
    gutter: 3em,
    row-gutter: 1.7em,
    ..params.map(p => figure(
      period-chart(rows, p),
      caption: [#p.label],
      supplement: none
    )),
  )
}

#let platform-table(path, caption) = data-table(
  with-fmax(load-platform(path)), "platform", [Platform], caption,
)

#let period-table(path, caption) = data-table(
  with-fmax(load-period(path)), "period", [Period, нс], caption,
)