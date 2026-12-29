# 龙珠主角团办公室 iOS App

SwiftUI 原生 App：成员两列卡片（杨间、路明非、比克、方源、王姗姗、布尔玛、叶真），点成员派活，任务本地保存，任务板可按状态筛选、改状态、左滑删除。

- 最低系统：iOS 17
- Bundle ID：`com.longzhu.office`
- 数据存在手机本地（UserDefaults），不联网

## 用 GitHub Actions 打包未签名 IPA

本地是 Linux，没有 Xcode，所以用 GitHub 免费的 Mac 云机器打包：

1. 在 GitHub 新建一个仓库（Public 或 Private 都行，免费额度够用）。
2. 把本工程所有文件（含隐藏目录 `.github`）上传到仓库根目录。注意 `.github/workflows/build-ipa.yml` 必须在根目录下。
3. 打开仓库的 **Actions** 页，点 **Build Unsigned IPA** → **Run workflow**（push 到 main 也会自动跑）。
4. 等几分钟跑完，点进那次运行记录，页面底部 **Artifacts** 里下载 `LongzhuOffice-ipa`，解压得到 `LongzhuOffice.ipa`。

这是**未签名** IPA，不能直接装，需要侧载工具用你自己的 Apple ID 重新签名。

## 用 AltStore 侧载到 iPhone

1. 电脑（Windows/Mac）装 AltServer，手机装 AltStore，按官网 https://altstore.io 的步骤配对（需要数据线连一次，同一 WiFi）。
2. AltStore 里登录你的 Apple ID（免费账号即可）。
3. 把 `LongzhuOffice.ipa` 传到手机（隔空投送/微信文件/网盘都行），在 AltStore「My Apps」左上角 `+` 选择这个 IPA 安装。
4. 免费 Apple ID 签的 App **7 天过期**，到期前 AltStore 连着电脑/WiFi 会自动续签；过期了重新装一次即可，任务数据一般还在。
5. 免费账号同时最多侧载 3 个 App。

## 有 Mac 时本地跑

双击 `LongzhuOffice.xcodeproj` 用 Xcode 打开，选你的 iPhone 或模拟器直接 Run。
