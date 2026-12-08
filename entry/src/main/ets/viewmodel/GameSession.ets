import { GameState } from '../model/GameModels';
import { GameEngine } from '../engine/GameEngine';
import { SaveService } from '../service/SaveService';

/**
 * 页面间的状态中转：内存中持有当前调查状态，任何变更立即落盘。
 * 页面不直接互相传参，避免多页面持有不同副本导致状态不一致。
 */
export class GameSession {
  private static current: GameState | null = null;

  /** 读取当前状态（优先内存，其次自动存档） */
  static get(): GameState {
    if (GameSession.current !== null) {
      return GameSession.current;
    }
    const saved: GameState | null = SaveService.getInstance().loadAuto();
    if (saved !== null) {
      GameSession.current = saved;
      return saved;
    }
    GameSession.current = GameEngine.createInitialState();
    return GameSession.current;
  }

  /** 只读探查：是否已有存档，不创建新局 */
  static peek(): GameState | null {
    if (GameSession.current !== null) {
      return GameSession.current;
    }
    const saved: GameState | null = SaveService.getInstance().loadAuto();
    GameSession.current = saved;
    return saved;
  }

  /** 写入新状态并自动存档 */
  static commit(state: GameState): GameState {
    GameSession.current = state;
    SaveService.getInstance().saveAuto(state);
    return state;
  }

  /** 重开：清空存档并回到首局 */
  static reset(): GameState {
    GameSession.current = SaveService.getInstance().resetAll();
    SaveService.getInstance().saveAuto(GameSession.current);
    return GameSession.current;
  }

  /** 从指定槽位恢复 */
  static restoreFromSlot(index: number): GameState | null {
    const state: GameState | null = SaveService.getInstance().loadSlot(index);
    if (state !== null) {
      GameSession.current = state;
      SaveService.getInstance().saveAuto(state);
    }
    return state;
  }

  static clearMemory(): void {
    GameSession.current = null;
  }
}
