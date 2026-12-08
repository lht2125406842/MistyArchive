import { router, promptAction } from '@kit.ArkUI';
import { GameSession } from '../viewmodel/GameSession';
import { SaveService, SlotInfo } from '../service/SaveService';
import { GameEngine } from '../engine/GameEngine';
import { GameState } from '../model/GameModels';
import { Palette, Typo, Metric } from '../common/Theme';

@Entry
@Component
struct ArchivePage {
  @State state: GameState = GameEngine.createInitialState();
  @State slots: SlotInfo[] = [];
  @State autoSummary: string = '—';
  @State resetConfirm: boolean = false;

  aboutToAppear(): void {
    this.refreshAll();
  }

  refreshAll(): void {
    this.state = GameSession.get();
    this.slots = SaveService.getInstance().listSlots();
    this.autoSummary = `「${GameEngine.phaseName(this.state.phase)}」阶段 · 线索 ${this.state.clues.length}/6 · 假设 ${this.state.verified.length}/3`;
  }

  saveTo(index: number): void {
    SaveService.getInstance().saveSlot(index, this.state);
    this.refreshAll();
    promptAction.showToast({ message: `已保存到方案槽 ${index + 1}` });
  }

  loadFrom(index: number): void {
    const restored: GameState | null = GameSession.restoreFromSlot(index);
    if (restored === null) {
      promptAction.showToast({ message: '该槽位没有可用存档' });
      return;
    }
    this.refreshAll();
    promptAction.showToast({ message: `已从方案槽 ${index + 1} 恢复` });
    router.pushUrl({ url: 'pages/InvestigationPage' });
  }

  deleteSlot(index: number): void {
    SaveService.getInstance().deleteSlot(index);
    this.refreshAll();
    promptAction.showToast({ message: `方案槽 ${index + 1} 已清空` });
  }

  doReset(): void {
    GameSession.reset();
    this.resetConfirm = false;
    this.refreshAll();
    promptAction.showToast({ message: '已重置全部存档' });
  }

