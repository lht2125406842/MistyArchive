import { router } from '@kit.ArkUI';
import { promptAction } from '@kit.ArkUI';
import { GameSession } from '../viewmodel/GameSession';
import { GameEngine } from '../engine/GameEngine';
import { GameState, SuspectItem, ClueItem, CheckResult } from '../model/GameModels';
import { SUSPECTS } from '../data/StoryData';
import { Palette, Typo, Metric } from '../common/Theme';

@Entry
@Component
struct VerdictPage {
  @State state: GameState = GameEngine.createInitialState();
  @State selectedId: string = '';
  @State confirmVisible: boolean = false;
  @State evidenceCount: number = 0;
  @State evidenceTotal: number = 0;
  @State warnText: string = '';
  @State clueNames: string[] = [];

  aboutToAppear(): void {
    this.state = GameSession.get();
    this.evidenceCount = this.state.verified.length;
    this.evidenceTotal = 3;
    this.clueNames = this.state.clues.map((id: string) => {
      const clue: ClueItem | undefined = GameEngine.findClue(id);
      return clue === undefined ? id : clue.name;
    });
    const check: CheckResult = GameEngine.canDecide(this.state);
    this.warnText = check.pass && this.state.verified.length < 3 ? check.message : '';
  }

  choose(id: string): void {
    this.selectedId = id;
  }

  confirm(): void {
    if (this.selectedId.length === 0) {
      return;
    }
    const next: GameState = GameEngine.decide(this.state, this.selectedId);
    this.state = GameSession.commit(next);
    this.confirmVisible = false;
    router.pushUrl({ url: 'pages/EndingPage' });
  }

