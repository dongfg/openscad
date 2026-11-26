# 树莓派 3B 与 3.5 寸 TFT 外壳

适用于树莓派 3B 和 3.5TFT-03-SPI-16P-8P-ST7796 屏幕模组。上盖的四根一体定位柱插入屏幕 PCB 的安装孔，正面开窗露出整圈黑边。上下壳通过两侧卡扣连接。底壳带树莓派安装柱、接口开口和蜂鸣器出声孔。

![上盖与屏幕、底壳与树莓派的分解装配预览](docs/assembly-preview.png)

## 打印文件

- [上盖 STL](stl/rpi3b-case-lid.stl)
- [底壳 STL](stl/rpi3b-case-bottom.stl)

两个 STL 对应当前模型，单位为毫米，推荐成对使用。当前外宽为 71.15 mm，两块 PCB 之间的距离为 30 mm，底板到树莓派 PCB 背面为 9 mm。卡扣和屏幕定位柱的松紧需要用实物试装确认。

## 预览和重新导出

用 OpenSCAD 打开 [rpi3b.scad](rpi3b.scad)，按 **F5** 预览。**Assembly** 参数组里的 `explode` 控制分解距离，设为 `0` 可看合盖效果。`explode_layout` 可切换两组分解或四层分解，`hide_upper` 和 `hide_lower` 可单独隐藏一组。

单独导出时，把 `case_view` 设为 `lid` 或 `bottom`，按 **F6** 渲染后导出 STL。也可以在项目根目录运行以下命令。Windows 安装如果有 `openscad.com`，可用它替代命令里的 `openscad`。

```sh
openscad --export-format binstl -D 'case_view="lid"' -o stl/rpi3b-case-lid.stl rpi3b.scad
openscad --export-format binstl -D 'case_view="bottom"' -o stl/rpi3b-case-bottom.stl rpi3b.scad
```

[tft35_st7796.scad](tft35_st7796.scad) 是独立屏幕模型，[rpi3b.json](rpi3b.json) 保存 OpenSCAD 参数预设。仓库中的 `stl/` 只跟踪当前一对打印文件，预览图放在 `docs/`。

## 树莓派模型来源

[`library/`](library/) 收录 Niccolò Rigacci 的 [openscad-rpi-library](https://github.com/RigacciOrg/openscad-rpi-library) 中用到的 `misc_boards.scad` 和 `misc_parts.scad`，基于上游提交 [`1279e70`](https://github.com/RigacciOrg/openscad-rpi-library/tree/1279e70)。这些文件随项目提交，打开模型时无需额外下载。

本项目在 `board_raspberrypi_3_model_b()` 中加了 `show_power_plug` 参数，使装配视图可以单独摆放 USB 供电插头。第三方模型保留原作者声明，按 [GNU GPL v3.0](library/LICENSE) 提供。
