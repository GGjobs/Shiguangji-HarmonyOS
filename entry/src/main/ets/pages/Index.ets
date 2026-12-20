import { common } from '@kit.AbilityKit'
import { Food, Kitchen, Purchase, today, normalize, missing, urgent, score, enqueue } from '../model/Kitchen'
import { recipes, Recipe } from '../model/Recipes'
import { Storage } from '../repository/Storage'
import { fetchTitles } from '../service/Online'

const GREEN = '#17624C'
const INK = '#182E27'
const MUTED = '#63736A'
const PAPER = '#F8F8F2'
const MINT = '#E1EFE3'
const ORANGE = '#B44A1B'
const tabs = ['发现', '冰箱', '清单', '我的']
const categories = ['全部', '主食', '荤菜', '素菜', '快手']

@Entry
@Component
struct Index {
  private nav: NavPathStack = new NavPathStack()
  private storage: Storage = new Storage()
  @State state: Kitchen = new Kitchen()
  @State tab: number = 0
  @State day: number = today()
  @State category: string = '全部'
  @State query: string = ''
  @State name: string = ''
  @State amount: string = ''
  @State days: string = '3'
  @State item: string = ''
  @State busy: boolean = false
  @State failed: boolean = false
  @State warning: string = ''

  aboutToAppear(): void {
    try {
      this.state = this.storage.load(this.getUIContext().getHostContext() as common.UIAbilityContext)
    } catch {
      this.warning = '本地数据读取失败，请重新打开应用'
    }
  }

  onPageShow(): void {
    this.day = today()
  }

  private tip(message: string): void {
    this.getUIContext().getPromptAction().showToast({ message: message })
  }

  private save(): void {
    if (this.warning) {
      this.tip(this.warning)
      return
    }
    this.storage.save(this.state).catch(() => {
      this.tip('保存失败，请检查存储空间')
    })
  }

  private async sync(): Promise<void> {
    if (this.busy) return
    this.busy = true
    this.failed = false
    try {
      this.state.online = await fetchTitles()
      this.state.updated = new Date().toLocaleString()
      this.save()
    } catch {
      this.failed = true
    } finally {
      this.busy = false
    }
  }

  private filtered(): Recipe[] {
    const key = normalize(this.query)
    return recipes.filter((r: Recipe) => (this.category === '全部' || r.category === this.category) &&
      (r.title.includes(key) || r.ingredients.join(' ').includes(key)))
  }

  private ranked(): Recipe[] {
    return recipes.slice().sort((a: Recipe, b: Recipe) =>
      score(b.ingredients, this.state.foods, this.day) - score(a.ingredients, this.state.foods, this.day) ||
      urgent(b.ingredients, this.state.foods, this.day) - urgent(a.ingredients, this.state.foods, this.day))
  }

  private editor(food?: Food, fromCart: string = ''): void {
    this.name = food?.name ?? fromCart
    this.amount = food?.amount ?? '1 份'
    this.days = food ? String(Math.max(0, food.expiry - this.day)) : '3'
    this.nav.pushPathByName('编辑', food?.id ?? (fromCart ? -1 : 0))
  }

  private submit(id: number): void {
    const name = normalize(this.name)
    if (!name || !this.amount.trim() || !/^\d{1,4}$/.test(this.days) || Number(this.days) > 3650) {
      this.tip('请填写名称、数量和 0 至 3650 的整数天数')
      return
    }
    this.day = today()
    const food = new Food(id > 0 ? id : Date.now(), name, this.amount.trim(), this.day + Number(this.days))
    this.state.foods = this.state.foods.filter((f: Food) => f.id !== id).concat([food])
      .sort((a: Food, b: Food) => a.expiry - b.expiry)
    if (id === -1) {
      this.state.cart = this.state.cart.filter((p: Purchase) => p.name !== name)
    }
    this.save()
    this.nav.pop()
    this.tip(id > 0 ? '食材已更新' : '已放入冰箱')
  }

  private addCart(names: string[]): void {
    const next = enqueue(this.state.cart, names)
    const count = next.length - this.state.cart.length
    this.state.cart = next
    this.save()
    this.tip(count ? '已添加 ' + count + ' 项到清单' : '已在购物清单中')
  }

