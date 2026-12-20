export class Food {
  constructor(public id: number, public name: string, public amount: string, public expiry: number) {}
}

export class Purchase {
  constructor(public name: string, public done: boolean = false) {}
}

export class Kitchen {
  foods: Food[] = []
  cart: Purchase[] = []
  favorites: number[] = []
  online: string[] = []
  updated: string = ''
  compact: boolean = false
}

// Local calendar days avoid rounding errors at midnight and across timezone offsets.
export function today(): number {
  const d = new Date()
  return Date.UTC(d.getFullYear(), d.getMonth(), d.getDate()) / 86400000
}

export function normalize(name: string): string {
  return name.trim().replace(/西红柿/g, '番茄').replace(/马铃薯/g, '土豆')
}

export function missing(names: string[], foods: Food[], day: number): string[] {
  return names.filter((n: string) => !foods.some((f: Food) => f.name === n && f.expiry >= day))
}

export function score(names: string[], foods: Food[], day: number): number {
  return Math.round(100 * (names.length - missing(names, foods, day).length) / names.length)
}

export function urgent(names: string[], foods: Food[], day: number): number {
  return names.filter((n: string) =>
    foods.some((f: Food) => f.name === n && f.expiry >= day && f.expiry <= day + 3)).length
}

export function enqueue(cart: Purchase[], names: string[]): Purchase[] {
  const next = cart.slice()
  names.forEach((name: string) => {
    if (name && !next.some((p: Purchase) => p.name === name)) {
      next.push(new Purchase(name))
    }
  })
  return next
}
