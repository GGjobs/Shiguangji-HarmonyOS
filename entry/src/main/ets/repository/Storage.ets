import { preferences } from '@kit.ArkData'
import { common } from '@kit.AbilityKit'
import { Kitchen } from '../model/Kitchen'

export class Storage {
  private db?: preferences.Preferences

  load(context: common.UIAbilityContext): Kitchen {
    this.db = preferences.getPreferencesSync(context, { name: 'kitchen' })
    const raw = this.db.getSync('data', '') as string
    return raw ? JSON.parse(raw) as Kitchen : new Kitchen()
  }

  async save(value: Kitchen): Promise<void> {
    if (!this.db) {
      throw new Error('Storage unavailable')
    }
    this.db.putSync('data', JSON.stringify(value))
    await this.db.flush()
  }
}
