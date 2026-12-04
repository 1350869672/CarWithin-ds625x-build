# CarWithin 1.0.10 + 无极 DS625X（PXC）修复 — 源码构建包

本目录是可以直接编译出 IPA 的完整源码。改动内容见 `../CarWithin-DS625X-改动说明.md`，
补丁原文 `../carwithin-ds625x.patch`（可用 `git apply` / `patch -p1` 打到干净源码上）。

已包含：
- 按 `carbit-20261204-223257.txt` 修好的 PXC 逐帧应答（一拉一回、无新帧重发上一帧、3 秒 10930 保活）
- 新增车型档位 **无极 DS625X**（800×480 / 28 FPS / 4 Mbps / 默认 192.168.13.1）
- `App/BundledIdentity/`：从你的 1.5.65c 安装包里提取的 MFi 身份（certificate.p7b / leaf.cer / private.x963），
  没这三件就无法做「本机 CarPlay」
- `TDSCarKit.xcodeproj`：重新生成过，已把上面的身份文件纳入资源

Bundle ID：`local.tds.carkit`（和你现在装的 1.5.65c 一致，可覆盖安装）
版本：1.0.10（构建号 106，比 1.5.65c 的 104 大，覆盖安装不会报降级）

---

## 路线 A：没有 Mac —— 用 GitHub Actions 出包（推荐，免费）

1. GitHub 新建一个 **Private** 仓库（必须私有：里面含 MFi 身份文件）。
2. 把本目录全部内容传上去（网页上传或 `git push`）。
3. 仓库 → **Actions** → 左侧 `build-ipa` → **Run workflow**。
4. 约 5~10 分钟后，跑完的任务页底部 **Artifacts** 下载 `CarWithin-ds625x-unsigned-ipa`。
5. Windows 上装：下载 **Sideloadly**（或爱思助手 / AltStore），把 IPA 拖进去，
   用你自己的 Apple ID 签一下 → 安装。Bundle ID 保持默认即可覆盖旧版。

> 说明：这是未签名包，必须自签；免费 Apple ID 签的有效期 7 天，付费开发者账号 1 年。

## 路线 B：有 Mac

```bash
cd 本目录
bash build-unsigned-ipa.sh
# 产物 CarWithin-1.0.10-106-ds625x-unsigned.ipa
```

需要 Xcode 15+（iOS 18 SDK），最低部署目标 iOS 16.0。

---

## 装好后怎么用

设置 → 连接与输出 → **当前输出** 选「无极 DS625X（实验）」→ 输出设置里仪表 IP 填 `192.168.13.1`
（iPhone 先加入仪表热点 `ap…`，并在仪表上打开手机互联/投屏页）→ 回首页「启动本机 CarPlay」。

判据：日志出现「仪表要求 800×480…」→「仪表要求开流」→ 持续「正在投屏 · 800×480 · H.264」
且不再每 60 秒断一次，就是修好了。

## 已知边界

- 本包基于公开主线 **1.0.10**，你手上 1.5.65c 私有分支多出来的车型档（首驱、无极 DS800X、春风 700MT、
  凯越多款等）不在其中。要两者兼得：把 `carwithin-ds625x.patch` 的三处改动移植到 1.5.65c 源码再编。
- 不改代码的临时验证：先用已有的「无极 DS800X / RR500S」档、IP 填 `192.168.13.1` 试连，
  能出画就说明只差“逐帧一拉一回”这一处。

---

## 用巨魔（TrollStore）装

这个包是**未签名 IPA**，正好符合巨魔的用法，不需要 Apple ID 签名：

1. 把 CarWithin-*.ipa 传到 iPhone（AirDrop / 文件 App / 局域网）
2. 在「文件」里点这个 ipa → 共享 → **TrollStore** → Install
   （或直接打开 TrollStore → 右下角 + → 选这个 ipa）
3. 因为 Bundle ID 还是 local.tds.carkit，会**覆盖**你现在的 1.5.65c，桌面数据和配对记录保留

## 一键出包（Windows）

本目录里的 生成IPA.cmd：双击后
- 装了 GitHub CLI 且已登录 → 自动建私有仓库、跑 Actions、把 ipa 下到桌面
- 没装 → 打印网页版 5 步操作，并自动打开建仓库页面

> 为什么不能在本机直接编：iOS App 只能用 Apple 的 macOS + Xcode 工具链编译，
> Windows/Linux 上没有 iOS SDK 和 swiftc 的 iOS 目标运行时。所以编译这一步交给
> Actions 的 macOS 机器（免费），其余全自动。
