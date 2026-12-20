export class Recipe {
  id: number
  title: string
  category: string
  minutes: number
  ingredients: string[]
  steps: string[]
  cover: Resource

  constructor(id: number, title: string, category: string,
    minutes: number, ingredients: string[], steps: string[], cover: Resource) {
    this.id = id
    this.title = title
    this.category = category
    this.minutes = minutes
    this.ingredients = ingredients
    this.steps = steps
    this.cover = cover
  }
}

export const recipes: Recipe[] = [
  new Recipe(0, '番茄肉酱意面', '主食', 25, '意面 番茄 牛肉 洋葱'.split(' '),
    '意面 100 克煮至软硬合口，留半碗面汤。|洋葱半个切碎，炒香后放入 100 克牛肉末炒熟。|加入两个切碎的番茄，小火熬浓。拌入意面和少许面汤，加盐、黑胡椒收汁。'.split('|'), $r('app.media.meal0')),
  new Recipe(1, '东北地三鲜', '素菜', 25, '茄子 土豆 青椒'.split(' '),
    '土豆、茄子各一个切滚刀块，青椒切片。|土豆煎至熟透，茄子煎软，一起盛出。|蒜末爆香，加青椒和煎好的食材，淋入生抽和少许水淀粉翻匀。'.split('|'), $r('app.media.meal1')),
  new Recipe(2, '番茄鸡蛋面', '主食', 15, '番茄 鸡蛋 挂面'.split(' '),
    '一个番茄切丁，两个鸡蛋打散。|炒熟鸡蛋盛出，番茄炒出汁，加两碗热水。|水开下挂面 90 克，煮熟后放回鸡蛋，加盐调味。'.split('|'), $r('app.media.meal2')),
  new Recipe(3, '小炒黄牛肉', '荤菜', 18, '牛肉 青椒 小米椒'.split(' '),
    '牛肉 200 克逆纹切片，用生抽和淀粉抓匀。|两种辣椒切段，放入热油中炒香。|放入牛肉快速滑炒至熟透，加少许蚝油调味。'.split('|'), $r('app.media.meal3')),
  new Recipe(4, '土豆咖喱饭', '主食', 35, '土豆 洋葱 胡萝卜 咖喱块 米饭'.split(' '),
    '土豆、胡萝卜各一个切块，半个洋葱切丝。|翻炒出香味，倒水没过食材，炖至软烂。|关火化开两块咖喱，再小火煮至浓稠，淋在热米饭上。'.split('|'), $r('app.media.meal4')),
  new Recipe(5, '洋葱炒鸡蛋', '快手', 10, '洋葱 鸡蛋'.split(' '),
    '半个洋葱切丝，两个鸡蛋加盐打散。|炒熟蛋液后盛出，余油炒软洋葱。|放回鸡蛋，淋少许生抽翻匀。'.split('|'), $r('app.media.meal5')),
  new Recipe(6, '上汤娃娃菜', '素菜', 15, '娃娃菜 皮蛋 火腿'.split(' '),
    '娃娃菜一颗纵切，皮蛋和火腿切丁。|蒜瓣煸香后放入两种丁，加热水煮开。|加入娃娃菜煮软，尝味后加盐。'.split('|'), $r('app.media.meal6')),
  new Recipe(7, '家常麻婆豆腐', '荤菜', 20, '豆腐 牛肉 豆瓣酱'.split(' '),
    '豆腐 300 克切小块，焯水沥干。|牛肉末 80 克炒熟，加入一勺豆瓣酱炒出红油。|加水放入豆腐炖五分钟，淋水淀粉，撒花椒粉。'.split('|'), $r('app.media.meal7')),
  new Recipe(8, '照烧鸡腿饭', '主食', 30, '鸡腿 米饭 西兰花'.split(' '),
    '鸡腿去骨，用生抽、糖和料酒腌十分钟。|鸡皮向下煎出油，翻面加水焖至中心熟透。|收汁后切条铺在米饭上，配焯熟的西兰花。'.split('|'), $r('app.media.meal8')),
  new Recipe(9, '椒盐玉米粒', '快手', 12, '玉米 鸡蛋'.split(' '),
    '玉米粒 200 克焯熟沥干。|拌入少许蛋液和淀粉，摊在锅中小火煎。|两面煎熟后撒椒盐，趁热装盘。'.split('|'), $r('app.media.meal9')),
  new Recipe(10, '土豆炒肉片', '荤菜', 20, '土豆 猪肉 青椒'.split(' '),
    '瘦肉 120 克切片加生抽拌匀，土豆切薄片。|肉片炒熟盛出，土豆片加少量水焖熟。|放入青椒和肉片，翻炒调味。'.split('|'), $r('app.media.meal10')),
  new Recipe(11, '火山飘雪', '快手', 5, '番茄 白糖'.split(' '),
    '两个番茄洗净，去蒂。|切成均匀薄片，依次叠放在盘里。|撒一小勺白糖，静置两分钟即可。'.split('|'), $r('app.media.meal11'))
]
