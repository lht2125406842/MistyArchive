/**
 * 迷雾档案 · 数据模型定义
 * 所有界面与引擎共用的类型，统一在此声明，避免各模块重复定义造成类型漂移。
 */

/** 调查阶段：接案 -> 勘察 -> 推理 -> 结案 -> 已出结局 */
export enum Phase {
  Intake = 0,
  Survey = 1,
  Deduction = 2,
  Verdict = 3,
  Closed = 4
}

/** 线索 */
export interface ClueItem {
  id: string;
  name: string;
  sceneId: string;
  summary: string;
  detail: string;
}

/** 可探索场景 */
export interface SceneNode {
  id: string;
  name: string;
  subtitle: string;
  ambient: string;
}

/** 事件选项：选项可以给线索、改变行动点、写入标记 */
export interface ChoiceItem {
  id: string;
  text: string;
  effectClue: string;
  actionDelta: number;
  setFlag: string;
  reply: string;
}

/** 事件节点 */
export interface EventNode {
  id: string;
  sceneId: string;
  title: string;
  body: string;
  requirePhase: Phase;
  requireClues: string[];
  requireEvents: string[];
  requireFlags: string[];
  cost: number;
  grantClues: string[];
  setFlags: string[];
  choices: ChoiceItem[];
}

/** 推理假设（条件组合） */
export interface HypothesisItem {
  id: string;
  title: string;
  summary: string;
  requireClues: string[];
  conclusion: string;
  failHint: string;
}

/** 嫌疑人 */
export interface SuspectItem {
  id: string;
  name: string;
  role: string;
  profile: string;
}

/** 结局 */
export interface EndingItem {
  id: string;
  title: string;
  kind: string;
  narrative: string;
  tip: string;
}

/** 游戏状态：唯一的可持久化对象 */
export interface GameState {
  caseId: string;
  phase: Phase;
  visitedScenes: string[];
  completedEvents: string[];
  clues: string[];
  verified: string[];
  flags: string[];
  accused: string;
  ending: string;
  actionPoints: number;
  updatedAt: number;
}

/** 假设验证结果 */
export interface CheckResult {
  pass: boolean;
  message: string;
}

/** 事件可用性判定结果 */
export interface EventAccess {
  available: boolean;
  reason: string;
}
