# 上游标注 / Upstream Notice

本内核包是**派生构建**，不是任何上游项目的官方发布。以下按组件标注来源、版本与许可证。

## 1. 内核源码

| 项 | 值 |
| --- | --- |
| 仓库 | https://github.com/cctv18/android_kernel_common_oneplus_sm8750 |
| 分支 | `oneplus/sm8750_b_16.0.0_oneplus_13_6.6.118` |
| 基线 | Linux 6.6.118 / Android GKI `android15-8` / 4K 页 |
| 许可证 | GPL-2.0-only（Linux 内核） |
| 说明 | 由 cctv18 维护的 OPPO/OnePlus/realme SM8750 OKI 源码 |

## 2. 构建流程

| 项 | 值 |
| --- | --- |
| 工作流仓库 | https://github.com/biuini/sm8750-kbuild（cctv18 工作流的 fork） |
| 使用工作流 | `.github/workflows/fastbuild_6.6.118-trio.yml`（本仓库新增） |
| 工具链 | AOSP clang r510928（Android 11368308，+pgo/+bolt/+lto/+mlgo） |
| 构建 | GitHub Actions `ubuntu-24.04`，`make LLVM=1 ARCH=arm64 ... Image` |

## 3. Root / 隐藏

| 组件 | 来源 | 版本 | 许可证 |
| --- | --- | --- | --- |
| BakaSU（KernelSU 分支） | https://github.com/Baka-SU/BakaSU | `v4.2.0-rc3-81-gd5e9e025`（uapi 6） | GPL-3.0 |
| SUSFS | https://github.com/cctv18/susfs4oki（`oki-android15-6.6`） | 随 cctv18 补丁集 | GPL-3.0 |

## 4. 内核补丁 / 特性来源

| 特性 | 来源 | 备注 |
| --- | --- | --- |
| ADIOS I/O 调度器 | cctv18 源码/补丁集 | 默认 I/O 调度器 |
| Baseband Guard（BBG） | https://github.com/cctv18/Baseband-guard | 基带保护 |
| IPset / 网络增强 | cctv18 工作流 `better_net` | 内核配置 |
| lz4 1.10.0 + zstd 1.5.7 | cctv18 `zram_patch/` | 压缩库 |
| Droidspace 支持 | cctv18 `droidspaces_patch/`（`fix_sysvipc_kabi_6_7_8`、`ntsync_*`） | 命名空间/SYSVIPC/NTSYNC；会动 KABI，属实验性 |
| BBR 拥塞控制（v1） | Linux 上游 | 未被设为默认（默认仍 cubic） |
| BBRv3（尝试） | https://github.com/sirlucjan/kernel-patches `6.10/bbr3-patches` | **本构建未应用**：6.10 补丁无法回移到 6.6，构建日志中 `BBR3_SKIPPED` |

## 5. AnyKernel3

| 项 | 值 |
| --- | --- |
| 上游 | https://github.com/osm0sis/AnyKernel3（cctv18 fork 打包） |
| 许可证 | 见包内 `LICENSE` |

## 6. 本构建的本地修改（相对上游工作流）

1. 新增工作流 `fastbuild_6.6.118-trio.yml`（复制自 `fastbuild_6.6.118.yml`）；
2. 默认开启 `droidspaces_enable=standard`、`bbr_enable=true`；
3. 追加 `CONFIG_NET_SCH_DEFAULT=y` + `CONFIG_DEFAULT_FQ_CODEL=y`，把默认 qdisc 设为 **fq_codel**；
4. 尝试回移 BBRv3（6.10 → 6.6），**失败已回退**，内核保持 BBR v1；
5. 打包时删除 `kpn.zip` / `zram.zip`，不自动安装额外模块；
6. 在 zip 内加入本文件与 `README.md`；
7. 本包未修改内核版本串（保持 `6.6.118-android15-8-g29d86c5fc9dd-abogki428889875-4k`），以保证 vendor 模块 vermagic 匹配。

## 7. 免责

本项目为个人派生构建，与 OPPO/OnePlus/realme、BakaSU、cctv18 均无隶属关系。
所有上游代码版权归其各自作者所有，按各自许可证分发。刷机风险自负。