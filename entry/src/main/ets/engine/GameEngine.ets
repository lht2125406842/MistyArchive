import {
  ClueItem, EventNode, EventAccess, CheckResult, GameState, HypothesisItem,
  Phase, ChoiceItem, SuspectItem
} from '../model/GameModels';
import {
  CLUES, EVENTS, HYPOTHESES, ENDINGS, SUSPECTS,
  CASE_ID, MAX_ACTION_POINTS
} from '../data/StoryData';

/**
 * 推理引擎：不依赖 UI 与持久化，便于单元测试。
 * 约定：读方法（accessEvent / checkHypothesis / canDecide）不改变传入状态；
 *       写方法中 applyEvent / decide 返回新的 GameState，verifyHypothesis 原地更新后由调用方保存。
 */
export class GameEngine {

  /** 首局初始状态 */
  static createInitialState(): GameState {
    const state: GameState = {
      caseId: CASE_ID,
      phase: Phase.Intake,
      visitedScenes: [],
      completedEvents: [],
      clues: [],
      verified: [],
      flags: [],
      accused: '',
      ending: '',
      actionPoints: MAX_ACTION_POINTS,
      updatedAt: Date.now()
    };
    return state;
  }

  /** 深拷贝，避免各页面共享同一引用 */
  static clone(state: GameState): GameState {
    const copy: GameState = {
      caseId: state.caseId,
      phase: state.phase,
      visitedScenes: state.visitedScenes.slice(),
      completedEvents: state.completedEvents.slice(),
      clues: state.clues.slice(),
      verified: state.verified.slice(),
      flags: state.flags.slice(),
      accused: state.accused,
      ending: state.ending,
      actionPoints: state.actionPoints,
      updatedAt: state.updatedAt
    };
    return copy;
  }

  static findEvent(eventId: string): EventNode | undefined {
    return EVENTS.find((item: EventNode) => item.id === eventId);
  }

  static findClue(clueId: string): ClueItem | undefined {
    return CLUES.find((item: ClueItem) => item.id === clueId);
  }

  static findHypothesis(id: string): HypothesisItem | undefined {
    return HYPOTHESES.find((item: HypothesisItem) => item.id === id);
  }

  static findSuspect(id: string): SuspectItem | undefined {
    return SUSPECTS.find((item: SuspectItem) => item.id === id);
  }

  static sceneEvents(sceneId: string): EventNode[] {
    return EVENTS.filter((item: EventNode) => item.sceneId === sceneId);
  }

  /** 事件是否可执行：阶段、前置线索、前置事件、标记、行动点五项逐条校验 */
  static accessEvent(state: GameState, event: EventNode): EventAccess {
    if (state.phase === Phase.Closed) {
      return { available: false, reason: '案件已经结案，无法继续勘察' };
    }
    if (state.completedEvents.indexOf(event.id) >= 0) {
      return { available: false, reason: '该节点已完成，可在档案中回看' };
    }
    if (state.phase < event.requirePhase) {
      return { available: false, reason: '当前阶段还不能进行这一步' };
    }
    const missClue: string[] = event.requireClues.filter((id: string) => state.clues.indexOf(id) < 0);
    if (missClue.length > 0) {
      return { available: false, reason: `还缺少线索：${missClue.join('、')}` };
    }
    const missEvent: string[] = event.requireEvents.filter((id: string) => state.completedEvents.indexOf(id) < 0);
    if (missEvent.length > 0) {
      return { available: false, reason: `需要先完成：${missEvent.join('、')}` };
    }
    const missFlag: string[] = event.requireFlags.filter((f: string) => state.flags.indexOf(f) < 0);
    if (missFlag.length > 0) {
      return { available: false, reason: '前置条件尚未满足' };
    }
    if (event.cost > 0 && state.actionPoints < event.cost) {
      return { available: false, reason: '行动点不足，只能前往推理台结案' };
    }
    return { available: true, reason: '' };
  }

  /** 执行事件 + 选项，返回新状态 */
  static applyEvent(state: GameState, event: EventNode, choice: ChoiceItem): GameState {
    const next: GameState = GameEngine.clone(state);

    if (next.completedEvents.indexOf(event.id) < 0) {
      next.completedEvents.push(event.id);
    }
    if (next.visitedScenes.indexOf(event.sceneId) < 0) {
      next.visitedScenes.push(event.sceneId);
    }

    event.grantClues.forEach((clueId: string) => {
      GameEngine.addClue(next, clueId);
    });
    event.setFlags.forEach((flag: string) => {
      GameEngine.addFlag(next, flag);
    });

    if (choice.effectClue.length > 0) {
      GameEngine.addClue(next, choice.effectClue);
    }
    if (choice.setFlag.length > 0) {
      GameEngine.addFlag(next, choice.setFlag);
    }

    next.actionPoints = Math.max(0, next.actionPoints - event.cost + choice.actionDelta);

    GameEngine.syncPhase(next);
    next.updatedAt = Date.now();
    return next;
  }

  /** 线索写入：同一条线索不重复计数 */
  static addClue(state: GameState, clueId: string): boolean {
    if (GameEngine.findClue(clueId) === undefined) {
      return false;
    }
    if (state.clues.indexOf(clueId) >= 0) {
      return false;
    }
    state.clues.push(clueId);
    return true;
  }

  static addFlag(state: GameState, flag: string): void {
    if (state.flags.indexOf(flag) < 0) {
      state.flags.push(flag);
    }
  }