  @Builder
  section(title: string, note: string) {
    Row() {
      Text(title).fontColor(INK).fontSize(20).fontWeight(700)
      Blank()
      Text(note).fontSize(13).fontColor(MUTED)
    }.width('100%').margin({ top: 8, bottom: 2 })
  }

  @Builder
  empty(message: string) {
    Text(message).fontColor(MUTED).fontSize(15).lineHeight(24).textAlign(TextAlign.Center)
      .padding(26).width('100%').backgroundColor(Color.White).borderRadius(18)
  }

  @Builder
  cards(list: Recipe[], ranking: boolean) {
    ForEach(list, (r: Recipe) => {
      Row({ space: 14 }) {
        Image(r.cover).objectFit(ImageFit.Cover).width(this.state.compact ? 70 : 106)
          .height(this.state.compact ? 68 : 96).borderRadius(14)
        Column({ space: 7 }) {
          Text(r.title).fontSize(18).fontWeight(700).fontColor(INK)
          Text(r.ingredients.join(' · ')).fontSize(13).fontColor(MUTED).maxLines(2)
          Text(ranking ? '匹配 ' + score(r.ingredients, this.state.foods, this.day) + '%  ·  ' +
            (urgent(r.ingredients, this.state.foods, this.day) ? '可用临期食材' : r.minutes + ' 分钟') :
            r.category + '   /   ' + r.minutes + ' 分钟').fontSize(13).fontColor(GREEN).fontWeight(600)
        }.alignItems(HorizontalAlign.Start).layoutWeight(1)
        Text(this.state.favorites.includes(r.id) ? '♥' : '›').fontColor(this.state.favorites.includes(r.id) ?
          ORANGE : MUTED).fontSize(20).margin({ right: 6 })
      }.padding(10).width('100%').backgroundColor(Color.White).borderRadius(20)
        .onClick(() => this.nav.pushPathByName('菜谱', r.id))
    }, (r: Recipe) => String(r.id))
  }

  @Builder
  discover() {
    TextInput({ placeholder: '搜索菜名或食材，如番茄', text: this.query })
      .height(46).backgroundColor('#EBEEE7').fontColor(INK).placeholderColor(MUTED)
      .onChange((s: string) => this.query = s)
    if (!this.query && this.category === '全部') {
      Stack({ alignContent: Alignment.BottomStart }) {
        Image(recipes[0].cover).width('100%').height(198).objectFit(ImageFit.Cover)
        Column({ space: 6 }) {
          Text('今日精选     /     25 分钟').fontColor('#E5FFBD').fontSize(13).fontWeight(600)
          Text(recipes[0].title).fontColor(Color.White).fontSize(26).fontWeight(800)
        }.alignItems(HorizontalAlign.Start).width('100%').padding({ left: 20, top: 62, bottom: 18 })
          .linearGradient({ angle: 180, colors: [['#00112318', 0], ['#EE112318', 1]] })
      }.borderRadius(24).clip(true).width('100%').onClick(() => this.nav.pushPathByName('菜谱', 0))
      Row({ space: 10 }) {
        Button('冰箱配菜  →').layoutWeight(1).backgroundColor(GREEN).height(46).fontWeight(600)
          .onClick(() => this.nav.pushPathByName('冰箱配菜', 0))
        Button('在线灵感  ↗').layoutWeight(1).backgroundColor(MINT).fontColor(GREEN).height(46).fontWeight(600)
          .onClick(() => {
            this.nav.pushPathByName('在线灵感', 0)
            if (!this.state.online.length) this.sync()
          })
      }
    }
    Row({ space: 6 }) {
      ForEach(categories, (c: string) => {
        Button(c).fontSize(14).padding(0).height(35).layoutWeight(1)
          .backgroundColor(this.category === c ? GREEN : Color.Transparent)
          .fontColor(this.category === c ? Color.White : MUTED)
          .onClick(() => this.category = c)
      })
    }.width('100%')
    if (!this.filtered().length) {
      this.empty('没有找到菜谱，试试其他食材或分类')
    }
    this.cards(this.filtered().slice(!this.query && this.category === '全部' ? 1 : 0), false)
  }

