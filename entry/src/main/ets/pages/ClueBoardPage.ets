import { router } from '@kit.ArkUI';
import { GameSession } from '../viewmodel/GameSession';
import { GameEngine } from '../engine/GameEngine';
import { GameState, ClueItem, HypothesisItem, CheckResult, Phase } from '../model/GameModels';
import { CLUES, HYPOTHESES } from '../data/StoryData';
import { Palette, Typo, Metric } from '../common/Theme';

interface ClueView {
  clue: ClueItem;
  owned: boolean;
}

interface HypView {
  item: HypothesisItem;
  verified: boolean;
  clueNames: string[];
  clueOwned: boolean[];
  ready: boolean;
}

@Entry
@Component
struct ClueBoardPage {
  @State state: GameState = GameEngine.createInitialState();
  @State clueViews: ClueView[] = [];
  @State hypViews: HypView[] = [];
  @State expandedClue: string = '';
  @State resultText: string = '';
  @State resultPass: boolean = false;
  @State resultTitle: string = '';
  @State decidedTip: string = '';

  aboutToAppear(): void {
    this.state = GameSession.get();
    this.refreshAll();
  }

  onPageShow(): void {
    this.state = GameSession.get();
    this.refreshAll();
  }

  refreshAll(): void {
    const clues: ClueView[] = CLUES.map((item: ClueItem) => {
      const view: ClueView = { clue: item, owned: this.state.clues.indexOf(item.id) >= 0 };
      return view;
    });
    this.clueViews = clues;

    const hyps: HypView[] = HYPOTHESES.map((item: HypothesisItem) => {
      const names: string[] = item.requireClues.map((id: string) => {
        const clue: ClueItem | undefined = GameEngine.findClue(id);
        return clue === undefined ? id : clue.name;
      });
      const owned: boolean[] = item.requireClues.map((id: string) => this.state.clues.indexOf(id) >= 0);
      const ready: boolean = owned.every((flag: boolean) => flag);
      const view: HypView = {
        item: item,
        verified: this.state.verified.indexOf(item.id) >= 0,
        clueNames: names,
        clueOwned: owned,
        ready: ready
      };
      return view;
    });
    this.hypViews = hyps;
  }

  verify(view: HypView): void {
    const result: CheckResult = GameEngine.verifyHypothesis(this.state, view.item.id);
    this.state = GameSession.commit(this.state);
    this.resultTitle = view.item.title;
    this.resultPass = result.pass;
    this.resultText = result.message;
    this.refreshAll();
  }

  goVerdict(): void {
    const check: CheckResult = GameEngine.canDecide(this.state);
    if (!check.pass) {
      this.decidedTip = check.message;
      return;
    }
    this.decidedTip = '';
    router.pushUrl({ url: 'pages/VerdictPage' });
  }

