interface ItemClickEffect {
  scale: number;
  level: ClickEffectLevel;
}

export class CommonStyles {

  // 通用的组件点击效果
  static itemClickEffect: ItemClickEffect = {
    scale: 0.9,
    level: ClickEffectLevel.LIGHT
  }

}