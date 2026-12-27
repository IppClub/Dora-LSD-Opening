# LSD-Opening

《灵数奇缘》的 3D 实时渲染开场动画，使用 Dora SSR 制作。全片共 1996 帧，按每秒 30 帧播放，时长约 66.5 秒。

## 运行

使用内置 Cine3D 和 RenderBatch 的 Dora SSR 版本。将仓库放入 Dora 工作区，在引擎中打开 LSD-Opening 工程并运行 `init.lua`。请保留 `Native/` 目录及其相对路径。

## 工程结构

- `OpeningSequence.lua`、`Stage.lua` 和 `Timeline.lua` 负责播放、场景调度和分镜时间。
- `ShotCamera.lua`、`Light.lua` 和 `HUD.lua` 控制相机、灯光和画面叠加。
- `Native/` 包含场景、配乐、镜头数据、界面贴图和各图形后端的预编译着色器。

[角色模型工程](https://atomgit.com/ippclub/LSD-3D) 独立维护，运行开场动画无需另行下载。

本示例使用 Dora SSR 1.10.3 revision 12。收录自 [LSD-Opening 提交 4542f4e](https://atomgit.com/ippclub/LSD-Opening/commit/4542f4e820ecb5a3d2262dffd1c8b0dab67d9b2e)。

引擎对应提交为 [68d7c81124](https://github.com/IppClub/Dora-SSR/commit/68d7c81124b5d38b527359149feaef51d45b8660)。

## Running the demo

Open the LSD-Opening project in Dora SSR 1.10.3 revision 12 and run `init.lua`. The scene, music, HUD and shader programs are included. This snapshot uses [opening revision 4542f4e](https://atomgit.com/ippclub/LSD-Opening/commit/4542f4e820ecb5a3d2262dffd1c8b0dab67d9b2e) and [engine revision 68d7c81124](https://github.com/IppClub/Dora-SSR/commit/68d7c81124b5d38b527359149feaef51d45b8660).

## Dora SSR controls

Tap the center or press Space/A to pause. Side taps, arrows or D-pad change shots. Top left or R/X restarts, top right or H/Y shows help. J/K or shoulders step frames.

[Play](https://dora-ssr.net/play/?game=lsd-opening) · [Dora SSR](https://github.com/IppClub/Dora-SSR) · Open `init.lua` in the project root.
