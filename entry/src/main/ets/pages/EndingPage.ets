import { router } from '@kit.ArkUI';
import { GameSession } from '../viewmodel/GameSession';
import { GameEngine } from '../engine/GameEngine';
import { GameState, EndingItem, SuspectItem } from '../model/GameModels';
import { ENDINGS } from '../data/StoryData';
import { Palette, Typo, Metric } from '../common/Theme';

@Entry
@Component
struct EndingPage {
  @State state: GameState = GameEngine.createInitialState();
  @State title: string = '';
  @State kind: string = '';
  @State narrative: string = '';
  @State tip: string = '';
  @State accusedName: string = '';
  @State clueCount: number = 0;
  @State verifiedCount: number = 0;
  @State actionLeft: number = 0;
  @State isTrueEnding: boolean = false;

  aboutToAppear(): void {
    this.state = GameSession.get();
    const item: EndingItem | undefined = ENDINGS.find((e: EndingItem) => e.id === this.state.ending);
    if (item === undefined) {
      this.title = '案件尚未结案';
      this.narrative = '请回到勘察页面继续收集线索，或前往推理台完成条件验证。';
      this.kind = 'pending';
    } else {
      this.title = item.title;
      this.kind = item.kind;
      this.narrative = item.narrative;
      this.tip = item.tip;
      this.isTrueEnding = item.kind === 'true';
    }
    const suspect: SuspectItem | undefined = GameEngine.findSuspect(this.state.accused);
    this.accusedName = suspect === undefined ? '未指认' : suspect.name;
    this.clueCount = this.state.clues.length;
    this.verifiedCount = this.state.verified.length;
    this.actionLeft = this.state.actionPoints;
  }

  backHome(): void {
    router.pushUrl({ url: 'pages/Index' });
  }

  restart(): void {
    GameSession.reset();
    router.pushUrl({ url: 'pages/InvestigationPage' });
  }

  build() {
    Column() {
      Column() {
        Text(this.isTrueEnding ? 'TRUE ENDING' : (this.kind === 'pending' ? 'CASE OPEN' : 'FALSE ENDING'))
          .fontSize(Typo.tiny)
          .fontColor(this.isTrueEnding ? '#E6C673' : '#D08C84')
          .letterSpacing(3)

        Blank().height(10)

        Text(this.title)
          .fontSize(Typo.title)
          .fontColor(Palette.paper)
          .fontWeight(FontWeight.Bold)

        Blank().height(8)

        Text(`指认对象：${this.accusedName}`)
          .fontSize(Typo.caption)
          .fontColor('#B9C2D2')
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)
      .padding({ left: Metric.pagePadding, right: Metric.pagePadding, top: 64, bottom: 22 })

      Scroll() {
        Column() {
          Text(this.narrative)
            .fontSize(Typo.body)
            .fontColor('#3E3B35')
            .lineHeight(26)
            .width('100%')

          Blank().height(18)

          Row() {
            this.statCell('线索', `${this.clueCount}/6`)
            this.statCell('假设', `${this.verifiedCount}/3`)
            this.statCell('剩余行动点', `${this.actionLeft}`)
          }
          .width('100%')

          Blank().height(14)

          Text(this.tip)
            .fontSize(Typo.caption)
            .fontColor(this.isTrueEnding ? Palette.ok : Palette.danger)
            .lineHeight(21)
            .width('100%')
            .padding(14)
            .backgroundColor(this.isTrueEnding ? '#EDF2ED' : '#F7EBE9')
            .borderRadius(12)

          Blank().height(20)

          Text('结局条件说明')
            .fontSize(Typo.caption)
            .fontColor(Palette.muted)
            .width('100%')
          Blank().height(6)
          Text('真结局：三条假设全部成立，且指认对象为周敬之。\n' +
            '误判结局：假设未全部成立，或指认对象为林小满、陈亦舟。')
            .fontSize(Typo.tiny)
            .fontColor('#6E675A')
            .lineHeight(19)
            .width('100%')
        }
        .width('100%')
        .padding(20)
        .backgroundColor(Palette.paper)
        .borderRadius(18)
        .margin({ left: Metric.pagePadding, right: Metric.pagePadding })
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .edgeEffect(EdgeEffect.Spring)

      Column() {
        Button('重新开始一局')
          .width('100%')
          .height(48)
          .fontSize(Typo.body)
          .fontColor(Palette.paper)
          .backgroundColor(Palette.navy)
          .borderRadius(24)
          .onClick(() => {
            this.restart();
          })

        Blank().height(10)

        Button('返回首页')
          .width('100%')
          .height(44)
          .fontSize(Typo.caption)
          .fontColor(Palette.muted)
          .backgroundColor(Color.Transparent)
          .onClick(() => {
            this.backHome();
          })
      }
      .width('100%')
      .padding({ left: Metric.pagePadding, right: Metric.pagePadding, bottom: 24 })
    }
    .width('100%')
    .height('100%')
    .linearGradient({ angle: 180, colors: [['#171A21', 0], ['#2B3A55', 1] ] })
  }

  @Builder
  statCell(label: string, value: string) {
    Column() {
      Text(value)
        .fontSize(Typo.section)
        .fontColor(Palette.navy)
        .fontWeight(FontWeight.Bold)
      Blank().height(4)
      Text(label)
        .fontSize(Typo.tiny)
        .fontColor(Palette.muted)
    }
    .layoutWeight(1)
    .padding({ top: 10, bottom: 10 })
    .backgroundColor('#F6F2E7')
    .borderRadius(12)
    .margin({ right: 8 })
  }
}
