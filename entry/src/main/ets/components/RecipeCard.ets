import { Recipe } from '../model/Recipes'
import { Kitchen, score, urgent } from '../model/Kitchen'
import { INK, GREEN, MUTED, ORANGE } from '../common/Theme'

@Component
export struct RecipeCard {
  @Link state: Kitchen
  @Prop day: number
  recipe: Recipe = new Recipe(-1, '', '', 0, [], [], $r('app.media.app_icon'))
  ranking: boolean = false

  build() {
    Row({ space: 14 }) {
      Image(this.recipe.cover).objectFit(ImageFit.Cover).width(this.state.compact ? 70 : 106)
        .height(this.state.compact ? 68 : 96).borderRadius(14)
      Column({ space: 7 }) {
        Text(this.recipe.title).fontSize(18).fontWeight(700).fontColor(INK)
        Text(this.recipe.ingredients.join(' · ')).fontSize(13).fontColor(MUTED).maxLines(2)
        Text(this.ranking ? '匹配 ' + score(this.recipe.ingredients, this.state.foods, this.day) + '%  ·  ' +
          (urgent(this.recipe.ingredients, this.state.foods, this.day) ? '可用临期食材' : this.recipe.minutes + ' 分钟') :
          this.recipe.category + '   /   ' + this.recipe.minutes + ' 分钟').fontSize(13).fontColor(GREEN).fontWeight(600)
      }.alignItems(HorizontalAlign.Start).layoutWeight(1)
      Text(this.state.favorites.includes(this.recipe.id) ? '♥' : '›').fontColor(this.state.favorites.includes(this.recipe.id) ?
        ORANGE : MUTED).fontSize(20).margin({ right: 6 })
    }.padding(10).width('100%').backgroundColor(Color.White).borderRadius(20)
  }
}