  @Builder
  detail(r: Recipe) {
    Image(r.cover).height(215).width('100%').objectFit(ImageFit.Cover).borderRadius(22)
    Row() {
      Text(r.title).fontSize(23).fontWeight(700).fontColor(INK).layoutWeight(1)
      Button(this.state.favorites.includes(r.id) ? '♥ 已收藏' : '♡ 收藏').backgroundColor('#FCEADB')
        .fontColor(ORANGE).fontSize(14).onClick(() => {
          this.state.favorites = this.state.favorites.includes(r.id) ?
            this.state.favorites.filter((n: number) => n !== r.id) : this.state.favorites.concat([r.id])
          this.save()
        })
    }.width('100%')
    this.section('主要食材', r.minutes + ' 分钟  ·  匹配 ' + score(r.ingredients, this.state.foods, this.day) + '%')
    Flex({ wrap: FlexWrap.Wrap }) {
      ForEach(r.ingredients, (name: string) => {
        Text((missing([name], this.state.foods, this.day).length ? '缺 ' : '✓ ') + name)
          .fontColor(missing([name], this.state.foods, this.day).length ? ORANGE : GREEN)
          .backgroundColor(Color.White).padding(10).borderRadius(12).margin({ right: 6, bottom: 5 })
      })
    }
    if (missing(r.ingredients, this.state.foods, this.day).length) {
      Button('缺少的食材加入清单').width('100%').height(46).backgroundColor(GREEN)
        .onClick(() => this.addCart(missing(r.ingredients, this.state.foods, this.day)))
    } else {
      this.empty('主要食材已备齐，开做前请核对分量')
    }
    this.section('烹饪步骤', '调料按口味调整')
    ForEach(r.steps, (s: string, i: number) => {
      Row({ space: 12 }) {
        Text('0' + (i + 1)).fontWeight(700).fontColor(GREEN)
        Text(s).layoutWeight(1).lineHeight(25).fontSize(16).fontColor(INK)
      }.alignItems(VerticalAlign.Top).padding(15).backgroundColor(Color.White).borderRadius(16)
    })
  }

  @Builder
  fridge() {
    Row() {
      Column({ space: 6 }) {
        Text('库存  ' + this.state.foods.length + '  份').fontSize(23).fontWeight(700).fontColor(Color.White)
        Text('临期 ' + this.state.foods.filter((f: Food) => f.expiry >= this.day && f.expiry <= this.day + 3).length +
          '    已过期 ' + this.state.foods.filter((f: Food) => f.expiry < this.day).length)
          .fontColor('#D9F2DB').fontSize(14)
      }.alignItems(HorizontalAlign.Start)
      Blank()
      Button('＋ 添加食材').fontColor(GREEN).backgroundColor('#DEFAAA').onClick(() => this.editor())
    }.padding(20).backgroundColor(GREEN).borderRadius(22).width('100%')
    Button('看看现有食材能做什么  →').width('100%').height(46).backgroundColor(MINT).fontColor(GREEN)
      .onClick(() => this.nav.pushPathByName('冰箱配菜', 0))
    this.section('我的食材', '按到期时间排序')
    if (!this.state.foods.length) {
      this.empty('冰箱还是空的\n添加食材，或从清单把已购食材放入冰箱')
    }
    ForEach(this.state.foods, (f: Food) => {
      Row({ space: 8 }) {
        Column({ space: 6 }) {
          Text(f.name + '  ·  ' + f.amount).fontWeight(600).fontColor(INK).fontSize(17)
          Text(f.expiry < this.day ? '已过期' : f.expiry === this.day ? '今天到期' :
            '剩余 ' + (f.expiry - this.day) + ' 天').fontSize(14)
            .fontColor(f.expiry < this.day ? '#BB2F2B' : f.expiry <= this.day + 3 ? ORANGE : GREEN)
        }.alignItems(HorizontalAlign.Start).layoutWeight(1)
        Button('编辑').fontSize(14).fontColor(GREEN).backgroundColor(MINT).onClick(() => this.editor(f))
        Button('移除').fontSize(14).fontColor(ORANGE).backgroundColor('#FFF1E7').onClick(() => {
          this.getUIContext().showAlertDialog({ title: '移除' + f.name + '？', message: '将从冰箱中删除这一份食材',
            primaryButton: { value: '取消', action: () => {} },
            secondaryButton: { value: '移除', action: () => {
              this.state.foods = this.state.foods.filter((v: Food) => v.id !== f.id)
              this.save()
            } } })
        })
      }.width('100%').padding(14).backgroundColor(Color.White).borderRadius(16)
    }, (f: Food) => JSON.stringify(f))
  }

