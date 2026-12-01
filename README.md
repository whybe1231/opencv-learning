# opencv-learning

个人 OpenCV 学习仓库。opencv 为 4.14.0 版本（官方 Windows 预编译版），语言 C++，IDE 为 Visual Studio 2022，平台 Windows x64。

仓库包含三部分内容：

- `OpencvWorld/` —— Visual Studio 练习工程（最小的 OpenCV 程序）
- `doc/` —— 学习手册与实测笔记
- `opencv-docs/` —— OpenCV 4.14.0 官方文档的离线镜像（教程与模块说明已中文化）

## 开发环境

| 项目 | 值 |
| --- | --- |
| OpenCV | 4.14.0 官方 Windows 预编译版，解压在 `E:\OpenCV\opencv\build` |
| 头文件 | `E:\OpenCV\opencv\build\include` |
| 导入库 | `E:\OpenCV\opencv\build\x64\vc16\lib`，Release 用 `opencv_world4140.lib`，Debug 用 `opencv_world4140d.lib` |
| 运行时 DLL | `E:\OpenCV\opencv\build\x64\vc16\bin\opencv_world4140.dll`（该目录已加入本机 `PATH`） |
| IDE / 工具集 | Visual Studio 2022（17.14），平台工具集 v143 |
| 源文件编码 | UTF-8 带 BOM |

## 目录结构

```text
opencv-learning/
├── .gitignore                               # Git 忽略规则
├── README.md                                # 本文件
├── doc/                                     # 学习手册与实测文档
│   ├── OpenCV学习手册.md                     # 12 周 C++ 零基础详解版（24 个实验，含环境搭建与附录）
│   └── imread-supported-image-formats.md    # cv::imread 支持的图片格式实测（OpenCV 4.14.0）
├── opencv-docs/                             # OpenCV 4.14.0 官方文档离线镜像
│   ├── README.md                            # 镜像说明、翻译范围、完成状态、如何查看英文原文
│   ├── origins/                             # 被翻译的 775 页英文原文备份（与 4.14.0/ 同结构）
│   └── 4.14.0/                              # 镜像本体（约 349 MB，随仓库入库），入口 index.html
└── OpencvWorld/                             # Visual Studio 解决方案目录
    ├── OpencvWorld.sln                      # 解决方案文件
    ├── OpencvWorld.vcxproj                  # 工程文件，OpenCV 头文件/库路径写在这里
    ├── OpencvWorld.vcxproj.filters          # 解决方案资源管理器的筛选器定义
    ├── OpencvWorld.vcxproj.user             # 用户个人设置（当前为空）
    ├── OpencvWorld.cpp                      # 唯一的源文件：读图 → 打印尺寸 → 显示 → 写出
    ├── out.png                              # 程序运行时 cv::imwrite 写出的图片
    ├── x64/Release/                         # 最终产物：OpencvWorld.exe、OpencvWorld.pdb
    └── OpencvWorld/x64/Release/             # 中间文件：.obj、.iobj、.ipdb、.log 等
```

`.vs/`（VS 缓存）和 `OpencvWorld.sdf`（IntelliSense 数据库）也存在于 `OpencvWorld/` 下，属于本机生成物，已被 `.gitignore` 忽略。

## 离线文档镜像

`opencv-docs/4.14.0/` 是 <https://docs.opencv.org/4.14.0/> 的完整镜像（13,845 个文件，保持原目录结构和相对链接），双击 `opencv-docs/4.14.0/index.html` 即可离线浏览，站内搜索可用。`doc/OpenCV学习手册.md` 也以它作为本地文档来源。

- **已中文化**：775 页教程与模块说明页（教程 382 + 模块组 282 + 其它说明 111），共 46,464 个文字块；代码、函数名、类名、签名一律保留英文。
- **保留英文**：class / struct / namespace / 目录等 API 参考页（约 5,200 页）和头文件页（约 1,100 页）。
- **英文原文**：被翻译的 775 页原版在 `opencv-docs/origins/` 下，路径与镜像一一对应，例如 `origins/d1/dfb/intro.html`。
- 镜像目录约 349 MB（连同 `origins/` 共约 383 MB），**已随仓库入库**，克隆或拉取后即可离线浏览，无需重新抓取；首次克隆体积较大，建议在网络良好时进行。

