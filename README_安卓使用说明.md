# 《剑仙传》真三维仙侠游戏工程

这是一个真正的 Godot 4 三维游戏工程，而不是只有设计文档或几张角色图片。项目默认使用可旋转的第三人称透视镜头，角色、建筑、树木、战斗和地图均处于真实三维空间；同时保留经典仙侠斜俯视镜头，以及可以直接用手机浏览器打开的离线轻量试玩版本。

## 先立即试玩

解压后，直接用支持 HTML 文件的浏览器打开：

`web/剑仙传_立即试玩.html`

这个试玩版本不需要安装 Godot，也不依赖网络。左下角摇杆控制移动，右下角可以交谈、挥剑、发动剑冢共鸣；右上角可以进入地图布景模式。

注意：浏览器试玩版是独立的轻量预览，不等同于 Godot 的原生三维渲染效果。真正的三维模型和三维场景需要导入 Godot 工程查看。

## 在安卓手机上打开完整工程

1. 在 Godot 官网下载并安装 Godot 安卓编辑器：

   https://godotengine.org/download/android/

2. 解压这个压缩包，让手机文件管理器能够看到 `project.godot`。

3. 打开 Godot 安卓编辑器，授予文件访问权限。

4. 点击“导入 / Import”，找到本项目根目录里的 `project.godot`。

5. 打开项目后，首次导入图片和 GLB 模型可能需要一些时间。

6. 点击编辑器右上角的运行按钮，即可进入游戏。

7. 使用左下角摇杆移动，靠近 NPC 后点击“交谈”，靠近邪影后点击“挥剑”。

8. 点击右上角“地图布景”，选择桃花树、竹林、石灯、民居或者剑碑，再点击地图地面放置。

9. 在画面右侧拖动，可以自由旋转第三人称三维镜头；点击“切换 3D 视角”，可以在第三人称和经典斜俯视之间切换。

## 在安卓手机上导出 APK

Godot 安卓编辑器可以编辑项目。若需要使用 Gradle 在手机上直接构建 APK/AAB，还应安装官方配套工具 Godot Android Build Environment，简称 GABE：

https://github.com/godotengine/android-editor-buildenv-app/releases/latest

完成安装后，在 Godot 中配置安卓导出模板和应用标识，再执行 Android 导出。首次安装导出模板、构建依赖可能需要联网。

这个压缩包交付的是可编辑游戏工程，不包含已经签名的 APK，也不附带 Godot 编辑器、GABE、安卓 SDK 或导出模板。

## 电脑键盘操作

- W、A、S、D 或方向键：移动。
- E：与附近 NPC 对话。
- J 或空格：普通挥剑。
- K：剑冢共鸣。
- V：切换第三人称与经典斜俯视镜头。
- 按住鼠标右键拖动：旋转三维镜头。
- 鼠标滚轮：拉近或拉远第三人称镜头。

## 第一章任务链

1. 前往渊边渔村找到阿棠。
2. 击退三只噬渊邪影。
3. 返回石桥与谢云昭交谈。
4. 前往云梦剑宗找到觉明真人。

发动“共鸣”会提升攻击范围与伤害，但会消耗阿棠的剑魂，并提高噬心值。这是《剑仙传》的核心机制。

## 文件结构

```text
project.godot                    Godot 工程入口
scenes/Main.tscn                 游戏主场景
scripts/Main.gd                  主场景、任务交互和战斗调度
scripts/GameState.gd             人物属性、剧情进度和自动存档
scripts/WorldBuilder.gd          三维地图、建筑、桃花树和地图布景
scripts/PlayerController.gd      沈惊鸿移动、动画、攻击
scripts/EnemyController.gd       怪物追击和受击
scripts/GameUI.gd                移动端界面、剧情对话和编辑工具
scripts/VirtualJoystick.gd       手机虚拟摇杆
addons/xianxia_builder/          Godot 仙侠编辑器扩展
assets/models/shen_jinghong.glb  沈惊鸿真实三维网格与三组动作
assets/portraits/                六位角色立绘
data/characters.json             角色名字、位置、阵营、立绘配置
data/story_chapter_01.json       第一章剧情、对话和任务配置
data/world_config.json           地图区域、出生点、怪物点配置
web/剑仙传_立即试玩.html          不需要安装引擎的离线试玩版
web/Shen_Jinghong_3D_Viewer.html 可旋转的沈惊鸿真实三维模型展示
```

## 如何继续制作其他仙侠游戏

修改 `data/characters.json` 可以替换人物身份和站位；修改 `data/story_chapter_01.json` 可以替换剧情对话、章节和任务；修改 `data/world_config.json` 可以调整出生点、地图分区、敌人刷新位置。

Godot 编辑器右侧的“仙侠制作器”面板还提供角色出生点、剧情交互点、NPC 站位、怪物刷新点、地图传送点和任务目标点的快捷添加功能。

## 当前限制

这是第一版可扩展的真三维仙侠游戏工程，不是已经完成商业级建模、美术和全部章节的正式游戏。NPC 在 Godot 场景中使用简化人物模型，沈惊鸿使用已生成的 GLB 角色原型；后续可以逐步替换为更精细的人物和环境资源。浏览器离线小游戏仍为轻量二维预览，完整第三人称三维效果以 Godot 游戏工程为准。
