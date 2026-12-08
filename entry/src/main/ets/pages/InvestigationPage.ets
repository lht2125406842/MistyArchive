import { router } from '@kit.ArkUI';
import { GameSession } from '../viewmodel/GameSession';
import { GameEngine } from '../engine/GameEngine';
import { GameState, EventNode, ChoiceItem, SceneNode, Phase, EventAccess } from '../model/GameModels';
import { SCENES, CASE_TITLE, MAX_ACTION_POINTS } from '../data/StoryData';
import { Palette, Typo, Metric } from '../common/Theme';

interface EventView {
  node: EventNode;
  completed: boolean;
  available: boolean;
  reason: string;
  index: number;
}

@Entry
@Component
struct InvestigationPage {
  @State state: GameState = GameEngine.createInitialState();
  @State sceneId: string = 'scene_lib';
  @State sceneName: string = '';
  @State sceneAmbient: string = '';
  @State views: EventView[] = [];
  @State showDetail: boolean = false;
  @State detailTitle: string = '';
  @State detailBody: string = '';
  @State detailCompleted: boolean = false;
  @State detailChoices: ChoiceItem[] = [];
  @State replyText: string = '';
  @State toastText: string = '';
  @State progressValue: number = 0;
  private currentNode: EventNode | null = null;

  aboutToAppear(): void {
    this.state = GameSession.get();
    this.sceneId = this.state.visitedScenes.length > 0 ? this.state.visitedScenes[0] : 'scene_lib';
    this.refreshAll();
  }

  onPageShow(): void {
    this.state = GameSession.get();
    this.refreshAll();
  }

  refreshAll(): void {
    const scene: SceneNode | undefined = SCENES.find((item: SceneNode) => item.id === this.sceneId);
    this.sceneName = scene === undefined ? '未知场景' : scene.name;
    this.sceneAmbient = scene === undefined ? '' : scene.ambient;

    const list: EventView[] = [];
    const events: EventNode[] = GameEngine.sceneEvents(this.sceneId);
    let i: number = 0;
    for (i = 0; i < events.length; i++) {
      const node: EventNode = events[i];
      const access: EventAccess = GameEngine.accessEvent(this.state, node);
      list.push({
        node: node,
        completed: this.state.completedEvents.indexOf(node.id) >= 0,
        available: access.available,
        reason: access.reason,
        index: i + 1
      });
    }
    this.views = list;
    this.progressValue = Math.round(GameEngine.progress(this.state) * 100);
  }

  switchScene(id: string): void {
    this.sceneId = id;
    this.showDetail = false;
    this.refreshAll();
  }

  openEvent(view: EventView): void {
    this.currentNode = view.node;
    this.detailTitle = view.node.title;
    this.detailBody = view.node.body;
    this.detailCompleted = view.completed;
    this.replyText = view.completed ? '该节点已经完成，可直接回看记录。' : '';
    if (!view.completed && !view.available) {
      this.toastText = view.reason;
      this.showDetail = false;
      return;
    }
    this.detailChoices = view.completed ? [] : view.node.choices;
    this.showDetail = true;
  }

  pickChoice(choice: ChoiceItem): void {
    const node: EventNode | null = this.currentNode;
    if (node === null) {
      return;
    }
    const next: GameState = GameEngine.applyEvent(this.state, node, choice);
    this.state = GameSession.commit(next);
    this.showDetail = false;
    this.currentNode = null;
    this.refreshAll();

    if (node.id === 'e12' || node.id === 'e13') {
      router.pushUrl({ url: 'pages/ClueBoardPage' });
      return;
    }
    if (node.id === 'e14') {
      router.pushUrl({ url: 'pages/VerdictPage' });
      return;
    }
    this.toastText = `已记录：${node.title}`;
  }