  @Builder
  form(id: number) {
    this.section('食材名称', '可点选常用食材')
    TextInput({ text: this.name, placeholder: '如番茄' }).maxLength(16).enabled(id !== -1)
      .onChange((s: string) => this.name = s)
    if (id !== -1) {
      Flex({ wrap: FlexWrap.Wrap }) {
        ForEach(['鸡蛋','番茄','洋葱','土豆','牛肉','青椒','挂面','意面'], (s: string) => {
          Button(s).fontColor(GREEN).backgroundColor(MINT).fontSize(14).height(34)
            .margin({ right: 6, bottom: 6 }).onClick(() => this.name = s)
        })
      }
    }
    this.section('数量', '含单位')
    TextInput({ text: this.amount }).maxLength(12).onChange((s: string) => this.amount = s)
    this.section('距离到期还有几天', '今天到期填 0')
    TextInput({ text: this.days }).type(InputType.Number).maxLength(4).onChange((s: string) => this.days = s)
    Text('请按包装标注填写。剩余 3 天以内会标记为临期。').fontColor(MUTED).fontSize(14)
    Button(id > 0 ? '保存修改' : '放入冰箱').height(48).backgroundColor(GREEN).width('100%')
      .onClick(() => this.submit(id))
  }

  @Builder
  shopping() {
    Row({ space: 8 }) {
      TextInput({ text: this.item, placeholder: '添加待购食材' }).maxLength(16).layoutWeight(1)
        .onChange((s: string) => this.item = s)
      Button('添加').backgroundColor(GREEN).onClick(() => {
        if (this.item.trim()) {
          this.addCart([normalize(this.item)])
          this.item = ''
        } else {
          this.tip('请输入食材名称')
        }
      })
    }
    this.section('购物清单', '已买 ' + this.state.cart.filter((p: Purchase) => p.done).length + ' / ' + this.state.cart.length)
    if (!this.state.cart.length) {
      this.empty('从菜谱一键添加缺料\n买好后勾选，就能办理入库')
    }
    ForEach(this.state.cart, (p: Purchase) => {
      Row({ space: 10 }) {
        Checkbox().select(p.done).selectedColor(GREEN).onChange((checked: boolean) => {
          this.state.cart = this.state.cart.map((v: Purchase) => v.name === p.name ? new Purchase(v.name, checked) : v)
          this.save()
        })
        Text(p.name).fontSize(17).fontColor(INK).layoutWeight(1)
        if (p.done) {
          Button('入库').fontColor(GREEN).backgroundColor(MINT).onClick(() => this.editor(undefined, p.name))
        }
        Button('移除').fontSize(14).backgroundColor(Color.Transparent).fontColor(ORANGE).onClick(() => {
          this.state.cart = this.state.cart.filter((v: Purchase) => v.name !== p.name)
          this.save()
        })
      }.padding(12).backgroundColor(Color.White).borderRadius(16)
    }, (p: Purchase) => p.name)
  }

  @Builder
  mine() {
    this.section('我的厨房', '食光记 1.0')
    Text('食材 ' + this.state.foods.length + '     清单 ' + this.state.cart.length + '     收藏 ' + this.state.favorites.length)
      .width('100%').padding(22).fontColor(GREEN).fontSize(18).backgroundColor(MINT).borderRadius(18)
    Row() {
      Text('紧凑菜谱列表').fontColor(INK)
      Blank()
      Toggle({ type: ToggleType.Switch, isOn: this.state.compact }).selectedColor(GREEN)
        .onChange((v: boolean) => {
          this.state.compact = v
          this.save()
        })
    }.padding(14).backgroundColor(Color.White).borderRadius(16)
    this.section('我的收藏', '保存在本机')
    if (!this.state.favorites.length) {
      this.empty('在菜谱详情里点收藏，就能在这里找到它')
    }
    this.cards(recipes.filter((r: Recipe) => this.state.favorites.includes(r.id)), false)
    Text('菜品配图与在线灵感来自 HowToCook').fontSize(13).fontColor(MUTED)
  }

