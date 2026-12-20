// Run with Node 24. Strip types from the actual pure ArkTS module, without duplicating its logic.
import { stripTypeScriptTypes } from 'node:module'
import { readFileSync } from 'node:fs'
import assert from 'node:assert/strict'

const source = readFileSync(new URL('../entry/src/main/ets/model/Kitchen.ets', import.meta.url), 'utf8')
const { Food, score, normalize, urgent, missing, enqueue, Purchase } =
  await import('data:text/javascript,' + encodeURIComponent(stripTypeScriptTypes(source)))
const names = ['鸡蛋', '番茄']
const stock = [new Food(1, '鸡蛋', '1 个', 100), new Food(2, '番茄', '2 个', 99)]
assert.equal(score(names, [], 100), 0)
assert.equal(score(names, stock, 100), 50)
assert.equal(score(names, stock, 101), 0)
assert.equal(score(names, stock, 99), 100)
assert.deepEqual(missing(names, stock, 100), ['番茄'])
assert.equal(urgent(names, stock, 96), 1)
assert.equal(urgent(names, stock, 97), 2)
assert.equal(normalize(' 西红柿 '), '番茄')
assert.equal(normalize('马铃薯'), '土豆')
const cart = [new Purchase('鸡蛋', true)]
const next = enqueue(cart, ['鸡蛋', '番茄', '番茄', ''])
assert.equal(next.length, 2)
assert.equal(next[0].done, true)
assert.equal(cart.length, 1)
console.log('12 assertions passed')