  build() {
    Column() {
      this.header()

      Scroll() {
        Column() {
          this.sectionTitle('线索板', `${this.state.clues.length}/6 已收集`)
          Blank().height(10)

          GridRow({ columns: 2, gutter: { x: 10, y: 10 } }) {
            ForEach(this.clueViews, (view: ClueView) => {
              GridCol({ span: 1 }) {
                this.clueCard(view)
              }
            }, (view: ClueView) => view.clue.id)
          }
          .padding({ left: Metric.pagePadding, right: Metric.pagePadding })

          if (this.expandedClue.length > 0) {
            this.clueDetail()
          }

          Blank().height(24)

          this.sectionTitle('推理台', `已成立 ${this.state.verified.length}/3`)
          Blank().height(10)

          ForEach(this.hypViews, (view: HypView) => {
            this.hypCard(view)
          }, (view: HypView) => view.item.id)

          if (this.resultText.length > 0) {
            Text(`${this.resultPass ? '✔ 结论成立' : '✘ 条件不足'} · ${this.resultTitle}\n${this.resultText}`)
              .fontSize(Typo.caption)
              .fontColor(this.resultPass ? Palette.ok : Palette.danger)
              .lineHeight(22)
              .width('100%')
              .padding(14)
              .backgroundColor(this.resultPass ? '#EDF2ED' : '#F7EBE9')
              .borderRadius(12)
              .margin({ left: Metric.pagePadding, right: Metric.pagePadding, top: 6 })
          }

          Blank().height(100)
        }
        .width('100%')
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Spring)

      Column() {
        if (this.decidedTip.length > 0) {
          Text(this.decidedTip)
            .fontSize(Typo.tiny)
            .fontColor(Palette.danger)
            .margin({ bottom: 8 })
        }
        Button(this.state.verified.length >= 3 ? '证据链完整，进入最终判断' : `仍有 ${3 - this.state.verified.length} 条假设未成立，草率结案`)
          .width('100%')
          .height(48)
          .fontSize(Typo.body)
          .fontColor(Palette.paper)
          .backgroundColor(this.state.verified.length >= 3 ? Palette.navy : Palette.danger)
          .borderRadius(24)
          .onClick(() => {
            this.goVerdict();
          })
      }
      .width('100%')
      .padding({ left: Metric.pagePadding, right: Metric.pagePadding, top: 10, bottom: 24 })
      .backgroundColor('#F2EDE1')
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Palette.paper)
  }

