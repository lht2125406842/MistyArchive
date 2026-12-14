"""生成应用图标与报告配图（架构图 / 状态机图 / 数据模型图）。

运行方式：python tools/make_assets.py
输出：
  AppScope/resources/base/media/app_icon.png
  entry/src/main/resources/base/media/app_icon.png
  docs/images/architecture.png
  docs/images/state_machine.png
  docs/images/data_model.png
"""
import os
from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
INK = (27, 31, 39)
NAVY = (43, 58, 85)
PAPER = (245, 241, 230)
GOLD = (176, 138, 62)
MUTED = (122, 116, 104)
DANGER = (156, 59, 51)
OK = (62, 107, 79)


def rounded(draw, box, radius, fill=None, outline=None, width=1):
    draw.rounded_rectangle(box, radius=radius, fill=fill, outline=outline, width=width)


def font(size, bold=False):
    candidates = [
        r"C:\Windows\Fonts\msyhbd.ttc" if bold else r"C:\Windows\Fonts\msyh.ttc",
        r"C:\Windows\Fonts\simhei.ttf",
        r"C:\Windows\Fonts\simsun.ttc",
    ]
    for path in candidates:
        if os.path.exists(path):
            return ImageFont.truetype(path, size)
    return ImageFont.load_default()


def make_icon():
    for path in (os.path.join(ROOT, "AppScope", "resources", "base", "media"),
                 os.path.join(ROOT, "entry", "src", "main", "resources", "base", "media")):
        os.makedirs(path, exist_ok=True)
    size = 1024
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    rounded(d, (0, 0, size - 1, size - 1), 220, fill=INK)
    # 内层纸面
    rounded(d, (120, 120, size - 120, size - 120), 150, fill=NAVY)
    # 放大镜
    d.ellipse((330, 300, 690, 660), outline=GOLD, width=34)
    d.ellipse((400, 370, 620, 590), outline=(232, 220, 194), width=10)
    d.line((660, 630, 800, 770), fill=GOLD, width=38)
    # 三条线索横线
    for i, y in enumerate((300, 330, 360)):
        d.line((210, y, 330, y), fill=(232, 220, 194), width=8)
    img.save(os.path.join(ROOT, "AppScope", "resources", "base", "media", "app_icon.png"))
    img.save(os.path.join(ROOT, "entry", "src", "main", "resources", "base", "media", "app_icon.png"))
    print("icon ok")


def canvas(w, h, bg=PAPER):
    img = Image.new("RGB", (w, h), bg)
    return img, ImageDraw.Draw(img)


def box(d, xy, title, lines, fill=(255, 255, 255), border=GOLD, tfont=None, bfont=None):
    rounded(d, xy, 18, fill=fill, outline=border, width=2)
    x0, y0, x1, y1 = xy
    d.text((x0 + 18, y0 + 14), title, fill=NAVY, font=tfont or font(26, True))
    yy = y0 + 14 + 40
    for line in lines:
        d.text((x0 + 18, yy), line, fill=(67, 65, 60), font=bfont or font(20))
        yy += 30


def arrow(d, start, end, color=GOLD, width=4):
    d.line((start, end), fill=color, width=width)
    # 简易箭头
    ex, ey = end
    sx, sy = start
    d.polygon([(ex, ey), (ex - 12, ey - 6), (ex - 12, ey + 6)], fill=color)


def make_architecture():
    W, H = 1600, 1000
    img, d = canvas(W, H)
    d.text((60, 40), "图 1  应用分层架构", fill=NAVY, font=font(30, True))
    box(d, (60, 100, 1540, 230), "表现层（ArkUI 页面）",
        ["Index 主菜单  ·  InvestigationPage 场景勘察  ·  ClueBoardPage 线索板与推理",
         "VerdictPage 最终判断  ·  EndingPage 结局  ·  ArchivePage 存档管理"], fill=(250, 247, 240))
    box(d, (60, 270, 1540, 380), "会话层（GameSession）",
        ["内存态唯一副本  ·  任何变更立即写盘  ·  页面之间不直接传参"], fill=(250, 247, 240))
    box(d, (60, 420, 760, 620), "领域层（GameEngine）",
        ["accessEvent 前置校验", "applyEvent 状态迁移", "checkHypothesis 条件判定",
         "decide 结局分流"], fill=(255, 255, 255))
    box(d, (840, 420, 1540, 620), "数据层（StoryData）",
        ["5 个场景 / 14 个事件节点", "6 条线索 / 3 组假设",
         "3 名嫌疑人 / 2 个结局"], fill=(255, 255, 255))
    box(d, (60, 660, 760, 830), "持久层（SaveService）",
        ["Preferences 自动存档", "3 个手动方案槽", "损坏存档回退首局"], fill=(255, 255, 255))
    box(d, (840, 660, 1540, 830), "测试层（Hypium）",
        ["13 条单元测试", "正常 / 边界 / 异常三类覆盖",
         "引擎不依赖 UI，可直接跑"], fill=(255, 255, 255))
    arrow(d, (800, 350), (800, 420))
    arrow(d, (800, 620), (800, 660))
    arrow(d, (760, 520), (840, 520))
    img.save(os.path.join(ROOT, "docs", "images", "architecture.png"))
    print("arch ok")


