import { preferences } from '@kit.ArkData';
import { common } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { GameState } from '../model/GameModels';
import { GameEngine } from '../engine/GameEngine';

const DOMAIN: number = 0x0001;
const TAG: string = 'MistyArchive';
const STORE_NAME: string = 'misty_archive_store';
const KEY_AUTO: string = 'auto_state';
const KEY_SLOT_PREFIX: string = 'slot_';
/** 可保存的方案槽位数量：1 个自动存档 + 3 个手动存档 */
export const SLOT_COUNT: number = 3;

export interface SlotInfo {
  index: number;
  occupied: boolean;
  label: string;
  clues: number;
  progress: number;
  updatedAt: number;
}

/**
 * 存档服务：基于 Preferences 的键值持久化。
 * 自动存档在每次状态变更后写入；手动存档按槽位写入，互不覆盖。
 */
export class SaveService {
  private static instance: SaveService = new SaveService();
  private store: preferences.Preferences | null = null;

  static getInstance(): SaveService {
    return SaveService.instance;
  }

  /** 由 EntryAbility 在 onCreate 时注入上下文 */
  static init(context: common.Context): void {
    SaveService.instance.attach(context);
  }

  private attach(context: common.Context): void {
    if (this.store !== null) {
      return;
    }
    try {
      this.store = preferences.getPreferencesSync(context, { name: STORE_NAME });
    } catch (error) {
      hilog.error(DOMAIN, TAG, 'init preferences failed: %{public}s', JSON.stringify(error));
    }
  }

  private read(key: string): string {
    if (this.store === null) {
      return '';
    }
    try {
      const value = this.store.getSync(key, '');
      return typeof value === 'string' ? value as string : '';
    } catch (error) {
      hilog.error(DOMAIN, TAG, 'read %{public}s failed', key);
      return '';
    }
  }

  private write(key: string, value: string): void {
    if (this.store === null) {
      return;
    }
    try {
      this.store.putSync(key, value);
      this.store.flush();
    } catch (error) {
      hilog.error(DOMAIN, TAG, 'write %{public}s failed', key);
    }
  }

  private remove(key: string): void {
    if (this.store === null) {
      return;
    }
    try {
      this.store.deleteSync(key);
      this.store.flush();
    } catch (error) {
      hilog.error(DOMAIN, TAG, 'delete %{public}s failed', key);
    }
  }

  /** 自动存档：进入任何页面后状态变化都调用一次 */
  saveAuto(state: GameState): void {
    this.write(KEY_AUTO, GameEngine.serialize(state));
  }

  loadAuto(): GameState | null {
    return GameEngine.deserialize(this.read(KEY_AUTO));
  }

  clearAuto(): void {
    this.remove(KEY_AUTO);
  }

  saveSlot(index: number, state: GameState): void {
    if (index < 0 || index >= SLOT_COUNT) {
      return;
    }
    this.write(`${KEY_SLOT_PREFIX}${index}`, GameEngine.serialize(state));
  }

  loadSlot(index: number): GameState | null {
    return GameEngine.deserialize(this.read(`${KEY_SLOT_PREFIX}${index}`));
  }

  deleteSlot(index: number): void {
    this.remove(`${KEY_SLOT_PREFIX}${index}`);
  }

  /** 槽位列表，用于存档页展示 */
  listSlots(): SlotInfo[] {
    const result: SlotInfo[] = [];
    let i: number = 0;
    for (i = 0; i < SLOT_COUNT; i++) {
      const state: GameState | null = this.loadSlot(i);
      if (state === null) {
        result.push({ index: i, occupied: false, label: `方案槽 ${i + 1}`, clues: 0, progress: 0, updatedAt: 0 });
      } else {
        result.push({
          index: i,
          occupied: true,
          label: `方案槽 ${i + 1}`,
          clues: state.clues.length,
          progress: Math.round(GameEngine.progress(state) * 100),
          updatedAt: state.updatedAt
        });
      }
    }
    return result;
  }

  /** 重开：清空全部存档，回到首局 */
  resetAll(): GameState {
    let i: number = 0;
    for (i = 0; i < SLOT_COUNT; i++) {
      this.deleteSlot(i);
    }
    this.clearAuto();
    return GameEngine.createInitialState();
  }
}