  build() {
    Stack({ alignContent: Alignment.Center }) {
      Column() {
        this.header()

        Scroll() {
          Column() {
            Text('自动存档')
              .fontSize(Typo.section)
              .fontColor(Palette.ink)
              .fontWeight(FontWeight.Bold)
              .width('100%')
            Blank().height(8)

            Column() {
              Row() {
                Text('当前进度')
                  .fontSize(Typo.caption)
                  .fontColor(Palette.muted)
                Blank().layoutWeight(1)
                Text('随每次操作自动写入')
                  .fontSize(Typo.tiny)
                  .fontColor(Palette.ok)
              }
              .width('100%')
              Blank().height(8)
              Text(this.autoSummary)
                .fontSize(Typo.body)
                .fontColor(Palette.ink)
                .width('100%')
              Blank().height(6)
              Text('关闭应用进程后重新打开，会自动接续到这里。')
                .fontSize(Typo.tiny)
                .fontColor('#8C8677')
                .width('100%')
            }
            .width('100%')
            .padding(14)
            .alignItems(HorizontalAlign.Start)
            .backgroundColor('#FBF8EF')
            .borderRadius(14)
            .borderWidth(1)
            .borderColor(Palette.line)

            Blank().height(22)

            Text('方案槽（手动存档）')
              .fontSize(Typo.section)
              .fontColor(Palette.ink)
              .fontWeight(FontWeight.Bold)
              .width('100%')
            Blank().height(4)
            Text('三个槽位独立保存，可用于比较不同推理路径。')
              .fontSize(Typo.tiny)
              .fontColor(Palette.muted)
              .width('100%')
            Blank().height(10)

            ForEach(this.slots, (item: SlotInfo) => {
              this.slotCard(item)
            }, (item: SlotInfo) => `${item.index}_${item.occupied}`)

            Blank().height(10)

            Button('重置全部存档并重开')
              .width('100%')
              .height(46)
              .fontSize(Typo.caption)
              .fontColor(Palette.danger)
              .backgroundColor('#F7EBE9')
              .borderRadius(23)
              .onClick(() => {
                this.resetConfirm = true;
              })

            Blank().height(90)
          }
          .width('100%')
          .padding({ left: Metric.pagePadding, right: Metric.pagePadding, top: 16 })
          .alignItems(HorizontalAlign.Start)
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
        .edgeEffect(EdgeEffect.Spring)
      }
      .width('100%')
      .height('100%')
      .backgroundColor(Palette.paper)

      if (this.resetConfirm) {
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
        Text('存档与重开')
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
  slotCard(item: SlotInfo) {
    Column() {
      Row() {
        Text(item.label)
          .fontSize(Typo.body)
          .fontColor(Palette.ink)
          .fontWeight(FontWeight.Medium)
        Blank().layoutWeight(1)
        Text(item.occupied ? `进度 ${item.progress}%` : '空')
          .fontSize(Typo.tiny)
          .fontColor(item.occupied ? Palette.accent : '#A29B8C')
      }
      .width('100%')

      Blank().height(6)

      Text(item.occupied ? `线索 ${item.clues}/6 · ${this.formatTime(item.updatedAt)}` : '尚未保存任何进度')
        .fontSize(Typo.tiny)
        .fontColor('#8C8677')
        .width('100%')

      Blank().height(10)

      Row() {
        Button('保存到此槽')
          .layoutWeight(1)
          .height(38)
          .fontSize(Typo.tiny)
          .fontColor(Palette.paper)
          .backgroundColor(Palette.navy)
          .borderRadius(19)
          .onClick(() => {
            this.saveTo(item.index);
          })

        Blank().width(8)

        Button('读取')
          .layoutWeight(1)
          .height(38)
          .fontSize(Typo.tiny)
          .fontColor(item.occupied ? Palette.navy : '#A29B8C')
          .backgroundColor('#EAE3D2')
          .borderRadius(19)
          .enabled(item.occupied)
          .onClick(() => {
            this.loadFrom(item.index);
          })

        Blank().width(8)

        Button('清空')
          .width(64)
          .height(38)
          .fontSize(Typo.tiny)
          .fontColor(item.occupied ? Palette.danger : '#A29B8C')
          .backgroundColor('#F7EBE9')
          .borderRadius(19)
          .enabled(item.occupied)
          .onClick(() => {
            this.deleteSlot(item.index);
          })
      }
      .width('100%')
    }
    .width('100%')
    .padding(14)
    .backgroundColor(Palette.card)
    .borderRadius(14)
    .borderWidth(1)
    .borderColor(Palette.line)
    .margin({ bottom: 10 })
  }

  @Builder
  confirmLayer() {
    Column() {
      Column() {
        Text('确认重置')
          .fontSize(Typo.section)
          .fontColor(Palette.ink)
          .fontWeight(FontWeight.Bold)
        Blank().height(10)
        Text('自动存档与三个方案槽都会被清空，当前调查无法恢复。')
          .fontSize(Typo.body)
          .fontColor('#4A4740')
          .lineHeight(22)
        Blank().height(18)
        Row() {
          Button('取消')
            .layoutWeight(1)
            .height(44)
            .fontSize(Typo.body)
            .fontColor(Palette.muted)
            .backgroundColor('#EFEBE1')
            .borderRadius(22)
            .onClick(() => {
              this.resetConfirm = false;
            })
          Blank().width(10)
          Button('确认重置')
            .layoutWeight(1)
            .height(44)
            .fontSize(Typo.body)
            .fontColor(Palette.paper)
            .backgroundColor(Palette.danger)
            .borderRadius(22)
            .onClick(() => {
              this.doReset();
            })
        }
        .width('100%')
      }
      .padding(24)
      .width('86%')
      .backgroundColor(Palette.paper)
      .borderRadius(20)
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .backgroundColor('#99000000')
  }

  formatTime(stamp: number): string {
    if (stamp <= 0) {
      return '—';
    }
    const date: Date = new Date(stamp);
    const month: number = date.getMonth() + 1;
    const day: number = date.getDate();
    const hour: number = date.getHours();
    const minute: number = date.getMinutes();
    return `保存于 ${month} 月 ${day} 日 ${hour}:${minute < 10 ? '0' : ''}${minute}`;
  }
}
