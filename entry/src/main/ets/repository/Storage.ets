import { preferences } from '@kit.ArkData'
import { common } from '@kit.AbilityKit'
import { Kitchen } from '../model/Kitchen'

export class Storage {
  private db?: preferences.Preferences

  load(context: common.UIAbilityContext): Kitchen {
    try {
      this.db = preferences.getPreferencesSync(context, { name: 'kitchen' })
      const data = this.db.getSync('data', '')
      const raw = Array.isArray(data) ? (data as string[]).join('') : data as string
      return raw ? JSON.parse(raw) as Kitchen : new Kitchen()
    } catch {
      throw new Error('Cannot read kitchen data')
    }
  }

  async save(value: Kitchen): Promise<void> {
    try {
      if (!this.db) {
        throw new Error('Storage unavailable')
      }
      // Keep individual strings below the Preferences UTF-8 byte limit.
      const raw = JSON.stringify(value)
      const chunks: string[] = []
      let start = 0
      while (start < raw.length) {
        let end = Math.min(start + 1800, raw.length)
        const last = raw.charCodeAt(end - 1)
        if (last >= 0xD800 && last <= 0xDBFF) end--
        chunks.push(raw.slice(start, end))
        start = end
      }
      this.db.putSync('data', chunks)
      await this.db.flush()
    } catch {
      throw new Error('Cannot persist kitchen data')
    }
  }
}
