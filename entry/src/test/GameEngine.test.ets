import { describe, it, expect } from '@ohos/hypium';
import { GameEngine } from '../main/ets/engine/GameEngine';
import { GameState, Phase, EventNode, EventAccess, CheckResult } from '../main/ets/model/GameModels';
import { EVENTS, MAX_ACTION_POINTS } from '../main/ets/data/StoryData';

/** 构造一个「线索齐备、节点走完」的状态，供结局与推理用例使用 */
function buildFullState(): GameState {
  const state: GameState = GameEngine.createInitialState();
  const clueIds: string[] = ['C1', 'C2', 'C3', 'C4', 'C5', 'C6'];
  clueIds.forEach((id: string) => {
    GameEngine.addClue(state, id);
  });
  const eventIds: string[] = ['e01', 'e02', 'e03', 'e04', 'e05', 'e06', 'e08', 'e09', 'e10', 'e11', 'e12', 'e13'];
  eventIds.forEach((id: string) => {
    state.completedEvents.push(id);
  });
  GameEngine.syncPhase(state);
  return state;
}

/** 构造一个只拿到 4 条线索、假设全部未成立的状态 */
function buildThinState(): GameState {
  const state: GameState = GameEngine.createInitialState();
  const clueIds: string[] = ['C1', 'C2', 'C3', 'C4'];
  clueIds.forEach((id: string) => {
    GameEngine.addClue(state, id);
  });
  state.completedEvents.push('e01');
  GameEngine.syncPhase(state);
  return state;
}

export default function gameEngineTest() {
  describe('GameEngineTest', () => {

    // 用例 1：初始状态
    it('initial_state', 0, () => {
      const state: GameState = GameEngine.createInitialState();
      expect(state.phase).assertEqual(Phase.Intake);
      expect(state.actionPoints).assertEqual(MAX_ACTION_POINTS);
      expect(state.clues.length).assertEqual(0);
      expect(state.verified.length).assertEqual(0);
      expect(state.ending.length).assertEqual(0);
    });

    // 用例 2：接案后阶段推进，且接案不消耗行动点
    it('intake_advance_phase', 0, () => {
      const state: GameState = GameEngine.createInitialState();
      const event: EventNode = EVENTS[0];
      const next: GameState = GameEngine.applyEvent(state, event, event.choices[0]);
      expect(next.phase).assertEqual(Phase.Survey);
      expect(next.actionPoints).assertEqual(MAX_ACTION_POINTS);
      expect(next.completedEvents.indexOf('e01') >= 0).assertTrue();
    });

    // 用例 3：前置未满足时事件不可执行（边界：初始状态直接勘察）
    it('event_locked_without_prerequisite', 0, () => {
      const state: GameState = GameEngine.createInitialState();
      const event: EventNode = GameEngine.findEvent('e02') as EventNode;
      const access: EventAccess = GameEngine.accessEvent(state, event);
      expect(access.available).assertFalse();
      expect(access.reason.length > 0).assertTrue();
    });

    // 用例 4：同一条线索重复写入只计一次（边界：重复收集）
    it('clue_deduplicated', 0, () => {
      const state: GameState = GameEngine.createInitialState();
      const first: boolean = GameEngine.addClue(state, 'C1');
      const second: boolean = GameEngine.addClue(state, 'C1');
      expect(first).assertTrue();
      expect(second).assertFalse();
      expect(state.clues.length).assertEqual(1);
    });

    // 用例 5：非法线索编号不写入（异常输入）
    it('invalid_clue_rejected', 0, () => {
      const state: GameState = GameEngine.createInitialState();
      const added: boolean = GameEngine.addClue(state, 'C99');
      expect(added).assertFalse();
      expect(state.clues.length).assertEqual(0);
    });

    // 用例 6：假设缺线索时判定不成立
    it('hypothesis_requires_both_clues', 0, () => {
      const state: GameState = GameEngine.createInitialState();
      GameEngine.addClue(state, 'C1');
      const result: CheckResult = GameEngine.checkHypothesis(state, 'H1');
      expect(result.pass).assertFalse();
      expect(result.message.length > 0).assertTrue();
    });

    // 用例 7：线索齐备后假设成立并写入已验证列表
    it('hypothesis_verified_once', 0, () => {
      const state: GameState = GameEngine.createInitialState();
      GameEngine.addClue(state, 'C1');
      GameEngine.addClue(state, 'C2');
      const first: CheckResult = GameEngine.verifyHypothesis(state, 'H1');
      const second: CheckResult = GameEngine.verifyHypothesis(state, 'H1');
      expect(first.pass).assertTrue();
      expect(second.pass).assertTrue();
      expect(state.verified.length).assertEqual(1);
    });

    // 用例 8：行动点耗尽后勘察事件不可执行（边界）
    it('action_point_exhausted', 0, () => {
      const state: GameState = buildThinState();
      state.actionPoints = 0;
      const event: EventNode = GameEngine.findEvent('e05') as EventNode;
      const access: EventAccess = GameEngine.accessEvent(state, event);
      expect(access.available).assertFalse();
    });

    // 用例 9：三假设齐备且指认周敬之 -> 真结局
    it('true_ending', 0, () => {
      const state: GameState = buildFullState();
      GameEngine.verifyHypothesis(state, 'H1');
      GameEngine.verifyHypothesis(state, 'H2');
      GameEngine.verifyHypothesis(state, 'H3');
      expect(state.phase).assertEqual(Phase.Verdict);
      const next: GameState = GameEngine.decide(state, 'S_ZHOU');
      expect(next.ending).assertEqual('E_TRUE');
      expect(next.phase).assertEqual(Phase.Closed);
    });

    // 用例 10：假设未齐备时指认任何人 -> 误判结局
    it('false_ending_on_weak_evidence', 0, () => {
      const state: GameState = buildThinState();
      expect(state.phase).assertEqual(Phase.Deduction);
      const next: GameState = GameEngine.decide(state, 'S_LIN');
      expect(next.ending).assertEqual('E_FALSE');
    });

    // 用例 11：假设齐备但指认对象错误 -> 仍是误判结局
    it('false_ending_on_wrong_suspect', 0, () => {
      const state: GameState = buildFullState();
      GameEngine.verifyHypothesis(state, 'H1');
      GameEngine.verifyHypothesis(state, 'H2');
      GameEngine.verifyHypothesis(state, 'H3');
      const next: GameState = GameEngine.decide(state, 'S_CHEN');
      expect(next.ending).assertEqual('E_FALSE');
    });

    // 用例 12：存档往返一致（正常）
    it('serialize_round_trip', 0, () => {
      const state: GameState = buildFullState();
      GameEngine.verifyHypothesis(state, 'H1');
      const json: string = GameEngine.serialize(state);
      const restored: GameState | null = GameEngine.deserialize(json);
      expect(restored === null).assertFalse();
      const copy: GameState = restored as GameState;
      expect(copy.clues.length).assertEqual(state.clues.length);
      expect(copy.verified.length).assertEqual(state.verified.length);
      expect(copy.phase).assertEqual(state.phase);
      expect(copy.actionPoints).assertEqual(state.actionPoints);
    });

    // 用例 13：损坏存档返回 null（异常）
    it('deserialize_broken_data', 0, () => {
      const broken: GameState | null = GameEngine.deserialize('{"clues":"not-an-array"}');
      expect(broken === null).assertTrue();
      const empty: GameState | null = GameEngine.deserialize('');
      expect(empty === null).assertTrue();
    });
  });
}