  build() {
    Stack({ alignContent: Alignment.Center }) {
      Column() {
        this.header()

        Scroll() {
          Column() {
            Text('最终判断')
              .fontSize(Typo.section)
              .fontColor(Palette.ink)
              .fontWeight(FontWeight.Bold)
              .width('100%')
            Blank().height(6)
            Text('线索板上的红线都指向同一个方向，但签字的人是你。指认之后不可撤回。')
              .fontSize(Typo.caption)
              .fontColor(Palette.muted)
              .lineHeight(20)
              .width('100%')

            Blank().height(14)

            Row() {
              Text(`已成立假设 ${this.evidenceCount}/${this.evidenceTotal}`)
                .fontSize(Typo.tiny)
                .fontColor(this.evidenceCount >= 3 ? Palette.ok : Palette.danger)
              Blank().layoutWeight(1)
              Text(`线索 ${this.state.clues.length}/6`)
                .fontSize(Typo.tiny)
                .fontColor(Palette.muted)
            }
            .width('100%')
            .padding(12)
            .backgroundColor('#FBF8EF')
            .borderRadius(12)
            .borderWidth(1)
            .borderColor(Palette.line)

            if (this.warnText.length > 0) {
              Blank().height(10)
              Text(this.warnText)
                .fontSize(Typo.tiny)
                .fontColor(Palette.danger)
                .lineHeight(19)
                .width('100%')
                .padding(12)
                .backgroundColor('#F7EBE9')
                .borderRadius(12)
            }

            Blank().height(18)

            ForEach(SUSPECTS, (item: SuspectItem) => {
              this.suspectCard(item)
            }, (item: SuspectItem) => item.id)

            Blank().height(16)

            Text('已收集线索')
              .fontSize(Typo.tiny)
              .fontColor(Palette.muted)
              .width('100%')
            Blank().height(8)
            Flex({ wrap: FlexWrap.Wrap }) {
              ForEach(this.clueNames, (name: string, index: number) => {
                Text(name)
                  .fontSize(Typo.tiny)
                  .fontColor(Palette.navy)
                  .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                  .borderRadius(8)
                  .backgroundColor('#EAE3D2')
                  .margin({ right: 6, bottom: 6 })
              }, (name: string, index: number) => `${index}_${name}`)
            }
            .width('100%')

            Blank().height(100)
          }
          .width('100%')
          .padding({ left: Metric.pagePadding, right: Metric.pagePadding })
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
        .edgeEffect(EdgeEffect.Spring)

        Column() {
          Button(this.selectedId.length === 0 ? '请先选择一名嫌疑人' : '提交指认结论')
            .width('100%')
            .height(48)
            .fontSize(Typo.body)
            .fontColor(this.selectedId.length === 0 ? '#8C8677' : Palette.paper)
            .backgroundColor(this.selectedId.length === 0 ? '#DED8C8' : Palette.navy)
            .borderRadius(24)
            .onClick(() => {
              if (this.selectedId.length === 0) {
                promptAction.showToast({ message: '请先选择一名嫌疑人' });
                return;
              }
              this.confirmVisible = true;
            })
        }
        .width('100%')
        .padding({ left: Metric.pagePadding, right: Metric.pagePadding, top: 10, bottom: 24 })
        .backgroundColor('#F2EDE1')
      }
      .width('100%')
      .height('100%')
      .backgroundColor(Palette.paper)

      if (this.confirmVisible) {
        this.confirmLayer()
      }
    }
    .width('100%')
    .height('100%')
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
        Text('结案报告')
          .fontSize(Typo.body)
          .fontColor(Palette.paper)
          .fontWeight(FontWeight.Medium)
          .layoutWeight(1)
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)
    }
    .padding({ left: Metric.pagePadding, right: Metric.pagePadding, top: 44, bottom: 16 })
    .backgroundColor(Palette.navy)
    .borderRadius({ bottomLeft: 24, bottomRight: 24 })
  }

  @Builder
  suspectCard(item: SuspectItem) {
    Column() {
      Row() {
        Text(item.name)
          .fontSize(Typo.body)
          .fontColor(Palette.ink)
          .fontWeight(FontWeight.Bold)
        Blank().width(8)
        Text(item.role)
          .fontSize(Typo.tiny)
          .fontColor(Palette.muted)
          .layoutWeight(1)
        Radio({ value: item.id, group: 'suspect' })
          .checked(this.selectedId === item.id)
          .onChange((checked: boolean) => {
            if (checked) {
              this.choose(item.id);
            }
          })
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)

      Blank().height(8)

      Text(item.profile)
        .fontSize(Typo.tiny)
        .fontColor('#5F5A50')
        .lineHeight(19)
        .width('100%')
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
    .padding(14)
    .backgroundColor(this.selectedId === item.id ? '#FBF6E9' : Palette.card)
    .borderRadius(14)
    .borderWidth(this.selectedId === item.id ? 1.5 : 1)
    .borderColor(this.selectedId === item.id ? Palette.accent : Palette.line)
    .margin({ bottom: 10 })
    .onClick(() => {
      this.choose(item.id);
    })
  }

  @Builder
  confirmLayer() {
    Column() {
      Column() {
        Text('确认指认')
          .fontSize(Typo.section)
          .fontColor(Palette.ink)
          .fontWeight(FontWeight.Bold)
        Blank().height(10)
        Text(`你将把「${this.selectedName()}」的名字写在结案报告上。\n这一步不可撤回，案件会立刻进入结局。`)
          .fontSize(Typo.body)
          .fontColor('#4A4740')
          .lineHeight(22)
        Blank().height(18)
        Row() {
          Button('再想想')
            .layoutWeight(1)
            .height(44)
            .fontSize(Typo.body)
            .fontColor(Palette.muted)
            .backgroundColor('#EFEBE1')
            .borderRadius(22)
            .onClick(() => {
              this.confirmVisible = false;
            })
          Blank().width(10)
          Button('确认指认')
            .layoutWeight(1)
            .height(44)
            .fontSize(Typo.body)
            .fontColor(Palette.paper)
            .backgroundColor(Palette.danger)
            .borderRadius(22)
            .onClick(() => {
              this.confirm();
            })
        }
        .width('100%')
      }
      .padding(24)
      .width('86%')
      .backgroundColor(Palette.paper)
      .borderRadius(20)
      .shadow({ radius: 24, color: '#66000000', offsetX: 0, offsetY: 8 })
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .backgroundColor('#99000000')
  }

  selectedName(): string {
    const item: SuspectItem | undefined = GameEngine.findSuspect(this.selectedId);
    return item === undefined ? '—' : item.name;
  }
}