  build() {
    Stack({ alignContent: Alignment.Bottom }) {
      Column() {
        this.header()

        Scroll() {
          Column() {
            this.phaseBar()
            Blank().height(14)
            this.sceneTabs()
            Blank().height(16)
            this.sceneIntro()
            Blank().height(14)

            ForEach(this.views, (item: EventView) => {
              this.eventCard(item)
            }, (item: EventView) => item.node.id + '_' + item.completed)

            Blank().height(90)
          }
          .width('100%')
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
        .edgeEffect(EdgeEffect.Spring)
      }
      .width('100%')
      .height('100%')

      this.bottomBar()

      if (this.toastText.length > 0) {
        Text(this.toastText)
          .fontSize(Typo.caption)
          .fontColor(Palette.paper)
          .padding({ left: 16, right: 16, top: 10, bottom: 10 })
          .borderRadius(18)
          .backgroundColor('#D92B3A55')
          .margin({ bottom: 110 })
          .transition(TransitionEffect.opacity(0).combine(TransitionEffect.translate({ y: 10 })))
      }

      if (this.showDetail) {
        this.detailLayer()
      }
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
          Text(CASE_TITLE)
            .fontSize(Typo.body)
            .fontColor(Palette.paper)
            .fontWeight(FontWeight.Medium)
            .maxLines(1)
          Text(`阶段 ${GameEngine.phaseName(this.state.phase)} · 行动点 ${this.state.actionPoints}/${MAX_ACTION_POINTS} · 线索 ${this.state.clues.length}/6`)
            .fontSize(Typo.tiny)
            .fontColor('#A9B4C6')
            .margin({ top: 3 })
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        Text('线索板')
          .fontSize(Typo.caption)
          .fontColor(Palette.accentSoft)
          .padding({ left: 10, right: 10, top: 6, bottom: 6 })
          .borderRadius(14)
          .borderWidth(1)
          .borderColor('#4DFFFFFF')
          .onClick(() => {
            router.pushUrl({ url: 'pages/ClueBoardPage' });
          })
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)

      Blank().height(10)

      Progress({ value: this.progressValue, total: 100, type: ProgressType.Linear })
        .width('100%')
        .height(3)
        .color(Palette.accent)
        .backgroundColor('#33FFFFFF')
    }
    .padding({ left: Metric.pagePadding, right: Metric.pagePadding, top: 44, bottom: 16 })
    .backgroundColor(Palette.navy)
    .borderRadius({ bottomLeft: 24, bottomRight: 24 })
  }

  @Builder
  phaseBar() {
    Row() {
      ForEach([Phase.Intake, Phase.Survey, Phase.Deduction, Phase.Verdict], (item: Phase) => {
        Column() {
          Text(GameEngine.phaseName(item))
            .fontSize(Typo.tiny)
            .fontColor(this.state.phase >= item ? Palette.paper : '#9A9384')
            .fontWeight(this.state.phase === item ? FontWeight.Bold : FontWeight.Normal)
          Blank().height(6)
          Column()
            .width('80%')
            .height(3)
            .backgroundColor(this.state.phase >= item ? Palette.accent : '#D9D2C2')
            .borderRadius(2)
        }
        .layoutWeight(1)
        .padding({ top: 10, bottom: 10 })
        .backgroundColor(this.state.phase === item ? Palette.navy : Color.Transparent)
        .borderRadius(10)
      }, (item: Phase) => `${item}`)
    }
    .width('100%')
    .padding({ left: Metric.pagePadding, right: Metric.pagePadding, top: 14 })
  }

  @Builder
  sceneTabs() {
    Scroll() {
      Row() {
        ForEach(SCENES, (item: SceneNode) => {
          Text(item.name)
            .fontSize(Typo.caption)
            .fontColor(this.sceneId === item.id ? Palette.paper : '#5C5850')
            .backgroundColor(this.sceneId === item.id ? Palette.navy : '#FFFFFF')
            .padding({ left: 14, right: 14, top: 8, bottom: 8 })
            .borderRadius(16)
            .margin({ right: 8 })
            .onClick(() => {
              this.switchScene(item.id);
            })
        }, (item: SceneNode) => item.id)
      }
    }
    .scrollable(ScrollDirection.Horizontal)
    .scrollBar(BarState.Off)
    .width('100%')
    .padding({ left: Metric.pagePadding, right: Metric.pagePadding })
  }

