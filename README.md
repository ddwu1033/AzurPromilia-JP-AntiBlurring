# Azur Promilia JP — 反虚化补丁

非官方资源补丁。替换 `default_package` 中的一组 sub-bundle，关闭相机的 depth of field（虚化）效果。
只修改本地资源包与清单，不触及可执行文件、脚本或网络协议。

补丁与 `PackageVersion 3219598` 的资源清单绑定：安装器会校验 manifest 的 SHA-256
与补丁包哈希，不匹配即拒绝执行。

## 环境

- Windows + 系统自带 Windows PowerShell 5.1
- 游戏已完全退出
- 日服客户端的资源清单为 `0release_default_package_3219598.bytes`

## 使用

运行 `AzurPromilia-JP-AntiBlur.bat`：

```
[1] 安装 / 更新
[2] 还原原文件
[3] 状态
[0] 退出
```

安装目录自动探测；失败时可手动输入，或设置环境变量 `AZUPRO_GAME_ROOT`。
首次写入前，原文件备份到程序目录下的 `backup\`（与 `patch\` 同级）。安装/还原需要重写约 55 MB 的清单并校验资源包，可能需要几秒到几十秒，请等待窗口提示完成，不要中途关闭。

## 技术细节

### 资源布局

- `StreamingAssets\.res\default_package\*.r`：builtin bundle。
- `.res\default_package\BundleFiles\*.r`：`DefaultCacheFileSystem` 的下载缓存。
- 每个 `.r` 是多个 UnityFS archive 首尾相接：offset 0 为签名 `UnityFS\0`，`+8` 为
  archive version，`+24` 为 big-endian `int64` archive size；下一个 archive 从
  `offset + size` 开始，直至文件末尾。因此子包在 `.r` 内的偏移等于前面所有 archive
  size 的累加。

### YooAsset manifest

`0release_default_package_3219598.bytes`（55,588,078 字节）：

- header：magic `OOY\0`、manifest `FileVersion` `2.3.1`、`BuildPipeline`
  `ScriptableBuildPipeline`、package name `default_package`、`PackageVersion` `3219598`、
  构建时间。
- **pack record（48 字节/条）**：

  | offset | type | 含义 |
  | --- | --- | --- |
  | +0 | int64 | 整包大小 |
  | +8 | uint32 | bundle id（客户端使用，补丁不修改） |
  | +12 | uint32 | 整包 CRC32 |
  | +16 | 16 B | 本地不参与校验，保持原值 |
  | +32 | 16 B | 同上 |

- **sub-bundle record（56 字节/条）**：

  | offset | type | 含义 |
  | --- | --- | --- |
  | +0 | int64 | 子包大小 |
  | +8 | uint32 | 子包 CRC32 |
  | +12 | uint32 | 子包 id |
  | +16 | uint32 | count（保持原值） |
  | +20 | uint32 | group id |
  | +32 | uint32 | 所属 pack id |
  | +36 | uint32 | 子包在 `.r` 内的偏移 |
  | +48 | uint32 | 子包 id（重复） |
  | +52 | uint32 | flags |

- 同名 `.hash`：32 个 ASCII 十六进制字符，内容为 `.bytes` 的 MD5。加载前先校验它，
  否则 manifest 会被判为损坏。
- 改动任何子包大小都必须同时重写 pack record 与 sub-bundle table；只改前者会让客户端
  按旧偏移切片，报 `Unable to read header from archive file`。

### Launcher manifest

`manifest.json` 的 `files[]` 每项为 `{ path, hash, size, vc }`：

- `vc = Base64(MD5(values.join(";")))`；顶层用 `name;version;basis`，条目用 `path;hash;size`。
- launcher 在启动游戏前只比较文件大小，并且会用 `version`/`basis` 去服务器重新拉取正式
  清单；本地 `files` 仅在服务器请求失败或 `version`/`basis` 为空时使用。
- 安装器更新受影响条目的 `size` 并重算 `vc`，同时清空 `version`/`basis`，使 launcher
  回退到本地清单。

### 安装流程

1. 校验目标 manifest 的 SHA-256 与补丁文件哈希；
2. 备份原包、manifest、`.hash`、`manifest.json`；
3. 以原 manifest 副本为底：改写 pack record，并遍历补丁后的 `.r` 重写对应
   sub-bundle record 的 size / CRC32 / offset；
4. 重算 `.hash`；
5. 所有写入先暂存、逐个校验，失败回滚；
6. 复核最终 manifest 的 SHA-256。

## 免责声明

1. **非官方**：本项目由玩家个人制作，与游戏开发商、发行商及其关联方无任何关系，
   未获授权或认可。
2. **风险自负**：修改游戏文件可能违反用户协议或服务条款，存在账号受限、封禁的
   风险；也可能导致游戏无法启动、黑屏、资源异常。作者不承担由此产生的任何直接
   或间接损失。
3. **无担保**：本补丁按“现状”提供，不保证正确、完整或适用于任何环境。**游戏更新
   可能随时使补丁失效或引发异常，作者不保证持续有效，也没有义务跟进更新。**
4. **无作弊功能**：仅修改本地视觉资源，不修改服务端，不提供破解、绕过检测或影响
   其他玩家的功能。
5. **版权**：补丁内的二进制资源为修改后的游戏资源，版权归原权利人所有。本项目仅供
   个人学习、研究与技术交流，**禁止商业使用、售卖或再分发**。权利人如有异议，
   将立即删除相关内容。
6. **备份**：安装前请自行确认备份可用；因未备份或删除备份导致无法还原的，作者不
   承担责任。
7. **支持正版**：请通过官方渠道获取并游玩游戏。
## License

- 脚本、文档：MIT（见 `LICENSE`）。
- `patch/` 下的二进制资源：不属于 MIT 授权范围，版权归原权利人所有，仅随补丁按原样分发。
- 项目整体仍受游戏最终用户许可协议（EULA）约束。
