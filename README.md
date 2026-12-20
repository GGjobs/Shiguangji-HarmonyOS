# 食光记

HarmonyOS 手机端食材管理与配菜应用。基于 Stage、ArkTS、ArkUI。目标与最低版本均为 HarmonyOS 6.0.0（API 20）。

## 打开工程

1. 用 DevEco Studio 打开含有 build-profile.json5 的根目录，等待同步结束。
2. 选择 entry 和 Phone 模拟器，点击 Run。验证设备为 Pura X View（HarmonyOS 6.0.2，API 22）。
3. 首页内置 12 道菜谱，无需账号、密钥或单独启动后端。在线灵感需要能访问 api.github.com 的网络。

本机实际构建使用 DevEco Studio 26.0.0.821 和内置 SDK 26。开发工具的编译 SDK 与 HAP 声明的最低、目标版本分开记录。模拟器可安装调试用的 unsigned HAP，真机发布需要另行配置签名。不要提交证书、口令或本机配置。

在已配置 ohpm、hvigorw、Java 和 DEVECO_SDK_HOME 的 DevEco 终端可运行

```sh
ohpm install
hvigorw assembleHap --mode module -p module=entry@default -p product=default -p buildMode=debug
node tests/kitchen.mjs
```

纯业务测试使用 Node 24。它直接读取 Kitchen.ets，用 Node 的类型剥离功能运行 12 个断言，不需要下载测试库。

## 演示流程

1. 在发现页选择快手菜。切换到冰箱，添加鸡蛋，填入数量和距到期天数。
2. 通过冰箱配菜打开洋葱炒鸡蛋。收藏后，将缺少的洋葱加入清单，重复点击验证去重。
3. 勾选已购的洋葱，点击入库，核对数量和到期天数。回冰箱查看匹配度从 50% 变为 100%。
4. 在我的页面切换列表密度。从发现页进入在线灵感并换一批。重启应用核对库存、收藏与偏好。

## 实现边界

- pages/Index.ets 管理四个主栏目和 Navigation 目的页。菜谱通过数字 ID 选取，食材通过记录 ID 编辑。components 复用标题和菜谱卡片，common 管理配色。
- model/Kitchen.ets 按本地日历日计算保质期。今天到期仍参与推荐，过期排除。匹配只计算主料种类，数量与调味料由用户核对。剩余 0 至 3 天计为临期。西红柿和马铃薯分别归一为番茄和土豆。
- repository/Storage.ets 用 Preferences 分段写入 JSON，保存后调用 flush。面向单用户小规模库存。清除应用数据或卸载会清空记录。
- service/Online.ets 通过 NetworkKit 读取 HowToCook 的公开目录，筛选并抽取 12 个菜名。服务限流、超时或解析失败时显示重试按钮和上次缓存。完整步骤仅在本地菜谱中提供。权限仅声明 ohos.permission.INTERNET。
- 配图及数据来源见 [CREDITS.md](CREDITS.md)。本机录屏、报告、构建输出及临时依赖不纳入源代码。
