# opencv-learning

个人 OpenCV 学习仓库。OpenCV 为 4.14.0 版本（官方 Windows 预编译版），语言 C++，IDE 为 Visual Studio 2022，平台 Windows x64。

仓库包含以下内容：

- `CaseProjects/` —— 解决方案 `OpencvWorld.sln` 与所有案例工程都在这里，以后新增工程也建在此目录下
- `CaseProjects/OpencvWorld/` —— 最小的 OpenCV 程序（读图 → 显示 → 存图）
- `CaseProjects/ConvolutionKernel/` —— 卷积核示例工程：同一个 `filter2D` 换三组权重，得到模糊 / 锐化 / 竖直边缘
- `demos/` —— 配合学习手册的可交互网页示意图（单文件 HTML，双击即可打开）
- `doc/` —— 学习手册与实测笔记
- `opencv-docs/` —— OpenCV 4.14.0 官方文档的离线镜像（教程与模块说明已中文化）
- `push-github.ps1` —— 推送到 GitHub 的辅助脚本，自动检测本机代理（git 不读系统代理，见[推送到 GitHub](#推送到-github)）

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
├── demos/                                   # 配合学习手册的可交互网页示意图（单文件 HTML，无外部依赖）
│   └── pinhole-camera-model.html            # 第 10 周：针孔相机模型，一张图读懂焦距、主点与像素帧
├── doc/                                     # 学习手册与实测文档
│   ├── OpenCV学习手册.md                     # 12 周 C++ 零基础详解版（24 个实验，含环境搭建与附录）
│   └── imread-supported-image-formats.md    # cv::imread 支持的图片格式实测（OpenCV 4.14.0）
├── opencv-docs/                             # OpenCV 4.14.0 官方文档离线镜像
│   ├── README.md                            # 镜像说明、翻译范围、完成状态、如何查看英文原文
│   ├── origins/                             # 被翻译的 775 页英文原文备份（与 4.14.0/ 同结构）
│   └── 4.14.0/                              # 镜像本体（约 349 MB，随仓库入库），入口 index.html
├── push-github.ps1                          # 推送到 GitHub：自动检测本机代理并实测连通后推送
└── CaseProjects/                            # 解决方案与所有案例工程，以后新增工程也建在此目录下
    ├── OpencvWorld.sln                      # 解决方案文件，用相对路径引用下面的各工程
    ├── x64/Release/                         # 最终产物：所有工程的 .exe（OpencvWorld.exe、ConvolutionKernel.exe）及 .pdb
    ├── OpencvWorld/                         # 最小的 OpenCV 程序（读图 → 显示 → 存图）
    │   ├── OpencvWorld.vcxproj              # 工程文件，OpenCV 头文件/库路径写在这里
    │   ├── OpencvWorld.vcxproj.filters      # 解决方案资源管理器的筛选器定义
    │   ├── OpencvWorld.vcxproj.user         # 用户个人设置（当前为空）
    │   ├── OpencvWorld.cpp                  # 唯一的源文件：读图 → 打印尺寸 → 显示 → 写出
    │   ├── out.png                          # 程序运行时 cv::imwrite 写出的图片
    │   └── OpencvWorld/x64/Release/         # 中间文件：.obj、.iobj、.ipdb、.log 等
    └── ConvolutionKernel/                   # 卷积核示例工程：同一个 filter2D 换三组权重，得到模糊 / 锐化 / 竖直边缘
        ├── ConvolutionKernel.vcxproj        # 工程文件，OpenCV 路径同样只写在 Release|x64
        ├── ConvolutionKernel.vcxproj.filters    # 筛选器定义
        ├── ConvolutionKernel.vcxproj.user       # 用户个人设置（当前为空）
        └── ConvolutionKernel.cpp                # 唯一的源文件：模糊 / 锐化 / 竖直边缘三种核
```

`.vs/`（VS 缓存）在 `CaseProjects/` 下，属于本机生成物，已被 `.gitignore` 忽略。各工程目录下的子文件夹（如 `OpencvWorld/OpencvWorld/x64/Release/`、`ConvolutionKernel/Convolut.089a104f/`）是中间文件，按扩展名被 `.gitignore` 忽略；若单独编译某个工程而不经过解决方案，它的 `.exe` 会落在该工程目录下的 `x64/Release/`。

## 离线文档镜像

`opencv-docs/4.14.0/` 是 <https://docs.opencv.org/4.14.0/> 的完整镜像（13,845 个文件，保持原目录结构和相对链接），双击 `opencv-docs/4.14.0/index.html` 即可离线浏览，站内搜索可用。`doc/OpenCV学习手册.md` 也以它作为本地文档来源。

- **已中文化**：775 页教程与模块说明页（教程 382 + 模块组 282 + 其它说明 111），共 46,464 个文字块；代码、函数名、类名、签名一律保留英文。
- **保留英文**：class / struct / namespace / 目录等 API 参考页（约 5,200 页）和头文件页（约 1,100 页）。
- **英文原文**：被翻译的 775 页原版在 `opencv-docs/origins/` 下，路径与镜像一一对应，例如 `origins/d1/dfb/intro.html`。
- 镜像目录约 349 MB（连同 `origins/` 共约 383 MB），**已随仓库入库**，克隆或拉取后即可离线浏览，无需重新抓取；首次克隆体积较大，建议在网络良好时进行。

详细说明（完成状态、翻译规则、如何整站还原为英文）见 [opencv-docs/README.md](opencv-docs/README.md)。

## 构建与运行

### 方式一：Visual Studio（推荐）

1. 用 VS 2022 打开 `CaseProjects/OpencvWorld.sln`。解决方案里有两个工程：`OpencvWorld` 和 `ConvolutionKernel`。
2. 配置切换到 **Release / x64**。两个工程都只有这一个配置写了 OpenCV 路径，其它三个配置会编译失败（见[工程配置说明](#工程配置说明)）。
3. 生成 → 生成解决方案（`Ctrl+Shift+B`）。VS 把输出放在 `$(SolutionDir)$(Platform)\$(Configuration)\`，解决方案目录是 `CaseProjects/`，所以**所有工程的 exe 都在 `CaseProjects/x64/Release/`**：`OpencvWorld.exe`、`ConvolutionKernel.exe`。
4. 调试 → 开始执行不调试（`Ctrl+F5`）运行的是"启动项目"。要切换：在解决方案资源管理器里右键另一个工程 → 设为启动项目。
   - `OpencvWorld.exe`：弹出 `demo` 窗口显示图片，按任意键关闭；同时在运行目录（VS 里默认是工程目录 `CaseProjects/OpencvWorld/`）写出 `out.png`。
   - `ConvolutionKernel.exe`：同时弹出 `1-blur`、`2-sharpen`、`3-edges` 三个窗口，按任意键一起关闭（见[ConvolutionKernel.cpp](#示例程序convolutionkernelcpp)）。

### 方式二：命令行（MSBuild）

在普通的命令提示符（cmd）中，于仓库根目录直接调用 VS 自带的 MSBuild（已实测可编译两个工程；用 PowerShell 时要在整条命令前加 `&`）：

```bat
"C:\Program Files\Microsoft Visual Studio\2022\Professional\MSBuild\Current\Bin\MSBuild.exe" CaseProjects\OpencvWorld.sln /p:Configuration=Release /p:Platform=x64
```

以上会编译两个工程，产物同样在 `CaseProjects/x64/Release/`；只编译其中一个，加 `/t:ConvolutionKernel`（或 `/t:OpencvWorld`）。

注意**不要**先运行 `vcvars64.bat` 再编译（"VS 开发者命令提示符"会自动运行它）：本机那样会报 `C1083`（找不到 `float.h`），原因是 Windows SDK `10.0.26100.0` 安装不完整（`Include` 目录下 26100 只有一个未解压的 `.rar`），绕过办法见 `doc/imread-supported-image-formats.md` 文末附录。VS 界面里编译不受影响。

### 运行前提

- **输入图片**：两个工程的源码都写死了 `E:/Learning/test.jpg`，换机器要先改路径。源码注释提示中文路径可能读取失败，建议用纯 ASCII 路径。
- **DLL**：运行时必须能找到 `opencv_world4140.dll`。本机 `E:\OpenCV\opencv\build\x64\vc16\bin` 已在 `PATH` 里；换机器时三选一：
   1. 把该目录加入 `PATH`；
   2. 把 DLL 复制到 `.exe` 同目录（经解决方案编译时是 `CaseProjects/x64/Release/`，所有工程共用这一份）；
   3. 在项目属性 → 配置属性 → 调试 → 环境 中填 `PATH=E:\OpenCV\opencv\build\x64\vc16\bin;%PATH%`。

### 在解决方案下新增工程

所有案例工程都放在 `CaseProjects/` 下，一个工程一个子目录，统一挂在 `OpencvWorld.sln` 里。在 VS 中：解决方案资源管理器 → 右键"解决方案 'OpencvWorld'" → 添加 → 新建项目，选好模板后，在"配置新项目"对话框里填：

- **项目名称**：例如 `MyDemo`，VS 会用它命名子目录和 `.vcxproj`；
- **位置**：`E:\Learning\opencv-learning\CaseProjects` —— 不要选进某个已有工程的目录，也不要选仓库根目录。

创建后检查三点：

1. **目录**：工程应落在 `CaseProjects/MyDemo/MyDemo.vcxproj`，`OpencvWorld.sln` 里自动多出一行 `Project(...) = "MyDemo", "MyDemo\MyDemo.vcxproj", "{…}"`（路径相对于 `.sln`，VS 自动维护，不用手改）。
2. **OpenCV 路径**：新工程默认没有 OpenCV 配置，要按[工程配置说明](#工程配置说明)在 **Release|x64** 下补上附加包含目录、附加库目录、附加依赖项三项，否则 `#include <opencv2/opencv.hpp>` 找不到。
3. **输出与运行目录**：`.exe` 统一输出到 `CaseProjects/x64/Release/`（解决方案级目录，所有工程共用一份 DLL 即可）；调试时的运行目录默认是工程自己的目录 `CaseProjects/MyDemo/`，源码里用相对路径读写的图片（如 `out.png`）都相对这里。

把**已有**工程加进来则是：右键解决方案 → 添加 → 现有项目，选中 `CaseProjects/<工程名>/<工程名>.vcxproj`。

## 工程配置说明

两个工程的 `.vcxproj` 配置方式相同：都定义了 4 个配置，OpenCV 相关路径只写在 **Release|x64** 一个里。下表以 `OpencvWorld.vcxproj` 为例，`ConvolutionKernel.vcxproj` 完全一致：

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

## 示例程序：ConvolutionKernel.cpp

卷积核示例：读图 → 转灰度 → 用**同一个** `cv::filter2D` 配三组不同的权重，分别得到模糊、锐化、竖直边缘，三个窗口同时显示。完整源码：

```cpp
#include <opencv2/opencv.hpp>

int main() {
    cv::Mat src = cv::imread("E:/Learning/test.jpg");
    if (src.empty()) return 1;
    cv::Mat gray, dst;
    cv::cvtColor(src, gray, cv::COLOR_BGR2GRAY);     // 灰度图看得更清楚

    // 1) 模糊：9 个权重都是 1/9
    cv::Mat blurK = cv::Mat::ones(3, 3, CV_32F) / 9.0;
    cv::filter2D(gray, dst, -1, blurK, cv::Point(-1, -1), 0, cv::BORDER_REFLECT_101);
    cv::imshow("1-blur", dst);

    // 2) 锐化：中间 5，上下左右各 -1
    // 注意：OpenCV 4.x 已弃用 (Mat_<float>(3, 3) << a, b, ...) 逗号初始化写法（MSVC 报 C4996），
    // 官方替代是 initializer_list 构造：Mat_<T>({行, 列}, {按行排列的元素})
    cv::Mat sharpK = cv::Mat_<float>({3, 3}, {
         0, -1,  0,
        -1,  5, -1,
         0, -1,  0});
    cv::filter2D(gray, dst, -1, sharpK, cv::Point(-1, -1), 0, cv::BORDER_REFLECT_101);
    cv::imshow("2-sharpen", dst);

    // 3) 竖直边缘：左列 -1，右列 +1
    cv::Mat edgeK = cv::Mat_<float>({3, 3}, {
        -1, 0, 1,
        -1, 0, 1,
        -1, 0, 1});
    cv::Mat edgeF;
    cv::filter2D(gray, edgeF, CV_32F, edgeK, cv::Point(-1, -1), 0, cv::BORDER_REFLECT_101);
    cv::convertScaleAbs(edgeF, dst);                // 结果有正有负，取绝对值转回 0~255
    cv::imshow("3-edges", dst);

    cv::waitKey(0);
    return 0;
}
```

要点：

- 卷积本身是固定动作（小窗口在图上滑动，对窗口内像素加权求和），效果只取决于核里的数字：9 个 `1/9` 是均值模糊；中心 5、四周 −1 是锐化；左列 −1、右列 +1 算的是"右边比左边亮多少"，平坦处为 0、边缘处很大，所以得到竖直边缘图。
- `ddepth` 传 `-1` 表示输出与输入同类型（8 位）；边缘核的结果有正有负，8 位存不下，所以先用 `CV_32F` 接收，再 `cv::convertScaleAbs` 取绝对值转回 0~255。
- 核用 `cv::Mat_<float>({3, 3}, {...})` 构造。OpenCV 4.x 已把 `(Mat_<float>(3, 3) << a, b, …)` 逗号初始化写法标为弃用（`core/mat.inl.hpp` 中 `operator <<` 带 `CV_DEPRECATED_EXTERNAL`），MSVC 会报 `C4996`。
- 显式传了 `cv::BORDER_REFLECT_101`（镜像补边）：`filter2D` 默认是 `BORDER_CONSTANT` 补 0，图片四周会多出一圈黑边；`blur` / `GaussianBlur` 默认就是镜像，不受影响。
- 离线文档：`filter2D` 见 `opencv-docs/4.14.0/d4/d86/group__imgproc__filter.html`，"用核做滤波"教程见 `opencv-docs/4.14.0/d4/dbd/tutorial_filter_2d.html`。

## 推送到 GitHub

VPN 开着、浏览器能打开 GitHub，但 `git push` 直连失败时，用 `push-github.ps1`。原因是 **git 不读取 Windows 的"系统代理"设置**，只认 `http.proxy` 配置或环境变量，所以必须显式告诉它代理地址。

脚本按顺序尝试：命令行 `-Proxy` → git 已有配置 → 环境变量 → Windows 系统代理 → 扫描本机常见代理端口 → 直连。每条线路都用 `git ls-remote` 实测，第一条连通的才用来推送；代理只通过 `-c` 传给本次命令，**不修改任何 git 配置**。推送前会检查远端是否已最新、是否会被拒绝（non-fast-forward），推送后再核对一次远端。

```powershell
.\push-github.ps1                                 # 自动找代理，推送当前分支到 origin
.\push-github.ps1 -TestOnly                       # 只检测线路、看有几个提交待推，不真推
.\push-github.ps1 -Proxy http://127.0.0.1:7897    # 手动指定代理
```

新机器上若提示"此系统上禁止运行脚本"，改用 `powershell -ExecutionPolicy Bypass -File .\push-github.ps1` 启动。全部参数说明见脚本头部注释。

## 文档

| 文档 | 内容 |
| --- | --- |
| [doc/OpenCV学习手册.md](doc/OpenCV学习手册.md) | 12 周 C++ 零基础详解版（2026-11）：第 0 章环境搭建（官方预编译包 / CMake 两种方式，含 VS 配置与自检清单）→ 12 周课程（Mat 基础、像素遍历、滤波与直方图、阈值/边缘/形态学、几何变换、轮廓与模板匹配、特征点匹配、视频与检测、相机标定、复习与毕业项目）→ 24 个实验（EXP-01~24，含验收标准）→ 附录 A–D（结业自测、Windows 常见坑、资源清单、最小数学工具箱） |
| [doc/imread-supported-image-formats.md](doc/imread-supported-image-formats.md) | `cv::imread` 在 OpenCV 4.14.0 预编译版上的图片格式逐个实测；按内容识别格式、默认转 BGR、失败的两种表现；OpenEXR 默认关闭与开启方法；`getBuildInformation()` / `haveImageReader()` 自查方法；附录记录本机 Windows SDK 10.0.26100.0 安装不完整的绕过办法 |
| [opencv-docs/README.md](opencv-docs/README.md) | 离线镜像说明：完成状态、翻译范围与规则、如何查看英文原文、如何整站还原、已知限制 |
| [demos/pinhole-camera-model.html](demos/pinhole-camera-model.html) | 配合手册第 10 周（相机模型与标定）的可交互示意图：针孔相机成像几何，焦距 / 主点 / 像素帧在图里的位置，相似三角形如何给出 `h = f·X/Z`；可拖动空间点 P 观察像点 p 的移动。单文件 HTML、无外部依赖，浏览器直接打开 |

## 已知问题

- **`.gitignore` 与仓库不匹配**：现有规则是从其它项目复制来的，大量条目（AFSIM 相关的 `*.aer`、`*.evt`、`wsf_extensions.hpp`、`swdev/dependencies/` 等）与本项目无关；`x64/`、`out.png` 又没有覆盖。
- **源码注释引用了不存在的"附录B"**：`OpencvWorld.cpp` 里"中文路径有坑，见附录B"指向原始教程的附录，本仓库没有这个附录。
- **手册引用的备份文件不存在**：`doc/OpenCV学习手册.md` 开头提到的 `OpenCV学习手册.原始提纲备份.md` 在仓库中没有。