  @Builder
  header() {
    Column() {
      Row() {
        Text('‹')
          .fontSize(24)
          .fontColor(Palette.paper)
          .width(32)
          .onClick(() => {
            router.back();
          })
        Column() {
          Text('线索板与推理台')
            .fontSize(Typo.body)
            .fontColor(Palette.paper)
            .fontWeight(FontWeight.Medium)
          Text(`阶段 ${GameEngine.phaseName(this.state.phase)} · 行动点 ${this.state.actionPoints}`)
            .fontSize(Typo.tiny)
            .fontColor('#A9B4C6')
            .margin({ top: 3 })
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        Text('勘察')
          .fontSize(Typo.caption)
          .fontColor(Palette.accentSoft)
          .padding({ left: 10, right: 10, top: 6, bottom: 6 })
          .borderRadius(14)
          .borderWidth(1)
          .borderColor('#4DFFFFFF')
          .onClick(() => {
            router.back();
          })
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)
    }
    .padding({ left: Metric.pagePadding, right: Metric.pagePadding, top: 44, bottom: 16 })
    .backgroundColor(Palette.navy)
    .borderRadius({ bottomLeft: 24, bottomRight: 24 })
  }

  @Builder
  sectionTitle(title: string, extra: string) {
    Row() {
      Text(title)
        .fontSize(Typo.section)
        .fontColor(Palette.ink)
        .fontWeight(FontWeight.Bold)
      Blank().layoutWeight(1)
      Text(extra)
        .fontSize(Typo.caption)
        .fontColor(Palette.muted)
    }
    .width('100%')
    .padding({ left: Metric.pagePadding, right: Metric.pagePadding, top: 14 })
  }

  @Builder
  clueCard(view: ClueView) {
    Column() {
      Row() {
        Text(view.owned ? '●' : '○')
          .fontSize(10)
          .fontColor(view.owned ? Palette.accent : '#C9C2B2')
        Blank().layoutWeight(1)
        Text(view.clue.id)
          .fontSize(Typo.tiny)
          .fontColor(view.owned ? Palette.accent : '#C9C2B2')
      }
      .width('100%')

      Blank().height(8)

      Text(view.owned ? view.clue.name : '未取得的线索')
        .fontSize(Typo.body)
        .fontColor(view.owned ? Palette.ink : '#B3AC9C')
        .fontWeight(FontWeight.Medium)
        .maxLines(2)

      Blank().height(6)

      Text(view.owned ? view.clue.summary : '继续勘察，才能把这一格填上。')
        .fontSize(Typo.tiny)
        .fontColor('#8C8677')
        .lineHeight(18)
        .maxLines(3)
    }
    .width('100%')
    .height(120)
    .alignItems(HorizontalAlign.Start)
    .padding(12)
    .backgroundColor(view.owned ? Palette.card : '#EFEBE1')
    .borderRadius(14)
    .borderWidth(1)
    .borderColor(view.owned ? Palette.line : '#E4DED0')
    .onClick(() => {
      if (!view.owned) {
        return;
      }
      this.expandedClue = this.expandedClue === view.clue.id ? '' : view.clue.id;
    })
  }

  @Builder
  clueDetail() {
    Column() {
      ForEach(this.clueViews.filter((item: ClueView) => item.owned && item.clue.id === this.expandedClue),
        (view: ClueView) => {
          Column() {
            Text(view.clue.name)
              .fontSize(Typo.body)
              .fontColor(Palette.ink)
              .fontWeight(FontWeight.Bold)
            Blank().height(8)
            Text(view.clue.detail)
              .fontSize(Typo.caption)
              .fontColor('#4A4740')
              .lineHeight(22)
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)
        }, (view: ClueView) => view.clue.id)
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#FBF8EF')
    .borderRadius(14)
    .borderWidth(1)
    .borderColor(Palette.line)
    .margin({ left: Metric.pagePadding, right: Metric.pagePadding, top: 10 })
  }

  @Builder
  hypCard(view: HypView) {
    Column() {
      Row() {
        Text(view.item.title)
          .fontSize(Typo.body)
          .fontColor(Palette.ink)
          .fontWeight(FontWeight.Medium)
          .layoutWeight(1)
        Text(view.verified ? '已成立' : (view.ready ? '可验证' : '缺线索'))
          .fontSize(Typo.tiny)
          .fontColor(view.verified ? Palette.ok : (view.ready ? Palette.accent : '#9A9384'))
          .padding({ left: 8, right: 8, top: 3, bottom: 3 })
          .borderRadius(9)
          .backgroundColor(view.verified ? '#E6EFE7' : (view.ready ? '#F4EBD9' : '#EFECE4'))
      }
      .width('100%')

      Blank().height(8)

      Text(view.item.summary)
        .fontSize(Typo.tiny)
        .fontColor('#6E675A')
        .lineHeight(19)

      Blank().height(10)

      Flex({ wrap: FlexWrap.Wrap }) {
        ForEach(view.clueNames, (name: string, index: number) => {
          Text(`${view.clueOwned[index] ? '✔' : '✘'} ${name}`)
            .fontSize(Typo.tiny)
            .fontColor(view.clueOwned[index] ? Palette.ok : '#A79F8E')
            .padding({ left: 8, right: 8, top: 4, bottom: 4 })
            .borderRadius(8)
            .backgroundColor(view.clueOwned[index] ? '#EDF2ED' : '#F3F0E8')
            .margin({ right: 6, bottom: 6 })
        }, (name: string, index: number) => `${view.item.id}_${index}`)
      }
      .width('100%')

      if (view.verified) {
        Blank().height(8)
        Text(view.item.conclusion)
          .fontSize(Typo.tiny)
          .fontColor(Palette.ok)
          .lineHeight(19)
      }

      Blank().height(10)

      Button(view.verified ? '已写入线索板' : '验证这一条')
        .width('100%')
        .height(40)
        .fontSize(Typo.caption)
        .fontColor(view.verified ? Palette.ok : Palette.paper)
        .backgroundColor(view.verified ? '#E6EFE7' : (view.ready ? Palette.navy : '#CFC8B8'))
        .borderRadius(20)
        .enabled(!view.verified && view.ready)
        .onClick(() => {
          this.verify(view);
        })
    }
    .width('100%')
    .padding(14)
    .backgroundColor(Palette.card)
    .borderRadius(Metric.cardRadius)
    .margin({ left: Metric.pagePadding, right: Metric.pagePadding, bottom: 10 })
  }
}