def make_state_machine():
    W, H = 1600, 760
    img, d = canvas(W, H)
    d.text((60, 36), "图 2  调查阶段状态机", fill=NAVY, font=font(30, True))
    names = ["接案 Intake", "勘察 Survey", "推理 Deduction", "结案 Verdict", "已结案 Closed"]
    xs = [80, 380, 680, 980, 1280]
    for x, name in zip(xs, names):
        rounded(d, (x, 220, x + 230, 330), 20, fill=(255, 255, 255), outline=GOLD, width=2)
        d.text((x + 24, 258), name, fill=NAVY, font=font(24, True))
    for i in range(4):
        arrow(d, (xs[i] + 232, 275), (xs[i + 1] - 6, 275))
    d.text((250, 360), "完成 e01", fill=MUTED, font=font(18))
    d.text((540, 360), "线索 ≥ 4", fill=MUTED, font=font(18))
    d.text((830, 360), "假设 ≥ 3", fill=MUTED, font=font(18))
    d.text((1140, 360), "指认后写入结局", fill=MUTED, font=font(18))
    d.text((80, 470), "结局由「假设是否全部成立 + 指认对象」共同决定：", fill=(67, 65, 60), font=font(22))
    rounded(d, (80, 520, 760, 640), 16, fill=(237, 242, 237), outline=OK, width=2)
    d.text((100, 536), "结局 A · 迟到的证词（真）", fill=OK, font=font(22, True))
    d.text((100, 578), "条件：H1/H2/H3 全部成立，且指认周敬之", fill=(67, 65, 60), font=font(18))
    rounded(d, (800, 520, 1520, 640), 16, fill=(247, 235, 233), outline=DANGER, width=2)
    d.text((820, 536), "结局 B · 替罪的影子（误判）", fill=DANGER, font=font(22, True))
    d.text((820, 578), "条件：假设未齐 或 指认林小满 / 陈亦舟", fill=(67, 65, 60), font=font(18))
    img.save(os.path.join(ROOT, "docs", "images", "state_machine.png"))
    print("state ok")


def make_data_model():
    W, H = 1600, 900
    img, d = canvas(W, H)
    d.text((60, 36), "图 3  核心数据模型", fill=NAVY, font=font(30, True))
    box(d, (60, 110, 700, 460), "GameState（唯一持久化对象）",
        ["caseId / phase", "visitedScenes : string[]", "completedEvents : string[]",
         "clues : string[]", "verified : string[]", "flags / accused / ending",
         "actionPoints / updatedAt"], fill=(255, 255, 255))
    box(d, (760, 110, 1540, 300), "SceneNode / EventNode",
        ["场景：id、名称、副标题、环境描述",
         "事件：前置阶段、前置线索、前置事件、代价、给予线索、选项"], fill=(255, 255, 255))
    box(d, (760, 340, 1540, 500), "ClueItem / HypothesisItem",
        ["线索：编号、名称、来源场景、摘要、详情",
         "假设：所需线索集合、结论、失败提示"], fill=(255, 255, 255))
    box(d, (760, 540, 1540, 700), "SuspectItem / EndingItem",
        ["嫌疑人：姓名、身份、线索侧写",
         "结局：编号、标题、类型（true / false）、叙述"], fill=(255, 255, 255))
    box(d, (60, 540, 700, 700), "SlotInfo（存档槽元信息）",
        ["index / occupied / label", "clues / progress / updatedAt"], fill=(255, 255, 255))
    arrow(d, (700, 405), (760, 300), color=NAVY)
    arrow(d, (700, 500), (760, 420), color=NAVY)
    arrow(d, (700, 600), (760, 620), color=NAVY)
    d.text((60, 760), "说明：GameState 只保存编号与计数值，剧情文本始终由 StoryData 提供，"
                      "因此存档体积小、版本升级时不必迁移正文。", fill=(67, 65, 60), font=font(20))
    img.save(os.path.join(ROOT, "docs", "images", "data_model.png"))
    print("model ok")


if __name__ == "__main__":
    os.makedirs(os.path.join(ROOT, "docs", "images"), exist_ok=True)
    make_icon()
    make_architecture()
    make_state_machine()
    make_data_model()
