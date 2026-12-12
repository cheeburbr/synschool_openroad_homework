#import "ch.typ": platform-figures, period-figures, platform-table, period-table

#set page(paper: "a4", margin: 2cm, numbering: "1")
#set text(font: "Times New Roman", size: 14pt, lang: "ru")
#set par(
  justify: true,
  leading: 0.9em,
  spacing: 0.9em,
  first-line-indent: (amount: 1.5em, all: true),
)
//#set heading(numbering: "1.1")
#show heading: set text(size: 16pt, weight: "bold")
#show heading: set block(above: 1.5em, below: 1em)
#show heading.where(level: 1): set text(size: 18pt)
#show heading.where(level: 1): set align(center)
#show heading.where(level: 1): it => {
  pagebreak(weak: true)
  it
}
#show heading.where(level: 3): set text(size: 14pt)

#show raw: set text(size: 12pt)
#show raw.where(block: true): block.with(
  fill: luma(245),
  inset: 8pt,
  radius: 4pt,
  width: 100%,
)

= Описание собственного проекта
//== Назначение
Реализация вычислительной части forth-процессора J1

== Описание функциональной структуры
Подробнее в j1.pdf (#link("https://excamera.com/files/j1.pdf"))
#image("fig1.png", width: 96%)
#grid(
  columns: 2,
  gutter: 1em,
  figure(image("t1.png"), caption: "Instruction encoding", supplement: none),
  figure(image("t2.png"), caption: "ALU operation codes", supplement: none)
)
#figure(image("t3.png"), caption: "Encoding of some Forth words", supplement: none)
=== Сигналы управления памятью
/ raddr: адрес чтения
/ rdata: читаемые данные
/ waddr: адрес записи
/ wdata: записываемые данные
/ we: разрешение записи
\
/ rstack\_: стек переходов
/ dstack\_: стек данных
/ imem\_: память инструкций
/ dmem\_: память данных


== RTL
#raw(read("j1.sv"), lang: "systemverilog", block: true)

= Исследование зависимости PPA от временных ограничений
$ "Frequency"_max = 1000 / ("constraint" - "worst setup slack") "МГц" $
== Эксперименты с ALU
#period-table("tables/e3-alu.csv", [])
#period-figures("tables/e3-alu.csv")
== Эксперименты с собственным проектом
#period-table("tables/e3-j1.csv", [])
#period-figures("tables/e3-j1.csv")
== Сравнительный анализ
- Площади ALU и J1 примерно равны, у J1 потребляемая мощность и частота больше
- Минимальным тактовым периодом с положительным slack для ALU окзаался 5 нс, для J1 $<=$ 3 нс
- При положительном setup slack площади ALU и J1 слабо меняются. При отрицательном slack у ALU возрастает площадь, скорее всего, из-за попыток исправить нарушение
- С уменьшением периода уменьшается setup slack, растут мощность и максимальная частота

= Исследование зависимости PPA от технологического процесса
Период 7 нс
== Эксперименты с ALU
#platform-table("tables/e4-alu.csv", [])
#platform-figures("tables/e4-alu.csv")
== Эксперименты с собственным проектом
#platform-table("tables/e4-j1.csv", [])
#platform-figures("tables/e4-j1.csv")
== Сравнительный анализ
- От _sky130hd_ к _nangate45_ к _asap7_ растёт slack, значит и максимальная частота. Уменьшается площадь и потребляемая мощность
- На sky130hd у ALU отрицательный setup slack, при заданных параметрах происходит нарушение тайминга




