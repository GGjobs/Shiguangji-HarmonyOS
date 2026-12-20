@Component
export struct SectionTitle {
  @Prop title: string
  @Prop note: string

  build() {
    Row() {
      Text(this.title).fontColor('#182E27').fontSize(20).fontWeight(700)
      Blank()
      Text(this.note).fontSize(13).fontColor('#63736A')
    }.width('100%').margin({ top: 8, bottom: 2 })
  }
}
