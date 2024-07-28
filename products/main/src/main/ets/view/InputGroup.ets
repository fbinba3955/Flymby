@Component
export default struct InputGroup {
  title?: string | Resource;
  required?: boolean;
  placeHolder?: string | Resource;
  text?: string | Resource;
  controller?: TextInputController;
  onTextChange?: (value: string) => void
  isPassword: boolean = false
  inputType?: InputType
  maxLength?: number

  build() {
    Column() {
      Text(this.title)
        .fontSize(12)
        .fontColor($r('app.color.text_tip'))
        .margin({ bottom: "5vp", left: "5vp" })
      TextInput({ text: this.text, placeholder: this.placeHolder, controller: this.controller })
        .placeholderColor(Color.Grey)
        .placeholderFont({ size: 14, weight: 400 })
        .caretColor(Color.Blue)
        .flexGrow(1)
        .fontColor($r('app.color.text_main'))
        .type(this.inputType)
        .maxLength(this.maxLength)
        .height(40)
        .fontSize(14)
        .onChange(this.onTextChange)
    }
    .alignItems(HorizontalAlign.Start)
  }
}