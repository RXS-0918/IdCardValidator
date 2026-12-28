# IdCardValidator · 身份证号码校验器

一个离线 Android 应用：校验 18 位居民身份证号码的格式、省级地区码、出生日期和第 18 位校验码，支持 15 位旧号自动升位；**只记录校验通过的号码**，记录仅保存在本机。

## 功能

- 18 位身份证校验：长度/字符格式、省级地区码、出生日期、GB 11643-1999 校验码
- 自动解析：出生日期、性别、年龄、省级地区
- 15 位旧号自动升位为 18 位
- 校验码加权计算明细
- 校验记录：**仅保存校验通过的号码**，支持打码/显示完整、点击重新校验、单条删除、一键清空
- 完全离线：不申请网络权限，无任何第三方 SDK
- 极简 WebView 壳，核心功能在 `app/src/main/assets/index.html`

## 下载 APK

每次推送代码后 GitHub Actions 会自动构建：

1. 打开本仓库的 **Actions** → **Build APK** → 最新一次运行
2. 在页面底部 **Artifacts** 下载 `IdCardValidator-APK`
3. 解压后得到 `IdCardValidator-v1.0.0.apk`，安装即可

> CI 每次使用临时调试密钥签名；如果已安装旧构建，重新安装新构建前请先卸载旧版。

## 本地构建

需要 JDK 17、Android SDK（platform 34、build-tools 34.0.0）、Python 3 + Pillow：

```bash
python3 -m pip install pillow
ANDROID_SDK_ROOT=/path/to/android-sdk bash scripts/build.sh
```

产物位于 `dist/IdCardValidator-v1.0.0.apk`。

## 说明

- 校验依据 GB 11643-1999；地区码仅校验到省级，校验通过不代表号码真实属于某人。
- 记录保存在 WebView 本地存储中，卸载应用或清除应用数据后会一并删除。