  @Builder
  sceneIntro() {
    Column() {
      Text(this.sceneName)
        .fontSize(Typo.section)
        .fontColor(Palette.ink)
        .fontWeight(FontWeight.Bold)
      Blank().height(6)
      Text(this.sceneAmbient)
        .fontSize(Typo.caption)
        .fontColor(Palette.muted)
        .lineHeight(20)
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
    .padding({ left: Metric.pagePadding, right: Metric.pagePadding })
  }

  @Builder
  eventCard(item: EventView) {
    Row() {
      Column() {
        Text(`${item.index}`)
          .fontSize(Typo.caption)
          .fontColor('#8C8677')
        Blank().height(4)
        Column()
          .width(1)
          .height(28)
          .backgroundColor(item.completed ? Palette.ok : '#D9D2C2')
      }
      .width(28)
      .alignItems(HorizontalAlign.Start)

      Column() {
        Row() {
          Text(item.node.title)
            .fontSize(Typo.body)
            .fontColor(item.completed || item.available ? Palette.ink : '#9A9384')
            .fontWeight(FontWeight.Medium)
            .layoutWeight(1)

          Text(item.completed ? '已完成' : (item.available ? '可勘察' : '未解锁'))
            .fontSize(Typo.tiny)
            .fontColor(item.completed ? Palette.ok : (item.available ? Palette.accent : '#9A9384'))
            .padding({ left: 8, right: 8, top: 3, bottom: 3 })
            .borderRadius(9)
            .backgroundColor(item.completed ? '#E6EFE7' : (item.available ? '#F4EBD9' : '#EFECE4'))
        }
        .width('100%')

        if (item.node.cost > 0) {
          Text(`消耗行动点 ${item.node.cost}`)
            .fontSize(Typo.tiny)
            .fontColor('#A29B8C')
            .margin({ top: 4 })
        }

        if (!item.completed && !item.available) {
          Text(item.reason)
            .fontSize(Typo.tiny)
            .fontColor('#A29B8C')
            .margin({ top: 4 })
            .maxLines(2)
        }
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .padding(14)
    .backgroundColor(Palette.card)
    .borderRadius(Metric.cardRadius)
    .margin({ left: Metric.pagePadding, right: Metric.pagePadding, bottom: 10 })
    .opacity(item.completed || item.available ? 1 : 0.72)
    .onClick(() => {
      this.openEvent(item);
    })
  }

  @Builder
  bottomBar() {
    Row() {
      Button('线索板')
        .layoutWeight(1)
        .height(46)
        .fontSize(Typo.body)
        .fontColor(Palette.navy)
        .backgroundColor('#EAE3D2')
        .borderRadius(23)
        .onClick(() => {
          router.pushUrl({ url: 'pages/ClueBoardPage' });
        })

      Blank().width(10)

      Button(this.state.phase >= Phase.Deduction ? '前往推理台' : '推理台未开启')
        .layoutWeight(1)
        .height(46)
        .fontSize(Typo.body)
        .fontColor(this.state.phase >= Phase.Deduction ? Palette.paper : '#8C8677')
        .backgroundColor(this.state.phase >= Phase.Deduction ? Palette.navy : '#DED8C8')
        .borderRadius(23)
        .onClick(() => {
          if (this.state.phase >= Phase.Deduction) {
            router.pushUrl({ url: 'pages/ClueBoardPage' });
          } else {
            this.toastText = '至少收集 4 条线索后，推理台才会开启';
          }
        })
    }
    .width('100%')
    .padding({ left: Metric.pagePadding, right: Metric.pagePadding, top: 10, bottom: 24 })
    .backgroundColor('#F2EDE1')
  }

  @Builder
  detailLayer() {
    Column() {
      Column() {
        Scroll() {
          Column() {
            Text('档案记录')
              .fontSize(Typo.tiny)
              .fontColor(Palette.accent)
              .letterSpacing(1)
            Blank().height(8)
            Text(this.detailTitle)
              .fontSize(Typo.section)
              .fontColor(Palette.ink)
              .fontWeight(FontWeight.Bold)
            Blank().height(10)
            Text(this.detailBody)
              .fontSize(Typo.body)
              .fontColor('#43413C')
              .lineHeight(24)

            if (this.replyText.length > 0) {
              Blank().height(14)
              Text(this.replyText)
                .fontSize(Typo.caption)
                .fontColor(Palette.ok)
                .lineHeight(20)
                .width('100%')
                .padding(14)
                .backgroundColor('#EDF2ED')
                .borderRadius(12)
            }

            Blank().height(16)
          }
          .width('100%')
          .alignItems(HorizontalAlign.Start)
        }
        .constraintSize({ maxHeight: 420 })
        .scrollBar(BarState.Off)

        if (!this.detailCompleted) {
          ForEach(this.detailChoices, (choice: ChoiceItem) => {
            Button(choice.text)
              .width('100%')
              .height(46)
              .fontSize(Typo.caption)
              .fontColor(Palette.ink)
              .backgroundColor('#F0EADB')
              .borderRadius(14)
              .margin({ top: 8 })
              .onClick(() => {
                this.pickChoice(choice);
              })
          }, (choice: ChoiceItem) => choice.id)
        }

        Button('关闭')
          .width('100%')
          .height(44)
          .fontSize(Typo.caption)
          .fontColor(Palette.muted)
          .backgroundColor(Color.Transparent)
          .margin({ top: 8 })
          .onClick(() => {
            this.showDetail = false;
            this.currentNode = null;
          })
      }
      .width('100%')
      .padding({ left: 20, right: 20, top: 20, bottom: 16 })
      .backgroundColor(Palette.paper)
      .borderRadius({ topLeft: 22, topRight: 22 })
      .transition(TransitionEffect.translate({ y: 260 }).combine(TransitionEffect.opacity(0)))
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.End)
    .backgroundColor('#66000000')
    .onClick(() => {
      this.showDetail = false;
      this.currentNode = null;
    })
  }
}