  @Builder
  online() {
    this.section('今天吃点什么', 'HowToCook')
    Text('从开放菜谱库抽取 12 道菜名，给下一餐找点灵感。').fontColor(MUTED).fontSize(15)
    Button(this.busy ? '正在请求菜谱…' : this.failed ? '重试' : '换一批').width('100%')
      .backgroundColor(GREEN).enabled(!this.busy).onClick(() => this.sync())
    if (this.failed) {
      this.empty(this.state.online.length ? '联网失败，以下为上次保存的菜名' : '暂时无法获取菜名，请检查网络后重试。首页菜谱可离线使用。')
    }
    if (this.state.updated) {
      Text('上次更新  ' + this.state.updated).fontSize(13).fontColor(MUTED)
    }
    ForEach(this.state.online, (s: string, i: number) => {
      Text((i + 1) + '     ' + s).width('100%').fontColor(INK).backgroundColor(Color.White).padding(16).borderRadius(16)
    })
  }

  @Builder
  destination(page: string, param: number) {
    NavDestination() {
      Column() {
        Row() {
          Button('‹ 返回').fontColor(GREEN).backgroundColor(MINT).height(36).fontSize(15).onClick(() => this.nav.pop())
          Text(page === '编辑' ? (param > 0 ? '编辑食材' : '添加食材') : page)
            .fontSize(20).fontWeight(700).fontColor(INK).margin({ left: 16 })
        }.width('100%').padding({ left: 18, top: 12, bottom: 8 })
        Scroll() {
          Column({ space: 13 }) {
            if (page === '菜谱') {
              this.detail(recipes[param])
            } else if (page === '编辑') {
              this.form(param)
            } else if (page === '冰箱配菜') {
              Text('按已有食材的种类占比排序，匹配相同时优先消耗临期食材。过期食材不参与匹配。')
                .lineHeight(23).fontSize(15).padding(16).fontColor(GREEN).backgroundColor(MINT).borderRadius(18)
              this.cards(this.ranked(), true)
            } else {
              this.online()
            }
          }.width('100%').padding({ left: 18, right: 18, top: 12, bottom: 32 })
        }.layoutWeight(1).align(Alignment.Top)
      }.width('100%').height('100%').backgroundColor(PAPER)
    }.hideTitleBar(true)
  }

  build() {
    Navigation(this.nav) {
      Column() {
        Row() {
          Image($r('app.media.app_icon')).width(36).height(36).borderRadius(13)
          Text(this.tab === 0 ? '食光记' : tabs[this.tab]).fontColor(INK).fontSize(26).fontWeight(800).margin({ left: 10 })
          Blank()
          Text('好好吃饭，少点浪费').fontSize(13).fontColor(GREEN)
        }.width('100%').padding({ left: 18, right: 18, top: 15, bottom: 10 })
        if (this.warning) {
          Text(this.warning).fontColor(ORANGE)
        }
        Scroll() {
          Column({ space: 14 }) {
            if (this.tab === 0) {
              this.discover()
            } else if (this.tab === 1) {
              this.fridge()
            } else if (this.tab === 2) {
              this.shopping()
            } else {
              this.mine()
            }
          }.padding({ left: 18, right: 18, top: 6, bottom: 22 }).width('100%')
        }.layoutWeight(1).align(Alignment.Top)
        Row() {
          ForEach(tabs, (label: string, i: number) => {
            Column({ space: 4 }) {
              Image([$r('app.media.discover'), $r('app.media.fridge'), $r('app.media.basket'), $r('app.media.user')][i])
                .width(24).height(24).fillColor(this.tab === i ? GREEN : MUTED)
              Text(label).fontSize(12).fontWeight(600).fontColor(this.tab === i ? GREEN : MUTED)
            }.layoutWeight(1).padding(7).borderRadius(18).backgroundColor(this.tab === i ? MINT : Color.Transparent)
              .onClick(() => {
                this.day = today()
                this.tab = i
              })
          })
        }.padding({ top: 6, bottom: 6, left: 14, right: 14 }).width('100%').backgroundColor(Color.White)
      }.width('100%').height('100%').backgroundColor(PAPER)
    }.hideTitleBar(true).mode(NavigationMode.Stack).navDestination(this.destination)
  }
}
