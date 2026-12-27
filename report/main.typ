#set page(paper: "a4", margin: (x: 2.1cm, y: 1.85cm))
#set text(font: "Times New Roman", size: 11.5pt, lang: "vi")
#set par(justify: true, leading: 0.61em)
#set figure(gap: 0.65em)
#show link: set text(fill: rgb("#184778"))
#align(center)[
  #v(24mm)
  #text(size: 15pt, weight: "bold")[HỌC PHẦN MACHINE LEARNING]
  #v(21mm)
  #text(size: 18pt, weight: "bold")[BÁO CÁO CUỐI KỲ]
  #v(9mm)
  #text(size: 21pt, weight: "bold")[PHÂN LOẠI NHÓM VỊ TRÍ CẦU THỦ FIFA 22 TỪ CHỈ SỐ KỸ NĂNG]
  #v(20mm)
  #text(size: 13pt, weight: "bold")[Nhóm thực hiện]
  #linebreak()
  Phan Thiện Khởi — 24110260
  #linebreak()
  Trần Nhật Tân — 24110324
]
#pagebreak()
#set page(numbering: "1", number-align: center + bottom)
#outline(title: [Mục lục], depth: 2)
#pagebreak()
#set heading(numbering: "1.1")
#show heading.where(level: 1): it => block(
  above: 1.15em, below: 0.85em,
  text(size: 16pt, weight: "bold")[
    #if counter(heading).get().first() <= 5 [
      Chương #counter(heading).display("1")#text(".") #it.body
    ] else [#it.body]
  ],
)
#include "01-bai-toan.typ"
#include "02-co-so.typ"
#include "03-trien-khai.typ"
#include "04-thuc-nghiem.typ"
#include "05-ket-luan.typ"