  /** 阶段推进：接案 -> 勘察 -> 推理 -> 结案 */
  static syncPhase(state: GameState): void {
    if (state.completedEvents.indexOf('e01') >= 0 && state.phase === Phase.Intake) {
      state.phase = Phase.Survey;
    }
    if (state.phase === Phase.Survey && state.clues.length >= 4) {
      state.phase = Phase.Deduction;
      GameEngine.addFlag(state, 'phase_deduction');
    }
    if (state.phase === Phase.Deduction && state.verified.length >= 3) {
      state.phase = Phase.Verdict;
      GameEngine.addFlag(state, 'phase_verdict');
    }
  }

  /** 校验一条假设当前是否成立（不改变状态） */
  static checkHypothesis(state: GameState, id: string): CheckResult {
    const item: HypothesisItem | undefined = GameEngine.findHypothesis(id);
    if (item === undefined) {
      return { pass: false, message: '未知的推理条件' };
    }
    const missing: string[] = item.requireClues.filter((c: string) => state.clues.indexOf(c) < 0);
    if (missing.length === 0) {
      return { pass: true, message: item.conclusion };
    }
    const names: string[] = missing.map((c: string) => {
      const clue: ClueItem | undefined = GameEngine.findClue(c);
      return clue === undefined ? c : clue.name;
    });
    return { pass: false, message: `${item.failHint}（缺少：${names.join('、')}）` };
  }

  /** 验证一条假设：通过则记录，重复验证不重复计数 */
  static verifyHypothesis(state: GameState, id: string): CheckResult {
    const result: CheckResult = GameEngine.checkHypothesis(state, id);
    if (result.pass && state.verified.indexOf(id) < 0) {
      state.verified.push(id);
      state.updatedAt = Date.now();
      GameEngine.syncPhase(state);
    }
    return result;
  }

  /** 是否可以进入最终判断 */
  static canDecide(state: GameState): CheckResult {
    if (state.phase === Phase.Closed) {
      return { pass: false, message: '案件已结案' };
    }
    if (state.phase < Phase.Deduction) {
      return { pass: false, message: '当前阶段还不能结案，请继续勘察并整理线索' };
    }
    if (state.verified.length < 3) {
      return {
        pass: true,
        message: `证据链尚未闭合（已成立 ${state.verified.length}/3），现在指认大概率是误判`
      };
    }
    return { pass: true, message: '三条假设全部成立，可以作出最终判断' };
  }

  /** 作出最终判断，写入结局 */
  static decide(state: GameState, suspectId: string): GameState {
    const next: GameState = GameEngine.clone(state);
    next.accused = suspectId;
    const suspect: SuspectItem | undefined = GameEngine.findSuspect(suspectId);
    const closed: boolean = next.verified.length >= 3 && suspect !== undefined && suspectId === 'S_ZHOU';
    next.ending = closed ? 'E_TRUE' : 'E_FALSE';
    next.phase = Phase.Closed;
    GameEngine.addFlag(next, 'case_closed');
    next.updatedAt = Date.now();
    return next;
  }

  static endingTitle(endingId: string): string {
    const item = ENDINGS.find((e) => e.id === endingId);
    return item === undefined ? '未结案' : item.title;
  }

  /** 剧情进度：已完成节点占全部节点的比例 */
  static progress(state: GameState): number {
    if (EVENTS.length === 0) {
      return 0;
    }
    const ratio: number = state.completedEvents.length / EVENTS.length;
    return Math.min(1, Math.round(ratio * 100) / 100);
  }

  /** 阶段中文名 */
  static phaseName(phase: Phase): string {
    switch (phase) {
      case Phase.Intake:
        return '接案';
      case Phase.Survey:
        return '勘察';
      case Phase.Deduction:
        return '推理';
      case Phase.Verdict:
        return '结案';
      case Phase.Closed:
        return '已结案';
      default:
        return '未知';
    }
  }

  /** 序列化：存档写入 Preferences 的字符串 */
  static serialize(state: GameState): string {
    return JSON.stringify(state);
  }

  /** 反序列化：结构不完整或损坏时返回 null，由调用方回退到新局 */
  static deserialize(json: string): GameState | null {
    if (json === undefined || json === null || json.length === 0) {
      return null;
    }
    try {
      const parsed: GameState = JSON.parse(json) as GameState;
      if (parsed === null || parsed === undefined) {
        return null;
      }
      if (!Array.isArray(parsed.clues) || !Array.isArray(parsed.completedEvents) ||
        !Array.isArray(parsed.visitedScenes) || !Array.isArray(parsed.verified) ||
        !Array.isArray(parsed.flags)) {
        return null;
      }
      if (typeof parsed.phase !== 'number' || typeof parsed.actionPoints !== 'number') {
        return null;
      }
      if (parsed.phase < Phase.Intake || parsed.phase > Phase.Closed) {
        return null;
      }
      const fixed: GameState = GameEngine.clone(parsed);
      fixed.actionPoints = Math.max(0, Math.min(MAX_ACTION_POINTS, fixed.actionPoints));
      fixed.clues = fixed.clues.filter((id: string) => GameEngine.findClue(id) !== undefined);
      fixed.completedEvents = fixed.completedEvents.filter((id: string) => GameEngine.findEvent(id) !== undefined);
      return fixed;
    } catch (error) {
      return null;
    }
  }
}
