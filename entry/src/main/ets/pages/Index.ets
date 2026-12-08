import { router } from '@kit.ArkUI';
import { GameSession } from '../viewmodel/GameSession';
import { GameEngine } from '../engine/GameEngine';
import { GameState } from '../model/GameModels';
import { Palette, Typo, Metric } from '../common/Theme';

@Entry
@Component
struct Index {
  @State hasSave: boolean = false;
  @State saveSummary: string = '尚无进行中的调查';
  @State showAbout: boolean = false;

  aboutToAppear(): void {
    this.refreshStatus();
  }

  onPageShow(): void {
    this.refreshStatus();
  }

  refreshStatus(): void {
    const saved: GameState | null = GameSession.peek();
    this.hasSave = saved !== null;
    this.saveSummary = saved === null
      ? '尚无进行中的调查'
      : `已进行到「${GameEngine.phaseName(saved.phase)}」，收集线索 ${saved.clues.length}/6`;
  }

  startNew(): void {
    GameSession.reset();
    router.pushUrl({ url: 'pages/InvestigationPage' });
  }

  continueCase(): void {
    router.pushUrl({ url: 'pages/InvestigationPage' });
  }

  build() {
    Stack({ alignContent: Alignment.Center }) {
      Column()
        .width('100%')
        .height('100%')
        .linearGradient({
          angle: 165,
          colors: [['#171A21', 0], ['#2B3A55', 0.6], ['#3C4A63', 1]]
        })

      Column() {
        Blank().height(56)

        Text('MISTY ARCHIVE · CASE 001')
          .fontSize(Typo.tiny)
          .fontColor('#9AA6BA')
          .letterSpacing(2)

        Blank().height(10)

        Text('迷雾档案')
          .fontSize(Typo.hero)
          .fontColor(Palette.paper)
          .letterSpacing(6)
          .fontWeight(FontWeight.Bold)

        Blank().height(8)

        Text('校园线索推理与多结局探索')
          .fontSize(Typo.body)
          .fontColor('#B9C2D2')
          .letterSpacing(1)

        Blank().height(24)

        Row() {
          Column()
            .width(28)
            .height(2)
            .backgroundColor(Palette.accent)
          Blank().layoutWeight(1)
        }
        .width('100%')
        .padding({ left: Metric.pagePadding, right: Metric.pagePadding })

        Blank().height(28)

        Column() {
          Text('当前调查')
            .fontSize(Typo.caption)
            .fontColor('#8E99AC')
            .letterSpacing(1)
          Blank().height(6)
          Text(this.saveSummary)
            .fontSize(Typo.body)
            .fontColor(Palette.paper)
            .maxLines(2)
            .lineHeight(22)
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
        .padding(18)
        .borderRadius(Metric.cardRadius)
        .backgroundColor('#22FFFFFF')
        .borderWidth(1)
        .borderColor('#33FFFFFF')
        .margin({ left: Metric.pagePadding, right: Metric.pagePadding })

        Blank().layoutWeight(1)

        this.actionButton(this.hasSave ? '继续调查' : '开始调查', true, () => {
          if (this.hasSave) {
            this.continueCase();
          } else {
            this.startNew();
          }
        })

        Blank().height(12)

        this.actionButton('开始新调查（覆盖旧档）', false, () => {
          this.startNew();
        })

        Blank().height(12)

        this.actionButton('存档与重开', false, () => {
          router.pushUrl({ url: 'pages/ArchivePage' });
        })

        Blank().height(20)

        Text('关于本作')
          .fontSize(Typo.caption)
          .fontColor('#8E99AC')
          .decoration({ type: TextDecorationType.Underline, color: '#8E99AC' })
          .onClick(() => {
            this.showAbout = true;
          })

        Blank().height(26)

        Text('HarmonyOS 5.0.5 · ArkTS / ArkUI · 期末大作业')
          .fontSize(Typo.tiny)
          .fontColor('#6F7A8C')

        Blank().height(30)
      }
      .width('100%')
      .height('100%')

      if (this.showAbout) {
        this.aboutLayer()
      }
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  actionButton(label: string, primary: boolean, action: () => void) {
    Button(label)
      .width('100%')
      .height(52)
      .fontSize(Typo.body)
      .fontWeight(primary ? FontWeight.Medium : FontWeight.Normal)
      .fontColor(primary ? Palette.night : Palette.paper)
      .backgroundColor(primary ? Palette.accentSoft : '#26FFFFFF')
      .borderWidth(primary ? 0 : 1)
      .borderColor('#33FFFFFF')
      .borderRadius(26)
      .margin({ left: Metric.pagePadding, right: Metric.pagePadding })
      .stateEffect(true)
      .onClick(action)
  }

  @Builder
  aboutLayer() {
    Column() {
      Column() {
        Text('关于《迷雾档案》')
          .fontSize(Typo.section)
          .fontColor(Palette.ink)
          .fontWeight(FontWeight.Bold)
        Blank().height(12)
        Text('一桩发生在校史馆古籍室的失踪案。你是校史馆的志愿讲解员，' +
          '被委托在十二次行动机会内查清手稿的去向。\n\n' +
          '全部剧情、线索与结局均为本应用内置静态数据，不含在线服务，也不依赖 AI 生成。')
          .fontSize(Typo.body)
          .fontColor('#4A4A46')
          .lineHeight(24)
        Blank().height(18)
        Text('提示：线索并非越多越好。三条假设全部成立后再指认，才会走到真结局。')
          .fontSize(Typo.caption)
          .fontColor(Palette.accent)
          .lineHeight(20)
        Blank().height(20)
        Button('知道了')
          .width('100%')
          .height(46)
          .fontSize(Typo.body)
          .fontColor(Palette.ink)
          .backgroundColor(Palette.accentSoft)
          .borderRadius(23)
          .onClick(() => {
            this.showAbout = false;
          })
      }
      .padding(24)
      .width('86%')
      .borderRadius(20)
      .backgroundColor(Palette.paper)
      .shadow({ radius: 24, color: '#66000000', offsetX: 0, offsetY: 8 })
      .transition(TransitionEffect.scale({ x: 0.94, y: 0.94 }).combine(TransitionEffect.opacity(0)))
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .backgroundColor('#99000000')
    .onClick(() => {
      this.showAbout = false;
    })
  }
}
