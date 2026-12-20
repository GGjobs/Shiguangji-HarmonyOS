import { http } from '@kit.NetworkKit'

interface PathItem {
  path: string
}

interface Tree {
  tree: PathItem[]
}

export async function fetchTitles(): Promise<string[]> {
  const client = http.createHttp()
  try {
    const result = await client.request('https://api.github.com/repos/Anduin2017/HowToCook/git/trees/master?recursive=1', {
      method: http.RequestMethod.GET,
      header: { 'User-Agent': 'Shiguangji-HarmonyOS' },
      connectTimeout: 6000, readTimeout: 8000,
      expectDataType: http.HttpDataType.STRING
    })
    if (result.responseCode !== 200) {
      throw new Error('HTTP ' + result.responseCode)
    }
    const tree = JSON.parse(result.result as string) as Tree
    const names = tree.tree.filter((entry: PathItem) => /^dishes\/(vegetable_dish|staple|meat_dish)\/.*\.md$/.test(entry.path))
      .map((entry: PathItem) => entry.path.slice(entry.path.lastIndexOf('/') + 1, -3))
      .filter((name: string) => name.length <= 16 && name !== 'README')
    if (names.length === 0) {
      throw new Error('Empty list')
    }
    const start = Math.floor(Math.random() * names.length)
    return names.concat(names).slice(start, start + 12)
  } catch {
    throw new Error('Recipe service unavailable')
  } finally {
    client.destroy()
  }
}

