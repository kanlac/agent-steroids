---
name: cjk-zip
description: 解压文件名含中文的 zip（常见于 Windows / 微信传来的压缩包），以及抢救截断的 zip。解压 zip 后文件名乱码、或要解压可能含中文名的 zip 时加载。
---

# 解压含中文文件名的 zip

- 不用 `unzip` / `ditto`：它们按 cp437 解码，中文名会乱。
- 用 Python `zipfile`：条目带 `0x7075`（Info-ZIP Unicode Path）扩展字段时取其中的 UTF-8 名，没有再按 GBK 解码原始名。
- 跳过 `__MACOSX/`；写出前检查路径不越出目标目录（zip-slip）。
- 截断的 zip 只能用 `zip -FF` 抢救已有条目，缺失部分救不回。