详细说明（完成状态、翻译规则、如何整站还原为英文）见 [opencv-docs/README.md](opencv-docs/README.md)。

## 构建与运行

### 方式一：Visual Studio（推荐）

1. 用 VS 2022 打开 `OpencvWorld/OpencvWorld.sln`。
2. 配置切换到 **Release / x64**。目前只有这一个配置写了 OpenCV 路径，其它三个配置会编译失败（见[工程配置说明](#工程配置说明)）。
3. 生成 → 生成解决方案（`Ctrl+Shift+B`），产物在 `OpencvWorld/x64/Release/OpencvWorld.exe`。
4. 调试 → 开始执行不调试（`Ctrl+F5`）。程序弹出 `demo` 窗口显示图片，按任意键关闭；同时在运行目录（VS 里默认是 `OpencvWorld/`）写出 `out.png`。

### 方式二：命令行（MSBuild）

在 VS 的开发者命令提示符中，于仓库根目录执行：

```bat
msbuild OpencvWorld\OpencvWorld.sln /p:Configuration=Release /p:Platform=x64
```

本机直接运行 `vcvars64.bat` 后编译会报 `C1083`（找不到 `float.h`），原因是 Windows SDK `10.0.26100.0` 安装不完整，绕过办法见 `doc/imread-supported-image-formats.md` 文末附录。VS 界面里编译不受影响。

### 运行前提

- **输入图片**：源码写死了 `E:/Learning/test.jpg`，换机器要先改路径。源码注释提示中文路径可能读取失败，建议用纯 ASCII 路径。
- **DLL**：运行时必须能找到 `opencv_world4140.dll`。本机 `E:\OpenCV\opencv\build\x64\vc16\bin` 已在 `PATH` 里；换机器时三选一：
   1. 把该目录加入 `PATH`；
   2. 把 DLL 复制到 `OpencvWorld.exe` 同目录；
   3. 在项目属性 → 配置属性 → 调试 → 环境 中填 `PATH=E:\OpenCV\opencv\build\x64\vc16\bin;%PATH%`。

## 工程配置说明

`OpencvWorld.vcxproj` 定义了 4 个配置，OpenCV 相关路径只写在 **Release|x64** 一个里：

| 配置 | 平台工具集 | OpenCV 路径 | 说明 |
| --- | --- | --- | --- |
| Release\|x64 | v143 | 已配置 | 可直接编译；`Optimization` 被设为 `Disabled` |
| Debug\|x64 | v143 | 未配置 | 找不到 `opencv2/opencv.hpp`，编译失败 |
| Release\|Win32 | v143 | 未配置 | 官方预编译包只有 x64，Win32 用不了 |
| Debug\|Win32 | v143 | 未配置 | 同上 |

Release|x64 当前写入的三项（项目属性里的对应位置）：

| 项目属性 | 值 |
| --- | --- |
| C/C++ → 常规 → 附加包含目录 | `E:\OpenCV\opencv\build\include` |
| 链接器 → 常规 → 附加库目录 | `E:\OpenCV\opencv\build\x64\vc16\lib` |
| 链接器 → 输入 → 附加依赖项 | `opencv_world4140.lib` |

要启用 Debug|x64：在对应配置里补上前两项，附加依赖项换成 `opencv_world4140d.lib`（Debug 必须用带 `d` 的库，与 `opencv_world4140d.dll` 配套，否则报运行库不匹配的链接错误）。

其它细节：

- `WindowsTargetPlatformVersion` 写的是 `8.1`，本机装有 8.1 SDK，可正常编译。
- 编译时会出几条 `warning C4819`，来自 OpenCV 的 `calib3d.hpp`、`imgcodecs.hpp`（代码页 936 无法表示文件里的某些字符），不影响结果。

## 示例程序：OpencvWorld.cpp

一个最小的 OpenCV 流程：读图 → 打印宽、高、通道数 → 显示窗口 → 另存为 PNG。完整源码：

```cpp
#include <opencv2/opencv.hpp>
#include <iostream>

int main() {
    cv::Mat img = cv::imread("E:/Learning/test.jpg");      // 注意：默认按 BGR 读入
    if (img.empty()) {                          // 永远判空
        std::cerr << "读取失败：检查路径（中文路径有坑，见附录B）\n";
        return 1;
    }
    std::cout << "cols=" << img.cols << " rows=" << img.rows
        << " channels=" << img.channels() << '\n';
    cv::imshow("demo", img);
    cv::imwrite("out.png", img);
    cv::waitKey(0);
    return 0;
}
```

要点：

- `#include <opencv2/opencv.hpp>` 会引入所有模块，配合链接 `opencv_world4140.lib` 即可，不用再单独指定模块。
- `imread` 失败时不抛异常，只返回空 `Mat`，所以读完必须用 `img.empty()` 判断。
- `imread` 不传第二个参数时默认 `IMREAD_COLOR`，结果一律是 8 位 3 通道 BGR；要保留透明通道或 16 位深度，传 `cv::IMREAD_UNCHANGED`。
- 支持哪些格式、失败时的两种表现、推荐的读取写法，见 [doc/imread-supported-image-formats.md](doc/imread-supported-image-formats.md)。

## 文档

| 文档 | 内容 |
| --- | --- |
| [doc/OpenCV学习手册.md](doc/OpenCV学习手册.md) | 12 周 C++ 零基础详解版（2026-11）：第 0 章环境搭建（官方预编译包 / CMake 两种方式，含 VS 配置与自检清单）→ 12 周课程（Mat 基础、像素遍历、滤波与直方图、阈值/边缘/形态学、几何变换、轮廓与模板匹配、特征点匹配、视频与检测、相机标定、复习与毕业项目）→ 24 个实验（EXP-01~24，含验收标准）→ 附录 A–D（结业自测、Windows 常见坑、资源清单、最小数学工具箱） |
| [doc/imread-supported-image-formats.md](doc/imread-supported-image-formats.md) | `cv::imread` 在 OpenCV 4.14.0 预编译版上的图片格式逐个实测；按内容识别格式、默认转 BGR、失败的两种表现；OpenEXR 默认关闭与开启方法；`getBuildInformation()` / `haveImageReader()` 自查方法；附录记录本机 Windows SDK 10.0.26100.0 安装不完整的绕过办法 |
| [opencv-docs/README.md](opencv-docs/README.md) | 离线镜像说明：完成状态、翻译范围与规则、如何查看英文原文、如何整站还原、已知限制 |

## 已知问题

- **编译产物被 Git 跟踪**：`.gitignore` 没有忽略 `x64/` 和 `*.exe`，`OpencvWorld/x64/Release/OpencvWorld.exe` 已入库，每次重新编译都会产生 diff。建议把 `x64/`、`*.exe` 加进 `.gitignore`，并执行 `git rm --cached OpencvWorld/x64/Release/OpencvWorld.exe`。
- **`.gitignore` 与仓库不匹配**：现有规则是从其它项目复制来的，大量条目（AFSIM 相关的 `*.aer`、`*.evt`、`wsf_extensions.hpp`、`swdev/dependencies/` 等）与本项目无关；`x64/`、`*.exe`、`*.recipe`、`out.png` 又没有覆盖。
- **源码注释引用了不存在的"附录B"**：`OpencvWorld.cpp` 里"中文路径有坑，见附录B"指向原始教程的附录，本仓库没有这个附录。
- **手册引用的备份文件不存在**：`doc/OpenCV学习手册.md` 开头提到的 `OpenCV学习手册.原始提纲备份.md` 在仓库中没有。
