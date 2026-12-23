# OpenCV 学习手册

**C++ · 零基础详解版 · 12 周**

<a id="top"></a>

| 项目 | 说明 |
|---|---|
| 适用对象 | 会 C++（变量、循环、函数、类、`std::vector`、引用），但没写过图像处理代码 |
| 平台 | Windows + Visual Studio 2022（MSVC x64） |
| API 基线 | OpenCV 4.x（示例按 4.14.0 编写；4.5 以后接口基本一致） |
| 版本 | 2026-11 详解版 |
| 学习周期 | 12 周，每周 8~10 小时 |
| 实验数量 | 24 个（EXP-01 ~ EXP-24） |
| 主线资源 | [官方文档](https://docs.opencv.org/4.x/) |
| 本地镜像 | `E:\Learning\opencv-learning\opencv-docs\4.14.0\index.html`（个别资源缺失时以线上文档为准） |
| 原版备份 | `OpenCV学习手册.原始提纲备份.md` |

> **本手册定位**：从"它是什么、为什么需要它"讲起，再落到 OpenCV 的 API，最后才是实验。每个概念都尽量翻译成"对每个像素做了什么"。
>
> **使用规则**：每章按「知识点 → 实验（含验收标准）→ 周末自测」推进；实验不做完不进入下一章；每个实验一个 Git 目录，附 README。

---

<a id="toc"></a>

## 目录

- [开始之前：这本手册怎么用](#intro)
- [第 0 章 环境搭建（开始前必做）](#ch0)
- [阶段一：图像与 Mat 基础（W1~W2）](#stage1)
  - [第 1 周：数字图像与 Mat](#w1)
  - [第 2 周：像素遍历、通道与混合](#w2)
- [阶段二：核心图像处理（W3~W5）](#stage2)
  - [第 3 周：滤波与直方图](#w3)
  - [第 4 周：阈值、边缘与形态学](#w4)
  - [第 5 周：几何变换与插值](#w5)
- [阶段三：轮廓、特征与匹配（W6~W7）](#stage3)
  - [第 6 周：轮廓分析与模板匹配](#w6)
  - [第 7 周：特征点、描述子与匹配](#w7)
- [阶段四：视频与检测（W8~W9）](#stage4)
  - [第 8 周：视频流、背景减除与光流](#w8)
  - [第 9 周：检测器实战 + NMS](#w9)
- [阶段五：相机模型与标定（W10）](#stage5)
  - [第 10 周：相机模型、标定与位姿](#w10)
- [阶段六：复习与综合挑战（W11）](#stage6)
  - [第 11 周：复习与综合挑战](#w11)
- [阶段七：毕业项目（W12）](#stage7)
  - [第 12 周：毕业项目（三选一）](#w12)
- [进阶选修（毕业后按需）](#advanced)
- [附录 A：结业自测（20 问 + 答案）](#appendix-a)
- [附录 B：常见坑（Windows 实战向）](#appendix-b)
- [附录 C：资源清单](#appendix-c)
- [附录 D：最小数学工具箱](#appendix-d)
- [附录 E：怎么读官方文档（Doxygen）](#appendix-e)
- [进度打卡](#progress)

> 目录项可点击跳转；每个阶段和附录末尾都有「↑ 回到目录」。第一次打开建议按「目录 → 开始之前 → 第 0 章 → W1」的顺序，之后每周只读对应章节。

---

<a id="intro"></a>

## 开始之前：这本手册怎么用

### 先建立三个认知

OpenCV 里大多数常用功能，本质只有三件事：

1. **图像是一个数字表格**（矩阵），每个格子是一个像素；
2. **处理图像就是按某种规则改写这些数字**（加减、乘、比较、取最大最小、加权求和……）；
3. **"看懂图像"就是把数字变成结论**（这里是边缘、那里有个圆、这张脸在什么位置）。

所以本手册会反复做一件事：**把公式翻译成"对每个像素做了什么"**。你只要跟得上这个翻译过程，就能学会。真正的数学推导（比如 SIFT 的尺度空间、MOG2 的高斯混合）第一遍**看懂直觉即可**，不要求手推。

### 时间怎么安排

| 时段 | 时长 | 做什么 |
|---|---|---|
| 工作日 2~3 次 | 每次 1~1.5h | 读当周"知识点"，把示例代码敲一遍并运行 |
| 周末大块时间 | 3~4h | 做本周实验（含调参、截图、写 README） |
| 周末收尾 | 1h | 闭卷做"周末自测"，把错题记进 `mistakes.md` |

**硬规则**：连续看文档不超过 45 分钟，必须动手写一次代码。图像处理是"手熟"技能，看会 ≠ 写会。

**别试图一次读完**：本版把概念展开得很细，是给你"卡住时查"的。每周先读「本周目标」和每个知识点的「一句话 / 为什么」，然后直接做实验；遇到不认识的 API 再回来查参数表和代码。实验做完，再用周末自测检验。

**实验目录约定**（方便回看和排错）：

```text
opencv-lab/
├── 01_hello_opencv/
│   ├── src/main.cpp
│   ├── CMakeLists.txt
│   ├── README.md          # 目的/思路/截图/踩坑
│   └── data/              # 本实验用的小图（大文件别入库）
├── 02_mat_play/
├── ...
├── cheatsheet.md          # 个人 API 速查
└── mistakes.md            # 错题本
```

### 标记说明

- 📖 **概念**：用白话和类比解释"这是什么、解决什么问题"。
- 🔧 **API**：函数签名、每个参数的含义、返回值。
- 💻 **代码**：可以直接复制运行的最小示例（记得把图片路径改成你自己的）。
- ⚠️ **坑**：初学者最常卡住的地方。
- ✅ **✅ 验收**：这个实验做到什么程度算过关。
- 🧠 **自测**：闭卷回答，答案在本周末尾。

> 代码约定：片段默认已 `#include <opencv2/opencv.hpp>` 并包含必要的标准库头；`img`、`gray` 等变量视为上文已定义；省略的 `main()`、窗口创建、`waitKey` 需要你按上下文补全。

### 12 周路线

```text
W1  图像是什么、Mat 怎么存、怎么读写显示
W2  怎么自己改每个像素、颜色怎么表示、ROI 与 mask
W3  怎么去噪（滤波）、怎么调对比度（直方图）
W4  怎么把图变成黑白（阈值）、怎么找边缘、怎么修形状（形态学）
W5  怎么缩放、旋转、拉正（几何变换 + 插值）
W6  怎么把目标"抠"出来并测量（轮廓）、怎么按样子找目标（模板匹配）
W7  怎么找"有辨识度的点"并在两张图之间对上（特征 + 单应）
W8  怎么处理摄像头/视频、怎么找运动物体和运动方向（背景减除 + 光流）
W9  怎么用人脸/行人/二维码检测器，以及检测后处理 NMS
W10 相机为什么有畸变、怎么标定、怎么算物体在 3D 中的位姿
W11 复习 + 以图搜图小挑战
W12 毕业项目
```

| 周 | 主题 | 编号实验 |
|---|---|---|
| W1 | 环境验证、图像 I/O、Mat 结构 | 01, 02 |
| W2 | 像素遍历、通道与混合、性能测量 | 03, 04, 05 |
| W3 | 滤波、卷积、直方图增强 | 06, 07 |
| W4 | 阈值、边缘检测、形态学 | 08, 09 |
| W5 | 几何变换与插值 | 10, 11 |
| W6 | 轮廓分析、模板匹配 | 12, 13, 14 |
| W7 | 特征点、描述子、匹配与单应 | 15, 16 |
| W8 | 视频流、背景减除、光流 | 17, 18 |
| W9 | 检测器：Haar / YuNet / HOG / ArUco、NMS | 19, 20, 21 |
| W10 | 相机模型、标定、位姿 | 22, 23 |
| W11 | 复习周 + 综合小挑战 | 24 |
| W12 | 毕业项目（三选一） | — |

### 术语表（先混个脸熟，后面都会讲）

| 术语 | 一句话解释 | 首次出现 |
|---|---|---|
| 像素（pixel） | 图像里最小的一个格子，存一个或几个数字 | W1 |
| 分辨率 | 图像宽 × 高，如 1920×1080 | W1 |
| 通道（channel） | 每个像素存几个数。灰度 1 个，彩色通常 3 个（B/G/R） | W1 |
| 位深 / 深度（depth） | 每个数用多少位存：`CV_8U` 是 0~255 的整数，`CV_32F` 是浮点 | W1 |
| 灰度图 | 每个像素只有一个亮度值（0 黑 ~ 255 白） | W1 |
| 二值图 | 只有 0 和 255 两种值的图，常用来表示"是/不是" | W3 |
| BGR | OpenCV 彩色通道顺序：蓝、绿、红（不是 RGB） | W1 |
| ROI | Region of Interest，图像中一块矩形区域 | W2 |
| mask（掩膜） | 和原图同样大小的"允许/不允许"表，非零处才处理 | W2 |
| 卷积 / 核（kernel） | 用一个小的权重窗口在图上滑动，对窗口内像素加权求和 | W3 |
| 滤波 | 用卷积等方式去掉噪声或模糊图像 | W3 |
| 阈值（threshold） | 设定一个分界线，把像素分成两类 | W4 |
| 形态学 | 用一个小形状去"腐蚀/膨胀"目标，修掉毛刺、小点、小洞 | W4 |
| 轮廓（contour） | 二值图中一块连通区域的外边界点序列 | W6 |
| 特征点（keypoint） | 图像中"有辨识度、容易再次找到"的点，如角点 | W7 |
| 描述子（descriptor） | 用一个向量描述特征点周围长什么样，便于比较 | W7 |
| 匹配（matching） | 在两张图的描述子之间找"最像的一对" | W7 |
| 单应（homography） | 一个 3×3 矩阵，描述同一平面在两个视角间的映射 | W5/W7 |
| 内参（intrinsics） | 相机自身的参数：焦距、主点、畸变 | W10 |
| 外参（extrinsics） | 物体/相机之间的旋转和平移 | W10 |
| 畸变（distortion） | 镜头让直线变弯的误差，分径向和切向 | W10 |
| 光流（optical flow） | 像素在连续帧之间移动的速度方向 | W8 |
| FPS | 每秒处理/显示多少帧 | W2/W8 |
| 检测（detection） | 找出目标"在哪里"（框） | W9 |
| 识别（recognition） | 判断目标"是什么"（类别/身份） | W9 |
| IoU | 两个框的交集面积 ÷ 并集面积，衡量重合度 | W9 |
| NMS | 非极大值抑制：去掉一堆重叠框，只留最好的 | W9 |
| 标定（calibration） | 用已知图案算出相机内参和畸变系数 | W10 |
| 位姿（pose） | 物体相对相机的旋转 + 平移 | W10 |

---

<a id="ch0"></a>

## 第 0 章 环境搭建（开始前必做）

### 0.1 先搞清楚三个东西分别干什么

很多初学者装环境失败，不是因为步骤难，而是不知道每个软件在整条链路里的角色。

| 工具 | 角色 | 类比 |
|---|---|---|
| **Visual Studio 2022** | 写代码、编译、调试的 IDE（自带 MSVC 编译器） | 厨房 + 灶台 |
| **OpenCV** | 别人写好的图像处理函数库（`.h` 头文件 + `.lib` 导入库 + `.dll` 运行时） | 一箱预制菜和调料 |
| **CMake** | 跨平台的"构建配方"工具，读 `CMakeLists.txt` 生成 VS 工程 | 菜谱翻译器 |

**编译 + 链接 + 运行**，是 C++ 必经的三步，先建立这个心智模型：

1. **编译（compile）**：把每个 `.cpp` 翻译成 `.obj`。你 `#include <opencv2/opencv.hpp>` 只是把**函数声明**告诉编译器："这个函数存在，参数是这样"，编译器此时**不需要**函数实现。
2. **链接（link）**：把 `.obj` 和 OpenCV 的 `.lib` 拼在一起，解析"这个函数到底在哪"。链接器只认 `.lib`，`.lib` 里记录了函数在哪个 `.dll` 里。
3. **运行（run）**：程序启动时，Windows 按 `PATH` 去找 `.dll`，把真正的函数代码加载进来。

所以三类典型错误分别发生在不同阶段：

- `C1083: 无法打开包括文件 opencv2/opencv.hpp` → **编译**阶段，头文件目录没配；
- `LNK2019: 无法解析的外部符号` → **链接**阶段，`.lib` 没配或 Debug/Release 配错；
- 双击 exe 弹"找不到 opencv_world4140d.dll" → **运行**阶段，`bin` 不在 `PATH`。

### 0.2 安装 OpenCV（方式 A：官方预编译包）

> 下文所有 `C:\opencv` 都替换成你的实际安装路径；路径不要含中文/空格。

1. 打开 <https://opencv.org/releases/>，下载 Windows 版自解压包（本手册以 `opencv-4.14.0-windows.exe` 为例）。
2. 解压到**不含中文、不含空格**的路径，例如 `C:\opencv`。解压后你会看到：

```text
C:\opencv\
├── build\
│   ├── include\opencv2\...          ← 头文件（编译时用）
│   ├── x64\vc16\lib\                ← .lib 导入库（链接时用）
│   ├── x64\vc16\bin\                ← .dll 运行时（运行时用）
│   └── etc\haarcascades\            ← 人脸检测等预训练 XML（W9 用）
└── sources\                          ← 源码（暂时不用）
```

> `vc16` 是编译器工具集版本，VS2019/2022 都用它。若你的包只有 `vc15`，说明版本较老，换新包或按包内实际目录填。

3. 把 `C:\opencv\build\x64\vc16\bin` 加入**系统 PATH**（不是用户 PATH 更稳妥），然后**重启 Visual Studio 和所有终端**。PATH 是进程启动时读取的，已打开的窗口不会自动刷新。

### 0.3 配置 Visual Studio 项目（最容易错的一步）

新建「控制台应用」后，先做两件事：

1. 顶部工具栏把 **解决方案平台** 从 `x86` 切成 **`x64`**（OpenCV 预编译包只有 64 位；用 x86 链接必失败）；
2. 明确当前是 **Debug** 还是 **Release** 配置（下拉框）。两种配置要分别设置，且库名不同。

然后右键项目 →「属性」，注意属性页左上角的「配置」选 **所有配置** 或分别设置：

| 属性页路径 | 填什么 |
|---|---|
| C/C++ → 常规 → 附加包含目录 | `C:\opencv\build\include` |
| 链接器 → 常规 → 附加库目录 | `C:\opencv\build\x64\vc16\lib` |
| 链接器 → 输入 → 附加依赖项（Debug） | `opencv_world4140d.lib` |
| 链接器 → 输入 → 附加依赖项（Release） | `opencv_world4140.lib` |

命名规则：`opencv_world` + 版本四位（4.14.0 → `4140`）+ `d`（仅 Debug）。`d` 结尾的库对应 Debug CRT，混用会在运行时崩（常见现象：一进 `imread` 就异常）。

> **为什么用 `opencv_world`？** 它把 core、imgproc、highgui 等所有模块打成一个库，学习期不用逐个列 `opencv_core.lib`、`opencv_imgproc.lib`……省事。工程化项目可以按模块链接，体积更小。

### 0.4 验证程序：逐行读懂它

新建 `main.cpp`，内容如下（这就是 EXP-01 的起点）：

```cpp
#include <opencv2/opencv.hpp>   // 一次包含 OpenCV 绝大部分模块
#include <iostream>

int main() {
    cv::Mat img = cv::imread("test.jpg");   // 默认按彩色 BGR 读入，8 位
    if (img.empty()) {                       // 读失败时 img 是空 Mat，不是异常
        std::cerr << "读取失败：检查路径（相对路径以“工作目录”为准）\n";
        return 1;
    }
    std::cout << "cols=" << img.cols << " rows=" << img.rows
              << " channels=" << img.channels() << '\n';
    cv::imshow("demo", img);                 // 创建窗口并显示
    cv::imwrite("out.png", img);             // 按扩展名决定编码格式
    cv::waitKey(0);                          // 必须调用，否则窗口不刷新/立刻关闭
    return 0;
}
```

逐行解释：

- `cv::Mat`：OpenCV 的核心图像容器，后面 W1 会拆开讲。现在把它当成"一张图的句柄"。
- `cv::imread("test.jpg")`：**相对路径相对于进程的"当前工作目录"**。VS 里调试时通常是项目目录（`.vcxproj` 所在目录），不是 `main.cpp` 所在目录，也不是 `x64\Debug`。找不到图时先打印 `std::filesystem::current_path()` 确认。
- `img.empty()`：`imread` 失败不会抛异常，而是返回一个 `data == nullptr` 的空 Mat。**每次读图/读视频后都要判空**，这是 OpenCV 代码的第一习惯。
- `img.cols` 是宽（列数），`img.rows` 是高（行数）。记住：**宽 = 列 = x 方向；高 = 行 = y 方向**。
- `cv::imshow` 只是把图像交给 GUI 线程，真正的绘制发生在 `waitKey` 里。**没有 `waitKey`，窗口可能灰白、不响应**。
- `cv::waitKey(0)`：等待任意按键，返回按键码；`waitKey(1)` 表示最多等 1ms，常用于视频循环。
- `cv::imwrite`：扩展名决定格式；`.jpg` 有损，`.png` 无损。W1 会让你对比质量参数。

⚠️ **中文路径**：Windows 版 `imread` 对非 ASCII 路径可能直接返回空。初学阶段把图片放在纯英文路径（如 `E:\opencv-lab\data\test.jpg`）。若必须支持中文，用 `std::ifstream` 读字节 + `cv::imdecode`（附录 B 有代码）。

### 0.5 方式 B：CMake + find_package（W3 起迁移）

VS 属性页点多了容易漏，CMake 把配置写进文件，换机器可复现。建议 W1~W2 先用方式 A 快速见效，W3 开始把实验迁到 CMake。

`CMakeLists.txt`：

```cmake
cmake_minimum_required(VERSION 3.20)
project(hello_opencv CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
if(MSVC)
    add_compile_options(/utf-8)      # MSVC：源码按 UTF-8 解析，避免中文注释 C4819
endif()

find_package(OpenCV REQUIRED)        # 找不到时用 -DOpenCV_DIR=C:/opencv/build
message(STATUS "OpenCV: ${OpenCV_VERSION} @ ${OpenCV_DIR}")

add_executable(hello_opencv src/main.cpp)
target_include_directories(hello_opencv PRIVATE ${OpenCV_INCLUDE_DIRS})
target_link_libraries(hello_opencv PRIVATE ${OpenCV_LIBS})
```

构建（在 `CMakeLists.txt` 所在目录）：

```bat
E:\Learning\cmake-3.31.6-windows-x86_64\bin\cmake.exe -S . -B build -G "Visual Studio 17 2022" -A x64
E:\Learning\cmake-3.31.6-windows-x86_64\bin\cmake.exe --build build --config Release
build\Release\hello_opencv.exe
```

要点：

- `-G "Visual Studio 17 2022" -A x64` 生成 64 位 VS 工程；
- 单配置生成器（如 Ninja）要加 `-DCMAKE_BUILD_TYPE=Release`，VS 生成器用 `--config Release`；
- **测性能一律用 Release**，Debug 版可能慢 10~50 倍，会把你对算法复杂度的判断带偏；
- `OpenCV_DIR` 指向包含 `OpenCVConfig.cmake` 的目录，通常是 `C:/opencv/build`。

也可用 vcpkg：`vcpkg install opencv4:x64-windows`，配置时加
`-DCMAKE_TOOLCHAIN_FILE=<vcpkg根>/scripts/buildsystems/vcpkg.cmake`。vcpkg 首次编译较久，但依赖管理省心。

### 0.6 环境自检清单（全勾上再进 W1）

- [ ] `x64` 平台能编译并运行验证程序，窗口正常显示图片；
- [ ] 输出目录生成了 `out.png`，且能打开；
- [ ] 故意把文件名改错，程序打印"读取失败"而不是崩溃；
- [ ] 知道当前用的是 Debug 还是 Release，库名是否带 `d`；
- [ ] `echo %PATH%` 里能看到 `C:\opencv\build\x64\vc16\bin`（新开的终端）；
- [ ] CMake 能 `--version`，且版本 ≥ 3.20；
- [ ] 建好 `E:\Learning\opencv-lab` 并 `git init`，第一次提交完成。

⚠️ **本阶段最常见的三个错误**

1. `LNK2019`：九成是平台选了 x86、库名版本号不对、或 Debug 链接了 Release 库。
2. 运行提示缺 dll：PATH 没生效（没重启终端），或直接把 `bin` 里的 dll 复制到 exe 旁边应急。
3. 窗口一闪而过：`waitKey(0)` 写成了 `waitKey()` 之外的东西，或者程序在 `imshow` 前就异常退出。

---

<a id="stage1"></a>

## 阶段一：图像与 Mat 基础（W1~W2）

<a id="w1"></a>

### 第 1 周：数字图像与 Mat

> **本周目标**：建立"图像 = 数字矩阵"的世界观；能独立读写、显示、创建图像；能说清 `Mat` 的浅拷贝与深拷贝。本周不涉及任何"算法"，但它是后面 11 周的地基。

#### 1.1 图像到底是什么

📖 **一句话**：图像是一个二维的"数字表格"，每个格子叫一个**像素**，格子里存的是亮度或颜色值。

一张 4×3 的灰度图，在内存里大致是：

```text
行\列   0     1     2     3
 0     10    20    30    40
 1     50    60    70    80
 2     90   100   110   120
```

- **宽（width）= 列数 = 4**，OpenCV 里叫 `cols`；
- **高（height）= 行数 = 3**，OpenCV 里叫 `rows`；
- 每个数字的范围取决于"位深"：`CV_8U` 是 0~255 的整数（8 位无符号），0 最黑、255 最白。

**彩色图**则是每个像素存 3 个数（3 个**通道**）。OpenCV 的顺序是 **B、G、R**，不是 RGB：

```text
一个 CV_8UC3 像素 = [B, G, R] = [255, 0, 0] 表示纯蓝
                                     ↑ 注意第一个是蓝
```

⚠️ **为什么是 BGR？** 历史原因：OpenCV 早期要兼容 Windows 位图（BMP）的内存布局，BMP 就是 BGR 顺序。这个传统一直保留。你写 `Scalar(0, 0, 255)` 得到的是**红色**，不是蓝色。记住口诀：**Scalar 的顺序是 BGR，和 Mat 一致**。

**图像占多少内存？**

```text
字节数 = 行数 × 列数 × 通道数 × 每个通道的字节数
```

- 1920×1080 的 `CV_8UC3`：1920×1080×3×1 = 6,220,800 字节 ≈ 5.93 MiB；
- 同样尺寸的 `CV_8UC1`：约 1.98 MiB；
- 同样尺寸的 `CV_32FC3`：1920×1080×3×4 ≈ 23.7 MiB。

这就是为什么视频处理要控制分辨率：1080p 彩色一帧就接近 6MB，30fps 一秒就是 180MB 的搬运量。

**常见"深度"（每个数怎么存）**：

| 类型 | 含义 | 范围/精度 | 典型用途 |
|---|---|---|---|
| `CV_8U` | 8 位无符号整数 | 0~255 | 普通图片、二值图、mask |
| `CV_16U` | 16 位无符号 | 0~65535 | 深度图、医学图像 |
| `CV_16S` | 16 位有符号 | -32768~32767 | Sobel 梯度（有负数） |
| `CV_32S` | 32 位整数 | ±21 亿 | 标签图、某些索引 |
| `CV_32F` | 32 位浮点 | 约 7 位有效数字 | 归一化图像、光流、矩阵运算 |
| `CV_64F` | 64 位浮点 | 约 15 位有效数字 | 标定、单应矩阵 |

**类型名怎么读**：`CV_8UC3` = 8 位无符号（`8U`）+ 3 通道（`C3`）。`CV_32FC1` = 32 位浮点 + 1 通道。

#### 1.2 Mat 到底是什么：头 + 数据

📖 **核心概念**：`cv::Mat` 由两部分组成：

```text
Mat 对象（通常在栈上）                 堆上的像素数据
┌──────────────────────┐
│ data  ───────────────┼──────────> ┌─────────────────────────┐
│ rows = 480           │            │ B G R B G R B G R ...   │
│ cols = 640           │            │ ...                     │
│ type = CV_8UC3 (16)  │            └─────────────────────────┘
│ step = 1920          │              ↑ 引用计数也在附近
│ u    ────────────────┼──────────> 引用计数 = 1
└──────────────────────┘
```

- **头（header）**：记录尺寸、类型、一行多少字节、数据指针等"元信息"，很小（几十字节）；
- **数据体（data）**：真正的像素，可能很大；
- **引用计数**：记录有多少个 Mat 头共享这块数据，归零时才释放。

关键字段：

| 字段/方法 | 含义 | 例子（640×480 CV_8UC3） |
|---|---|---|
| `rows` | 高（行数） | 480 |
| `cols` | 宽（列数） | 640 |
| `channels()` | 通道数 | 3 |
| `depth()` | 单通道的深度枚举 | `CV_8U`（值为 0） |
| `type()` | 深度 + 通道打包后的整数 | `CV_8UC3`（值为 16） |
| `elemSize()` | 一个像素占几字节 | 3 |
| `step` | **一行占几字节**（含可能的填充） | 1920 |
| `total()` | 像素总数（rows×cols） | 307200 |
| `isContinuous()` | 行与行之间是否无空隙 | 通常 true |
| `empty()` | 是否没有数据 | false |

**`step` 是最容易被忽略、也最容易导致 bug 的字段。** 它不一定等于 `cols × elemSize()`：

- 完整图像通常是紧凑的，`step = cols × elemSize`；
- 但如果你从大图里切一块 ROI（比如宽 100），ROI 的 `cols=100`，`step` 仍然等于**原图一行**的字节数（比如 3000），因为 ROI 的数据还嵌在原图里，行与行之间隔着原图的其他像素。

```text
原图一行： [ ROI 100 像素 ][ 原图剩余 900 像素 ]   step = 3000
ROI 第一行结束，下一行要跳 3000 字节，而不是 300 字节
```

所以：**遍历 ROI 时不能用"从第一个像素连续走 rows×cols 步"的写法**，除非 `isContinuous()` 为真。

**类型打包规则**（了解即可，不必背）：

```text
type = depth + ((channels - 1) << 3)
CV_8UC3 = 0 + (2 << 3) = 16
CV_32FC1 = 5
CV_32FC3 = 5 + 16 = 21
```

反过来用 `CV_MAT_DEPTH(type)` 取深度、`CV_MAT_CN(type)` 取通道数；C++ 里更常用 `img.depth()` / `img.channels()`。

#### 1.3 浅拷贝与深拷贝（本周最重要的概念）

```cpp
cv::Mat a = cv::imread("test.jpg");   // a 拥有数据，引用计数 = 1
cv::Mat b = a;                        // 浅拷贝：只复制头，引用计数 = 2
cv::Mat c = a.clone();                // 深拷贝：新开一块内存，引用计数各自 = 1
cv::Mat d;
a.copyTo(d);                          // 深拷贝的另一种写法

cv::Mat roi = a(cv::Rect(10, 10, 100, 100));  // ROI 也是浅拷贝！
roi.setTo(cv::Scalar(0, 0, 255));             // 会把 a 的对应区域改成红色
```

用一张图理解：

```text
a ─┐
   ├──> [同一块像素数据]        b = a       （浅拷贝，改 b 影响 a）
b ─┘

c ────> [新的一块像素数据]      c = a.clone()（深拷贝，互不影响）

a ────> [原图数据]
roi ──>       ↑ 指向原图中间某块，step 仍是原图 step
```

**什么时候会发生浅拷贝？**

- `Mat b = a;`
- 函数按值传参 `void f(cv::Mat m)`（但通常写 `const cv::Mat&` 避免）；
- `img(Rect(...))`、`img.row(y)`、`img.colRange(...)`；
- `img.reshape(...)`（改变行列/通道的"视角"，不复制数据）。

**什么时候需要深拷贝？**

- 你要修改副本但保留原图；
- 你要把 ROI 存起来，而原图可能被释放/复用；
- 你要把数据交给另一个线程，避免共享。

⚠️ **经典 bug**：

```cpp
cv::Mat makeImage() {
    cv::Mat img(100, 100, CV_8UC3);
    return img;            // 返回值是浅拷贝，但引用计数正确，安全
}

cv::Mat roi = big(cv::Rect(0, 0, 10, 10));
big.release();             // 释放 big 的头，但 roi 仍持有数据，引用计数 > 0，安全
```

引用计数会保证"还有 Mat 头指向数据"时数据不被释放。真正的坑是**逻辑上的共享**：你以为改了副本，其实改了原图。

#### 1.4 OpenCV 模块地图（知道去哪找函数）

| 模块 | 负责什么 | 本手册对应 |
|---|---|---|
| `core` | `Mat`、`Scalar`、`Point`、`Rect`、基本数学、`TickMeter` | W1~W2 |
| `imgproc` | 滤波、颜色转换、阈值、边缘、形态学、几何变换、轮廓、直方图 | W2~W6 |
| `imgcodecs` | `imread` / `imwrite` / `imdecode` / `imencode` | W1 |
| `highgui` | `imshow` / `waitKey` / `namedWindow` / trackbar | W1、W4 |
| `videoio` | `VideoCapture` / `VideoWriter` | W8 |
| `video` | 背景减除、光流、跟踪 | W8 |
| `calib3d` | 相机标定、`solvePnP`、单应、立体视觉 | W5、W10 |
| `features2d` | 角点、SIFT/ORB、描述子匹配 | W7 |
| `objdetect` | Haar、HOG、ArUco、QRCode、人脸检测 | W9 |
| `dnn` | 加载 ONNX 等模型做推理 | W9 |
| `photo` | 修复、去噪、HDR、无缝融合 | 选修 |
| `stitching` | 全景拼接 | W7 |

`#include <opencv2/opencv.hpp>` 会把常用模块都包含进来，学习期够用；工程化时可以只包含需要的头（如 `<opencv2/imgproc.hpp>`）以加快编译。

**先认识几个会反复出现的类型**：

| 类型 | 含义 | 构造/访问 | 易错点 |
|---|---|---|---|
| `cv::Point` / `Point2f` | 一个点 `(x, y)` | `Point(10, 20)`；`p.x`、`p.y` | 参数顺序是 x,y |
| `cv::Rect` | 矩形：左上角 + 宽高 | `Rect(10, 20, 100, 50)`；`r.x/r.y/r.width/r.height` | 不是右下角坐标 |
| `cv::Size` | 尺寸：宽、高 | `Size(640, 480)`；`s.width/s.height` | 与 `Mat(rows, cols)` 顺序相反 |
| `cv::Scalar` | 4 个 double，颜色/填充 | `Scalar(b, g, r)` | 顺序是 BGR |
| `cv::Vec3b` | 3 个 `uchar`（一个彩色像素） | `v[0]`、`v[1]`、`v[2]` | 下标不是 `.b/.g/.r` |
| `cv::Mat` | 图像/矩阵 | `rows/cols/at/ptr` | 宽高别写反 |

#### 1.5 读写与显示：每个参数都要知道

> **看到 `InputArray` / `OutputArray` 不要慌**：它们是 OpenCV 的参数包装，`Mat`、`std::vector<Point>`、`UMat` 都能传；初学阶段把它们当成"输入 / 输出"即可。`cv::noArray()` 表示"这个可选参数我不提供"（比如不用 mask）。
>
> **`cv::Scalar`** 本质是 4 个 `double`，常用来表示颜色（按 B、G、R、Alpha 顺序）或填充值；灰度图只用第一个分量。

🔧 **`cv::imread`**

```cpp
cv::Mat imread(const String& filename, int flags = IMREAD_COLOR);
```

| 参数 | 含义 |
|---|---|
| `filename` | 路径。相对路径相对于**进程工作目录** |
| `flags` | `IMREAD_COLOR`（默认，转成 3 通道 BGR，丢弃 alpha）<br>`IMREAD_GRAYSCALE`（转成 1 通道灰度）<br>`IMREAD_UNCHANGED`（原样读，保留 alpha/16 位） |

返回值：成功是 `Mat`，失败是**空 Mat**（`data == nullptr`），不抛异常。

🔧 **`cv::imwrite`**

```cpp
bool imwrite(const String& filename, InputArray img,
             const std::vector<int>& params = {});
```

- 格式由扩展名决定：`.jpg/.jpeg`、`.png`、`.bmp`、`.tif`、`.webp` 等；
- `params` 是"参数 ID + 值"的成对数组：
  - JPEG 质量：`{IMWRITE_JPEG_QUALITY, 0~100}`，默认 95，越低文件越小、块状伪影越明显；
  - PNG 压缩：`{IMWRITE_PNG_COMPRESSION, 0~9}`，默认 3，越高文件越小、编码越慢。
- 返回 `false` 表示写失败（目录不存在、无权限、扩展名不支持）。

🔧 **`cv::imshow` / `cv::waitKey` / `cv::namedWindow`**

```cpp
void imshow(const String& winname, InputArray mat);
int  waitKey(int delay = 0);
void namedWindow(const String& winname, int flags = WINDOW_AUTOSIZE);
```

- `imshow` 遇到 `CV_32F` 图像时，默认把 0~1 映射到 0~255 显示（不是自动拉伸）；`CV_16U` 会除以 256。显示前最好自己 `convertTo` 到 `CV_8U` 并确认范围。
- `waitKey(delay)`：`delay=0` 无限等；`delay>0` 等多少毫秒；返回按键 ASCII，没按键返回 -1。**它同时驱动 GUI 事件循环**，视频循环里必须调用。
- `namedWindow(..., WINDOW_NORMAL)` 允许鼠标缩放窗口；`WINDOW_AUTOSIZE`（默认）窗口跟图像一样大。
- 关闭窗口用 `destroyWindow` / `destroyAllWindows`。

⚠️ **不要用 `imshow` 做"图像检查"的唯一手段**。它的缩放、插值、颜色管理都会骗你的眼睛；定量比较要用数值（PSNR、像素差）和保存原图。

#### 1.6 程序化造图：不读文件也能玩

`Mat` 的构造函数可以直接分配并填充：

```cpp
cv::Mat img(480, 640, CV_8UC3, cv::Scalar(0, 0, 255));  // 高 480、宽 640、纯红
cv::Mat gray(480, 640, CV_8UC1, cv::Scalar(128));       // 中灰
cv::Mat black = cv::Mat::zeros(480, 640, CV_8UC3);      // 全黑
cv::Mat white = cv::Mat::ones(480, 640, CV_8UC1) * 255; // 全白（ones 是 1，要乘 255）
```

注意构造函数参数顺序是 **(rows, cols, type)**，即 **(高, 宽, 类型)**，和 `Size(width, height)` 相反。这是初学者高频错误。

**画图函数**（直接改像素，返回 void）：

```cpp
cv::circle(img, cv::Point(320, 240), 100, cv::Scalar(255, 255, 255), -1); // 实心白圆
cv::rectangle(img, cv::Rect(50, 50, 200, 100), cv::Scalar(0, 255, 0), 2); // 绿色空心矩形
cv::line(img, cv::Point(0, 0), cv::Point(639, 479), cv::Scalar(255, 0, 0), 3);
cv::putText(img, "OpenCV", cv::Point(50, 400),
            cv::FONT_HERSHEY_SIMPLEX, 1.5, cv::Scalar(0, 255, 255), 2, cv::LINE_AA);
```

- `Point(x, y)` 的顺序是 **(x, y)**，即 (列, 行)；
- `Rect(x, y, w, h)` 是**左上角坐标 + 宽高**；
- `thickness = -1` 表示填充；
- `LINE_AA` 是抗锯齿，线条更平滑但稍慢。

**逐像素写**（理解"图就是内存"）：

```cpp
cv::Mat grad(256, 256, CV_8UC1);
for (int y = 0; y < grad.rows; ++y)
    for (int x = 0; x < grad.cols; ++x)
        grad.at<uchar>(y, x) = cv::saturate_cast<uchar>(x);  // 从左到右 0→255
```

#### 🧪 实验 01（EXP-01）图像读写体检

**📝 任务**

1. 准备 3 张图：一张 JPG 照片、一张 PNG（带透明通道更好）、一张 BMP；没有就用画图/截图另存。
2. 编译并运行验证程序，打印每张图的 `rows / cols / channels / type / total / elemSize / step / isContinuous`。
3. 把同一张 JPG 分别以质量 10、95 另存，再把同一张图存成 PNG；用文件资源管理器看文件大小，记录到表格。(答：原图jpg：1992KB；jpg10：40KB；jpg95：320KB；JpgtoPng：2073KB)
4. 把质量 10 的 JPG 再读进来，和原图并排显示（或放大局部），观察块状伪影。

**代码提示**

```cpp
std::vector<int> q10{cv::IMWRITE_JPEG_QUALITY, 10};
std::vector<int> q95{cv::IMWRITE_JPEG_QUALITY, 95};
cv::imwrite("q10.jpg", img, q10);
cv::imwrite("q95.jpg", img, q95);
cv::imwrite("lossless.png", img);
```

**✅ 验收**

- 能指着输出解释：`rows` 是高、`cols` 是宽、`step` 是一行字节数；
- 能回答"有损/无损压缩体现在哪"：JPEG 把图像分成 8×8 小块做**离散余弦变换（DCT）**，再把高频系数除以较大的量化步长——很多高频变成 0，丢掉的信息回不来，所以有损；PNG 只做无损熵编码；
- 能解释为什么质量 10 的文件小很多、放大后出现 8×8 块状纹理（量化太重，块内高频被抹平，块边界对不齐）。

**思考题**：同一张图存成 BMP 为什么比 PNG 大很多？（BMP 基本不压缩，逐像素存；PNG 用 DEFLATE 无损压缩。）

#### 🧪 实验 02（EXP-02）程序化造图

**📝 任务**：不读任何文件，生成三张图并保存：

1. **水平渐变灰度图**：宽 256、高 256，从左到右 0→255；
2. **红绿蓝三色竖条纹**：宽 300、高 200，三等分；
3. **黑底白色实心圆**：半径 80，圆心在图像中心，并用 `putText` 写上 "OpenCV"。

**代码提示**

```cpp
cv::Mat grad(256, 256, CV_8UC1);
for (int y = 0; y < grad.rows; ++y)
    for (int x = 0; x < grad.cols; ++x)
        grad.at<uchar>(y, x) = cv::saturate_cast<uchar>(255.0 * x / (grad.cols - 1));

cv::Mat stripes(200, 300, CV_8UC3, cv::Scalar(0, 0, 0));
stripes.colRange(0, 100).setTo(cv::Scalar(255, 0, 0));    // 蓝
stripes.colRange(100, 200).setTo(cv::Scalar(0, 255, 0));  // 绿
stripes.colRange(200, 300).setTo(cv::Scalar(0, 0, 255));  // 红

cv::Mat canvas(400, 400, CV_8UC3, cv::Scalar(0, 0, 0));
cv::circle(canvas, cv::Point(200, 200), 80, cv::Scalar(255, 255, 255), -1);
cv::putText(canvas, "OpenCV", cv::Point(120, 360),
            cv::FONT_HERSHEY_SIMPLEX, 1.2, cv::Scalar(0, 255, 0), 2, cv::LINE_AA);
```

**✅ 验收**

- 三张图都能保存并打开；
- 能解释 `colRange` 返回的是浅拷贝，所以 `setTo` 能改到原图；
- 能解释 `saturate_cast<uchar>` 在干什么（把浮点结果安全地夹到 0~255）。

**思考题**：如果把渐变循环写成 `grad.at<uchar>(x, y)` 会怎样？（x、y 反了：`at` 的第一个参数是行号 y。图像会转置，甚至越界。）

#### 🧠 周末自测（闭卷回答，答案在下面）

1. 1920×1080 的 `CV_8UC3` 图占多少字节？
2. `Mat a = imread(...); Mat b = a;` 改 `b` 的像素会影响 `a` 吗？为什么？
3. OpenCV 彩色图为什么是 BGR 而不是 RGB？
4. `imread` 失败时返回什么？最稳妥的判断写法？
5. `Mat(480, 640, CV_8UC3)` 里 480 和 640 分别是什么？
6. `step` 和 `cols × elemSize()` 一定相等吗？什么情况下不等？

**💡 答案**

1. 1920×1080×3 = 6,220,800 字节 ≈ 5.93 MiB。
2. 会。`b = a` 是浅拷贝，两个头共享同一块像素数据和引用计数。
3. 兼容早期 Windows BMP 的内存布局（BGR），历史遗留。
4. 返回空 `Mat`（`data == nullptr`），不抛异常；用 `if (img.empty())` 判断。
5. 480 是高（rows），640 是宽（cols）。
6. 不一定。ROI/子矩阵的 `step` 仍等于原图一行字节数，通常大于 `cols × elemSize()`；只有连续内存（`isContinuous()`）时才相等。

---

<a id="w2"></a>

### 第 2 周：像素遍历、通道与混合

> **本周目标**：能自己写循环改每一个像素；理解颜色空间和 mask；能定量比较不同写法的性能。这是"从会用 API 到能实现算法"的第一步。

#### 2.1 坐标与内存地址：把二维图压成一维内存

📖 图像在内存里是**按行连续存放**的（row-major）：

```text
像素 (x=0,y=0) (x=1,y=0) (x=2,y=0) ... (x=0,y=1) (x=1,y=1) ...
```

访问像素 `(x, y)` 的地址：

```text
addr = data + y × step + x × elemSize()
```

- `y` 是行号（从 0 开始，向下增大）；
- `x` 是列号（从 0 开始，向右增大）；
- `step` 是一行的字节数。

**务必记住：`at<T>(y, x)` 的第一个参数是行，第二个是列。** 写成 `at<T>(x, y)` 是最常见的崩溃/花屏原因之一。

#### 2.2 三种遍历方式：先能写，再谈快

以"整图反色"（每个通道 `255 - v`）为例。

**方式 1：`at<T>(y, x)`——最直观，最慢**

```cpp
for (int y = 0; y < img.rows; ++y)
    for (int x = 0; x < img.cols; ++x) {
        cv::Vec3b& p = img.at<cv::Vec3b>(y, x);
        p[0] = 255 - p[0];
        p[1] = 255 - p[1];
        p[2] = 255 - p[2];
    }
```

- `cv::Vec3b` = 3 个 `uchar` 的定长向量，`p[0]/p[1]/p[2]` 对应 B/G/R；
- `at` 在 Debug 下带边界断言，Release 下每次都要算地址、有函数调用开销，编译器不容易向量化。

**方式 2：行指针 `ptr<T>(y)`——推荐**

```cpp
for (int y = 0; y < img.rows; ++y) {
    cv::Vec3b* row = img.ptr<cv::Vec3b>(y);   // 第 y 行首像素的指针
    for (int x = 0; x < img.cols; ++x) {
        row[x][0] = 255 - row[x][0];
        row[x][1] = 255 - row[x][1];
        row[x][2] = 255 - row[x][2];
    }
}
```

- 每行只取一次行首指针，内层用普通指针下标，编译器可以做循环优化/SIMD；
- 这是日常手写像素处理的标准写法。

**方式 3：迭代器 / `Mat_<T>`——更 C++，性能接近指针**

```cpp
cv::Mat_<cv::Vec3b> m = img;   // 轻量包装，不复制数据；类型必须匹配
for (int y = 0; y < m.rows; ++y)
    for (int x = 0; x < m.cols; ++x)
        m(y, x) = cv::Vec3b(255, 255, 255) - m(y, x);

// 或标准迭代器
auto it = img.begin<cv::Vec3b>();
auto end = img.end<cv::Vec3b>();
for (; it != end; ++it)
    *it = cv::Vec3b(255, 255, 255) - *it;
```

`Mat_<T>` 在编译期知道类型，`m(y,x)` 比 `at<T>` 少一次类型检查；`Vec3b` 支持逐元素减法（`cv::Vec` 重载了运算符）。

**方式 4：连续内存一维遍历——最快，但只对连续图有效**

```cpp
if (img.isContinuous()) {
    cv::Vec3b* p = img.ptr<cv::Vec3b>(0);
    size_t n = img.total();               // 像素个数
    for (size_t i = 0; i < n; ++i)
        p[i] = cv::Vec3b(255, 255, 255) - p[i];
}
```

⚠️ **只能在 `isContinuous()` 为真时用**。ROI 通常不连续，强行 `p[i]` 会把别的行/别的图的数据也改掉。

**为什么 `at` 慢？**

1. 每像素一次函数调用（Release 可能内联，但不保证）；
2. 每次都要按 `step` 计算地址；
3. Debug 下有 `CV_DbgAssert` 边界检查；
4. 编译器难以证明"没有别名"，不敢向量化。

实际差距取决于编译器和图像大小，通常 `ptr` 比 `at` 快 2~10 倍；连续一维版本还可能再快一点。**但不要为了快而牺牲正确性**：先写对，再用 `TickMeter` 测，最后才优化。

#### 2.3 颜色空间：RGB 不是唯一选择

📖 **颜色空间**就是"用哪几个数描述颜色"的一套约定。同一张图可以换不同的坐标系表示，信息不变，但某些操作会变得简单。

**BGR**：OpenCV 默认。适合显示、保存。

**灰度（GRAY）**：`Y = 0.299R + 0.587G + 0.114B`（人眼对绿色最敏感）。适合边缘、轮廓、阈值，因为只处理一个通道，快且不受颜色干扰。

**HSV**：用**色相（Hue）、饱和度（Saturation）、明度（Value）**描述颜色，更接近人的直觉。

- **H（色相）**：是什么颜色，绕色环 0°~360°；
- **S（饱和度）**：颜色有多纯，0 是灰白，255 是鲜艳；
- **V（明度）**：有多亮，0 是黑。

OpenCV 的 `CV_8U` HSV 图里：

- **H 被压缩到 0~179**（因为 360 放不进 0~255，统一除以 2）；
- S、V 是 0~255。

为什么用 HSV 抠颜色？因为在 BGR 里"蓝色"的 B 高、G/R 低，但光照变化会让三个值一起变；在 HSV 里，光照主要影响 V，颜色本身由 H 决定，**设定 H 的范围就能稳定地找颜色**。

```cpp
cv::Mat hsv;
cv::cvtColor(img, hsv, cv::COLOR_BGR2HSV);   // 8 位图：H∈[0,179]
cv::Mat mask;
cv::inRange(hsv, cv::Scalar(100, 80, 80), cv::Scalar(140, 255, 255), mask);
// 蓝色 H 大约 120；范围要留余量
```

常见 H 范围（8 位）：红 0~10 与 170~179（跨越 0，要两个区间合并）、橙 11~25、黄 26~34、绿 35~85、青 86~99、蓝 100~140、紫 141~169。

**YCrCb / Lab**：把亮度与色度分离。做直方图均衡时，只处理亮度通道（Y 或 L），避免颜色失真（W3 用）。

🔧 **`cvtColor`**

```cpp
void cvtColor(InputArray src, OutputArray dst, int code, int dstCn = 0);
```

常用 `code`：`COLOR_BGR2GRAY`、`COLOR_GRAY2BGR`、`COLOR_BGR2HSV`、`COLOR_HSV2BGR`、`COLOR_BGR2YCrCb`、`COLOR_BGR2Lab`、`COLOR_BGR2RGB`。

⚠️ 转换不是"无损可逆"的：BGR→灰度会丢颜色；BGR→HSV→BGR 在 8 位下会有舍入误差。

#### 2.4 通道操作：拆分、合并、提取

```cpp
std::vector<cv::Mat> ch;
cv::split(img, ch);          // ch[0]=B, ch[1]=G, ch[2]=R，每个都是 CV_8UC1
cv::Mat blue = ch[0];

cv::Mat merged;
cv::merge(ch, merged);       // 再合回 3 通道

cv::Mat onlyG;
cv::extractChannel(img, onlyG, 1);   // 直接取 G 通道

// 更灵活的底层 API：把输入通道 0（B）复制到单通道输出
cv::Mat onlyB(img.rows, img.cols, CV_8UC1);
std::vector<cv::Mat> src{img}, dst{onlyB};
cv::mixChannels(src, dst, std::vector<int>{0, 0});
```

📖 **`mixChannels` 参数速查**：

- `src{img}` / `dst{onlyB}`：`mixChannels` 接收的是**图像数组**（`InputArrayOfArrays`），单张图也要先包进 vector；`src[0]` 是 `img`，`dst[0]` 是 `onlyB`。
- **输出必须提前分配**：`onlyB` 要先有正确的尺寸/类型/通道数，函数不会帮你创建输出。
- `std::vector<int>{0, 0}` 是 `fromTo`，每两个数一组：`{源通道索引, 目标通道索引}`。`{0, 0}` 表示 `src` 的通道 0 → `dst` 的通道 0；两边都只有一张图时，就是 `img` 的 B 通道 → `onlyB`。
- 通道编号**连续累加**：`src={imgA(3通道), imgB(3通道)}` 时，`imgA` 是 0/1/2，`imgB` 是 3/4/5；`dst` 同理。例如 `dst={outA(2通道), outB(2通道)}` 时，`{3, 2, 4, 3}` 表示 `imgB` 的 B、G → `outB` 的 ch0、ch1。

只取一个通道时，`extractChannel` / `split` 更直接；`mixChannels` 的优势是**多图之间搬通道、只搬部分通道、重排通道**（如 BGR→RGB：`{0,2, 1,1, 2,0}`）。

⚠️ `fromTo` 长度必须是偶数；数字是**通道索引**不是图像索引；源索引为负时目标通道填 0；函数返回 `void`，直接修改 `dst`。

显示单通道时，`imshow` 会把它当灰度图显示。若想用彩色看"蓝色分量"，可以 `cvtColor(blue, blueBGR, COLOR_GRAY2BGR)` 再显示。

#### 2.5 图像算术：饱和、加权、位运算

**饱和（saturate）**：8 位图像的运算结果超出 0~255 时，OpenCV 的函数会**夹住**而不是回绕：

```cpp
cv::saturate_cast<uchar>(300)   // 255
cv::saturate_cast<uchar>(-5)    // 0
cv::saturate_cast<uchar>(3.7)   // 4（四舍五入）
```

⚠️ **"夹住"不是 `uchar` 类型自带的能力，而是 OpenCV 的函数和 `saturate_cast` 专门做的检查。** 如果自己写循环、用普通的 `unsigned char` 存结果，C++ 的规则是"只保留低 8 位"，也就是回绕。同样是 200 + 100 = 300：

```cpp
cv::add(a, b, dst);                 // OpenCV 函数：内部调用 saturate_cast → 255
cv::saturate_cast<uchar>(300);      // 手动循环里显式调用           → 255
unsigned char c = 200 + 100;        // 普通类型转换：只保留低 8 位   → 44
dst.at<uchar>(y, x) = a + b;        // 手动循环里忘了 saturate_cast → 44
```

300 的二进制是 `1 0010 1100`（9 位），放进 8 位的 `uchar` 时最高位被丢掉，剩下 `0010 1100` = 44。本该更亮的像素反而变暗，所以画面里亮的地方会出现诡异的暗斑。（`200 + 100` 这一步本身不溢出——`uchar` 会先提升成 `int` 再相加；回绕发生在把结果**存回 8 位变量**的那一刻。）

规则：**自己写像素运算，结果一定经过 `cv::saturate_cast`；用 OpenCV 的 `add` / `addWeighted` 等函数则不用操心。**

🔧 **`add` / `subtract` / `addWeighted`**

```cpp
cv::Mat dst;
cv::add(a, b, dst);                       // dst = saturate(a + b)
cv::subtract(a, b, dst);                  // dst = saturate(a - b)
cv::addWeighted(a, 0.7, b, 0.3, 10, dst); // dst = saturate(0.7a + 0.3b + 10)
cv::absdiff(a, b, dst);                   // dst = |a - b|
```

📖 **混合（blend）**：输出的每个像素，都是两张图对应像素的**加权平均**。可以想象成把两张透明胶片叠在一起：一张 70% 不透明、另一张 30%，看到的画面就是"七成 A 加三成 B"。**淡入淡出**是混合在视频里的用法：转场时让 A 的权重逐帧从 1 降到 0、B 的权重从 0 升到 1，画面就从 A 平滑过渡到 B（A 淡出、B 淡入）。

`addWeighted` 就是做这件事的标准函数，公式：

```text
dst(x,y) = saturate_cast(α·src1(x,y) + β·src2(x,y) + γ)
```

函数签名 `addWeighted(src1, alpha, src2, beta, gamma, dst)` 和公式一一对应：

| 参数 | 公式里 | 意义 | 直觉 |
|---|---|---|---|
| `alpha` | α | 第一张图的权重 | `src1` 的"不透明度" |
| `beta` | β | 第二张图的权重 | `src2` 的"不透明度" |
| `gamma` | γ | 最后加到每个像素上的常数 | 整体提亮（大于 0）或压暗（小于 0），与两张图的内容无关 |

`src2` 必须和 `src1` 尺寸相同、通道数相同；彩色图的三个通道各自独立计算。

**手算**：某个像素 `src1 = 100`、`src2 = 200`，取 `alpha = 0.7`、`beta = 0.3`、`gamma = 10`（就是上面代码里的那组参数）：

```text
0.7 × 100 + 0.3 × 200 + 10 = 70 + 60 + 10 = 140
```

**`α + β` 决定整体亮度**（设两张图在某个位置都是 100）：

| α + β | 例子 | 结果 | 效果 |
|---|---|---|---|
| 等于 1 | α = β = 0.5 | 100 | 亮度不变，只是内容互相"渗透"，叫**插值混合**；两张图相同的地方保持原样 |
| 大于 1 | α = β = 1 | 200 | 整体变亮（极端情况就是 `a + b`，大面积饱和成白） |
| 小于 1 | α = β = 0.3 | 60 | 整体变暗 |

`α + β = 1` 时，让 β 从 0 连续变到 1，输出就从 `src1` 线性"走到" `src2`，这正是淡入淡出要的效果（实验 05）。同一性质还有别的用法：W3 的锐化 `addWeighted(src, 1.5, blurred, -0.5, 0, sharp)` 也满足 `α + β = 1`，所以平坦区域（`src` 和 `blurred` 相等的地方）亮度不变，只有有细节的地方被增强。

**位运算**：把像素当二进制，逐位 AND/OR/NOT/XOR。最常用的是 **mask**：

```cpp
cv::Mat mask = ...;                       // CV_8UC1，非零=保留
cv::Mat out;
cv::bitwise_and(img, img, out, mask);     // 只保留 mask 非零处；其余保持 out 原样（新建的 out 即 0）
```

`bitwise_and(img, img, out, mask)` 看起来奇怪（自己与自己 AND），其实是"用 mask 选择像素"的惯用法：自己和自己 AND 结果还是自己，所以 mask 非零处得到 `img` 的原值。对单通道 mask 来说，它和 `img.copyTo(out, mask)` 的效果完全相同。

**mask 的三条规则**：

1. **尺寸必须和 `img` 完全相同**（宽、高都一样），而且是按**位置**一一对应的：mask 第 `y` 行第 `x` 列的值，决定 `img` 第 `y` 行第 `x` 列那个像素的去留。注意不是"像素总数相同"——4×6 的图配 6×4 的 mask 同样是 24 个像素，OpenCV 会直接断言报错。
2. **mask 是单通道 8 位（`CV_8UC1`）**，`img` 可以是 1、3、4 通道。一个 mask 像素管 `img` 对应像素的**全部通道**，所以彩色图配的 mask 仍然只有一个通道。
3. **只看是否为 0**：非 0（1、128、255 都一样）= 保留，0 = 不动。

⚠️ **mask 为 0 的地方，`out` 是"保持原样"，不是"置 0"。** `out` 是函数内部新建的（比如上面的 `cv::Mat out;`），原样就是 0，所以看起来是黑底；如果 `out` 里本来有图，mask 之外的画面会被原封不动地保留。实验 05 的 `logo.copyTo(roi, logoMask)` 正是靠这一点实现"无缝贴图"：`roi` 是 canvas 的一块，logo 轮廓之外仍然是 canvas 原来的内容。

#### 2.6 ROI 与 mask：图像处理的"选区"

**ROI（矩形选区）**：

```cpp
cv::Rect r(100, 50, 200, 150);       // x=100, y=50, w=200, h=150
cv::Mat roi = img(r);                // 浅拷贝，共享数据
roi.setTo(cv::Scalar(0, 0, 255));    // 直接把原图这块涂红

cv::Mat copy = img(r).clone();       // 需要独立副本时 clone
```

也可以按行/列范围：

```cpp
cv::Mat rows = img.rowRange(0, 100);          // 前 100 行
cv::Mat cols = img.colRange(50, 150);         // 第 50~149 列
cv::Mat block = img(cv::Range(0, 100), cv::Range(50, 150));
```

⚠️ `Rect` 必须完全落在图像内，否则 `at`/`setTo` 会越界；需要安全裁剪时用 `r & cv::Rect(0, 0, img.cols, img.rows)` 求交集。

**mask（像素级选区）**：和原图同尺寸的 `CV_8UC1`，非零处"允许"，零处"不允许"。

```cpp
cv::Mat result(img.size(), img.type(), cv::Scalar(0, 0, 0));
img.copyTo(result, mask);            // 只复制 mask 非零的像素
img.setTo(cv::Scalar(0, 255, 0), mask);  // 只把 mask 区域涂绿
```

**ROI 与 mask 的区别**：ROI 是矩形范围（快、简单）；mask 可以是任意形状（灵活、稍慢）。抠一个圆形物体、按颜色选区域，都必须用 mask。

#### 2.7 性能测量：不要凭感觉

🔧 **`cv::TickMeter`**

```cpp
cv::TickMeter tm;
tm.start();
for (int i = 0; i < 10; ++i) {
    // 被测代码
}
tm.stop();
double avg = tm.getTimeMilli() / 10;   // 平均每帧多少毫秒
std::cout << "avg " << avg << " ms, fps " << 1000.0 / avg << '\n';
// 注意：TickMeter::getFPS() 统计的是 start/stop 次数，不是循环迭代次数；
// 想按帧率用 1000/平均每帧毫秒更直观。
```

要点：

1. **Release 模式测**，Debug 的数字没有参考价值；
2. **先跑 1~2 次预热**（缓存、CPU 升频），再计时；
3. 多跑几次取平均，图像处理受缓存和线程调度影响大；
4. 只测你关心的那段，不要把 `imshow`/`waitKey` 算进去（它们包含 GUI 等待）；
5. 记录图像尺寸、类型、CPU、编译选项，否则数据无法复现。

#### 🧪 实验 03（EXP-03）三种遍历性能对比

**📝 任务**

1. 准备一张 ≥1080p 的彩色图；
2. 分别用 `at`、行指针、`Mat_` 迭代器做整图反色，各跑 10 次取平均；
3. 再加一个"连续内存一维指针"版本（先用 `isContinuous()` 判断）；
4. 输出表格：方法 / 总耗时 / 每帧耗时 / 相对倍数；
5. 把同一张图切成一个 ROI（比如 800×600），重复实验，观察一维版本是否还能用。

**代码骨架**

```cpp
template <class F>
double bench(F f, int n = 10) {
    f();                                  // 预热
    cv::TickMeter tm;
    tm.start();
    for (int i = 0; i < n; ++i) f();
    tm.stop();
    return tm.getTimeMilli() / n;
}

double t1 = bench([&] {
    for (int y = 0; y < img.rows; ++y)
        for (int x = 0; x < img.cols; ++x) {
            auto& p = img.at<cv::Vec3b>(y, x);
            p = cv::Vec3b(255, 255, 255) - p;
        }
});
```

**✅ 验收**

- 能解释性能差异来源（函数调用、地址计算、边界检查、向量化、连续性）；
- 能说明为什么 ROI 上的一维遍历是错的；
- 表格数据是自己机器上测出来的，不是抄的。

#### 🧪 实验 04（EXP-04）通道与颜色空间

**📝 任务**

1. 读一张彩色图，`split` 出 B/G/R 三个通道，分别显示（灰度显示即可）；
2. 转 HSV，用 `inRange` 提取画面中的蓝色物体，得到二值 mask；
3. 用 `bitwise_and` 或 `copyTo(mask)` 把蓝色区域抠出来，背景置黑；
4. 用 trackbar 调 H 的下界/上界，观察 mask 变化（trackbar 写法见 W4，可先硬编码）。

**代码提示**

```cpp
cv::Mat hsv, mask;
cv::cvtColor(img, hsv, cv::COLOR_BGR2HSV);
cv::inRange(hsv, cv::Scalar(100, 80, 80), cv::Scalar(140, 255, 255), mask);

cv::Mat blueOnly;
img.copyTo(blueOnly, mask);          // 背景为黑
```

**✅ 验收**

- 能解释 H=120 为什么对应蓝色；
- 能解释 S/V 的下界太低会引入什么（灰白/暗部噪声）；
- 能说出 mask 必须是 `CV_8UC1`、尺寸一致。

#### 🧪 实验 05（EXP-05）混合与 ROI 叠加

**📝 任务**

1. 用 `addWeighted` 做两张图淡入淡出，按键或 trackbar 改变权重；
2. 准备一个小 logo（黑底），用 ROI + mask 无缝贴到大图指定位置；
3. 对比"直接 copyTo 不带 mask"和"带 mask"的效果差异。

**代码提示**

```cpp
cv::Rect dstRect(x, y, logo.cols, logo.rows);
cv::Mat roi = canvas(dstRect);

cv::Mat logoMask;
cv::cvtColor(logo, logoMask, cv::COLOR_BGR2GRAY);
cv::threshold(logoMask, logoMask, 10, 255, cv::THRESH_BINARY);  // 非黑区域=255
logo.copyTo(roi, logoMask);
```

**✅ 验收**

- 能说清"为什么贴图要 mask"：logo 的黑底如果直接覆盖，会在大图上留一个黑方块；mask 只复制 logo 的非黑像素；
- 能解释 `roi` 是浅拷贝，所以 `copyTo` 能写回 `canvas`。

#### 🧠 周末自测（答案在下面）

1. HSV 里 H 为什么是 0~179？
2. `saturate_cast<uchar>(300)` 结果是多少？
3. ROI 切片后修改像素，原图会变吗？为什么？
4. `addWeighted(a, 0.5, b, 0.5, 0, dst)` 的数学表达式是什么？
5. mask 是什么类型？非零值代表什么？
6. 为什么性能测试要用 Release？

**💡 答案**

1. 8 位图一个通道只能存 0~255，而色相是 0~360°，OpenCV 统一除以 2，变成 0~179。
2. 255（饱和夹住）。
3. 会。ROI 是浅拷贝，共享原图数据，只是头里的 `cols/rows/step` 不同。
4. `dst = 0.5a + 0.5b`（再饱和到 0~255）。
5. `CV_8UC1`，与原图同尺寸；非零表示该像素参与处理/保留。
6. Debug 版带大量断言、不优化，可能慢 10~50 倍，测出的相对性能会失真。

[↑ 回到目录](#toc)

---

<a id="stage2"></a>

## 阶段二：核心图像处理（W3~W5）

<a id="w3"></a>

### 第 3 周：滤波与直方图

> **本周目标**：理解"卷积"这个图像处理最核心的操作；能用四种滤波对付不同噪声；能用直方图判断一张图亮不亮、对比度够不够，并做增强。

#### 3.1 卷积：图像处理的第一块基石

📖 **一句话**：卷积就是拿一个很小的"权重模板"（叫**核 / kernel**）在图像上逐像素滑动，每到一个位置，把模板覆盖的像素按权重加起来，结果写到输出图对应位置。

**手算一个例子**。假设图像某 3×3 邻域是：

```text
10  20  30
40  50  60
70  80  90
```

核是"3×3 均值"：

```text
1/9  1/9  1/9
1/9  1/9  1/9
1/9  1/9  1/9
```

把对应位置相乘再相加：

```text
(10+20+30+40+50+60+70+80+90) / 9 = 450 / 9 = 50
```

所以输出图这个位置的值是 50——正好是邻域平均值，这就是**均值模糊**。

如果核是：

```text
0  0  0
0  1  0
0  0  0
```

输出等于输入（恒等变换）。

如果核是：

```text
0  -1   0
-1  5  -1
0  -1   0
```

中心像素乘 5，减去上下左右，结果会放大"中心与邻居的差异"——这就是**锐化**。

**几个必须建立的概念**：

1. **核的大小**通常是奇数（3×3、5×5），因为要有一个中心像素；
2. **权重和**决定亮度：均值核权重和为 1，输出亮度不变；全 1 的核权重和为 9，输出会亮 9 倍；
3. **边界怎么办**：核滑到图像边缘时，窗口会超出图像。OpenCV 用 `borderType` 决定怎么补：
   - `BORDER_CONSTANT`：补常数（默认 0，黑边）；
   - `BORDER_REPLICATE`：复制边缘像素；
   - `BORDER_REFLECT`：镜像（`abcd` → `cb|abcd|cb`）；
   - `BORDER_REFLECT_101`（`BORDER_DEFAULT`）：不重复边缘的镜像（`abcd` → `dc|abcd|ba`）；
   - `BORDER_WRAP`：循环。
4. **卷积 vs 相关**：数学上的卷积会把核翻转 180°，而 `filter2D` 实际做的是**相关**（不翻转）。对均值、高斯、拉普拉斯这些对称核，两者结果一样；只有方向性核才需要在意。初学阶段不用纠结。

🔧 **`cv::filter2D`**

```cpp
void filter2D(InputArray src, OutputArray dst, int ddepth,
              InputArray kernel,
              Point anchor = Point(-1, -1),
              double delta = 0,
              int borderType = BORDER_DEFAULT);
```

| 参数 | 含义 |
|---|---|
| `ddepth` | 输出深度。`-1` 表示与输入相同；要保留负梯度用 `CV_16S`/`CV_32F` |
| `kernel` | 核，`Mat` 或 `Mat_<float>`，通常 `CV_32F` |
| `anchor` | 核的锚点，默认 `(-1,-1)` 表示中心 |
| `delta` | 算完后统一加上的常数（提亮/压暗） |
| `borderType` | 边界填充方式 |

```cpp
cv::Mat k = (cv::Mat_<float>(3, 3) <<
    1/9.f, 1/9.f, 1/9.f,
    1/9.f, 1/9.f, 1/9.f,
    1/9.f, 1/9.f, 1/9.f);
cv::Mat blurred;
cv::filter2D(src, blurred, -1, k);
```

⚠️ 对 8 位图做带负权重的核（锐化、边缘），`ddepth=-1` 会把负结果直接截成 0，丢掉一半响应，看起来"没锐化/边缘不全"。正确做法：`ddepth=CV_16S` 或 `CV_32F`，最后再 `convertScaleAbs` 转回 8 位。

#### 3.2 噪声：滤波要对付的敌人

📖 **噪声**是图像里"本不该有"的随机像素变化。常见三类：

| 噪声 | 表现 | 来源 | 适合的滤波 |
|---|---|---|---|
| 高斯噪声 | 每个像素加一个正态分布的随机值，整体"沙沙" | 传感器热噪声、暗光 | 高斯滤波、双边滤波 |
| 椒盐噪声 | 随机出现纯黑/纯白点（像撒了盐和胡椒） | 传输错误、坏点 | **中值滤波** |
| 斑点噪声 | 乘性噪声，颗粒感 | 雷达/超声 | 中值、双边、非局部均值 |

**生成高斯噪声**（推荐用浮点，避免 8 位饱和）：

```cpp
cv::Mat noise(img.size(), CV_32FC3);
cv::randn(noise, 0, 25);                 // 均值 0，标准差 25

cv::Mat f;
img.convertTo(f, CV_32FC3);
cv::Mat noisyF = f + noise;
cv::Mat noisy;
noisyF.convertTo(noisy, CV_8UC3);        // 自动饱和回 0~255
```

**生成椒盐噪声**：

```cpp
cv::Mat sp = img.clone();
cv::RNG rng(12345);
int count = sp.total() / 100;            // 约 1% 像素
for (int i = 0; i < count; ++i) {
    int x = rng.uniform(0, sp.cols);
    int y = rng.uniform(0, sp.rows);
    sp.at<cv::Vec3b>(y, x) = (i % 2) ? cv::Vec3b(255, 255, 255)
                                    : cv::Vec3b(0, 0, 0);
}
```

#### 3.3 四种常用滤波：各自适合什么

**① 均值滤波 `blur`**

```cpp
void blur(InputArray src, OutputArray dst, Size ksize,
          Point anchor = Point(-1,-1), int borderType = BORDER_DEFAULT);
```

- 核内所有像素权重相同，取平均；
- 快，但会把边缘也糊掉；
- `ksize` 越大越模糊。

**② 高斯滤波 `GaussianBlur`**

```cpp
void GaussianBlur(InputArray src, OutputArray dst, Size ksize,
                  double sigmaX, double sigmaY = 0,
                  int borderType = BORDER_DEFAULT);
```

- 权重按二维高斯分布，离中心越近权重越大；
- 比均值滤波"自然"，边缘保留稍好；
- **`ksize` 通常是正奇数**；也可以传 `Size(0,0)`，让 OpenCV 根据 `sigma` 自动算核大小（此时 `sigma` 必须 >0）；
- `sigmaX=0` 时由 `ksize` 自动推算（`sigma ≈ 0.3×((ksize-1)×0.5 - 1) + 0.8`）；
- 高斯核可分离（先横后竖），所以大核也不算太慢。

```cpp
cv::GaussianBlur(src, dst, cv::Size(5, 5), 1.5);
```

**③ 中值滤波 `medianBlur`——椒盐噪声克星**

```cpp
void medianBlur(InputArray src, OutputArray dst, int ksize);
```

- 把邻域内所有像素**排序，取中位数**，而不是平均；
- 一个极端的白点（255）在排序后会被排到两端，中位数不受它影响，所以能"无视"椒盐点；
- `ksize` 是奇数且 >1（如 3、5、7）；核越大越干净，但也越慢、细节损失越多；
- 对高斯噪声效果一般（中位数不是最优估计）。

**④ 双边滤波 `bilateralFilter`——保边去噪**

```cpp
void bilateralFilter(InputArray src, OutputArray dst, int d,
                     double sigmaColor, double sigmaSpace,
                     int borderType = BORDER_DEFAULT);
```

- 权重 = **空间距离高斯** × **颜色差异高斯**；
- 空间上近的像素权重大；颜色差得多的像素权重小；
- 所以"同一块皮肤内部"会被平滑，而"皮肤与背景的边界"因为颜色差大而保留；
- `d`：邻域直径，`<=0` 时由 `sigmaSpace` 推算；
- `sigmaColor`：颜色容忍度，越大越多颜色被混在一起（太大会把边缘也糊掉）；
- `sigmaSpace`：空间影响范围；
- 慢（每像素要算邻域内所有像素的颜色差），实时应用要控制 `d`。

```cpp
cv::bilateralFilter(src, dst, 9, 75, 75);
```

**怎么选？**

| 需求 | 首选 |
|---|---|
| 快速轻微模糊、预处理 | `blur` 或小核 `GaussianBlur` |
| 高斯噪声 | `GaussianBlur` |
| 椒盐噪声 | `medianBlur` |
| 去噪但必须保边（人脸/医学） | `bilateralFilter` |
| 二值图去小噪点 | 形态学开运算（W4） |

#### 3.4 锐化与反锐化掩模

锐化的本质是**增强高频（边缘）**。最常用的 3×3 锐化核：

```text
 0  -1   0
-1   5  -1
 0  -1   0
```

中心权重 5，四邻 -1，权重和 = 1，所以整体亮度不变，但中心与邻居的差异被放大。

```cpp
cv::Mat k = (cv::Mat_<float>(3, 3) << 0, -1, 0, -1, 5, -1, 0, -1, 0);
cv::Mat sharp16;
cv::filter2D(src, sharp16, CV_16S, k);
cv::Mat sharp;
cv::convertScaleAbs(sharp16, sharp);     // 取绝对值并转 8 位
```

**反锐化掩模（unsharp mask）** 是更可控的锐化：

```text
锐化图 = 原图 × (1 + amount) - 模糊图 × amount
```

```cpp
cv::Mat blurred;
cv::GaussianBlur(src, blurred, cv::Size(0, 0), 2.0);
cv::addWeighted(src, 1.5, blurred, -0.5, 0, sharp);
```

`amount` 越大越锐，但会放大噪声、产生白边（halo）。

#### 3.5 怎么客观评价去噪效果：PSNR

📖 **PSNR（峰值信噪比）** 衡量"处理后的图与干净原图差多少"，单位 dB：

```text
MSE = 所有像素、所有通道的 (a-b)² 的平均值
PSNR = 10 × log10(255² / MSE)
```

- 完全一样：MSE=0，PSNR 趋于无穷（代码里要单独处理）；
- 差异越大，PSNR 越小；
- 经验：>30 dB 很好，25~30 dB 可接受，<20 dB 肉眼明显变差；
- **局限**：它只看数值差异，不看人眼感受。模糊一张图可能 PSNR 不低，但看起来"糊"；双边滤波保边好，PSNR 却可能不如高斯。

```cpp
double psnr = cv::PSNR(clean, denoised);   // 尺寸、类型必须一致
```

#### 3.6 直方图：一张图的"亮度户口本"

📖 **直方图**统计每个亮度值有多少个像素。横轴是 0~255，纵轴是该亮度的像素数。

- 整体偏左：图偏暗；偏右：偏亮；
- 集中在中间一小段：对比度低（灰蒙蒙）；
- 铺满整个 0~255：对比度高；
- 出现两个峰（双峰）：常见于"前景/背景"分明的图，适合用 OTSU 阈值（W4）。

🔧 **`calcHist`**

```cpp
void calcHist(const Mat* images, int nimages,
              const int* channels, InputArray mask,
              OutputArray hist, int dims, const int* histSize,
              const float** ranges, bool uniform = true, bool accumulate = false);
```

看起来参数很多，逐个拆：

```cpp
cv::Mat gray;
cv::cvtColor(img, gray, cv::COLOR_BGR2GRAY);

int histSize[] = {256};
float range[] = {0, 256};          // 上界不含
const float* ranges[] = {range};
int channels[] = {0};

cv::Mat hist;
cv::calcHist(&gray, 1, channels, cv::noArray(),
             hist, 1, histSize, ranges);
// hist 是 256×1 的 CV_32F，hist.at<float>(i) 是亮度 i 的像素数
```

- `images`：图像数组（可以多张一起统计）；
- `nimages`：几张；
- `channels`：用哪些通道。灰度只有 `{0}`；BGR 可以是 `{0}`、`{1}`、`{2}`；
- `mask`：只统计 mask 非零区域，`noArray()` 表示全图；
- `dims`：直方图维数，灰度 1 维；
- `histSize`：每维多少个 bin，灰度用 256；
- `ranges`：每维的取值范围，8 位图是 `{0,256}`；**HSV 的 H 要用 `{0,180}`**。

**把直方图画出来**（否则只是一堆数字）：

```cpp
int histW = 512, histH = 400;
int binW = cv::saturate_cast<int>(std::round((double)histW / 256));
cv::Mat canvas(histH, histW, CV_8UC3, cv::Scalar(0, 0, 0));

cv::normalize(hist, hist, 0, histH, cv::NORM_MINMAX);  // 高度缩放到画布
for (int i = 0; i < 256; ++i) {
    int h = cv::saturate_cast<int>(hist.at<float>(i));
    cv::rectangle(canvas, cv::Point(i * binW, histH),
                  cv::Point((i + 1) * binW, histH - h),
                  cv::Scalar(255, 255, 255), -1);
}
```

**直方图均衡 `equalizeHist`**

📖 它把"挤在一起的亮度分布"拉直，让暗部变亮、亮部不过曝，从而拉开对比度。数学上是按累积分布函数（CDF）做映射：

```text
新亮度 = round(255 × CDF(旧亮度))
```

```cpp
cv::Mat eq;
cv::equalizeHist(gray, eq);   // 只支持 CV_8UC1
```

⚠️ 限制与副作用：

- 只支持单通道 8 位；
- 全局操作：如果图里有一块特别亮/暗的区域，会拉偏整张图；
- 会放大噪声（暗部噪声一起被拉亮）；
- 彩色图不能直接对 BGR 三通道分别均衡（会破坏颜色关系），要先转 YCrCb/Lab，只均衡亮度通道。

**限制对比度的自适应均衡 `CLAHE`**

📖 CLAHE = Contrast Limited Adaptive Histogram Equalization：

1. 把图分成若干小块（tile，默认 8×8）；
2. 每块单独做直方图均衡；
3. 对每块的直方图做**限幅**（clipLimit），超过阈值的部分被削平并均匀分给其他 bin，防止噪声被过度放大；
4. 块与块之间做双线性插值，避免出现方块接缝。

```cpp
auto clahe = cv::createCLAHE(2.0, cv::Size(8, 8));
// clipLimit=2.0（默认 40.0），tileGridSize=8×8
cv::Mat enhanced;
clahe->apply(gray, enhanced);
```

- `clipLimit` 越大，增强越强、噪声也越明显；
- `tileGridSize` 越小，局部性越强，但块效应风险越高；
- 常用于医学影像、低照度监控、文档增强。

**彩色图均衡的正确姿势**：

```cpp
cv::Mat ycrcb;
cv::cvtColor(img, ycrcb, cv::COLOR_BGR2YCrCb);
std::vector<cv::Mat> ch;
cv::split(ycrcb, ch);
cv::equalizeHist(ch[0], ch[0]);       // 只动 Y（亮度）
cv::merge(ch, ycrcb);
cv::cvtColor(ycrcb, out, cv::COLOR_YCrCb2BGR);
```

#### 🧪 实验 06（EXP-06）去噪大比武（定量）

**📝 任务**

1. 准备一张干净图（人脸/静物均可），复制两份：一份加高斯噪声（σ=15、25、40），一份加椒盐噪声（1%、3%）；
2. 对每种噪声，分别用：
   - 均值 `blur`：3×3、5×5；
   - 高斯 `GaussianBlur`：3×3、5×5、9×9（σ 自动）；
   - 中值 `medianBlur`：3、5、7；
   - 双边 `bilateralFilter`：`d=5/9`、`sigmaColor=50/75`、`sigmaSpace=50/75`；
3. 计算每种组合的 PSNR（与干净原图比），填入表格；
4. 把最好的一组和原图拼成对比图，保存。

**✅ 验收**

- 结论正确：椒盐 → 中值最优；高斯 → 高斯/双边较好；双边在边缘处视觉更清晰；
- 能解释"为什么双边 PSNR 可能不是最高，但看起来更好"；
- 能说出核大小变大时，去噪变强但细节损失也变大。

**思考题**：为什么先加噪声再算 PSNR，而不是拿"去噪图 vs 噪声图"算？（PSNR 的参考应该是干净原图，否则衡量的是"改了多少"而不是"恢复得多好"。）

#### 🧪 实验 07（EXP-07）直方图与增强

**📝 任务**

1. 读一张灰度图，用 `calcHist` 统计并画出直方图；
2. 人为制造一张低对比度图（如 `dst = src * 0.4 + 80`），再画直方图；
3. 对低对比度图分别做 `equalizeHist` 与 CLAHE（`clipLimit` 取 2、4、8；`tileGridSize` 取 4×4、8×8、16×16），输出对比拼图；
4. 对一张彩色图，用 YCrCb 只均衡 Y 通道，再转回 BGR，和"直接对 BGR 三通道分别均衡"对比颜色差异。

**✅ 验收**

- 能指着直方图说出"偏暗/偏亮/低对比度/双峰"；
- 能解释"直方图均衡在做什么"（拉直分布 → 拉开动态范围）；
- 能解释 CLAHE 为什么能避免全局均衡的过增强。

#### 🧠 周末自测（答案在下面）

1. 为什么中值滤波对付椒盐噪声特别有效？
2. CLAHE 与全局均衡的核心区别？
3. 锐化核为什么能锐化？
4. 高斯滤波的 `ksize` 为什么必须是奇数？
5. PSNR 越大越好还是越小越好？
6. `calcHist` 里 HSV 的 H 通道范围应该填多少？

**💡 答案**

1. 中值滤波取邻域排序后的中间值；极端黑/白点在排序中位于两端，不会影响中位数。
2. CLAHE 分块做局部均衡，并对直方图限幅、块间插值；全局均衡只用一个累积分布，容易过增强和放大噪声。
3. 核中心为正、邻居为负，相当于"中心 - 周围平均"，把局部差异（边缘）放大。
4. 需要一个明确的中心像素；偶数核没有唯一中心，OpenCV 会直接断言失败。
5. 越大越好（与参考图差异越小）。
6. `{0, 180}`（8 位 HSV 的 H 被压缩到 0~179）。

---

<a id="w4"></a>

### 第 4 周：阈值、边缘与形态学

> **本周目标**：把彩色/灰度图变成"是/不是"的二值图；找到边缘；用形态学修掉噪点、连上断裂。这三样是 W6 轮廓分析的前置技能。

#### 4.1 阈值：把连续亮度切成两类

📖 **阈值**就是设定一条分界线 `T`：比它亮的算"前景"（255），比它暗的算"背景"（0），或者反过来。它是所有"抠目标"流程里最便宜、最常用的一步。

🔧 **`cv::threshold`**

```cpp
double threshold(InputArray src, OutputArray dst,
                 double thresh, double maxval, int type);
```

返回值：实际使用的阈值（用 OTSU 时特别有用）。

| `type` | 规则 | 说明 |
|---|---|---|
| `THRESH_BINARY` | `src > T ? maxval : 0` | 最常用 |
| `THRESH_BINARY_INV` | `src > T ? 0 : maxval` | 前景是暗色时用（如黑字白纸） |
| `THRESH_TRUNC` | `min(src, T)` | 超过 T 的压平成 T，保留亮部层次 |
| `THRESH_TOZERO` | `src > T ? src : 0` | 暗部清零，亮部保留原值 |
| `THRESH_TOZERO_INV` | `src > T ? 0 : src` | 亮部清零 |
| `THRESH_OTSU` | 自动算 T，再按 BINARY/INV 处理 | 只能用于 `CV_8UC1` |
| `THRESH_TRIANGLE` | 三角法自动阈值 | 适合单峰、偏斜的直方图 |

**OTSU 的直觉**：它遍历所有可能的 T，选一个让"两类之间的差异最大、类内差异最小"的阈值。等价说法是**最大化类间方差**。所以它假设直方图大致是双峰的（前景一峰、背景一峰）；如果图里全是渐变、没有明显两类，OTSU 会给出一个"凑合"的阈值。

```cpp
cv::Mat gray, binary;
cv::cvtColor(img, gray, cv::COLOR_BGR2GRAY);
double t = cv::threshold(gray, binary, 0, 255,
                         cv::THRESH_BINARY | cv::THRESH_OTSU);
std::cout << "OTSU 选出的阈值 = " << t << '\n';
```

⚠️ **常见错误**：

- 对彩色图直接 `threshold`：会对 B/G/R 三个通道分别阈值，得到的颜色组合通常不是你要的"目标/背景"，所以一般先转灰度；OTSU 还额外要求 `CV_8UC1`；
- 忘记 `THRESH_OTSU` 时 `thresh` 参数仍要传（通常传 0）；
- 以为 OTSU 万能：光照不均时它会顾此失彼，这时要用自适应阈值。

#### 4.2 自适应阈值：光照不均的解法

📖 全局阈值只有一个 T；如果图左边很暗、右边很亮，一个 T 不可能同时切好。自适应阈值对**每个像素**用它周围一小块的统计量算局部 T：

- `ADAPTIVE_THRESH_MEAN_C`：局部均值 − C；
- `ADAPTIVE_THRESH_GAUSSIAN_C`：局部高斯加权均值 − C。

```cpp
void adaptiveThreshold(InputArray src, OutputArray dst,
                       double maxValue, int adaptiveMethod,
                       int thresholdType, int blockSize, double C);
```

| 参数 | 含义 |
|---|---|
| `maxValue` | 满足条件时赋的值，通常 255 |
| `adaptiveMethod` | `MEAN_C` 或 `GAUSSIAN_C` |
| `thresholdType` | 只能是 `THRESH_BINARY` 或 `THRESH_BINARY_INV` |
| `blockSize` | 邻域大小，**必须是大于 1 的奇数**（3、5、11、21…） |
| `C` | 从局部均值里减去的常数，用来微调松紧；C 越大阈值越低（`THRESH_BINARY` 下更多像素变白，`THRESH_BINARY_INV` 下更多变黑） |

```cpp
cv::Mat adap;
cv::adaptiveThreshold(gray, adap, 255,
                      cv::ADAPTIVE_THRESH_GAUSSIAN_C,
                      cv::THRESH_BINARY, 11, 2);
```

- `blockSize` 要大于目标笔画宽度，否则会把笔画内部也切成背景；
- 平坦区域（没有纹理）容易被噪声主导，产生"麻点"；可以先轻微高斯模糊；
- 文档扫描（EXP-13）最后一步常用它，把阴影和光照差异抹平。

#### 4.3 边缘：亮度变化最剧烈的地方

📖 **边缘**就是图像亮度发生"陡变"的位置。数学上，边缘 = 梯度大的地方：

- **一阶导数（Sobel）**：找"坡度最大"的位置；
- **二阶导数（Laplacian）**：找"坡度变化"的过零点，对噪声更敏感。

**Sobel 核**（3×3）：

```text
Gx = [-1  0  1]      Gy = [-1 -2 -1]
     [-2  0  2]           [ 0  0  0]
     [-1  0  1]           [ 1  2  1]
```

`Gx` 检测**竖直边缘**（左右亮度变化），`Gy` 检测**水平边缘**（上下亮度变化）。注意命名容易绕：`Sobel(dx=1, dy=0)` 求的是 x 方向导数，它对**竖直**边缘响应最强。

🔧 **`Sobel` / `Scharr` / `Laplacian`**

```cpp
void Sobel(InputArray src, OutputArray dst, int ddepth,
           int dx, int dy, int ksize = 3,
           double scale = 1, double delta = 0,
           int borderType = BORDER_DEFAULT);

void Scharr(InputArray src, OutputArray dst, int ddepth,
            int dx, int dy, double scale = 1, double delta = 0,
            int borderType = BORDER_DEFAULT);

void Laplacian(InputArray src, OutputArray dst, int ddepth,
               int ksize = 1, double scale = 1, double delta = 0,
               int borderType = BORDER_DEFAULT);
```

- `ddepth` 用 `CV_16S`（保留负梯度）或 `CV_32F`；不要用 `-1`（8 位会把负值截成 0）；
- `ksize` 可取 1、3、5、7；`ksize=1` 实际是 3×1 的一维核；
- `Scharr` 是 3×3 下更精确的近似（比 Sobel 3×3 旋转对称性更好）；
- `Laplacian` 是二阶导，`ksize=1` 时用 3×3 核 `[0 1 0; 1 -4 1; 0 1 0]`。

**把梯度变成可视的边缘图**：

```cpp
cv::Mat gx, gy;
cv::Sobel(gray, gx, CV_16S, 1, 0, 3);
cv::Sobel(gray, gy, CV_16S, 0, 1, 3);

cv::Mat gx8, gy8;
cv::convertScaleAbs(gx, gx8);   // |gx| 并转 8U
cv::convertScaleAbs(gy, gy8);

cv::Mat mag;
cv::magnitude(gx, gy, mag);     // sqrt(gx²+gy²)，CV_32F
cv::Mat mag8;
cv::normalize(mag, mag8, 0, 255, cv::NORM_MINMAX, CV_8U);
```

**Canny：工业界最常用的边缘检测器**

📖 Canny 不是"一个算子"，而是一条流水线：

1. **高斯平滑**：降噪（OpenCV 的 `Canny` 内部不做高斯，通常要你自己先 `GaussianBlur`）；
2. **Sobel 求梯度**：得到每个像素的梯度幅值和方向；
3. **非极大值抑制（NMS）**：沿梯度方向只保留局部最大值，把粗边缘**细化到 1 像素**；
4. **双阈值 + 滞后**：
   - 梯度 > 高阈值 → **强边缘**，直接保留；
   - 梯度 < 低阈值 → 丢弃；
   - 介于两者 → **弱边缘**，只有当它连接到某个强边缘时才保留（这就是"滞后"）。

双阈值的好处：高阈值保证"留下的都靠谱"，低阈值保证"边缘不断裂"，再靠连通性把噪声弱边缘剔掉。

```cpp
void Canny(InputArray image, OutputArray edges,
           double threshold1, double threshold2,
           int apertureSize = 3, bool L2gradient = false);
```

- `threshold1` 是低阈值，`threshold2` 是高阈值（顺序别反）；
- 经验比例：`高 ≈ 低 × 2~3`；
- `apertureSize` 是内部 Sobel 的核大小（3、5、7）；
- `L2gradient=true` 用 `sqrt(gx²+gy²)`，更准但稍慢；`false` 用 `|gx|+|gy|`；
- 输出 `edges` 是 `CV_8UC1`，边缘为 255，其余 0。

```cpp
cv::Mat gray, edges;
cv::cvtColor(img, gray, cv::COLOR_BGR2GRAY);
cv::GaussianBlur(gray, gray, cv::Size(5, 5), 1.5);
cv::Canny(gray, edges, 50, 150);
```

⚠️ **Canny 调参的直觉**：

- 低阈值太低 → 噪声全变成边缘；
- 高阈值太高 → 边缘断裂、漏检；
- 先固定比例调低阈值，观察边缘增减，再微调高阈值；
- 图像模糊程度会显著影响结果：先平滑后边缘是标准顺序。

#### 4.4 形态学：用一个小形状修目标

📖 **形态学**是"用一个结构元（一个小形状）去扫描二值图"的操作。它不关心像素的具体亮度，只关心"这个形状能不能塞进去"。

**结构元（structuring element）**：

```cpp
cv::Mat kernel = cv::getStructuringElement(
    cv::MORPH_RECT,      // 形状：矩形 / 椭圆 / 十字
    cv::Size(15, 1));    // 宽 15、高 1 的横条
```

- `MORPH_RECT`：矩形（默认）；
- `MORPH_ELLIPSE`：椭圆/圆；
- `MORPH_CROSS`：十字；
- 结构元的**形状决定保留什么**：横条结构元会保留水平长线，竖条保留竖线。

**腐蚀 `erode` 与膨胀 `dilate`**：

- **腐蚀**：结构元覆盖的区域内**全是**前景（255）时，中心才保留 255；否则变 0。效果：前景**缩小**、小白点消失、细连接断开。
- **膨胀**：结构元覆盖的区域内**只要有一个**前景，中心就变 255。效果：前景**扩大**、小洞被填、断裂连上。

对灰度图，腐蚀变成"取邻域最小值"，膨胀变成"取邻域最大值"——所以会让图变暗/变亮。

```cpp
void erode(InputArray src, OutputArray dst, InputArray kernel,
           Point anchor = Point(-1,-1), int iterations = 1,
           int borderType = BORDER_CONSTANT,
           const Scalar& borderValue = morphologyDefaultBorderValue());

void dilate(InputArray src, OutputArray dst, InputArray kernel, ...);
```

- `iterations`：重复几次，等效于用更大的核；
- 对二值图，腐蚀/膨胀就是"与/或"。

🔧 **`morphologyEx`：组合操作**

```cpp
void morphologyEx(InputArray src, OutputArray dst, int op,
                  InputArray kernel, Point anchor = Point(-1,-1),
                  int iterations = 1, int borderType = BORDER_CONSTANT,
                  const Scalar& borderValue = morphologyDefaultBorderValue());
```

| `op` | 等价于 | 作用 |
|---|---|---|
| `MORPH_OPEN` | 先腐蚀后膨胀 | **去小白点/毛刺**，大形状基本不变 |
| `MORPH_CLOSE` | 先膨胀后腐蚀 | **填小黑洞/裂缝**，大形状基本不变 |
| `MORPH_GRADIENT` | 膨胀 − 腐蚀 | 得到目标**轮廓**（粗边） |
| `MORPH_TOPHAT` | 原图 − 开运算 | 提取**比核小的亮细节**（如文字） |
| `MORPH_BLACKHAT` | 闭运算 − 原图 | 提取**比核小的暗细节**（如黑点） |

```cpp
cv::Mat opened, closed;
cv::morphologyEx(binary, opened, cv::MORPH_OPEN, kernel);
cv::morphologyEx(binary, closed, cv::MORPH_CLOSE, kernel);
```

**为什么开运算能去小白点？** 腐蚀时，比结构元小的高亮区域会被完全抹掉；膨胀再把剩下的较大区域恢复原尺寸。小白点已经没了，所以恢复不回来。

**为什么闭运算能填小洞？** 膨胀先把洞填上，腐蚀再把外边界缩回原尺寸；洞已经被填，缩不回去。

#### 4.5 交互调参：trackbar

📖 阈值、Canny 这类参数没有"万能值"，最快的学习方式是**实时拖动看效果**。

```cpp
int low = 50;

void onLowChanged(int, void*) {
    // 回调里不要创建窗口/不要死循环，只做轻量处理
    cv::Mat edges;
    cv::Canny(gray, edges, low, low * 3);
    cv::imshow("edges", edges);
}

int main() {
    cv::namedWindow("edges");
    cv::createTrackbar("low", "edges", &low, 255, onLowChanged);
    onLowChanged(0, nullptr);          // 初始化显示
    cv::waitKey(0);
}
```

- `createTrackbar` 只能绑定 `int`，范围 0~`count`；
- 回调签名固定 `void(int, void*)`，第二个参数可以传自己的结构体指针；
- 回调在 `waitKey` 处理事件时被调用；
- 需要高精度参数时，把 trackbar 的整数映射成浮点（如 `low/10.0`）。

#### 🧪 实验 08（EXP-08）Canny 调参台

**📝 任务**

1. 读一张有丰富边缘的图（建筑/文字/零件），转灰度；
2. 建两个 trackbar：低阈值（0~255）、高阈值（0~255，初始为低的 3 倍）；
3. 实时显示 Canny 结果；
4. 固定低阈值，比较高阈值变化；再固定比例，比较"先高斯模糊"与"不模糊"的结果；
5. 记录 3 组你认为最好的参数，并说明适用场景。

**✅ 验收**

- 能解释双阈值滞后的作用（强边缘带动弱边缘）；
- 能解释为什么先平滑后边缘；
- 能说出低阈值过低/高阈值过高分别会怎样。

#### 🧪 实验 09（EXP-09）形态学提形状

**📝 任务**

1. 找一张含文字/条码/表格线的图（自己画也行）；
2. 灰度 → 二值化（注意前景是白还是黑，必要时 `THRESH_BINARY_INV`）；
3. 用**宽扁**结构元（如 15×1、25×1）做开运算，提取所有**水平长条**；
4. 用**竖长**结构元（1×15）提取竖线；
5. 用椭圆结构元（5×5）提取圆点/去除小点；
6. 把每一步的中间结果保存成拼图。

**✅ 验收**

- 理解"结构元形状决定保留什么"；
- 能解释开运算和闭运算分别修掉了什么；
- 能根据目标尺寸选择结构元大小（比目标小会保留，比目标大会抹掉）。

#### 🧠 周末自测（答案在下面）

1. 一句话讲 OTSU。
2. 开运算为什么能去小白点？
3. Canny 为什么需要两个阈值？
4. `adaptiveThreshold` 的 `blockSize` 为什么必须是奇数？
5. Sobel 的 `ddepth` 为什么常用 `CV_16S`？
6. `MORPH_TOPHAT` 提取的是亮细节还是暗细节？

**💡 答案**

1. 遍历所有阈值，选使前景/背景两类之间方差最大的那个（等价于类内方差最小）。
2. 腐蚀会把小于结构元的亮区域完全抹掉，膨胀只能恢复还存在的较大区域，小白点回不来。
3. 高阈值保证强边缘可靠，低阈值保留弱边缘，再通过连通性（滞后）只保留与强边缘相连的弱边缘，兼顾抗噪与连续性。
4. 它要取以当前像素为中心的邻域，必须有唯一中心；偶数尺寸没有中心。
5. 8 位无符号存不了负梯度，负值会被截成 0；`CV_16S` 能保留正负，最后再取绝对值显示。
6. 亮细节（原图减去开运算，开运算会抹掉小亮块，剩下的就是它们）。

---

<a id="w5"></a>

### 第 5 周：几何变换与插值

> **本周目标**：理解"缩放/旋转/拉正"背后是坐标映射 + 采样；能手写双线性插值；能用 4 个点把任意四边形拉成正视图。

#### 5.1 几何变换的本质：给每个像素找"新家"

📖 几何变换分两步：

1. **坐标映射**：目标图的像素 `(x', y')` 对应原图的哪个位置 `(x, y)`？
2. **采样/插值**：那个位置通常不是整数坐标，怎么从周围像素算出值？

**两种映射方向**：

- **前向映射**：遍历原图每个像素，算它落到目标图的哪里。问题是：多个原像素可能落到同一个目标像素，目标图还会出现"没被写到的洞"。
- **反向映射**（OpenCV 采用）：遍历**目标图**每个像素，反算它在原图的位置，再采样。保证目标图每个像素都有值，不会空洞。

所以 `warpAffine` / `warpPerspective` / `remap` 内部都是"反向映射 + 插值"。

#### 5.2 插值：非整数坐标怎么取值

假设目标像素反算回原图的坐标是 `(2.3, 5.7)`，原图只有整数坐标的像素，怎么办？

**最近邻（INTER_NEAREST）**：四舍五入到最近的整数坐标 `(2, 6)`。

- 最快；输出有块状锯齿；适合 mask、标签图（不能产生新值）。

**双线性（INTER_LINEAR）**：用周围 4 个整数像素做加权平均。

设 `x0=floor(x), y0=floor(y), ax=x-x0, ay=y-y0`，四个邻居为 `Q00=(x0,y0)`、`Q10=(x0+1,y0)`、`Q01=(x0,y0+1)`、`Q11=(x0+1,y0+1)`：

```text
f(x,y) = (1-ax)(1-ay)·Q00
       +    ax (1-ay)·Q10
       + (1-ax)  ay ·Q01
       +    ax   ay ·Q11
```

**手算例子**：四个角的值是

```text
Q00=10   Q10=20
Q01=30   Q11=40
```

采样点 `(0.5, 0.5)`：

```text
0.25×10 + 0.25×20 + 0.25×30 + 0.25×40 = 25
```

双线性是"先横向插值、再纵向插值"，所以叫双线性。它比最近邻平滑，但会让边缘略微变软。

**双三次（INTER_CUBIC）**：用 4×4 邻域，三次函数加权。更平滑、边缘更锐，但更慢，可能产生轻微振铃（ringing）。

**区域（INTER_AREA）**：缩小图像时，对源图对应区域做平均。**缩小优先用它**，能减少摩尔纹/锯齿；放大的效果类似最近邻，不推荐。

**缩小为什么会混叠？** 假设 1000 个像素缩到 100 个，如果只取每 10 个里的第 1 个（最近邻），会丢掉大量信息，细密纹理变成随机条纹。`INTER_AREA` 把 10 个像素平均，等价于先低通再采样。

#### 5.3 `resize`：缩放

```cpp
void resize(InputArray src, OutputArray dst, Size dsize,
            double fx = 0, double fy = 0, int interpolation = INTER_LINEAR);
```

- `dsize` 非空（`Size(w,h)`）时，按它输出，`fx/fy` 被忽略；
- `dsize` 为空（`Size()`）时，按 `fx/fy` 缩放：`dst.cols = round(src.cols × fx)`；
- 两者不能同时为 0；
- 缩小推荐 `INTER_AREA`，放大推荐 `INTER_LINEAR`/`INTER_CUBIC`。

```cpp
cv::Mat small;
cv::resize(src, small, cv::Size(), 0.5, 0.5, cv::INTER_AREA);  // 宽高各一半
cv::Mat big;
cv::resize(small, big, cv::Size(1280, 720), 0, 0, cv::INTER_LINEAR);
```

⚠️ `Size` 的参数顺序是 `(width, height)`，而 `Mat` 构造函数是 `(rows, cols)`。写反了不会报错，只会得到转置/拉伸的图。

#### 5.4 仿射变换：平移、旋转、缩放、错切

📖 **仿射变换**保持"直线还是直线、平行线还是平行线"。它用 2×3 矩阵表示：

```text
[x']   [a  b  c] [x]
[y'] = [d  e  f] [y]
[1 ]   [0  0  1] [1]
```

6 个未知数，所以需要 **3 对不共线的点** 才能确定。

常见矩阵：

```text
平移(tx,ty):      [1 0 tx; 0 1 ty]
缩放(sx,sy):      [sx 0 0; 0 sy 0]
旋转θ(绕原点):    [cosθ -sinθ 0; sinθ cosθ 0]
```

🔧 **`getRotationMatrix2D`**

```cpp
Mat getRotationMatrix2D(Point2f center, double angle, double scale);
```

- 绕 `center` 旋转 `angle` 度（**正值逆时针**），再缩放 `scale`；
- 返回 2×3 的 `CV_64F` 矩阵；
- 旋转后图像尺寸不变时，边角会被裁掉；要完整保留，需要自己算新尺寸并调整平移。

```cpp
cv::Point2f center(img.cols / 2.f, img.rows / 2.f);
cv::Mat M = cv::getRotationMatrix2D(center, 30, 1.0);
cv::Mat rotated;
cv::warpAffine(img, rotated, M, img.size());
```

🔧 **`warpAffine`**

```cpp
void warpAffine(InputArray src, OutputArray dst, InputArray M, Size dsize,
                int flags = INTER_LINEAR,
                int borderMode = BORDER_CONSTANT,
                const Scalar& borderValue = Scalar());
```

- `M`：2×3 变换矩阵；
- `dsize`：输出尺寸；
- `flags`：插值方式（`INTER_LINEAR` 等），可加 `WARP_INVERSE_MAP` 表示 `M` 是"目标→源"的反向矩阵；
- `borderMode/borderValue`：超出原图范围的像素怎么填（默认黑）。

**用 3 对点求仿射**：

```cpp
std::vector<cv::Point2f> srcPts{{0, 0}, {100, 0}, {0, 100}};
std::vector<cv::Point2f> dstPts{{10, 20}, {120, 15}, {5, 130}};
cv::Mat M = cv::getAffineTransform(srcPts, dstPts);
```

#### 5.5 透视变换：把任意四边形拉正

📖 **透视变换**用 3×3 矩阵（**单应，homography**）表示，保持"直线还是直线"，但**不保持平行**——这正是它能把斜拍的照片拉正的原因。

齐次坐标下的映射：

```text
[x']   [h00 h01 h02] [x]
[y'] = [h10 h11 h12] [y]
[w ]   [h20 h21 h22] [1]

u = x' / w,  v = y' / w
```

矩阵整体乘一个常数不改变映射，所以 9 个元素只有 **8 个自由度**；需要 **4 对点**（任意三点不共线）求解。

🔧 **`getPerspectiveTransform` + `warpPerspective`**

```cpp
Mat getPerspectiveTransform(InputArray src, InputArray dst,
                            int solveMethod = DECOMP_LU);

void warpPerspective(InputArray src, OutputArray dst, InputArray M, Size dsize,
                     int flags = INTER_LINEAR,
                     int borderMode = BORDER_CONSTANT,
                     const Scalar& borderValue = Scalar());
```

```cpp
std::vector<cv::Point2f> src{p1, p2, p3, p4};  // 顺序：左上/右上/右下/左下
std::vector<cv::Point2f> dst{{0, 0}, {w - 1.f, 0}, {w - 1.f, h - 1.f}, {0, h - 1.f}};

cv::Mat H = cv::getPerspectiveTransform(src, dst);
cv::Mat warped;
cv::warpPerspective(input, warped, H, cv::Size(w, h));
```

**点顺序必须一致**：源图的左上对目标图的左上，右上对右上……顺序错了会得到扭曲/翻转的结果。

**自动把 4 个点排成左上/右上/右下/左下**（常用技巧）：

```cpp
// 左上：x+y 最小；右下：x+y 最大；右上：x-y 最大；左下：x-y 最小
std::sort(pts.begin(), pts.end(), [](auto& a, auto& b) { return a.x + a.y < b.x + b.y; });
cv::Point2f tl = pts[0], br = pts[3];
std::sort(pts.begin(), pts.end(), [](auto& a, auto& b) { return a.x - a.y > b.x - b.y; });
cv::Point2f tr = pts[0], bl = pts[3];
```

（更严谨的写法要处理重复/共线，但日常够用。）

#### 5.6 `remap`：自定义每个像素的来源

📖 `remap` 是最通用的几何变换：你直接给出目标图每个像素对应的原图坐标 `(map_x, map_y)`，它负责插值。

```cpp
void remap(InputArray src, OutputArray dst,
           InputArray map1, InputArray map2,
           int interpolation = INTER_LINEAR,
           int borderMode = BORDER_CONSTANT,
           const Scalar& borderValue = Scalar());
```

两种写法：

- `map1` 是 `CV_32FC1` 的 x 坐标，`map2` 是 `CV_32FC1` 的 y 坐标；
- 或 `map1` 是 `CV_32FC2`（每个像素存 `(x,y)`），此时 `map2` 传 `noArray()`。

```cpp
cv::Mat mapX(src.size(), CV_32FC1), mapY(src.size(), CV_32FC1);
for (int y = 0; y < src.rows; ++y)
    for (int x = 0; x < src.cols; ++x) {
        mapX.at<float>(y, x) = x + 10.f * std::sin(y / 10.f);  // 波浪
        mapY.at<float>(y, x) = static_cast<float>(y);
    }
cv::remap(src, dst, mapX, mapY, cv::INTER_LINEAR, cv::BORDER_REFLECT);
```

- 坐标是浮点，允许非整数；
- 超出原图范围时由 `borderMode` 决定；
- 极坐标展开、镜头去畸变（W10）、图像配准都可以用它；
- 对视频，`mapX/mapY` 只需算一次，之后每帧复用，这是性能关键。

#### 5.7 顺手的几何操作

```cpp
cv::flip(src, dst, 1);        // 1=水平翻转，0=垂直翻转，-1=同时
cv::rotate(src, dst, cv::ROTATE_90_CLOCKWISE);
cv::transpose(src, dst);      // 转置（沿主对角线）
```

#### 🧪 实验 10（EXP-10）手写双线性插值

**📝 任务**

1. 实现一个 `resizeBilinear(const cv::Mat& src, cv::Mat& dst, int newW, int newH)`；
2. 对彩色图逐通道（或逐像素三通道）双线性采样；
3. 与 `cv::resize(..., INTER_LINEAR)` 的结果做 `absdiff`，统计平均绝对误差；
4. 各跑 10 次，比较耗时。

**关键细节：半像素对齐**

OpenCV 的 `resize` 使用"像素中心"约定：

```text
scale_x = src.cols / dst.cols
src_x = (x + 0.5) × scale_x - 0.5
```

如果你写成 `src_x = x × scale_x`，结果会整体偏移半个像素，和 OpenCV 对不上。**这是本实验最容易卡住的地方**。

**代码骨架**

> 下面假设输入是 3 通道 `CV_8UC3`；如果是灰度图，把 `Vec3b` 换成 `uchar`，并去掉通道循环。

```cpp
cv::Mat resizeBilinear(const cv::Mat& src, int newW, int newH) {
    cv::Mat dst(newH, newW, src.type());
    double sx = (double)src.cols / newW;
    double sy = (double)src.rows / newH;

    for (int y = 0; y < newH; ++y) {
        double fy = (y + 0.5) * sy - 0.5;
        int y0 = std::max(0, std::min(src.rows - 1, (int)std::floor(fy)));
        int y1 = std::min(src.rows - 1, y0 + 1);
        double ay = std::max(0.0, std::min(1.0, fy - y0));

        for (int x = 0; x < newW; ++x) {
            double fx = (x + 0.5) * sx - 0.5;
            int x0 = std::max(0, std::min(src.cols - 1, (int)std::floor(fx)));
            int x1 = std::min(src.cols - 1, x0 + 1);
            double ax = std::max(0.0, std::min(1.0, fx - x0));

            for (int c = 0; c < src.channels(); ++c) {
                double v00 = src.at<cv::Vec3b>(y0, x0)[c];
                double v10 = src.at<cv::Vec3b>(y0, x1)[c];
                double v01 = src.at<cv::Vec3b>(y1, x0)[c];
                double v11 = src.at<cv::Vec3b>(y1, x1)[c];
                double v = (1 - ax) * (1 - ay) * v00 + ax * (1 - ay) * v10
                         + (1 - ax) * ay * v01 + ax * ay * v11;
                dst.at<cv::Vec3b>(y, x)[c] = cv::saturate_cast<uchar>(v);
            }
        }
    }
    return dst;
}
```

**✅ 验收**

- `absdiff` 的平均误差很小（通常 < 2，允许舍入差异）；
- 能解释半像素对齐；
- 能解释为什么双线性比最近邻慢、但边缘更平滑。

#### 🧪 实验 11（EXP-11）交互式透视矫正（mini 版）

**📝 任务**

1. 显示一张斜拍的文档/卡片；
2. 用鼠标回调依次点 4 个角（左上→右上→右下→左下），并把点画在图上；
3. 点满 4 个后，计算 `getPerspectiveTransform`，`warpPerspective` 输出正视图；
4. 允许按 `r` 重置点，按 `ESC` 退出。

**代码骨架**

```cpp
std::vector<cv::Point2f> pts;

void onMouse(int event, int x, int y, int, void*) {
    if (event == cv::EVENT_LBUTTONDOWN && pts.size() < 4) {
        pts.emplace_back((float)x, (float)y);
    }
}

// main 里：
cv::setMouseCallback("input", onMouse);
while (true) {
    cv::Mat show = img.clone();
    for (auto& p : pts) cv::circle(show, p, 5, cv::Scalar(0, 0, 255), -1);
    if (pts.size() == 4) {
        int w = 600, h = 800;   // 目标尺寸按实际长宽比调整
        std::vector<cv::Point2f> dst{{0, 0}, {(float)w - 1, 0},
                                     {(float)w - 1, (float)h - 1}, {0, (float)h - 1}};
        cv::Mat H = cv::getPerspectiveTransform(pts, dst);
        cv::warpPerspective(img, show, H, cv::Size(w, h));
    }
    cv::imshow("input", show);
    int k = cv::waitKey(30);
    if (k == 27) break;
    if (k == 'r') pts.clear();
}
```

**✅ 验收**

- 理解 4 点对应即可求解 3×3（8 自由度）；
- 能处理点顺序错误导致的结果异常；
- 输出图长宽比合理（不要硬编码成正方形，除非目标就是正方形）。

#### 🧠 周末自测（答案在下面）

1. 仿射保持什么、透视不保持什么？各举一例。
2. 为什么单应是 3×3 而"有效"自由度是 8？
3. 双线性插值用了几个邻居？权重怎么算？
4. 缩小图像为什么优先 `INTER_AREA`？
5. `warpAffine` 的 `dsize` 写 `img.size()` 时，旋转 45° 会怎样？
6. `remap` 的 `map1/map2` 通常是什么类型？

**💡 答案**

1. 仿射保持平行线（如旋转矩形仍是矩形）；透视不保持平行（如斜拍的门框在图中不平行，拉正后恢复平行）。
2. 齐次坐标下矩阵整体乘一个非零常数不改变映射，所以 9 个元素只有 8 个独立自由度。
3. 4 个（左上、右上、左下、右下），按横向/纵向的小数部分做两次线性加权。
4. 它对源图的对应区域做平均，相当于先低通再采样，能减少混叠；最近邻/线性在缩小会丢信息。
5. 旋转后的四角会超出原尺寸，被裁掉（默认黑边/裁剪）；要完整保留需计算新尺寸并平移。
6. `CV_32FC1`（分别存 x、y），或 `CV_32FC2`（一个矩阵存坐标对）。

---

<a id="w6"></a>

### 第 6 周：轮廓分析与模板匹配（工程最高频技能）

> **本周目标**：把二值图里的目标"抠"出来，测量面积、周长、外接框、形状；能在图里按"样子"找目标。这是工业检测、文档扫描、计数类项目的基本盘。

#### 6.1 标准链路：从彩色图到轮廓

```text
彩色图 → 灰度 → 滤波（去噪） → 阈值/边缘（二值化） → 形态学（修形状） → findContours → 分析/绘制
```

每一步的目的：

- **灰度**：去掉颜色干扰，只留亮度；
- **滤波**：减少噪声，避免阈值后出现碎点；
- **二值化**：把"目标/背景"分开（OTSU、自适应、Canny 都可以）；
- **形态学**：去掉小噪点、连接断裂、填小洞；
- **findContours**：提取每块前景的边界点。

⚠️ **前景必须是白色（非零）**。`findContours` 把非零像素当目标。如果目标在原图里是黑色（比如黑字白纸），先 `THRESH_BINARY_INV` 把目标变白。

#### 6.2 `findContours`：参数与层级

```cpp
void findContours(InputArray image, OutputArrayOfArrays contours,
                  OutputArray hierarchy, int mode, int method,
                  Point offset = Point());
```

| 参数 | 含义 |
|---|---|
| `image` | 8 位单通道二值图（OpenCV 4 不会修改它；3.x 会） |
| `contours` | 输出，`std::vector<std::vector<cv::Point>>`，每个元素是一条轮廓 |
| `hierarchy` | 可选输出，`std::vector<cv::Vec4i>`，描述轮廓之间的父子/兄弟关系 |
| `mode` | 检索模式：`RETR_EXTERNAL` / `RETR_LIST` / `RETR_CCOMP` / `RETR_TREE` |
| `method` | 点存储方式：`CHAIN_APPROX_NONE` / `CHAIN_APPROX_SIMPLE` |
| `offset` | 所有点加一个偏移（用于 ROI 坐标还原） |

**检索模式**：

- `RETR_EXTERNAL`：只要最外层轮廓（忽略洞里的轮廓）——计数、找最大目标最常用；
- `RETR_LIST`：所有轮廓，不建父子关系；
- `RETR_CCOMP`：两层结构（外轮廓 + 洞）；
- `RETR_TREE`：完整树（外轮廓 → 洞 → 洞里的物体……）。

**点存储方式**：

- `CHAIN_APPROX_NONE`：保存边界上每个像素，点很多；
- `CHAIN_APPROX_SIMPLE`：把水平/垂直/对角线的连续段压缩成端点，**大幅减少点数**，形状不变。日常首选。

**层级 `hierarchy` 的含义**：每个轮廓对应一个 `Vec4i`：

```text
hierarchy[i] = [next, previous, first_child, parent]
```

- `next`：同级的下一轮廓索引，-1 表示没有；
- `previous`：同级上一轮廓；
- `first_child`：第一个子轮廓（洞）；
- `parent`：父轮廓。

```cpp
std::vector<std::vector<cv::Point>> contours;
std::vector<cv::Vec4i> hierarchy;
cv::findContours(binary, contours, hierarchy,
                 cv::RETR_EXTERNAL, cv::CHAIN_APPROX_SIMPLE);
```

**画轮廓**：

```cpp
cv::drawContours(img, contours, -1, cv::Scalar(0, 255, 0), 2);
// 第三个参数：-1 画全部；>=0 只画指定索引
```

#### 6.3 轮廓的几何属性

```cpp
double area = cv::contourArea(c);                 // 面积（像素²）
double peri = cv::arcLength(c, true);             // 周长，true=闭合
cv::Rect box = cv::boundingRect(c);               // 正矩形
cv::RotatedRect rbox = cv::minAreaRect(c);        // 最小旋转矩形
cv::Point2f center; float radius;
cv::minEnclosingCircle(c, center, radius);        // 最小外接圆
cv::RotatedRect ell = cv::fitEllipse(c);          // 拟合椭圆（至少 5 点）
```

**`boundingRect` vs `minAreaRect`**：

- `boundingRect` 的边永远水平/垂直，返回 `(x, y, w, h)`；
- `minAreaRect` 会跟着目标旋转，返回 `RotatedRect`：`center`、`size`、`angle`；
- 画旋转框用 `cv::boxPoints(rbox, pts)` 取 4 个角点，再 `polylines`。**不要自己猜 `angle` 的含义**，不同 OpenCV 版本的角度定义有差异，用 `boxPoints` 最稳。

**多边形拟合 `approxPolyDP`**：

```cpp
void approxPolyDP(InputArray curve, OutputArray approxCurve,
                  double epsilon, bool closed);
```

- 用一条折线近似轮廓，`epsilon` 是允许的最大偏差（像素）；
- `epsilon` 越大，点数越少、形状越"粗"；
- 常用 `epsilon = 0.02 * arcLength(c, true)`；
- 判断四边形：`approx.size() == 4`；判断三角形：`== 3`。

```cpp
std::vector<cv::Point> approx;
double eps = 0.02 * cv::arcLength(c, true);
cv::approxPolyDP(c, approx, eps, true);
```

**凸包与凸性**：

```cpp
std::vector<cv::Point> hull;
cv::convexHull(c, hull);                 // 最小凸多边形
bool convex = cv::isContourConvex(c);    // 是否凸
```

#### 6.4 矩：面积、重心与形状特征

📖 **矩（moments）** 是轮廓像素坐标的统计量：

- `m00` = 面积（像素数）；
- `m10/m00` = 重心 x；`m01/m00` = 重心 y；
- 更高阶矩描述形状的偏斜、伸展；
- **Hu 矩** 是 7 个对平移、缩放、旋转都不敏感的量，可用于形状匹配。

```cpp
cv::Moments m = cv::moments(c);
double area = m.m00;
double cx = m.m10 / m.m00;
double cy = m.m01 / m.m00;

cv::Mat hu;
cv::HuMoments(m, hu);                    // 7 个值，范围差异大，通常取 log
```

**形状匹配 `matchShapes`**：

```cpp
double score = cv::matchShapes(c1, c2, cv::CONTOURS_MATCH_I1, 0);
```

- 返回值越小越相似（0 表示完全一样）；
- 对旋转/缩放较稳健，但对遮挡、变形敏感；
- 适合粗分类（圆 vs 方 vs 三角），不适合精细识别。

#### 6.5 粘连目标：距离变换 + 分水岭

📖 当多个硬币粘在一起，二值化后是一整块，`findContours` 只会给一个轮廓。**分水岭（watershed）** 可以把它们分开：

1. **距离变换**：每个前景像素到最近背景的距离。目标中心距离大，边缘距离小；
2. 对距离图取阈值，得到"确定的前景核心"（每个硬币一个种子）；
3. 膨胀原二值图得到"确定的背景"；
4. 两者之间的"未知区域"让分水岭去填；
5. `connectedComponents` 给种子编号，作为 `markers`；
6. `watershed` 按"地形"把未知区域分给不同种子。

```cpp
cv::Mat dist;
cv::distanceTransform(binary, dist, cv::DIST_L2, 5);
cv::normalize(dist, dist, 0, 1, cv::NORM_MINMAX);

cv::Mat sureFg;
cv::threshold(dist, sureFg, 0.5, 1.0, cv::THRESH_BINARY);
sureFg.convertTo(sureFg, CV_8U, 255);

cv::Mat sureBg;
cv::dilate(binary, sureBg, cv::Mat(), cv::Point(-1, -1), 3);

cv::Mat unknown;
cv::subtract(sureBg, sureFg, unknown);

cv::Mat markers;
cv::connectedComponents(sureFg, markers);
markers = markers + 1;                    // 背景从 1 开始
markers.setTo(0, unknown);                // 未知区域标 0
cv::watershed(img, markers);              // 注意：会修改 img
```

结果 `markers` 中每个目标是一个 >=2 的整数标签，边界是 -1。按标签给每个区域上色即可。

#### 6.6 模板匹配：按"样子"找目标

📖 **模板匹配**把一个小图（模板）在大图上逐位置滑动，计算两者的相似度，得到一张"相似度地图"。

```cpp
void matchTemplate(InputArray image, InputArray templ,
                   OutputArray result, int method,
                   InputArray mask = noArray());
```

- `image`：大图；`templ`：模板，尺寸不能大于大图；
- `result`：尺寸为 `(W-w+1, H-h+1)` 的相似度图，每个位置一个分数；
- `method` 决定"分数越大越好"还是"越小越好"。

| method | 最优值 | 说明 |
|---|---|---|
| `TM_SQDIFF` | 越小越好（0 最好） | 平方差 |
| `TM_SQDIFF_NORMED` | 越小越好 | 归一化平方差 |
| `TM_CCORR` | 越大越好 | 相关，对亮区敏感 |
| `TM_CCORR_NORMED` | 越大越好 | 归一化相关 |
| `TM_CCOEFF` | 越大越好 | 去均值相关 |
| `TM_CCOEFF_NORMED` | 越大越好（1 最好） | **最常用**，对亮度线性变化较稳 |

```cpp
cv::Mat result;
cv::matchTemplate(img, templ, result, cv::TM_CCOEFF_NORMED);

double minVal, maxVal;
cv::Point minLoc, maxLoc;
cv::minMaxLoc(result, &minVal, &maxVal, &minLoc, &maxLoc);

cv::Rect match(maxLoc, templ.size());
cv::rectangle(img, match, cv::Scalar(0, 255, 0), 2);
```

**找多个目标**：

1. 对 `result` 阈值化（如 `> 0.8`）；
2. 取所有高于阈值的点；
3. 这些点会在真实峰值周围连成一片，需要**聚类/NMS**：按分数从高到低，抑制距离太近的点；
4. 每个保留点对应一个框。

**局限**（务必记住）：

- 对**尺度**敏感：模板放大/缩小后匹配不上；
- 对**旋转**敏感：转 10° 就可能失效；
- 对**光照/颜色**变化敏感（归一化方法能缓解线性变化，但不能解决剧变）；
- 对**遮挡**敏感；
- 计算量随模板尺寸增长，大模板很慢。

工程上的替代/补充：多尺度金字塔 + 多角度旋转模板；或者直接用 W7 的特征匹配。

#### 🧪 实验 12（EXP-12）数硬币/数零件

**📝 任务**

1. 准备 10 张硬币/螺丝照片（不同背景、光照、有无粘连）；
2. 灰度 → 高斯模糊 → OTSU 或自适应阈值；
3. 形态学开运算去噪；
4. `findContours(RETR_EXTERNAL, CHAIN_APPROX_SIMPLE)`；
5. 用面积过滤掉噪点（先打印所有面积，找合理区间）；
6. 对每个轮廓画框、编号、输出总数；
7. 对粘连的图，尝试距离变换 + 分水岭，比较计数结果。

**✅ 验收**

- 10 张图平均计数准确率 ≥95%（允许个别粘连失败，但要能解释）；
- 能根据面积/长宽比过滤噪声；
- 能说出 `RETR_EXTERNAL` 为什么适合计数。

#### 🧪 实验 13（EXP-13）文档扫描器（正式版，毕业项目 A 的核心）

**📝 任务**

1. 拍照/找一张斜拍的文档（背景与纸张有对比）；
2. 缩小到宽 800 左右加速；
3. 灰度 → 高斯模糊 → Canny（或自适应阈值）；
4. `findContours`，按面积从大到小排序；
5. 对每个候选轮廓 `approxPolyDP`，找到第一个 4 点且凸的轮廓；
6. 4 点排序（左上/右上/右下/左下）；
7. `getPerspectiveTransform` + `warpPerspective` 拉正；
8. 对拉正结果做 `adaptiveThreshold`，得到"扫描件"效果；
9. 保存原图、边缘图、拉正图、二值图四联图。

**✅ 验收**

- 对 5 张不同角度/背景的照片都能正确拉正（允许 1 张失败并分析原因）；
- 能解释为什么要按面积排序、为什么要判断 4 点；
- 能解释 `adaptiveThreshold` 在这里解决什么问题（阴影/光照不均）。

**提示**：Canny 边缘图里文档边界可能是断的，可以先 `morphologyEx(CLOSE)` 连一下，或改用 `threshold` + 最大轮廓。

#### 🧪 实验 14（EXP-14）多目标模板匹配

**📝 任务**

1. 截一张包含多个相同小图标/按钮的界面图；
2. 截一个图标作为模板；
3. `matchTemplate(TM_CCOEFF_NORMED)`；
4. 阈值 0.8，收集候选点，按分数排序做 NMS（距离小于模板宽/2 的抑制）；
5. 画出所有保留框，输出数量；
6. 故意把模板缩放 0.8/1.2 倍、旋转 15°，观察失效。

**✅ 验收**

- 能正确找出 N 个目标（允许少量误检，能解释）；
- 理解模板匹配失效场景；
- 能说出 NMS 在其中的作用。

#### 🧠 周末自测（答案在下面）

1. `CHAIN_APPROX_SIMPLE` 压缩了什么信息？
2. `minAreaRect` 和 `boundingRect` 的区别？
3. 模板匹配为什么怕旋转缩放？
4. `findContours` 对输入图有什么要求？
5. 为什么计数时常用 `RETR_EXTERNAL`？
6. 分水岭前面的距离变换是干什么的？

**💡 答案**

1. 把水平、垂直、对角线方向连续的点压缩成线段端点，只保留拐点，减少点数但形状不变。
2. `boundingRect` 是水平/垂直外接矩形；`minAreaRect` 是面积最小的旋转矩形，能贴合倾斜目标。
3. 它本质是固定尺寸/方向的像素块逐位置相关；目标旋转/缩放后像素对不上，相似度骤降。
4. 8 位单通道二值图，前景为非零（通常 255）；OpenCV 4 不修改输入。
5. 只取最外层轮廓，避免把目标内部的洞/纹理也当成独立目标，计数更干净。
6. 把每个前景像素到最近背景的距离算出来，距离大的地方是目标"核心"，用来生成分水岭的种子。

[↑ 回到目录](#toc)

---

<a id="stage3"></a>

## 阶段三：轮廓、特征与匹配（W6~W7）

<a id="w7"></a>

### 第 7 周：特征点、描述子与匹配

> **本周目标**：理解"特征点 + 描述子"这套思路为什么能让两张不同视角的照片对上；能用 ORB/SIFT 做匹配、比率测试、RANSAC 单应，并把目标框出来。

#### 7.1 为什么需要特征点

📖 模板匹配要求"像素几乎一样"，一旦旋转、缩放、视角变化就失效。**特征点**换了个思路：

- 不比较整块像素，而是找图像中**有辨识度、可重复定位**的点（角点、斑点）；
- 每个点用一个**描述子**（一串数字）概括它周围的样子；
- 两张图各自找点、算描述子，再比较描述子距离，就能建立对应关系。

一个好的特征点应该：

1. **可重复**：同一物体在不同视角/光照下都能被检测到；
2. **有区分度**：不同位置的特征点描述子差异大；
3. **定位准**：坐标稳定；
4. **对变换稳健**：旋转、缩放、亮度变化下描述子变化小。

**角点为什么是好特征？** 在平坦区域移动窗口，画面不变；在边缘上沿边缘移动，画面也不变；只有在角点处，往任何方向移动窗口，画面都变化明显——所以角点容易被唯一地再次找到。

#### 7.2 Harris 与 Shi-Tomasi 角点

📖 **Harris 的直觉**：在像素周围开一个小窗口，往各个方向平移，计算窗口内像素变化的总和。变化越大，越可能是角点。

数学上，二阶近似后得到一个 2×2 矩阵 `M`（由图像梯度构成），看它的两个特征值 `λ1, λ2`：

- 两个都大 → 角点；
- 一大一小 → 边缘；
- 两个都小 → 平坦区。

Harris 响应：

```text
R = det(M) - k · trace(M)²
```

`k` 通常 0.04~0.06。`R` 大的位置就是角点。

```cpp
void cornerHarris(InputArray src, OutputArray dst, int blockSize,
                  int ksize, double k,
                  int borderType = BORDER_DEFAULT);
```

```cpp
cv::Mat gray, response;
cv::cvtColor(img, gray, cv::COLOR_BGR2GRAY);
cv::cornerHarris(gray, response, 2, 3, 0.04);
cv::Mat response8;
cv::normalize(response, response8, 0, 255, cv::NORM_MINMAX, CV_8U);
cv::threshold(response8, response8, 200, 255, cv::THRESH_BINARY);  // 粗略取强角点
```

**Shi-Tomasi** 改进了 Harris：直接用较小的特征值 `min(λ1, λ2)` 作为响应，通常更稳：

```cpp
void goodFeaturesToTrack(InputArray image, OutputArray corners,
                         int maxCorners, double qualityLevel,
                         double minDistance, InputArray mask = noArray(),
                         int blockSize = 3, bool useHarrisDetector = false,
                         double k = 0.04);
```

| 参数 | 含义 |
|---|---|
| `maxCorners` | 最多返回多少个（0 表示不限，但会按质量排序） |
| `qualityLevel` | 质量阈值，相对于最强角点的比例（0.01 表示最强点的 1%） |
| `minDistance` | 两个角点之间的最小像素距离，避免扎堆 |
| `mask` | 只在非零区域找 |
| `blockSize` | 计算梯度的邻域 |
| `useHarrisDetector` | `true` 用 Harris，`false` 用 Shi-Tomasi |

```cpp
std::vector<cv::Point2f> corners;
cv::goodFeaturesToTrack(gray, corners, 500, 0.01, 10);
```

**亚像素精化**（需要更准的坐标时）：

```cpp
cv::cornerSubPix(gray, corners, cv::Size(5, 5), cv::Size(-1, -1),
                 cv::TermCriteria(cv::TermCriteria::COUNT + cv::TermCriteria::EPS, 30, 0.01));
```

#### 7.3 SIFT 与 ORB：两种主流特征

**SIFT（Scale-Invariant Feature Transform）**

📖 SIFT 要解决"尺度不变"：同一个物体，近看和远看，角点的尺度不同。它的做法：

1. **尺度空间**：用不同 σ 的高斯模糊 + 降采样，得到多层图像金字塔；
2. **DoG（差分高斯）**：相邻两层相减，找局部极值点（在空间和尺度上都极值）；
3. **关键点精化**：拟合二次曲面求亚像素位置，剔除低对比度和边缘响应点；
4. **方向分配**：统计关键点邻域的梯度方向直方图，给每个点一个主方向（旋转不变）；
5. **描述子**：把邻域旋转到主方向，分成 4×4 个子块，每块统计 8 个方向梯度 → 4×4×8 = **128 维**浮点向量，最后归一化（光照不变）。

```cpp
auto sift = cv::SIFT::create();   // 4.4+ 在主库；4.4 以前在 contrib/xfeatures2d
std::vector<cv::KeyPoint> kp;
cv::Mat desc;
sift->detectAndCompute(img, cv::noArray(), kp, desc);   // desc: CV_32F, N×128
```

- `cv::SIFT::create()` 返回 `cv::Ptr<SIFT>`（OpenCV 的智能指针），用 `->` 调用，不需要手动 `delete`；
- 参数：`nfeatures`（保留最强多少个，0 不限）、`nOctaveLayers`、`contrastThreshold`、`edgeThreshold`、`sigma`。

**ORB（Oriented FAST and Rotated BRIEF）**

📖 ORB 是"免费、快"的替代品：

1. 用 **FAST** 检测角点（比较圆周像素亮度），再用 Harris 响应排序保留最好的 N 个；
2. 用**灰度质心**给关键点分配方向；
3. 用 **rBRIEF** 生成二进制描述子：在关键点周围随机选 256 对像素，比较大小，得到 256 位（32 字节）；
4. 金字塔实现尺度不变。

```cpp
auto orb = cv::ORB::create(1000);
std::vector<cv::KeyPoint> kp;
cv::Mat desc;
orb->detectAndCompute(img, cv::noArray(), kp, desc);    // desc: CV_8U, N×32
```

**对比**：

| 维度 | SIFT | ORB |
|---|---|---|
| 描述子 | 128 维浮点 | 256 位二进制 |
| 距离 | L2（欧氏） | Hamming（异或后数 1） |
| 速度 | 慢 | 快 |
| 尺度/旋转 | 很强 | 较好 |
| 专利 | 已过期（2020） | 免费 |
| 适用 | 离线、精度优先 | 实时、嵌入式 |

#### 7.4 描述子匹配与比率测试

🔧 **`BFMatcher`（暴力匹配）**

```cpp
cv::Ptr<cv::BFMatcher> bf = cv::BFMatcher::create(cv::NORM_HAMMING, false);
std::vector<cv::DMatch> matches;
bf->match(desc1, desc2, matches);          // 每个点找最近的一个
```

- `NORM_HAMMING`：ORB/二进制描述子；
- `NORM_L2`：SIFT/浮点描述子；
- `crossCheck=true`：互相都是最近邻才保留，简单但更严；
- `DMatch` 里 `queryIdx / trainIdx` 是两张图关键点的索引，`distance` 是描述子距离，越小越像；关键点坐标在 `kp[i].pt`。

**`knnMatch` + Lowe 比率测试**：

```cpp
std::vector<std::vector<cv::DMatch>> knn;
bf->knnMatch(desc1, desc2, knn, 2);        // 每个点找最近的两个

std::vector<cv::DMatch> good;
for (auto& m : knn) {
    if (m.size() == 2 && m[0].distance < 0.75f * m[1].distance)
        good.push_back(m[0]);
}
```

**比率测试在过滤什么？** 如果最近邻距离 `d1` 和第二近 `d2` 差不多（`d1/d2 ≈ 1`），说明这个点有多个"候选答案"，匹配不可靠；只有当 `d1` 明显小于 `d2`（比如小于 0.75 倍）时，才认为它是唯一匹配。经验阈值 0.7~0.8。

```cpp
cv::Mat out;
cv::drawMatches(img1, kp1, img2, kp2, good, out);
```

🔧 **FLANN**（数据量大时加速）：对 SIFT 用 `FlannBasedMatcher` + `KDTreeIndexParams`；对 ORB 用 `LshIndexParams`。学习期先用 BFMatcher，理解原理更重要。

#### 7.5 单应矩阵与 RANSAC：把匹配点变成"位置"

📖 即使做了比率测试，匹配里仍有错误（outliers）。**单应**假设两张图看的是同一个平面，用一个 3×3 矩阵 `H` 把一张图的点映射到另一张：

```text
[x']       [x]
[y'] = H · [y]
[1 ]       [1]
```

求解需要至少 4 对点。但错误匹配会污染最小二乘，所以用 **RANSAC**：

1. 随机抽 4 对点，拟合一个 `H`；
2. 用 `H` 变换所有点，统计"重投影误差 < 阈值"的内点（inliers）；
3. 重复很多次，保留内点最多/误差最小的 `H`；
4. 用所有内点重新拟合一次。

```cpp
cv::Mat H = cv::findHomography(srcPts, dstPts, cv::RANSAC, 3.0, inlierMask);
// inlierMask: N×1 CV_8U，1 表示内点
```

- `srcPts/dstPts` 是 `std::vector<cv::Point2f>`；
- `RANSAC` 的阈值单位是像素（3.0 表示重投影误差 3 像素内算内点）；
- 返回 `CV_64F` 的 3×3 矩阵；失败时为空。

**把目标框出来**：

```cpp
std::vector<cv::Point2f> objCorners{{0, 0}, {(float)templ.cols, 0},
                                    {(float)templ.cols, (float)templ.rows}, {0, (float)templ.rows}};
std::vector<cv::Point2f> sceneCorners;
cv::perspectiveTransform(objCorners, sceneCorners, H);

for (int i = 0; i < 4; ++i)
    cv::line(img2, sceneCorners[i], sceneCorners[(i + 1) % 4], cv::Scalar(0, 255, 0), 3);
```

**RANSAC 的局限**：

- 内点比例太低（<20%）时可能失败；
- 平面假设不成立（有视差/非平面）时会漂；
- 阈值要按图像分辨率调；
- 匹配点分布太集中（都在一条线上）会导致解不稳定。

**全景拼接 `Stitcher`** 就是"特征 + 匹配 + 单应 + 曝光补偿 + 融合"的封装：

```cpp
auto stitcher = cv::Stitcher::create(cv::Stitcher::PANORAMA);
std::vector<cv::Mat> imgs{img1, img2, img3};
cv::Mat pano;
cv::Stitcher::Status status = stitcher->stitch(imgs, pano);
if (status != cv::Stitcher::OK) { /* 拼接失败：重叠不足/视差太大 */ }
```

#### 🧪 实验 15（EXP-15）两图匹配 + 比率测试

**📝 任务**

1. 对同一场景拍两张视角不同的照片（或找两张有重叠的图）；
2. 用 ORB 检测 + 描述，`knnMatch(k=2)`；
3. 分别输出"原始最近邻匹配"和"比率测试后"的匹配图与数量；
4. 换 SIFT 再做一遍，比较匹配数量、正确率和耗时；
5. 尝试不同比率阈值（0.6/0.7/0.75/0.8），观察数量与错误率的变化。

**✅ 验收**

- 能解释比率测试过滤掉的是"两个邻居都很像的歧义点"；
- 能说出 ORB 与 SIFT 的适用场景差异；
- 匹配图里连线大体正确（允许少量错误，后面用 RANSAC 清）。

#### 🧪 实验 16（EXP-16）平面目标定位

**📝 任务**

1. 打印一张卡片/书封面作为目标，拍一张正面图作为模板；
2. 在另一张照片/摄像头画面中做 ORB 匹配 + 比率测试；
3. `findHomography(RANSAC)`，用 `perspectiveTransform` 把模板四角映射到场景，画绿框；
4. 故意旋转 30°/60°、缩放 0.5/1.5 倍、遮挡 30%，记录何时失效；
5. 输出内点数量与内点比例，分析失败原因。

**✅ 验收**

- 能解释 RANSAC 剔除误匹配的作用；
- 能理解"单应要求目标在同一平面"；
- 能根据内点比例判断结果可不可信。

#### 🧠 周末自测（答案在下面）

1. ORB 描述子为什么用汉明距离？
2. 比率测试的分子分母各是什么？
3. RANSAC 一句话原理？
4. Harris 的两个特征值分别大/小代表什么？
5. SIFT 描述子多少维？ORB 多少位？
6. `findHomography` 至少需要几对点？

**💡 答案**

1. ORB 是 256 位二进制串，汉明距离 = 异或后 1 的个数，用 CPU 位运算即可，极快。
2. 分子是最近邻距离 `d1`，分母是次近邻距离 `d2`；`d1/d2` 越小越可靠。
3. 随机抽最小点集拟合模型，统计内点；重复多次，内点最多的模型胜出，最后用内点重拟合。
4. 两个都大 = 角点；一大一小 = 边缘；两个都小 = 平坦区。
5. SIFT 128 维浮点；ORB 256 位（32 字节）。
6. 4 对（任意三点不共线）。

[↑ 回到目录](#toc)

---

<a id="stage4"></a>

## 阶段四：视频与检测（W8~W9）

<a id="w8"></a>

### 第 8 周：视频流、背景减除与光流

> **本周目标**：能稳定地读摄像头/视频、写视频；能找出画面中"在动的东西"；能跟踪一组点的运动。视频处理的核心约束是**实时性**：每帧只有几十毫秒预算。

#### 8.1 视频 = 一连串图像帧

📖 视频文件本质是"按时间排列的图片 + 帧率信息"。`VideoCapture` 负责解码，给你一帧一帧的 `Mat`。

```cpp
cv::VideoCapture cap(0, cv::CAP_DSHOW);   // 0 = 默认摄像头；CAP_DSHOW 加快 Windows 首帧
// 或 cv::VideoCapture cap("video.mp4");

if (!cap.isOpened()) {
    std::cerr << "无法打开摄像头/视频\n";
    return 1;
}

cap.set(cv::CAP_PROP_FRAME_WIDTH, 1280);
cap.set(cv::CAP_PROP_FRAME_HEIGHT, 720);
cap.set(cv::CAP_PROP_FPS, 30);

cv::Mat frame;
while (cap.read(frame)) {                 // 读到空帧/结束返回 false
    // 处理 frame
    cv::imshow("cam", frame);
    int key = cv::waitKey(1);
    if (key == 27) break;                 // ESC
}
```

要点：

- `read(frame)` 等价于 `grab()` + `retrieve()`；需要跳帧时可以用 `grab` 丢弃；
- `get(CAP_PROP_FPS)` 返回标称帧率，不一定是实际帧率；
- `get(CAP_PROP_FRAME_COUNT)` 对视频文件有效，摄像头通常返回 -1；
- `set` 的分辨率不一定被摄像头接受，读完要用 `get` 确认真实值；
- Windows 后端：默认 `CAP_MSMF`，打开慢/黑屏时试 `CAP_DSHOW`；`CAP_ANY` 让 OpenCV 自己选；
- `waitKey(1)` 既处理按键，也让 GUI 刷新；不要用 `waitKey(0)`（会卡住视频）。

**写视频**：

```cpp
cv::VideoWriter writer;
int fourcc = cv::VideoWriter::fourcc('M', 'J', 'P', 'G');
writer.open("out.avi", fourcc, fps, cv::Size(width, height));
if (!writer.isOpened()) { /* 编码器不可用/尺寸不对 */ }

writer.write(frame);      // 每帧写一次
writer.release();         // 结束时释放
```

- `fourcc` 是四字符编码标识：`MJPG` + `.avi` 兼容性最好；`mp4v` + `.mp4` 常用；`XVID` 也行；
- `writer` 的 `frameSize` 必须和 `write` 的帧尺寸**完全一致**，否则写不进去；
- `fps` 建议用源的实际帧率；写完后用播放器确认能打开；
- 不是所有 fourcc 都有解码器，失败时换一个。

#### 8.2 背景减除：找"在动的东西"

📖 思路：先建立"背景长什么样"的模型，每帧与背景比较，差异大的像素就是前景。难点是光照变化、树叶晃动、影子。

**MOG2（高斯混合模型）**：

- 每个像素用 K 个高斯分布（默认 5）描述它历史上的颜色；
- 新像素如果落在某个高斯内，算背景；否则算前景；
- 定期更新模型，所以缓慢变化的背景会被吸收；
- `detectShadows=true` 时，影子会被标成 127（前景是 255，背景 0）。

```cpp
auto mog2 = cv::createBackgroundSubtractorMOG2(500, 16, true);
// history=500 帧，varThreshold=16，detectShadows=true

cv::Mat fgmask;
mog2->apply(frame, fgmask, -1);   // learningRate=-1 表示自动（约 1/history）
```

| 参数 | 含义 | 调大/调小的影响 |
|---|---|---|
| `history` | 建模用多少帧 | 大：背景更稳，但适应慢；小：适应快，但容易把慢动物体当背景 |
| `varThreshold` | 判定前景的方差阈值 | 大：更宽松（前景少）；小：更敏感（噪声多） |
| `detectShadows` | 是否检测影子 | 开：影子标 127，可过滤；关：影子算前景 |
| `learningRate` | 模型更新速度 | 0：不更新；1：完全用当前帧；-1：自动 |

**后处理**（几乎必做）：

1. 开运算去掉小白点；
2. 闭运算填小洞；
3. `findContours` 找前景块；
4. 按面积过滤；
5. 画包围盒/中心点。

**MOG2 的典型现象**：

- **预热**：前几十帧模型还没建好，整幅图都可能被当成前景；
- **物体久停**：静止的物体会慢慢融进背景（模型把它学成背景），再动时又变成前景；
- **光照突变**：整幅图瞬间变前景（"鬼影"），过几帧恢复；
- **影子**：开 `detectShadows` 后会得到 127 的灰区，可用 `fgmask == 255` 过滤。

**KNN 背景减除**是另一种选择（`createBackgroundSubtractorKNN`），对动态背景有时更好，接口类似。

#### 8.3 光流：像素"往哪走、走多快"

📖 **光流**估计连续两帧之间每个像素的位移。它基于两个假设：

1. **亮度恒定**：同一个物体点在不同帧的亮度不变；
2. **小运动**：相邻帧之间位移很小（否则要用金字塔）。

**稀疏光流（Lucas-Kanade）**：只跟踪一组特征点。

```cpp
void calcOpticalFlowPyrLK(InputArray prevImg, InputArray nextImg,
                          InputArray prevPts, InputOutputArray nextPts,
                          OutputArray status, OutputArray err,
                          Size winSize = Size(21, 21), int maxLevel = 3,
                          TermCriteria criteria = TermCriteria(...),
                          int flags = 0, double minEigThreshold = 1e-4);
```

- `prevPts`：上一帧的点（通常用 `goodFeaturesToTrack` 选）；
- `nextPts`：输出，下一帧的估计位置；
- `status`：每个点是否跟踪成功（1/0）；
- `err`：每个点的误差；
- `winSize`：每个点周围搜索窗口；
- `maxLevel`：金字塔层数，处理较大位移；
- 失败/出画面的点要剔除，点太少时重新检测。

```cpp
std::vector<cv::Point2f> p0, p1;
cv::goodFeaturesToTrack(prevGray, p0, 300, 0.01, 10);

std::vector<uchar> status;
std::vector<float> err;
cv::calcOpticalFlowPyrLK(prevGray, nextGray, p0, p1, status, err);

std::vector<cv::Point2f> goodNew;
for (size_t i = 0; i < p0.size(); ++i)
    if (status[i]) goodNew.push_back(p1[i]);
```

**稠密光流（Farneback）**：给每个像素算位移，得到 `CV_32FC2` 的流场。

```cpp
cv::Mat flow;   // CV_32FC2: (dx, dy)
cv::calcOpticalFlowFarneback(prevGray, nextGray, flow,
                             0.5, 3, 15, 3, 5, 1.2, 0);
```

**可视化**：把 `(dx,dy)` 转成极坐标 `(magnitude, angle)`，用 HSV 上色：

- H = 方向（angle/2，映射到 0~179）；
- S = 255（饱和）；
- V = 幅值归一化到 0~255（越快越亮）。

```cpp
std::vector<cv::Mat> xy(2);
cv::split(flow, xy);
cv::Mat mag, ang;
cv::cartToPolar(xy[0], xy[1], mag, ang, true);   // ang 单位度

cv::Mat hsv(flow.size(), CV_8UC3);
for (int y = 0; y < flow.rows; ++y)
    for (int x = 0; x < flow.cols; ++x) {
        hsv.at<cv::Vec3b>(y, x)[0] = cv::saturate_cast<uchar>(ang.at<float>(y, x) / 2);
        hsv.at<cv::Vec3b>(y, x)[1] = 255;
        hsv.at<cv::Vec3b>(y, x)[2] = cv::saturate_cast<uchar>(std::min(255.f, mag.at<float>(y, x) * 10));
    }
cv::Mat vis;
cv::cvtColor(hsv, vis, cv::COLOR_HSV2BGR);
```

**光流什么时候会失败？**

- 大位移（超出窗口/金字塔层数）；
- 遮挡、出画面；
- 亮度突变（开关灯）；
- 无纹理区域（白墙）；
- 运动模糊。

#### 8.4 实时性：每帧的预算

```text
每帧可用时间(ms) = 1000 / 目标 FPS
```

- 30 FPS → 33.3ms/帧；25 FPS → 40ms；
- 处理时间超过预算 → 帧率下降、画面卡顿、延迟累积；
- 优化顺序：**降分辨率 → 降算法复杂度 → ROI → 跳帧 → 多线程**；
- 用 `TickMeter` 测"处理一帧"的时间，不要把 `imshow/waitKey` 算进去；
- 摄像头采集和处理在同一线程时，处理慢会导致采集缓冲堆积，延迟越来越大；可以开线程只保留最新帧。

#### 🧪 实验 17（EXP-17）运动物体高亮

**📝 任务**

1. 打开摄像头或一段视频；
2. MOG2 前景 → 开运算去噪 → 闭运算填洞；
3. `findContours`，按面积过滤，画包围盒和中心点；
4. 维护每个目标的轨迹（简单做法：按中心点距离做最近邻关联），画最近 N 帧的轨迹线；
5. 用 `TickMeter` 输出处理 FPS；
6. 观察并记录：预热需要多久、物体静止多久会融入背景、影子是否被检测。

**✅ 验收**

- 能解释"背景建模需要预热、物体久停会融进背景"；
- 能通过调 `history/varThreshold` 改善效果；
- 能说出影子检测的 127 值怎么过滤。

#### 🧪 实验 18（EXP-18）LK 光流追踪

**📝 任务**

1. 摄像头/视频，转灰度；
2. 第一帧用 `goodFeaturesToTrack` 采点；
3. 每帧 `calcOpticalFlowPyrLK`，按 `status` 保留成功点，画轨迹；
4. 成功点少于阈值（如 50）时重新采点；
5. 对比 `winSize=15/21/31`、`maxLevel=2/3/4` 的跟踪稳定性；
6. 记录失效场景（快速移动、遮挡、出画面）。

**✅ 验收**

- 理解光流的亮度恒定假设与失效场景；
- 能解释为什么要先选角点（平坦区域无法唯一匹配）；
- 能解释金字塔的作用（处理较大位移）。

#### 🧠 周末自测（答案在下面）

1. MOG2 输出的是什么图？各灰度值代表什么？
2. 为什么稀疏光流先选好特征点？
3. 处理一帧 40ms，理论 FPS 是多少？
4. `VideoWriter` 写不进去，常见原因有哪些？
5. 背景减除为什么需要"预热"？
6. 稠密光流的输出是什么类型？

**💡 答案**

1. `CV_8UC1` 前景掩膜：255 前景、0 背景、127 影子（开启 `detectShadows` 时）。
2. LK 在平坦区域没有梯度，方程欠定，匹配不唯一；角点/纹理点才有稳定的位移估计。
3. 1000/40 = 25 FPS（不考虑其他开销）。
4. fourcc 编码器不可用、帧尺寸与打开时不一致、路径/权限、忘记 `release`、fps/尺寸为 0。
5. 模型需要用若干帧学习背景的分布；前几帧没有可靠背景，整幅图会被判为前景。
6. `CV_32FC2`，每个像素存 `(dx, dy)`。

---

<a id="w9"></a>

### 第 9 周：检测器实战 + NMS

> **本周目标**：知道"检测"和"识别"的区别；能跑通 Haar、YuNet、HOG 三种经典检测器；能手写 NMS 和 IoU；能用 ArUco 做可靠的标记检测。

#### 9.1 检测的基本套路：滑窗 + 分类

📖 **检测（detection）**回答"目标在哪"，输出通常是矩形框；**识别（recognition）**回答"是什么"，输出类别/身份。

传统检测器的通用流程：

1. **滑窗**：在图像上按不同位置、不同尺度取很多小窗口；
2. **特征**：每个窗口算一个特征向量（Haar、HOG、CNN……）；
3. **分类**：判断"是目标/不是目标"；
4. **后处理**：同一目标会被很多窗口检出，用 **NMS** 合并。

深度学习检测器（YOLO 等）省掉了显式滑窗，但"输出一堆框 + 置信度 + NMS"的后处理是一样的。

#### 9.2 Haar 级联：经典人脸检测

📖 Haar 用简单的"黑白矩形差值"作为特征：

- 边缘特征：一边亮一边暗；
- 线特征：中间亮两边暗；
- 四矩形特征：棋盘式对比。

**积分图**让任意矩形区域的像素和可以在 O(1) 时间算出，所以特征计算极快。

**AdaBoost** 从海量 Haar 特征里挑出几百个"弱分类器"，加权组合成强分类器。它的直觉是：每一轮挑一个在当前样本上错误率最低的弱分类器，并把上一轮分错的样本权重调高，让下一轮更关注难样本；最后按各自的表现加权投票。

**级联（cascade）** 把多个强分类器串起来：前几级非常简单，能快速排除大量"明显不是脸"的窗口，只有少数候选进入后面的复杂级。这就是 Haar 能在 CPU 上实时跑的原因。

```cpp
cv::CascadeClassifier faceCascade;
faceCascade.load("C:/opencv/build/etc/haarcascades/haarcascade_frontalface_default.xml");
if (faceCascade.empty()) { /* 路径错 */ }

cv::Mat gray;
cv::cvtColor(frame, gray, cv::COLOR_BGR2GRAY);
cv::equalizeHist(gray, gray);       // 光照归一化，通常有帮助

std::vector<cv::Rect> faces;
faceCascade.detectMultiScale(gray, faces,
                             1.1,    // scaleFactor
                             5,      // minNeighbors
                             0,      // flags
                             cv::Size(30, 30));  // minSize
```

| 参数 | 含义 | 调大/调小 |
|---|---|---|
| `scaleFactor` | 每次缩放图像的比例（1.01~1.3） | 越小：越慢、越全；越大：越快、可能漏 |
| `minNeighbors` | 一个候选框周围至少要有多少个邻居才保留 | 越大：越严、误检少、漏检多 |
| `minSize/maxSize` | 目标尺寸范围 | 限制范围可大幅提速 |
| `flags` | 旧参数，通常 0 | — |

**Haar 的局限**：

- 只擅长正面/接近正面的脸；侧脸、遮挡、极端光照容易失败；
- 误检率较高（尤其背景复杂）；
- 需要灰度输入；
- 模型文件在 `build/etc/haarcascades/`，路径别写错。

#### 9.3 DNN 推理与 YuNet 人脸检测

📖 OpenCV 的 `dnn` 模块不训练模型，只负责**加载和运行**已经训练好的网络（ONNX、Caffe、TensorFlow 等）。流程固定：

```text
图像 → blobFromImage（缩放/归一化/换通道/减均值）→ net.setInput → net.forward → 解析输出 → NMS
```

🔧 **`blobFromImage`**

```cpp
void blobFromImage(InputArray image, OutputArray blob,
                   double scalefactor = 1.0,
                   const Size& size = Size(),
                   const Scalar& mean = Scalar(),
                   bool swapRB = false,
                   bool crop = false,
                   int ddepth = CV_32F);
```

- `scalefactor`：像素值乘的系数，常见 `1/255.0` 把 0~255 变 0~1；
- `size`：网络输入尺寸（如 320×320），会先缩放；
- `mean`：各通道减去的均值，**顺序要和模型训练时一致**（BGR 或 RGB，取决于 `swapRB`）；很多 BGR 模型用 `Scalar(104, 117, 123)`；
- `swapRB`：OpenCV 读入是 BGR，而模型可能按 RGB 训练，需要交换；
- `crop`：是否中心裁剪而不是拉伸；
- 输出 `blob` 是 4 维 `NCHW`（batch、通道、高、宽）。

```cpp
cv::dnn::Net net = cv::dnn::readNetFromONNX("model.onnx");
cv::Mat blob = cv::dnn::blobFromImage(frame, 1/255.0, cv::Size(320, 320),
                                      cv::Scalar(), true, false);
net.setInput(blob);
cv::Mat out = net.forward();     // 形状取决于模型
```

**YuNet 人脸检测**（OpenCV 4.5.4+，`objdetect` 模块）：

- 模型：`face_detection_yunet_2023mar.onnx`，从 <https://github.com/opencv/opencv_zoo> 下载；
- 速度快、CPU 可实时、输出人脸框 + 5 个关键点（双眼、鼻尖、两个嘴角）+ 置信度。

```cpp
cv::Ptr<cv::FaceDetectorYN> detector = cv::FaceDetectorYN::create(
    "face_detection_yunet_2023mar.onnx",
    "",                              // 空的 config
    cv::Size(320, 320),              // 初始输入尺寸
    0.9f,                            // scoreThreshold
    0.3f,                            // nmsThreshold
    5000);                           // topK

detector->setInputSize(frame.size());   // 输入尺寸变了要重设

cv::Mat faces;                          // N×15 CV_32F
detector->detect(frame, faces);

for (int i = 0; i < faces.rows; ++i) {
    float* f = faces.ptr<float>(i);
    cv::Rect box(cvRound(f[0]), cvRound(f[1]), cvRound(f[2]), cvRound(f[3]));
    float score = f[14];
    // f[4..13]：右眼、左眼、鼻、右嘴角、左嘴角（各 2 个坐标）
    cv::rectangle(frame, box, cv::Scalar(0, 255, 0), 2);
}
```

⚠️ YuNet 的输出列顺序以官方文档/模型说明为准；换模型版本时先打印 `faces.cols` 和一行数据确认。

#### 9.4 HOG + SVM 行人检测

📖 **HOG（方向梯度直方图）** 的思路：

1. 把图像切成 8×8 的 cell，统计每个 cell 内梯度方向的直方图（9 个 bin）；
2. 把 2×2 个 cell 组成一个 block，对 block 内的直方图做归一化（抗光照）；
3. 把所有 block 的直方图拼成一个长向量（64×128 窗口约 3781 维）；
4. 用线性 SVM 分类。SVM 的直觉是：在特征空间里找一张"分界面"，让正样本（行人）和负样本（背景）分得最开——离分界面最近的样本到界面的距离（间隔）越大越好。

OpenCV 内置了在 INRIA 行人数据集上训练好的权重，**不需要下载模型**：

```cpp
cv::HOGDescriptor hog;
hog.setSVMDetector(cv::HOGDescriptor::getDefaultPeopleDetector());

std::vector<cv::Rect> found;
std::vector<double> weights;
hog.detectMultiScale(frame, found, weights,
                     0.0,               // hitThreshold
                     cv::Size(8, 8),    // winStride
                     cv::Size(8, 8),    // padding
                     1.05);             // scale

for (auto& r : found)
    cv::rectangle(frame, r, cv::Scalar(0, 255, 0), 2);
```

- 默认窗口 64×128，适合直立行人；
- `scale` 越小越慢越全；
- 对遮挡、非直立、远小目标效果一般；
- 误检可用权重阈值过滤（`weights[i] > 0.5`）。

#### 9.5 NMS 与 IoU：检测后处理通用件

📖 **IoU（Intersection over Union）**：

```text
IoU = 两个框的交集面积 / 两个框的并集面积
```

- 完全不重叠：0；完全重合：1；
- 通常阈值 0.3~0.5 判断"是不是同一个目标"。

📖 **NMS（非极大值抑制）**：

1. 所有框按置信度从高到低排序；
2. 取分数最高的框，加入结果；
3. 把与它 IoU 超过阈值的框全部删掉（认为是同一个目标）；
4. 重复 2~3，直到没有框。

```cpp
float iou(const cv::Rect& a, const cv::Rect& b) {
    int x1 = std::max(a.x, b.x);
    int y1 = std::max(a.y, b.y);
    int x2 = std::min(a.x + a.width,  b.x + b.width);
    int y2 = std::min(a.y + a.height, b.y + b.height);
    int w = std::max(0, x2 - x1);
    int h = std::max(0, y2 - y1);
    float inter = (float)w * h;
    float uni = (float)a.area() + b.area() - inter;
    return uni > 0 ? inter / uni : 0.f;
}

std::vector<cv::Rect> nms(const std::vector<cv::Rect>& boxes,
                          const std::vector<float>& scores,
                          float iouThr) {
    std::vector<int> idx(boxes.size());
    std::iota(idx.begin(), idx.end(), 0);
    std::sort(idx.begin(), idx.end(),
              [&](int i, int j) { return scores[i] > scores[j]; });

    std::vector<cv::Rect> keep;
    std::vector<char> removed(boxes.size(), 0);
    for (size_t i = 0; i < idx.size(); ++i) {
        if (removed[idx[i]]) continue;
        keep.push_back(boxes[idx[i]]);
        for (size_t j = i + 1; j < idx.size(); ++j) {
            if (removed[idx[j]]) continue;
            if (iou(boxes[idx[i]], boxes[idx[j]]) > iouThr)
                removed[idx[j]] = 1;
        }
    }
    return keep;
}
```

OpenCV 也提供了 `cv::dnn::NMSBoxes(bboxes, scores, scoreThreshold, nmsThreshold, indices)`，可以直接用。

#### 9.6 ArUco：可靠的二维码式标记

📖 **ArUco** 是一种黑白方形标记，内部是二进制编码。相比普通二维码：

- 检测快、位姿估计准；
- 字典里有固定数量的 ID，每个 ID 有纠错能力；
- 四个角点顺序固定，方便算位姿（W10）。

**字典**：`DICT_6X6_250` 表示内部 6×6 个格子、共 250 个 ID。格子越多，ID 越多、越不容易误识别，但需要分辨率更高。

```cpp
#include <opencv2/objdetect/aruco_detector.hpp>
#include <opencv2/objdetect/aruco_dictionary.hpp>

// 1) 生成并打印
auto dict = cv::aruco::getPredefinedDictionary(cv::aruco::DICT_6X6_250);
cv::Mat marker;
cv::aruco::generateImageMarker(dict, 23, 400, marker, 1);  // id=23, 400×400, 边框 1 格
cv::imwrite("marker_23.png", marker);

// 2) 检测
cv::aruco::DetectorParameters params;
cv::aruco::ArucoDetector detector(dict, params);

std::vector<std::vector<cv::Point2f>> corners, rejected;
std::vector<int> ids;
detector.detectMarkers(frame, corners, ids, rejected);
cv::aruco::drawDetectedMarkers(frame, corners, ids);
```

- `corners[i]` 是 4 个角点，顺序固定（通常从左上开始顺时针）；
- `rejected` 是被判定"像 marker 但解码失败"的候选，可用于调参；
- 4.7 以前 API 在 `aruco` contrib 模块（`cv::aruco::detectMarkers`），4.7+ 移到 `objdetect`，接口变成 `ArucoDetector`；
- 打印时留白边（quiet zone），否则检测率下降；
- 光照均匀、不要反光；太小/太斜会失败。

#### 🧪 实验 19（EXP-19）人脸检测三方对比

**📝 任务**

1. 同一段摄像头视频/同一批图片，分别跑 Haar 与 YuNet；
2. 记录：平均处理耗时、FPS、检出人脸数、漏检帧数、误检帧数；
3. 改变光照（开灯/关灯/侧光）、遮挡（口罩/手）、角度（±30°），记录两者表现；
4. 写一张对比结论表。

**✅ 验收**

- 得出"深度模型精度高、Haar 依赖环境"的一手结论；
- 能解释 Haar 为什么快（积分图 + 级联早退）；
- 能解释 YuNet 的预处理/后处理各做了什么。

#### 🧪 实验 20（EXP-20）手写 NMS + IoU

**📝 任务**

1. 实现上面的 `iou` 与 `nms`；
2. 构造测试用例：1 个真框 + 3 个与它重叠的框（分数递减），NMS 后应只剩 1 个；
3. 再构造两个分离的目标，NMS 后应保留 2 个；
4. 对比 `cv::dnn::NMSBoxes` 的结果；
5. 统计不同 `iouThr`（0.3/0.5/0.7）下保留框数。

**✅ 验收**

- 代码 ≤40 行、测试通过；
- 能解释"为什么要先按分数排序"；
- 能解释 IoU 阈值大小对结果的影响。

#### 🧪 实验 21（EXP-21）ArUco 初体验

**📝 任务**

1. 生成 3 个不同 ID 的 marker，打印/显示在屏幕上；
2. 摄像头检测，画框并显示 ID；
3. 遮挡 marker 的 1/4、1/2，记录是否还能识别；
4. 改变距离/角度，记录最小可识别尺寸；
5. 打印 `rejected` 数量，尝试调 `DetectorParameters`（如 `minMarkerPerimeterRate`）。

**✅ 验收**

- 理解"字典 + 内部纠错码"让 marker 可靠识别；
- 能解释 6×6_250 的含义；
- 能说出检测失败时的排查顺序（尺寸、光照、模糊、留白）。

#### 🧠 周末自测（答案在下面）

1. Haar 为什么快？
2. NMS 解决什么问题？
3. 6X6_250 字典含义？
4. `blobFromImage` 的 `swapRB` 什么时候要设 true？
5. HOG 的 block 归一化有什么用？
6. 检测与识别的区别？

**💡 答案**

1. 积分图 O(1) 算矩形特征 + 级联结构让大量背景窗口在前几级被快速排除。
2. 同一目标被多个窗口/锚点检出，NMS 按分数保留最好的、抑制重叠的，避免重复框。
3. 内部 6×6 个二进制格子，字典共 250 个 ID。
4. 模型按 RGB 训练，而 OpenCV 读入是 BGR 时。
5. 对局部对比度/光照变化做归一化，让特征更稳定。
6. 检测输出"在哪里"（框），识别输出"是什么"（类别/身份）。

[↑ 回到目录](#toc)

---

<a id="stage5"></a>

## 阶段五：相机模型与标定（W10）——通往 3D 与 OpenGL 的桥

<a id="w10"></a>

### 第 10 周：相机模型、标定与位姿

> **本周目标**：理解一张照片里的像素坐标和真实 3D 世界怎么对应；能标定相机、去畸变；能用 `solvePnP` 算出物体相对相机的位姿。这是 AR、机器人、三维重建的地基。

#### 10.1 针孔模型：3D 点怎么变成像素

📖 把相机想象成一个暗箱：光线穿过一个小孔，打在后面的成像平面上。设相机坐标系：

- **X 向右**；
- **Y 向下**（注意：不是向上，这是图像坐标的传统）；
- **Z 向前**（光轴方向）。

一个 3D 点 `P=(X,Y,Z)` 投影到成像平面（归一化坐标）：

```text
x = X / Z
y = Y / Z
```

再乘以焦距、加上主点，得到像素坐标：

```text
u = fx · X/Z + cx
v = fy · Y/Z + cy
```

写成矩阵：

```text
[u]   [fx  0  cx] [X/Z]
[v] = [ 0 fy  cy] [Y/Z]
[1]   [ 0  0   1] [ 1 ]
```

中间这个 3×3 就是**内参矩阵 K**：

```text
K = [fx  0  cx]
    [ 0 fy  cy]
    [ 0  0   1]
```

**四个参数的含义**：

- `fx, fy`：**以像素为单位的焦距**。物理焦距 `f`（毫米）除以像元尺寸 `s`（毫米/像素）：`fx = f/s`。通常 fx≈fy，但制造误差会让它们略有差异。
- `cx, cy`：**主点**，光轴与成像平面的交点在像素坐标里的位置，通常接近图像中心 `(W/2, H/2)`，但不完全相等。

**视场角（FOV）**：

```text
fx = (W/2) / tan(HFOV/2)
```

例：1920 宽、水平视场 60°，则 `fx = 960 / tan(30°) ≈ 1662.8` 像素。

**为什么需要内参？** 同一个 3D 点，用不同相机拍，像素坐标不同；知道 K 才能从像素反推方向（`X/Z = (u-cx)/fx`），进而做 3D 定位。

#### 10.2 畸变：为什么直线会变弯

📖 真实镜头不是理想针孔，边缘光线折射不均匀，导致：

- **径向畸变**：越靠边缘，缩放越不对。
  - 桶形（barrel）：边缘向内缩，`k1 < 0`；
  - 枕形（pincushion）：边缘向外扩，`k1 > 0`。
- **切向畸变**：镜头与传感器不平行（装配误差），`p1, p2`。

**数学模型**（归一化坐标 `x=X/Z, y=Y/Z`，`r²=x²+y²`）：

```text
径向因子 = 1 + k1·r² + k2·r⁴ + k3·r⁶
x_dist = x·径向因子 + 2·p1·x·y + p2·(r² + 2x²)
y_dist = y·径向因子 + p1·(r² + 2y²) + 2·p2·x·y
u = fx·x_dist + cx
v = fy·y_dist + cy
```

OpenCV 的 `distCoeffs` 顺序通常是：

```text
(k1, k2, p1, p2[, k3[, k4, k5, k6[, s1, s2, s3, s4[, τx, τy]]]])
```

学习期用前 5 个 `(k1,k2,p1,p2,k3)` 就够了。

**去畸变**：

```cpp
cv::undistort(src, dst, K, dist);        // 单张图，简单但每次重算映射
```

视频要用"映射只算一次"的版本：

```cpp
cv::Mat map1, map2;
cv::initUndistortRectifyMap(K, dist, cv::Mat(), newK, size,
                            CV_32FC1, map1, map2);
// 每帧：
cv::remap(frame, undistorted, map1, map2, cv::INTER_LINEAR);
```

`newK` 可以用 `getOptimalNewCameraMatrix(K, dist, size, alpha)` 计算：

- `alpha=0`：裁掉黑边，只保留有效区域；
- `alpha=1`：保留所有像素，会有黑边；
- 中间值折中。

#### 10.3 外参：世界坐标 → 相机坐标

📖 **外参**描述物体/世界坐标系相对于相机的位置：

```text
Xc = R · Xw + t
```

- `R`：3×3 旋转矩阵；
- `t`：3×1 平移向量；
- `Xw` 是世界坐标，`Xc` 是相机坐标。

OpenCV 常用**旋转向量 `rvec`**（轴角表示）代替矩阵：方向是旋转轴，长度是旋转角（弧度）。用 `Rodrigues` 互转：

```cpp
cv::Mat R;
cv::Rodrigues(rvec, R);      // rvec → R
cv::Rodrigues(R, rvec);      // R → rvec
```

**完整的投影链**：

```text
世界点 Xw
  →（外参 R,t）→ 相机坐标 Xc = R·Xw + t
  →（透视除法）→ 归一化坐标 (Xc/Zc, Yc/Zc)
  →（畸变）→ 畸变后的归一化坐标
  →（内参 K）→ 像素坐标 (u,v)
```

#### 10.4 相机标定：把 K 和畸变算出来

📖 标定需要**已知几何的图案**（最常用棋盘格）和它在图像中的对应点：

1. 棋盘格的内角点在世界坐标里是已知的（假设棋盘在 `Z=0` 平面，格子边长已知，比如 25mm）；
2. 在图像里检测这些角点的像素坐标；
3. 用多张不同角度的图，联立求解 K、畸变、每张图的外参。

**流程**：

```cpp
// 1) 准备：棋盘内角点数量（注意是内角点，不含最外圈黑白边）
cv::Size patternSize(9, 6);        // 9 列 × 6 行内角点
float squareSize = 25.f;           // 毫米

std::vector<std::vector<cv::Point3f>> objectPoints;
std::vector<std::vector<cv::Point2f>> imagePoints;

// 2) 遍历每个视角的图片
std::vector<cv::String> files;
cv::glob("data/calib/*.jpg", files);

cv::Size imageSize;
for (const auto& path : files) {
    cv::Mat img = cv::imread(path);
    if (img.empty()) continue;
    imageSize = img.size();

    cv::Mat gray;
    cv::cvtColor(img, gray, cv::COLOR_BGR2GRAY);

    std::vector<cv::Point2f> corners;
    bool found = cv::findChessboardCornersSB(gray, patternSize, corners);

    if (!found) {
        std::cout << "未检测到角点：" << path << '\n';
        continue;
    }

    // 3) 亚像素精化（findChessboardCornersSB 已较准，可省略）
    // cv::cornerSubPix(gray, corners, cv::Size(11, 11), cv::Size(-1, -1),
    //                  cv::TermCriteria(cv::TermCriteria::COUNT + cv::TermCriteria::EPS, 30, 0.01));

    // 4) 生成对应的 3D 点（Z=0）
    std::vector<cv::Point3f> obj;
    for (int i = 0; i < patternSize.height; ++i)
        for (int j = 0; j < patternSize.width; ++j)
            obj.emplace_back(j * squareSize, i * squareSize, 0.f);

    objectPoints.push_back(obj);
    imagePoints.push_back(corners);
}

// 5) 标定（至少 10 张，越多越稳）
if (objectPoints.size() < 3) {
    std::cerr << "有效标定图太少\n";
    return 1;
}

cv::Mat K, dist;
std::vector<cv::Mat> rvecs, tvecs;
double rms = cv::calibrateCamera(objectPoints, imagePoints, imageSize,
                                 K, dist, rvecs, tvecs);
std::cout << "RMS = " << rms << " px\n";
```

**怎么拍标定图？**

- ≥10~15 张，棋盘占画面 1/3~2/3；
- 不同角度：左倾、右倾、上仰、下俯、旋转；
- 覆盖画面的四个角和中心（畸变在边缘最明显）；
- 避免运动模糊、反光、过曝；
- 不要所有图都同一个角度（参数不可观测，解会病态）。

**RMS 重投影误差**：把 3D 点用标定结果投影回图像，与检测到的角点比较，误差的均方根。经验：

- < 0.5 像素：很好；
- 0.5~1.0：可用；
- > 1.0：检查角点检测、模糊、棋盘不平、视角太单一。

**保存/加载**：

```cpp
cv::FileStorage fs("camera.yml", cv::FileStorage::WRITE);
fs << "K" << K << "dist" << dist << "width" << gray.cols << "height" << gray.rows;
fs.release();

cv::FileStorage fs2("camera.yml", cv::FileStorage::READ);
fs2["K"] >> K;
fs2["dist"] >> dist;
```

#### 10.5 位姿估计：`solvePnP`

📖 已知：

- 一组 3D 点（物体坐标系）；
- 它们在图像中的 2D 对应点；
- 相机内参 K 和畸变；

求：物体相对相机的 `rvec, tvec`。注意方向是**物体坐标系 → 相机坐标系**（`Xc = R·Xw + t`）；若需要相机在物体坐标系中的位置，要对变换取逆。

```cpp
bool ok = cv::solvePnP(objectPoints3D, imagePoints2D, K, dist, rvec, tvec,
                       false,                    // useExtrinsicGuess
                       cv::SOLVEPNP_ITERATIVE);  // 常用；平面四点可用 IPPE
```

| 场景 | 推荐 flag |
|---|---|
| 一般 3D 点 | `SOLVEPNP_ITERATIVE`（默认） |
| 共面点（棋盘/标记） | `SOLVEPNP_IPPE`、`SOLVEPNP_IPPE_SQUARE` |
| 点很多、有误匹配 | `solvePnPRansac` |
| 需要初值 | `useExtrinsicGuess=true` + 上一帧结果 |

**把位姿画出来**：

```cpp
cv::drawFrameAxes(img, K, dist, rvec, tvec, 0.05f);
// 0.05 = 坐标轴长度，单位与 objectPoints 一致（米/毫米）
```

- 三根轴：红 X、绿 Y、蓝 Z（相机坐标系方向）；
- 轴长要和物体尺寸同单位，否则看起来太长/太短；
- 坐标轴抖动大 → 角点检测不稳/标定不准/距离太远。

**ArUco 位姿**：对每个 marker，用它的 4 个角点和已知边长 `s` 构造 3D 点 `(0,0,0),(s,0,0),(s,s,0),(0,s,0)`，再 `solvePnP`（平面用 `IPPE_SQUARE`）。4.7 以前有 `estimatePoseSingleMarkers` 封装；新 API 建议自己 `solvePnP`，更可控。

#### 🧪 实验 22（EXP-22）标定你的摄像头

**📝 任务**

1. 打印棋盘格（OpenCV 自带 `pattern.png`，或在线生成），量出格子边长；
2. 用摄像头/手机拍 15~20 张不同角度的图，存到 `data/calib/`；
3. 跑标定，输出 K、dist、RMS；
4. 用 `FileStorage` 存成 `camera.yml`；
5. 对原始视频做实时去畸变（`initUndistortRectifyMap` + `remap`），对比"直线变直"；
6. 故意只用 3 张/同一角度标定，观察 RMS 和去畸变效果变差。

**✅ 验收**

- RMS < 1.0 像素；
- yaml 可复用（重新加载后结果一致）；
- 能解释 `alpha=0/1` 对去畸变结果的影响。

#### 🧪 实验 23（EXP-23）实时位姿追踪

**📝 任务**

1. 用标定好的 K、dist；
2. 打印一个棋盘/ArUco，量出物理尺寸；
3. 每帧检测角点/marker，`solvePnP` 得到 `rvec,tvec`；
4. `drawFrameAxes` 画坐标轴；
5. 沿 X/Y/Z 平移、绕各轴旋转，观察坐标轴变化是否符合直觉；
6. 输出 `tvec` 的数值，估计距离（Z 分量）。

**✅ 验收**

- 坐标轴贴合卡片，移动时平滑；
- 能解释"为什么 Z 轴指向相机前方/物体后方"；
- **这个实验就是阶段 3 融合项目（AR）的地基**，务必吃透。

#### 🧠 周末自测（答案在下面）

1. `cx, cy` 的几何含义？
2. 为什么标定要多角度？
3. `rvec` 是什么？怎么转成旋转矩阵？
4. `fx` 的单位是什么？
5. `k1 < 0` 通常对应桶形还是枕形畸变？
6. `solvePnP` 需要哪些输入？

**💡 答案**

1. 光轴与成像平面的交点在像素坐标中的位置（主点），通常接近图像中心。
2. 不同角度让内参/畸变在不同约束下可观测，避免退化；单一角度会导致解不稳定、边缘畸变学不到。
3. 旋转向量（轴角）：方向为旋转轴，模长为旋转角（弧度）；用 `cv::Rodrigues` 转 3×3 矩阵。
4. 像素（物理焦距除以像元尺寸）。
5. 桶形（边缘向内缩）。
6. 3D 物点、对应的 2D 像点、内参 K、畸变系数（可选初值/flag）。

[↑ 回到目录](#toc)

---

<a id="stage6"></a>

## 阶段六：复习与综合挑战（W11）

<a id="w11"></a>

### 第 11 周：复习与综合挑战

> **本周目标**：把前 10 周的知识串起来，查漏补缺；用一个"以图搜图"小项目检验你是否真的会组合 API，而不是只会照抄示例。

### 11.1 复习怎么做才有效

1. **闭卷重做**：EXP-06（去噪）、EXP-12（计数）、EXP-17（运动检测），不看任何资料，从空文件开始写；
2. **对照错题本**：把 `mistakes.md` 里的条目按"概念错/API 错/环境错"分类，逐条用自己的话解释；
3. **画知识图**：用一张纸画出"图像 → Mat → 滤波 → 二值化 → 轮廓 → 测量"的流程图，标出每步的 API；
4. **讲给别人听**：挑 3 个概念（BGR、卷积、单应），用 2 分钟讲清楚；讲不清的就是没懂。

### 11.2 实验 24（EXP-24）迷你"以图搜图"

**📝 任务**

1. 自备 ≥50 张小图库（同一类物体/场景，尺寸不必一致），另备 10 张查询图；
   - 查询图最好是对图库图片做变换得到的（裁剪、旋转、调亮度），这样你知道正确答案；
2. 实现两种打分：
   - **颜色直方图**：`calcHist`（建议 HSV 的 H/S 二维）+ 归一化 + `compareHist`；
   - **ORB 匹配**：关键点 + 描述子 + 比率测试，统计好匹配数（可按关键点数归一化）；
3. 对每张查询图，按分数排序输出 Top-5；
4. 统计 Top-1 / Top-5 命中率，记录每张图的耗时；
5. 写分析：两种方法各自在什么查询上成功/失败？为什么？

**颜色直方图方案**

```cpp
cv::Mat hsv;
cv::cvtColor(img, hsv, cv::COLOR_BGR2HSV);

int histSize[] = {30, 32};          // H 30 档、S 32 档
float hRange[] = {0, 180};
float sRange[] = {0, 256};
const float* ranges[] = {hRange, sRange};
int channels[] = {0, 1};

cv::Mat hist;
cv::calcHist(&hsv, 1, channels, cv::noArray(), hist, 2, histSize, ranges);
cv::normalize(hist, hist, 0, 1, cv::NORM_MINMAX);

// 假设 histDb 是图库里某张图用同样参数算出的直方图
double score = cv::compareHist(hist, histDb,
                               cv::HISTCMP_BHATTACHARYYA);  // 越小越像
```

- `HISTCMP_CORREL`：越大越像（-1~1）；
- `HISTCMP_BHATTACHARYYA` / `HISTCMP_CHISQR`：越小越像；
- 直方图**丢失空间信息**：一张"上蓝下绿"和"上绿下蓝"的图可能分数一样。

**ORB 方案**

```cpp
auto orb = cv::ORB::create(500);
std::vector<cv::KeyPoint> kp1, kp2;
cv::Mat d1, d2;
orb->detectAndCompute(query, cv::noArray(), kp1, d1);
orb->detectAndCompute(db, cv::noArray(), kp2, d2);

if (d1.empty() || d2.empty()) return 0.0;

cv::BFMatcher bf(cv::NORM_HAMMING);
std::vector<std::vector<cv::DMatch>> knn;
bf.knnMatch(d1, d2, knn, 2);

int good = 0;
for (auto& m : knn)
    if (m.size() == 2 && m[0].distance < 0.75f * m[1].distance) ++good;

double score = (double)good / std::min(kp1.size(), kp2.size());
```

- 纯结构匹配，对颜色不敏感，对旋转/缩放较稳；
- 纹理少的图（纯色、模糊）关键点少，分数低；
- 查询图和库图尺寸差异大时，先统一缩放到相似尺度。

**评价**

- **Top-1 命中率**：排名第一的是不是正确答案；
- **Top-5 命中率**：正确答案在前 5 即可；
- 记录失败案例的排名和分数，分析是"颜色相近但结构不同"还是"结构相近但颜色不同"。

**✅ 验收**

- 两种方案的适用场景说清楚（颜色 vs 结构）；
- Top-1/Top-5 数字真实可复现；
- 能提出至少 2 条改进思路（如空间金字塔直方图、多尺度 ORB、拼接特征、用预训练 embedding）。

### 11.3 整理两份长期笔记

- `cheatsheet.md`：按"读写 / Mat / 颜色 / 滤波 / 阈值 / 形态学 / 几何 / 轮廓 / 特征 / 视频 / 标定"分类，每类只记你最常用的 5~10 个 API 和参数；
- `mistakes.md`：每条写"现象 → 原因 → 修复 → 如何避免"，例如：
  - 现象：`at<Vec3b>` 崩溃；原因：图是灰度图；修复：改 `at<uchar>` 或先 `cvtColor`；
  - 现象：轮廓是反的；原因：前景是黑色；修复：`THRESH_BINARY_INV`。

[↑ 回到目录](#toc)

---

<a id="stage7"></a>

## 阶段七：毕业项目（W12，三选一）

<a id="w12"></a>

### 第 12 周：毕业项目（三选一）

> **要求（三者相同）**：
> 1. 参数可配置（命令行或 yaml）；
> 2. 有错误处理（文件打不开、摄像头失败、参数越界）；
> 3. 实时显示 FPS（如果是视频）；
> 4. README 含编译步骤、运行命令、效果截图、已知限制；
> 5. 代码按功能分文件（如 `capture/`、`detect/`、`ui/`、`main.cpp`），不要一个 1000 行的 `main.cpp`。

### 12.1 项目 A：文档扫描增强应用

**功能**

- 输入：单张图片或一个目录批量处理；
- 自动找文档四边 → 透视拉正 → 增强（CLAHE / 自适应二值化可选）→ 输出；
- 参数：输出尺寸、是否二值化、CLAHE 的 clipLimit、是否保留彩色；
- 失败处理：找不到四边形时输出原图并提示。

**技术路线**：EXP-13 的工程化版本。

**加分项**：批量 CSV 报告（文件名、是否成功、耗时）、简单 GUI（trackbar 调参）、输出 PDF。

### 12.2 项目 B：生产线计数/缺陷检测台

**功能**

- 输入：视频/图片流（可以是录制视频，不强制工业相机）；
- 检测目标（颜色/轮廓/模板/ArUco 任选）；
- 几何测量：面积、外接框尺寸、圆度；
- 阈值判定 OK/NG；
- 计数、统计、落盘 CSV；
- 实时显示 FPS 与当前统计。

**技术路线**：W4 阈值 + W6 轮廓 + W9 NMS/检测；测量部分用 `minAreaRect`、`contourArea`、`fitEllipse`。

**加分项**：简单标定（像素→毫米）、NG 图片自动保存、按时间分文件。

### 12.3 项目 C（推荐）：AR 前置站

**功能**

- 相机标定（复用 EXP-22 的 `camera.yml`）；
- 实时检测 ArUco/棋盘，`solvePnP` 输出每帧 `rvec/tvec`；
- 把 `K`、`dist`、`rvec`、`tvec`、时间戳通过共享内存或本地 socket 发出去；
- 阶段 3 的 OpenGL 端直接消费这些数据，把 3D 物体叠加到标记上。

**为什么推荐**：它是 OpenCV 与 OpenGL 的接缝，做完这个，融合项目就有了感知端；而且能真正理解"内参/外参/位姿"。

**技术路线**：W10 全流程 + W9 ArUco；通信可以用 Boost.Interprocess、命名管道或 TCP。

**加分项**：位姿平滑（卡尔曼/指数滤波）、丢失检测后的短时预测、可视化坐标轴与 3D 立方体。

### 12.4 一周节奏（D1~D7）

| 天 | 任务 |
|---|---|
| D1 | 定需求、画流程图、建仓库、写 README 骨架 |
| D2 | 打通输入（图片/视频/相机）与输出（窗口/文件） |
| D3 | 实现核心算法第一版（先跑通，不追求完美） |
| D4 | 加参数配置、错误处理、FPS |
| D5 | 用真实数据测试，记录失败案例，调参 |
| D6 | 重构分文件、补 README、截图/录屏 |
| D7 | 按验收标准自测，写"已知限制"与"下一步" |

### 12.5 README 模板

````markdown
# 项目名

## 功能
- ...

## 依赖
- OpenCV 4.x、CMake ≥3.20、Visual Studio 2022

## 编译
​```bat
cmake -S . -B build -G "Visual Studio 17 2022" -A x64
cmake --build build --config Release
```

## 运行
```bat
build\Release\app.exe --input data\demo.mp4 --threshold 0.5
```

## 参数
| 参数 | 含义 | 默认值 |
|---|---|---|

## 效果
（截图/ GIF）

## 已知限制
- ...

## 目录结构
- ...
````

### 12.6 验收评分（自评）

| 项 | 分值 | 标准 |
|---|---|---|
| 核心功能 | 40 | 主流程在 5 张/段测试数据上成功率 ≥80% |
| 稳定性 | 15 | 输入错误不崩溃，有提示 |
| 代码结构 | 15 | 分文件、命名清晰、无大段复制粘贴 |
| 参数化 | 10 | 关键参数可配置，有默认值 |
| 文档 | 10 | README 可让别人从零编译运行 |
| 演示 | 10 | 有截图/录屏，能讲清原理与限制 |

[↑ 回到目录](#toc)

---

<a id="advanced"></a>

## 进阶选修（毕业后按需）

> 这些不是 12 周的必做内容；学完主线、做完项目后，按兴趣/工作方向挑。

- **dnn 模块**：`readNetFromONNX` 跑分类/检测/分割模型（opencv_zoo 有现成 ONNX）；`blobFromImage`、`cv::dnn::NMSBoxes`；理解预处理/后处理如何影响结果；进阶可学 ONNX Runtime / OpenVINO / TensorRT 部署。
- **photo 模块**：`inpaint`（去水印/修补）、`seamlessClone`（泊松融合）、`fastNlMeansDenoising`（非局部均值去噪）、HDR。
- **stitching 深入**：多图全景、曝光补偿、接缝融合；理解 bundle adjustment 的作用。
- **3D 方向**：`viz` 点云可视化、`sfm` 运动恢复结构、`rgbd` 深度图处理；把 W10 的标定/位姿与点云配准串起来。
- **性能**：`UMat` / Transparent API（OpenCL 加速，调用侧几乎零改动）、`setNumThreads`、`cv::parallel_for_` 自写并行、`TickMeter` + profiler 找热点；理解"内存带宽往往比算力更先成为瓶颈"。
- **读源码**：`imshow` 的高层做了什么；`GaussianBlur` 的 SIMD 优化（体会工程级实现）；`findContours` 的扫描线算法。
- **工程化**：参数用 yaml/命令行、日志、单元测试（给算法函数喂固定小图）、CI 编译、打包 dll。
- **跨语言**：Python 绑定（`cv2`）适合快速实验；C++ 适合部署/性能；同一套算法两边 API 几乎一一对应。

[↑ 回到目录](#toc)

---

<a id="appendix-a"></a>

## 附录 A：结业自测（闭卷 20 问，≥16 题通过才进入 OpenGL）

> 先闭卷写答案，再对照下面的参考答案。答不出的回到对应周复习。

1. 一张 640×480 的 `CV_8UC1` 图占多少字节？
2. Mat 浅拷贝与深拷贝的区别及对应 API？
3. BGR 顺序的历史原因？
4. 三种像素遍历方式及最快的是哪种？
5. 高斯/中值/双边滤波各自最适合的噪声类型？
6. OTSU 的原理一句话？
7. 开运算与闭运算的用途区别？
8. Canny 双阈值的作用？
9. 自适应阈值为什么适合光照不均？
10. 仿射与透视变换的自由度（6 / 8）？
11. 双线性插值的公式思路？
12. `findContours` 之前必须做什么预处理？
13. `minAreaRect` 返回什么类型？
14. Lowe 比率测试怎么过滤？
15. RANSAC 在 `findHomography` 中的作用？
16. MOG2 的输出与预热问题？
17. 光流的基本假设？
18. 相机内参 4 个元素分别是什么？
19. `solvePnP` 需要哪些输入？
20. NMS 的算法流程？

### 💡 参考答案

1. 640×480 = 307,200 字节（约 300KB）。
2. 浅拷贝只复制 Mat 头、共享像素（`Mat b = a;`、ROI）；深拷贝新开内存（`clone()`、`copyTo()`）。
3. OpenCV 早期兼容 Windows BMP 的 BGR 内存布局，历史遗留。
4. `at<T>(y,x)`、行指针 `ptr<T>(y)`、迭代器/`Mat_<T>`；通常行指针最快，连续内存的一维指针还可能更快。
5. 高斯噪声 → 高斯滤波/双边；椒盐 → 中值；斑点 → 双边/非局部均值。
6. 遍历阈值，最大化前景/背景的类间方差（等价类内方差最小）。
7. 开运算去小白点/毛刺；闭运算填小黑洞/裂缝。
8. 高阈值保证强边缘可靠，低阈值保留弱边缘，再靠连通性（滞后）只保留与强边缘相连的弱边缘。
9. 它为每个像素用局部邻域算阈值，能跟随光照渐变，而不是全图一个阈值。
10. 仿射 6 个自由度（3 对点）；透视 8 个（4 对点，3×3 齐次矩阵差一个尺度）。
11. 用周围 4 个像素，按横向/纵向的小数部分做两次线性加权。
12. 灰度化、去噪（高斯模糊）、二值化（阈值/自适应/Canny），必要时形态学清理。
13. `cv::RotatedRect`：`center`、`size`、`angle`。
14. 最近邻距离 `d1` 与次近邻 `d2` 的比值小于阈值（0.7~0.8）才保留。
15. 随机采样最小点集拟合单应，统计内点，迭代保留内点最多的模型，剔除误匹配。
16. 输出 `CV_8UC1` 前景掩膜（255 前景、0 背景、127 影子）；前几十帧模型未建立，会整幅判前景（预热）。
17. 亮度恒定 + 相邻帧小运动（+ 邻域运动一致）。
18. `fx, fy, cx, cy`（焦距的像素表示、主点）。
19. 3D 物点、对应 2D 像点、内参 K、畸变系数（可选初值/flag）。
20. 按分数降序；取最高分框；删除与它 IoU 超阈值的框；重复直到结束。

[↑ 回到目录](#toc)

---

<a id="appendix-b"></a>

## 附录 B：常见坑（Windows 实战向）

**先记住调试三件套**：

1. **打印属性**：`rows / cols / type() / channels() / depth() / empty()`，90% 的"莫名其妙"是类型或通道不对；
2. **中间结果落盘**：每一步 `imwrite("debug_XX.png", mat)`，比盯着窗口猜靠谱；
3. **先小后大**：先用 100×100 的图/3 帧视频跑通，再上真实数据；大图会掩盖逻辑错误、放大性能问题。

1. **找不到 `opencv_world4140d.dll`（版本号按你的包替换）**
   - 原因：`bin` 不在 PATH；或改 PATH 后没重启终端/VS。
   - 修复：把 `C:\opencv\build\x64\vc16\bin` 加入系统 PATH 并重启；应急可把 dll 复制到 exe 旁。

2. **`LNK2019` 无法解析外部符号**
   - 原因：平台选成 x86；库名版本号不对；Debug 链接了 Release 库（或反之）；附加库目录没配。
   - 修复：确认 x64；Debug 用 `...d.lib`，Release 用不带 d 的；检查「附加依赖项」。

3. **`imread` 中文路径返回空**
   - 原因：Windows 版 `imread` 对非 ASCII 路径支持不稳定。
   - 修复：用纯英文路径；或 `std::ifstream` 读字节 + `cv::imdecode`。

4. **`imshow` 窗口灰白/无响应**
   - 原因：没有 `waitKey`，GUI 事件没被处理。
   - 修复：`imshow` 后调用 `waitKey(0)`（静态图）或 `waitKey(1)`（视频循环）。

5. **`at<Vec3b>` 崩溃/花屏**
   - 原因：图是灰度图（应 `at<uchar>`）；坐标写反；越界。
   - 修复：先查 `channels()`；记住 `at<T>(y,x)`；Debug 下打开断言。

6. **坐标写反**
   - 记住：`x` 是列（宽方向），`y` 是行（高方向）；`Point(x,y)`、`Rect(x,y,w,h)`、`at<T>(y,x)`。
   - `Mat(rows, cols, type)` 是 (高, 宽)，`Size(width, height)` 是 (宽, 高)。

7. **摄像头打开慢/黑屏**
   - 修复：`VideoCapture(0, cv::CAP_DSHOW)`；确认没被其他程序占用；`cap.isOpened()` 判空；读第一帧可能要等几秒。

8. **HSV 的 H 范围搞错**
   - 8 位图 H 是 0~179，不是 0~359；`calcHist` 的范围要写 `{0,180}`。

9. **CMake 找不到 OpenCV**
   - 修复：`-DOpenCV_DIR=C:/opencv/build`；确认该目录下有 `OpenCVConfig.cmake`。

10. **MSVC 中文注释 C4819/乱码**
    - 修复：源码保存为 UTF-8；CMake 加 `add_compile_options(/utf-8)`；VS 项目属性 C/C++ → 命令行加 `/utf-8`。

11. **Debug/Release 混用**
    - 现象：Debug 正常、Release 崩溃，或反之；STL 容器跨 DLL 传递崩溃。
    - 修复：库、exe、所有依赖统一 Debug 或 Release；不要混链。

12. **以为改了副本，其实改了原图**
    - 原因：`Mat b = a;`、ROI 都是浅拷贝。
    - 修复：需要独立数据时 `clone()` / `copyTo()`。

13. **`findContours` 找不到轮廓**
    - 原因：输入不是二值图；前景是黑色（应为白色）；图是 3 通道。
    - 修复：`cvtColor` → `threshold`（必要时 `THRESH_BINARY_INV`）→ 确认 `CV_8UC1`。

14. **`resize` 后图像拉伸/转置**
    - 原因：`Size` 写成了 `(height, width)`。
    - 修复：`Size(width, height)`；`dsize` 非空时 `fx/fy` 会被忽略。

15. **`warpAffine` 旋转后边角被裁**
    - 原因：输出 `dsize` 还是原尺寸，旋转后的四角超出画布。
    - 修复：计算旋转后外接矩形的新尺寸，并调整平移量。

16. **`VideoWriter` 写出的文件打不开**
    - 原因：fourcc 编解码器不支持；帧尺寸与打开时不一致；fps 为 0。
    - 修复：先用 `MJPG + .avi`；确认 `writer.isOpened()`；`frame.size()` 与 `Size` 完全一致。

17. **`solvePnP` 结果乱跳/单位不对**
    - 原因：3D 点与 `tvec` 单位不一致；点顺序与 2D 点不匹配；内参/畸变用错。
    - 修复：物点用米或毫米并保持一致；检查角点顺序；先用棋盘验证。

18. **`compareHist` 报错/结果怪**
    - 原因：两个直方图维度/范围/bin 数不一致；没有归一化。
    - 修复：用同一套 `histSize/ranges/channels`；先 `normalize`。

19. **对彩色图直接 `threshold`**
    - 原因：它会对每个通道独立阈值，得到的颜色组合通常不是"目标/背景"；OTSU 还要求 `CV_8UC1`。
    - 修复：先 `cvtColor(BGR2GRAY)`；或明确只对某个通道处理。

20. **视频循环里用了 `waitKey(0)`**
    - 现象：只显示第一帧，程序卡住。
    - 修复：视频用 `waitKey(1)`；静态图才用 `waitKey(0)`。

21. **类型不匹配（`CV_8UC3` vs `CV_32FC1`）**
    - 现象：函数断言失败、输出全黑/全白、`imshow` 显示异常。
    - 修复：先打印 `type()`；用 `convertTo` 显式转换；滤波/梯度保留 `CV_16S`/`CV_32F`，显示/保存前再转 `CV_8U` 并确认数值范围。

[↑ 回到目录](#toc)

---

<a id="appendix-c"></a>

## 附录 C：资源清单

- 官方文档+教程（主线）：<https://docs.opencv.org/4.x/>
- 本机离线镜像：`E:\Learning\opencv-learning\opencv-docs\4.14.0\index.html`
- 官方发布页（Windows 包）：<https://opencv.org/releases/>
- 官方论坛（提问前先搜）：<https://forum.opencv.org/>
- 源码：<https://github.com/opencv/opencv>
- 预训练模型（YuNet 等 ONNX）：<https://github.com/opencv/opencv_zoo>
- 书：《Learning OpenCV 3》（O'Reilly，有中文版；基于 3.x，原理部分极好，API 对照 4.x 文档读）
- 数学：3Blue1Brown《线性代数的本质》（B 站官方账号）
- 可选：LearnOpenCV（<https://learnopencv.com/>，工程示例多，注意核对 API 版本）

[↑ 回到目录](#toc)

---

<a id="appendix-d"></a>

## 附录 D：最小数学工具箱

> 不需要系统学完线代/微积分，但下面这些概念必须"看得懂"。

📖 **这一附录怎么读**：每个知识点都按「是什么 → 为什么需要它 → 手算一个例子 → 在 OpenCV 里是谁」展开。公式看不懂没关系，先把"为什么"和例子看懂，再回头对公式。只需记住一件事：这里所有的数学，最后都落在"对每个像素做什么"上。

先看地图，知道每件工具在哪一章会用到：

| 小节 | 工具 | 主要用在哪 |
|---|---|---|
| D.1 | 向量与矩阵 | W1 `Mat`、W5 几何变换、W10 内参 `K` |
| D.2 | 齐次坐标 | W5 仿射 / 透视变换、W7 单应 |
| D.3 | 导数与梯度 | W4 Sobel / Canny、W7 角点、W8 光流 |
| D.4 | 高斯函数 | W3 高斯滤波与噪声、W7 SIFT 尺度空间 |
| D.5 | 直方图与累积分布 | W3 直方图均衡、W4 OTSU |
| D.6 | 最小二乘与 RANSAC | W7 `findHomography`、W10 `solvePnPRansac` |
| D.7 | 概率直觉 | W3 噪声、W4 OTSU、W9 检测器置信度 |
| D.8 | 公式速查 | 一页复习，实验前快速对照 |

📖 **正文里的符号怎么写**：独立成行的公式块用的是标准数学排版（Typora、VS Code 预览、GitHub 都能直接显示）；正文和表格里统一用纯文本写法（放在反引号里，和手册其它章节一致），任何软件都能正常阅读。约定：希腊字母直接写（σ、μ、θ、λ），上标用 Unicode（x²、w⁴、Aᵀ、A⁻¹），下标直接跟在字母后面（`gx` 表示 g 的 x 分量，`h22` 表示 H 第 3 行第 3 列那个数），乘号写 ·，根号写 √(...)，求和写 ∑，指数写 exp(...) 或 ^（如 `w^m`）。

### D.1 向量与矩阵

📖 **一句话**：向量是"一串数"，矩阵是"一张数表"。它们的用处是把"对每个像素做什么"写成一条能反复套用的规则。

**① 向量：一串数**

向量把几个必须一起看的数绑成一个整体：像素颜色 `(B, G, R)`、点坐标 `(x, y)`、3D 点 `(X, Y, Z)`、SIFT 的 128 维描述子。

**为什么**：单独一个 `B=30` 说明不了颜色，单独一个 `x=120` 也定位不了像素。绑成向量后，"整体提亮""整体平移"可以一步写完。

**例（向量加法 = 对应位置相加）**：`(30, 200, 90) + (20, 20, 20) = (50, 220, 110)`。每个通道加 20，这就是 W2"提亮"的本质。

**向量的长度（范数）**回答"这个向量有多长"：

$$
\|\mathbf{v}\| = \sqrt{v_1^2 + v_2^2 + \cdots + v_n^2}
$$

**为什么需要它**：它度量"两个东西差多远"。两个点 `p1 = (120, 45)`、`p2 = (130, 60)` 的距离，就是差向量的长度：

$$
d = \|p_2 - p_1\| = \sqrt{(130-120)^2 + (60-45)^2} = \sqrt{100 + 225} = \sqrt{325} \approx 18.0
$$

`cv::norm(p1 - p2)`（默认 `NORM_L2`）算的就是它；W7 里 SIFT 描述子的 L2 距离，是同一个公式推广到 128 维。

**② 矩阵：二维数组**

灰度图是一张数表（W1），3×3 卷积核、内参矩阵 `K` 也是数表。记号 `Aij` 表示第 `i` 行、第 `j` 列的那个数。

**为什么需要它**：除了"图像本身是数表"，很多**变换规则**也天然是数表——"输出的第 `i` 个数，由输入的第 `j` 个数贡献多少"。规则存成矩阵，就能对任意输入反复套用，还能提前把几步规则合并成一步。

**③ 矩阵乘向量** `y = Ax`：把 `x` 变换成 `y`
$$
y_i = \sum_{j} A_{ij}\,x_j
$$

读法：**输出的第 `i` 个数 = `A` 的第 `i` 行与 `x` 对应相乘再相加**（这一步叫点积）。

**为什么是"行乘列"而不是逐元素乘**：输出的每一项都要"收集"所有输入的信息再重新分配；逐元素相乘只能一一对应，表达不了"混合"，比如旋转。

**手算**：把点绕原点转 90°——右边的 `(1, 0)` 转到下面的 `(0, 1)`（图像坐标 `y` 向下）。这条规则写成矩阵是

$$
A = \begin{bmatrix} 0 & -1 \\ 1 & 0 \end{bmatrix},\qquad \mathbf{x} = \begin{bmatrix} 2 \\ 0 \end{bmatrix}
$$

$$
y_1 = 0\cdot 2 + (-1)\cdot 0 = 0,\qquad y_2 = 1\cdot 2 + 0\cdot 0 = 2
\qquad\Longrightarrow\qquad \mathbf{y} = \begin{bmatrix} 0 \\ 2 \end{bmatrix}
$$

换个角度看：`A` 的第 1 列 `(0, 1)` 是 `x` 轴单位向量 `(1, 0)` 变换后的落点，第 2 列 `(-1, 0)` 是 `y` 轴单位向量 `(0, 1)` 的落点。`x = (2, 0) = 2 · (1, 0) + 0 · (0, 1)`，变换后自然是 `2 · (0, 1) + 0 · (-1, 0) = (0, 2)`。**矩阵的列 = 坐标轴变换后的新位置。** 这个 `A` 就是 ⑦ 要讲的旋转矩阵在 90° 时的特例。

W10 的内参也是一次矩阵乘向量：

$$
\begin{bmatrix} u \\ v \\ 1 \end{bmatrix} = K \begin{bmatrix} X/Z \\ Y/Z \\ 1 \end{bmatrix}
$$

**④ 单位矩阵 `I`：不改变向量**

$$
I = \begin{bmatrix} 1 & 0 \\ 0 & 1 \end{bmatrix},\qquad I\mathbf{x} = \mathbf{x}
$$

**为什么需要它**：它是矩阵乘法里的"1"——第 `i` 行只有第 `i` 列是 1，其余全是 0，所以 `yi = xi`。有了它才能定义逆矩阵（`A⁻¹A = I`），也才能判断"某个变换是不是等于什么都没做"。

**例**：`I·(5, 7)ᵀ = (1·5 + 0·7, 0·5 + 1·7) = (5, 7)`。OpenCV 里写 `cv::Mat::eye(3, 3, CV_64F)`。

**⑤ 转置 `Aᵀ`：行列互换**（`Aᵀij = Aji`）

**为什么需要它**：一是把行向量和列向量互相转换；二是**旋转矩阵的逆等于它的转置**（`R⁻¹ = Rᵀ`），这条性质只有旋转矩阵才有（见 ⑦），"撤销一次旋转"不必真的求逆，W10 的外参天天用到；三是它满足 `(AB)ᵀ = BᵀAᵀ`。

**手算**：

$$
A = \begin{bmatrix} 1 & 2 \\ 3 & 4 \\ 5 & 6 \end{bmatrix}_{3\times 2},\qquad A^{\top} = \begin{bmatrix} 1 & 3 & 5 \\ 2 & 4 & 6 \end{bmatrix}_{2\times 3}
$$

验证"转置 = 逆"（用 ③ 的旋转矩阵）：

$$
R^{\top}R = \begin{bmatrix} 0 & 1 \\ -1 & 0 \end{bmatrix}\begin{bmatrix} 0 & -1 \\ 1 & 0 \end{bmatrix} = \begin{bmatrix} 0\cdot 0 + 1\cdot 1 & 0\cdot(-1) + 1\cdot 0 \\ (-1)\cdot 0 + 0\cdot 1 & (-1)\cdot(-1) + 0\cdot 0 \end{bmatrix} = \begin{bmatrix} 1 & 0 \\ 0 & 1 \end{bmatrix}
$$

OpenCV 里写 `cv::transpose(src, dst)` 或 `A.t()`；对图像做转置，效果就是沿主对角线翻转。

**⑥ 逆矩阵 `A⁻¹`：满足 `A⁻¹A = I`**，只有方阵且行列式非零才存在

**为什么需要它**：变换做了还想撤销。`warpAffine` 的 `WARP_INVERSE_MAP`、W5 `remap` 里"从目标图反推原图坐标"、把"A→B 的单应 `H`"反过来用于"B→A"，本质都是求逆。2×2 矩阵的逆有现成公式：
$$
A = \begin{bmatrix} a & b \\ c & d \end{bmatrix},\qquad \det A = ad - bc,\qquad A^{-1} = \frac{1}{\det A}\begin{bmatrix} d & -b \\ -c & a \end{bmatrix}
$$

**为什么要求行列式非零**：`det A` 是这个变换对面积（2D）或体积（3D）的缩放倍数。`det A = 0` 意味着整个平面被压扁到一条线上，信息丢了，自然无法恢复。

**手算**：
$$
A = \begin{bmatrix} 3 & 1 \\ 2 & 2 \end{bmatrix},\qquad \det A = 3\cdot 2 - 1\cdot 2 = 4,\qquad A^{-1} = \frac{1}{4}\begin{bmatrix} 2 & -1 \\ -2 & 3 \end{bmatrix}
$$

取 `x = (2, 4)`：`Ax = (3 · 2 + 1 · 4, 2 · 2 + 2 · 4) = (10, 12)`；再乘 `A⁻¹`，得 `((2 · 10 - 1 · 12)/4, (-2 · 10 + 3 · 12)/4) = (8/4, 16/4) = (2, 4)`，回到原点。`det A = 4` 的含义是：`A` 把单位正方形变成了面积为 4 的平行四边形。

**反例**：

$$
B = \begin{bmatrix} 1 & 2 \\ 2 & 4 \end{bmatrix},\qquad \det B = 1\cdot 4 - 2\cdot 2 = 0
$$

`B` 把任何点 `(x, y)` 都送到 `(x + 2y) · (1, 2)`，全部落在直线 `y = 2x` 上：`(0, 1)`、`(2, 0)`、`(-2, 2)` 变换后都是 `(2, 4)`，分不清谁才是输入，所以不可逆。

**⑦ 旋转矩阵 `R(θ)`：把每个点绕原点转 θ 角**

③ 里"把点转 90°"的那个矩阵不是随手举的，它是旋转矩阵在 θ = 90° 时的特例。旋转矩阵就是把"绕原点转 θ 角"这件事写成矩阵（按数学坐标系定义，`y` 轴向上）：

$$
R(\theta) = \begin{bmatrix} \cos\theta & -\sin\theta \\ \sin\theta & \cos\theta \end{bmatrix}
$$

用它乘一个点 `(x, y)`，就得到旋转后的坐标：`x' = x·cosθ - y·sinθ`，`y' = x·sinθ + y·cosθ`。

**为什么需要它**：W5 的图像旋转、W10 的相机朝向（外参里的 `R`），本质都是它。它有三个特点：

1. **只转、不变形**：任何点到原点的距离不变，任意两点之间的夹角不变。
2. **每一列是坐标轴转后的落点**：第 1 列 `(cosθ, sinθ)` 是 `x` 轴单位向量 `(1, 0)` 转到哪，第 2 列 `(-sinθ, cosθ)` 是 `y` 轴单位向量 `(0, 1)` 转到哪；两列互相垂直，长度都是 1。
3. **行列式等于 1**：旋转不放大也不缩小，"面积缩放倍数"自然是 1。

**手算：转 30°**。`cos30° ≈ 0.866`，`sin30° = 0.5`，所以

$$
R(30^\circ) = \begin{bmatrix} 0.866 & -0.5 \\ 0.5 & 0.866 \end{bmatrix},\qquad
R(30^\circ)\begin{bmatrix} 2 \\ 0 \end{bmatrix} = \begin{bmatrix} 0.866\cdot 2 - 0.5\cdot 0 \\ 0.5\cdot 2 + 0.866\cdot 0 \end{bmatrix} = \begin{bmatrix} 1.732 \\ 1.0 \end{bmatrix}
$$

点 `(2, 0)` 转到了 `(1.732, 1.0)`：长度仍是 `√(1.732² + 1.0²) ≈ 2`，方向从 0° 变成了 30°。把 θ 换成 90°（`cos90° = 0`、`sin90° = 1`）就是 ③ 里的 `[0 -1 / 1 0]`。注意图像坐标是 `y` 向下的，所以同一个矩阵作用在图像上，看起来是顺时针转。

**为什么 ⑤ 说"旋转矩阵的转置就是它的逆"**：想撤销旋转，就是反方向再转一次，即 `R(θ)⁻¹ = R(-θ)`。而 `cos(-θ) = cosθ`、`sin(-θ) = -sinθ`，所以把 `R(θ)` 行列互换，正好得到 `R(-θ)`：

$$
R(\theta)^{\top} = \begin{bmatrix} \cos\theta & \sin\theta \\ -\sin\theta & \cos\theta \end{bmatrix} = R(-\theta) = R(\theta)^{-1}
$$

⚠️ **这条性质只对旋转矩阵成立**（更一般地，对满足 `AᵀA = I` 的"正交矩阵"成立），不是任意矩阵都有。拿本节的例子对比：

| 矩阵 | 转置 | 逆 | 相等吗 |
|---|---|---|---|
| `A = [3 1 / 2 2]`（⑥ 的 `A`） | `[3 2 / 1 2]` | `[0.5 -0.25 / -0.5 0.75]` | 否 |
| `[2 0 / 0 3]`（缩放） | `[2 0 / 0 3]`（还是自己） | `[0.5 0 / 0 0.333]` | 否 |
| `R(30°)`（旋转） | `[0.866 0.5 / -0.5 0.866]` | `[0.866 0.5 / -0.5 0.866]` | **是** |

实用意义：求逆要做消元，计算量大，还可能数值不稳定；转置只是行列互换，几乎没有成本。所以 W10 里"撤销一次旋转"直接取转置即可。

**旋转在 OpenCV 里是谁**：三维旋转矩阵是 3×3，`cv::Rodrigues(rvec, R)` 在"旋转向量"和"旋转矩阵"之间互转（W10）。注意 `cv::getRotationMatrix2D` 返回的是 2×3 矩阵，里面还带着缩放和绕指定中心的平移，**不是**纯旋转矩阵，不能靠转置求逆。

**在 OpenCV 里**：`cv::Mat` 既是图像也是矩阵。`A * B` 是矩阵乘法（`Mat` 对 `*` 的重载，底层是 `cv::gemm`），**要求 `CV_32F` 或 `CV_64F`**——8 位图像不能直接做矩阵乘法，要先 `convertTo`；逐元素乘用 `cv::multiply(A, B, dst)` 或 `A.mul(B)`；求逆用 `cv::invert(A, Ainv)` 或 `A.inv()`（默认 LU 分解，矩阵奇异（奇异：行列式为0）时 `cv::invert` 返回 0）；解线性方程组 `Ax = b` 用 `cv::solve(A, b, x)`，比"先求逆再乘"更快更稳。

### D.2 齐次坐标

📖 **一句话**：给坐标补一个 `1`，平移就能和旋转、缩放一样写成矩阵乘法，而且能表达"近大远小"的透视。

**为什么非要补一个 1**

普通的 2×2 矩阵只能表达"乘法型"的变换（缩放、旋转、错切），平移却是加法：

$$
\begin{bmatrix} x' \\ y' \end{bmatrix} = \begin{bmatrix} a & b \\ c & d \end{bmatrix}\begin{bmatrix} x \\ y \end{bmatrix}
\qquad\Longrightarrow\qquad
\begin{cases} x' = ax + by \\ y' = cx + dy \end{cases}
$$

注意：原点 `(0, 0)` 永远被映射到 `(0, 0)`——这两个式子里没有任何位置能写下"加 `tx`"，而平移偏偏要挪动原点。

解决办法：把 2D 点写成 3 个数 `(x, y, 1)`，多出来的那一列专门放平移量，多出来的那一行补 `(0, 0, 1)`：

$$
\begin{bmatrix} x' \\ y' \\ 1 \end{bmatrix} = \begin{bmatrix} a & b & t_x \\ c & d & t_y \\ 0 & 0 & 1 \end{bmatrix}\begin{bmatrix} x \\ y \\ 1 \end{bmatrix}
\qquad\Longleftrightarrow\qquad
\begin{cases} x' = ax + by + t_x \\ y' = cx + dy + t_y \end{cases}
$$

好处：**一串变换可以预先乘成一个矩阵**，对几百万个像素只做一次矩阵乘法。

**手算：旋转 + 平移**

把点 `(2, 4)` 先绕原点转 90°（`(1, 0) → (0, 1)`），再平移 `(5, -3)`：

- 分两步算：`(2, 4) → (-4, 2) → (-4 + 5, 2 - 3) = (1, -1)`；
- 合成一个矩阵 `H`（左上 2×2 放旋转，最后一列放平移量），一步算完：

$$
\begin{bmatrix} x' \\ y' \\ w' \end{bmatrix} = \begin{bmatrix} 0 & -1 & 5 \\ 1 & 0 & -3 \\ 0 & 0 & 1 \end{bmatrix}\begin{bmatrix} 2 \\ 4 \\ 1 \end{bmatrix} = \begin{bmatrix} 0\cdot 2 - 1\cdot 4 + 5\cdot 1 \\ 1\cdot 2 + 0\cdot 4 - 3\cdot 1 \\ 0\cdot 2 + 0\cdot 4 + 1\cdot 1 \end{bmatrix} = \begin{bmatrix} 1 \\ -1 \\ 1 \end{bmatrix}
$$

结果一致。OpenCV 的 `getAffineTransform` 返回的 2×3 矩阵，就是省略了最后一行 `(0, 0, 1)` 的 `H`（W5）。

**透视除法：当第三行不再是 (0, 0, 1)**

此时 `w' = h20x + h21y + h22` 不再恒等于 1，必须除回去才能得到真正的坐标：

$$
u = \frac{x'}{w'} = \frac{h_{00}x + h_{01}y + h_{02}}{h_{20}x + h_{21}y + h_{22}},\qquad
v = \frac{y'}{w'} = \frac{h_{10}x + h_{11}y + h_{12}}{h_{20}x + h_{21}y + h_{22}}
$$

**为什么这叫"透视"**：`w'` 随位置变化，相当于给每个点一个不同的缩放——"远"的点被缩得更小、向中间靠拢，平行线因此可以汇聚到一点。斜拍的书页能被 `warpPerspective` 拉正，靠的就是这一行（W5）。

**手算：透视 + 尺度不变性**

取一个简单的透视矩阵：

$$
H = \begin{bmatrix} 1 & 0 & 0 \\ 0 & 1 & 0 \\ 0 & 0.1 & 1 \end{bmatrix}
$$

用它变换点 `(10, 20)`：

- `x' = 10`，`y' = 20`，`w' = 0 · 10 + 0.1 · 20 + 1 = 3`，所以 `(u, v) = (10/3, 20/3) ≈ (3.33, 6.67)`；
- 把 `H` 整体乘 2：`(x', y', w') = (20, 40, 6)`，`(u, v) = (20/6, 40/6) ≈ (3.33, 6.67)`——**同一个结果**；
- 同一列 `x = 10` 上的三个点：`y = 5 → x ≈ 6.67`，`y = 10 → x = 5`，`y = 20 → x ≈ 3.33`。越往下越向中间收，像一条伸向远方的路。

**为什么 3×3 单应只有 8 个自由度**

`H` 有 9 个数，但上面算过 `H` 和 `2H`（更一般地，`H` 和 `λH`）描述同一个映射，所以有一个数只是"刻度"。习惯上固定 `h22 = 1`，剩 8 个未知数。把 `u`、`v` 两式两边同乘分母，整理成线性方程：

$$
\begin{cases} h_{00}x + h_{01}y + h_{02} - u\,(h_{20}x + h_{21}y + 1) = 0 \\ h_{10}x + h_{11}y + h_{12} - v\,(h_{20}x + h_{21}y + 1) = 0 \end{cases}
$$

一对对应点给出 2 个方程，4 对点给出 8 个方程，正好解 8 个未知数。这就是"**仿射 6 个自由度要 3 对点、单应 8 个自由度要 4 对点**"的来历（W5、W7）。

**3D 的情况**：同理把 `(X, Y, Z)` 写成 `(X, Y, Z, 1)`，外参 `[R | t]` 写成齐次形式就是在下面补一行 `(0, 0, 0, 1)`。W10 的整条投影链最后一步也是透视除法：

$$
s\begin{bmatrix} u \\ v \\ 1 \end{bmatrix} = K\,[\,R \mid \mathbf{t}\,]\begin{bmatrix} X \\ Y \\ Z \\ 1 \end{bmatrix}
$$

除掉的 `s` 正好是该点的深度 `Zc`。

⚠️ `cv::warpPerspective`、`cv::perspectiveTransform` 内部会帮你做透视除法；自己手写单应变换时别忘了除以 `w'`，否则点的位置会错得离谱。

### D.3 导数与梯度

📖 **一句话**：导数衡量"变化有多快"。边缘就是亮度变化最快的地方，所以找边缘 = 算导数。

**① 导数：函数的变化率**

$$
f'(x) = \lim_{\Delta x \to 0}\frac{f(x + \Delta x) - f(x)}{\Delta x}
$$

**公式在说什么**：自变量走一小步 `Δx`，函数值变了多少，除以步长，就是"每单位长度的变化量"；步长趋于 0 时的极限就是这一点的瞬时变化率。

**为什么需要它**：判断"这里是不是边缘"，等价于判断"亮度在这里变得快不快"。只比较相邻两个像素谁大谁小不够，需要一个数来衡量"有多陡"。

**例**：一行像素每往右走 1 格亮度增加 5，`f' = 5`；另一种情况每格只增加 0.5，`f' = 0.5`。前者陡 10 倍，更像边缘。

**② 图像是离散的，用差分代替导数**

$$
f'(x) \approx \frac{f(x+1) - f(x)}{1} = f(x+1) - f(x)
$$

**为什么只能"代替"**：像素之间最小间距就是 1，`Δx` 不可能趋于 0，只能取 `Δx = 1`（分母是 1，可以直接省略）。

**为什么更常用中心差分**：`f(x + 1) - f(x)` 算出的其实是 `x` 和 `x + 1` **中点**的斜率，定出的边缘位置会偏半个像素。左右各看一格更居中，这就是 Sobel 里 `[-1 0 1]` 的来历（等于中心差分乘 2）：

$$
f'(x) \approx \frac{f(x+1) - f(x-1)}{2}
$$

**手算：一条竖直边缘**

一行像素 `10  10  10  60  60  60`（下标 0~5，左边暗、右边亮）：

| 位置 `x` | 0 | 1 | 2 | 3 | 4 | 5 |
|---|---|---|---|---|---|---|
| 亮度 `f(x)` | 10 | 10 | 10 | 60 | 60 | 60 |
| 前向差分 `f(x + 1) - f(x)` | 0 | 0 | **50** | 0 | 0 | — |
| 中心差分 `(f(x + 1) - f(x - 1)) / 2` | — | 0 | **25** | **25** | 0 | — |

前向差分只在 `x = 2` 处响应（边缘在 2 和 3 之间）；中心差分把响应平分给 2 和 3，位置更居中、幅值减半。两者说的是同一件事：**这里有一个跳跃为 50 的边缘**。

**③ 梯度** `(∂f/∂x, ∂f/∂y)`：指向亮度增长最快的方向

$$
\nabla f = (g_x,\ g_y),\qquad
|\nabla f| = \sqrt{g_x^2 + g_y^2},\qquad
\theta = \operatorname{atan2}(g_y,\ g_x)
$$

**为什么是两个数**：图像是二维函数 `f(x, y)`，往右走有一个变化率 `gx`，往下走有另一个变化率 `gy`。两个合起来才是一个完整的"朝哪个方向、有多陡"。

**为什么指向亮度增长最快的方向**：沿单位方向 `(cos φ, sin φ)` 走，亮度的变化率是 `gx cos φ + gy sin φ`，即梯度向量与该方向的点积。方向与梯度同向时点积最大，最大值正好是梯度的长度。

**为什么"幅值大 = 边缘"**：边缘是亮度的陡坡，陡坡上变化率最大；平坦区域 `gx = gy = 0`，幅值为 0。

**为什么边缘方向 ⊥ 梯度方向**：沿着边缘走亮度不变，跨过边缘才变。Canny 的非极大值抑制正是沿梯度方向比较、只留脊线（W4）。

**手算：一个 3×3 邻域**

```text
10  20  30
40  50  60
70  80  90
```

中心像素是 50，用中心差分：`gx = (60 - 40)/2 = 10`，`gy = (80 - 20)/2 = 30`。

- 幅值 = `√(10² + 30²) = √(1000) ≈ 31.6`；
- 方向 `θ = arctan(30/10) ≈ 71.6°`：主要朝下、略朝右（图像坐标 `y` 向下）——因为往下每格亮度 +30，往右只 +10；
- 边缘走向与它垂直，约 `-18.4°`：一条从左下到右上、坡度很缓的线。

**④ Sobel 核就是"带平滑的差分"**

**为什么要先平滑**：差分是相邻两个像素相减，一个噪点（比如 +40）会在两处各制造一个 40 的假响应。先在**垂直于差分的方向**上取加权平均，把噪声摊薄，再差分，就稳得多。

**怎么来的**：一维差分 × 一维平滑，两者相乘就是 Sobel 核：

$$
G_x = \begin{bmatrix} -1 & 0 & 1 \\ -2 & 0 & 2 \\ -1 & 0 & 1 \end{bmatrix} = \begin{bmatrix} 1 \\ 2 \\ 1 \end{bmatrix}\begin{bmatrix} -1 & 0 & 1 \end{bmatrix},\qquad
G_y = \begin{bmatrix} -1 & -2 & -1 \\ 0 & 0 & 0 \\ 1 & 2 & 1 \end{bmatrix} = \begin{bmatrix} -1 \\ 0 \\ 1 \end{bmatrix}\begin{bmatrix} 1 & 2 & 1 \end{bmatrix}
$$

`[-1 0 1]` 是中心差分，`[1 2 1]` 是加权平均（也可看成 `σ` 很小的高斯，见 D.4）。

**手算**：还是 10~90 的那个邻域，核与邻域对应位置相乘再相加（`filter2D` 的做法，不翻转核）：

- `Gx`：`(-10 + 30) + (-80 + 120) + (-70 + 90) = 20 + 40 + 20 = 80`
- `Gy`：`(-10 - 40 - 30) + (70 + 160 + 90) = -80 + 320 = 240`

结果正好是中心差分 `(10, 30)` 的 8 倍（平滑核权重和 4 × 差分核的倍数 2）。**倍数不影响边缘的位置和方向，但影响阈值**——这是 `Sobel` 有 `scale` 参数、以及换一个核以后阈值必须重调的原因。

**在 OpenCV 里**：`cv::Sobel(gray, gx, CV_16S, 1, 0, 3)` 求 `gx`，`cv::Sobel(gray, gy, CV_16S, 0, 1, 3)` 求 `gy`，`cv::magnitude(gx, gy, mag)` 算幅值，`cv::phase(gx, gy, ang)` 算方向。

### D.4 高斯函数

📖 **一句话**：高斯函数就是那条"中间高、两边低"的钟形曲线。它既是滤波时"近处权重大、远处权重小"的权重表，也是描述随机噪声的概率曲线。

$$
G(x) = \frac{1}{\sigma\sqrt{2\pi}}\,\exp\!\left(-\frac{x^2}{2\sigma^2}\right)
$$

**为什么要用它**

- **作为平滑权重**：离中心近的像素更可能和中心属于同一个物体，应该占更大权重。均值核"一视同仁"，会把边缘两侧硬混在一起；高斯核让边缘保留得稍好，模糊看起来更自然（W3）。
- **作为噪声模型**：许多互不相关的小随机因素叠加起来，结果趋向高斯（中心极限定理）。传感器热噪声正是这样，所以 W3 用 `cv::randn(noise, 0, 25)` 模拟它。
- **没有副作用**：高斯核处处光滑，平滑后不会产生原本没有的"振铃"（Box 核就会）。

**公式各部分在说什么**

| 部分 | 作用 | 直观理解 |
|---|---|---|
| `exp(-x² / (2σ²))` | 钟形衰减：`x = 0` 时最大（等于 1），离中心越远越小 | "权重表"的形状 |
| `σ` | 标准差，曲线的"腰有多粗"；在 `x = ±σ` 处高度降到峰值的 `exp(-0.5) ≈ 0.607` | 就是"模糊半径" |
| `1 / (σ√(2π))` | 归一化常数：让曲线下方的总面积等于 1（总概率为 1） | 滤波时不用它，改为让核内权重之和等于 1（见下面的手算） |

**`σ` 越大，曲线越宽，模糊越强**

**为什么**：`σ` 大 → 指数项衰减得慢 → 更远的像素仍占有可观的权重 → 平均的范围更大 → 细节被抹掉更多。

**例**：看离中心 2 个像素处的相对权重。`σ = 1`：`exp(-4/2) = exp(-2) ≈ 0.135`；`σ = 2`：`exp(-4/8) = exp(-0.5) ≈ 0.607`。同一个"距离 2 的邻居"，`σ = 2` 时它还占 61% 的权重，`σ = 1` 时只剩 14%。

**核该取多大**：离中心超过 `3σ` 时权重不到峰值的 `exp(-4.5) ≈ 1.1%`，可以忽略。所以 `GaussianBlur` 在 `ksize` 传 0 时会自动取 `ksize ≈ 6σ + 1`（再取奇数），刚好覆盖 `±3σ`；反过来 `sigma` 传 0 时由 `ksize` 推算 `σ ≈ 0.3 · ((k - 1) · 0.5 - 1) + 0.8`（W3）。

**二维高斯可分离：先横后竖，计算量从 `k²` 降到 `2k`**

$$
G(x, y) = \frac{1}{2\pi\sigma^2}\exp\!\left(-\frac{x^2 + y^2}{2\sigma^2}\right)
= \underbrace{\left(\frac{1}{\sqrt{2\pi}\,\sigma}e^{-\frac{x^2}{2\sigma^2}}\right)}_{G(x)}\;\underbrace{\left(\frac{1}{\sqrt{2\pi}\,\sigma}e^{-\frac{y^2}{2\sigma^2}}\right)}_{G(y)}
$$

**为什么能拆**：指数上是 `x² + y²` 相加，而 `exp(a + b) = exp(a) · exp(b)`，所以二维高斯 = 两个一维高斯的乘积。

**省了多少**：`k × k` 的核对每个像素要做 `k²` 次乘加；拆成一横一竖两遍，只要 `2k` 次。`k = 7`（`σ ≈ 1`）：`49 → 14`；`k = 13`（`σ ≈ 2`）：`169 → 26`。`cv::GaussianBlur` 内部就是这么算的（`sepFilter2D`），所以大核也不算太慢。

**手算：`σ = 1` 的 3×3 高斯核**

第 1 步，算一维权重。常数先不管，只算指数部分：`x = 0` 时 `exp(0) = 1`；`x = 1` 时 `exp(-0.5) ≈ 0.6065`。

第 2 步，归一化。三个数相加 `1 + 2 × 0.6065 = 2.2131`，逐个除回去，得到一维核

$$
g = \begin{bmatrix} 0.274 & 0.452 & 0.274 \end{bmatrix}
\qquad\big(1/2.2131 = 0.452,\ \ 0.6065/2.2131 = 0.274\big)
$$

第 3 步，外积得到二维核——这正是"可分离"的直接应用：

$$
g^{\top}g = \begin{bmatrix} 0.274 \\ 0.452 \\ 0.274 \end{bmatrix}\begin{bmatrix} 0.274 & 0.452 & 0.274 \end{bmatrix} = \begin{bmatrix} 0.075 & 0.124 & 0.075 \\ 0.124 & 0.204 & 0.124 \\ 0.075 & 0.124 & 0.075 \end{bmatrix}
$$

（`0.274² = 0.075`，`0.274 × 0.452 = 0.124`，`0.452² = 0.204`；九个数加起来正好是 1。）

第 4 步，用到 D.3 那个 10~90 的邻域上，中心像素的输出是

$$
0.075\times(10 + 30 + 70 + 90) + 0.124\times(20 + 40 + 60 + 80) + 0.204\times 50 = 15.0 + 24.8 + 10.2 = 50.0
$$

和原值 50 一样。这不是巧合：**权重和为 1 的对称核，在亮度均匀或线性变化的区域不改变像素值**，只在突变处（噪声、边缘）才起"抹平"作用。这也解释了高斯模糊为什么既能去噪、又会让边缘变软。

可以用 `cv::getGaussianKernel(3, 1, CV_64F)` 打印出 `[0.274, 0.452, 0.274]` 核对。

**高斯滤波的权重就是二维高斯采样**：拿第 3 步得到的九个数，对邻域内每个像素按距离加权求和。`cv::GaussianBlur(src, dst, cv::Size(3, 3), 1)` 做的就是这件事。

### D.5 直方图与累积分布

📖 **一句话**：直方图回答"每种亮度各有多少像素"，累积分布回答"亮度不超过 `v` 的像素占多少"。后者天然是一条"旧灰度 → 新灰度"的映射曲线。

**① 直方图：每个亮度值的像素计数**

$$
h(v) = \#\{\,(x, y) \mid f(x, y) = v\,\},\qquad v = 0, 1, \ldots, 255
$$

（读法：图像中亮度恰好等于 `v` 的像素个数。）

**为什么需要它**：一张 1920×1080 的图有两百多万个像素，逐个看不可能。直方图把它们压缩成 256 个数，一眼看出图偏暗（挤在左边）、偏亮（挤在右边）还是灰蒙蒙（挤在中间一小段）。它丢掉了"像素在哪"，只保留"亮度怎么分布"——而这正是判断曝光和对比度所需要的信息。

**例**：夜景照片的直方图几乎全堆在 0~60；过曝照片在最右端 255 处竖起一根柱子。

**② 归一化直方图：计数 ÷ 总像素数，可看成概率分布**

$$
p(v) = \frac{h(v)}{N},\qquad \sum_{v=0}^{255} p(v) = 1
$$

**为什么要除**：一是去掉图像大小的影响，不同分辨率的图才能互相比较；二是除完之后 `p(v)` 可以读成"随机抽一个像素，它的亮度恰好是 `v` 的概率"，后面才能把它当概率来用。

**③ 累积分布 CDF**：`CDF(v)` = 亮度 ≤ `v` 的像素比例

$$
\mathrm{CDF}(v) = \sum_{u=0}^{v} p(u) = \frac{1}{N}\sum_{u=0}^{v} h(u)
$$

**为什么需要它**：它回答"随机抽一个像素，亮度不超过 `v` 的概率"。这条曲线从 0 **单调**升到 1，输入是灰度、输出在 0~1 之间——乘上 255 以后，恰好是一条合法的灰度映射曲线。

**为什么这两条性质重要**：**单调**保证暗的仍然暗、亮的仍然亮（不会把明暗关系颠倒）；**值域 0~1** 保证输出不会越界。这正是均衡化需要的全部性质。

**手算：一张 4×4 的小图**

```text
100 100 100 110
110 110 120 120
120 120 130 130
100 130 130 130
```

共 `N = 16` 个像素，只用了 4 个灰度级，全挤在 100~130 这 30 个灰度级里——典型的"对比度低"。

| 灰度 `v` | 100 | 110 | 120 | 130 |
|---|---|---|---|---|
| 计数 `h(v)` | 4 | 3 | 4 | 5 |
| 归一化 `p(v) = h/16` | 0.25 | 0.1875 | 0.25 | 0.3125 |
| 累积 `CDF(v)` | 0.25 | 0.4375 | 0.6875 | 1.0 |

验证：`p` 各项相加等于 1；CDF 单调上升且最后一项为 1。

**④ 直方图均衡：把 CDF 当映射函数，把分布"拉平"**

$$
g = \operatorname{round}\!\big(255 \times \mathrm{CDF}(f)\big)
$$

（`f` 是旧灰度，`g` 是新灰度。）

**为什么用 CDF 当映射**：像素扎堆的灰度级，CDF 在那里"跳得高"，映射后的新灰度就隔得远——密集的区间被**拉开**；没几个像素的灰度级，CDF 几乎不涨，它们被**并到一起**。对比度于是从"没人用的区间"挪到了"大多数像素所在的地方"。

**为什么能"拉平"**：映射把 `h(v)` 个像素摊到宽度约为 `255·p(v)` 的新灰度区间上，新的密集程度约为 `(N·p(v)) / (255·p(v)) = N/255`——各灰度级上的像素数大致相同，这就是"均匀"。（连续情况下严格成立；离散图只有 256 个级，只能近似均匀。）

**手算（接上表）**：

| 旧灰度 `f` | 100 | 110 | 120 | 130 |
|---|---|---|---|---|
| `255 × CDF(f)` | 63.75 | 111.56 | 175.31 | 255 |
| 新灰度 `g` | **64** | **112** | **175** | **255** |

均衡后的图：

```text
 64  64  64 112
112 112 175 175
175 175 255 255
 64 255 255 255
```

4 个灰度级从"挤在 100~130"变成"铺在 64~255"，相邻两级的间距从 10 拉到 48、63、80。间距正好等于 `255 × p`（p 是下一个灰度级的概率）：像素越多的灰度级，分到的新区间越宽。这就是 `cv::equalizeHist` 做的事（W3），拿这 16 个像素去验证，输出会和上表一致。

⚠️ 最暗的灰度被映射到 64 而不是 0（因为 `CDF(100) = 0.25`）。有些教材会先把 CDF 减去最小值再归一化，让最暗级落到 0；OpenCV 的 `equalizeHist` **没有**这一步，用的就是上面的公式。

### D.6 最小二乘与 RANSAC

📖 **一句话**：观测数据总带着误差，"拟合"就是找一组参数让预测和观测最接近。最小二乘假设所有误差都不大；RANSAC 假设有一部分数据完全是错的。

**① 最小二乘：让"预测值与观测值的平方误差之和"最小**

$$
\hat{\theta} = \arg\min_{\theta}\ \sum_{i=1}^{n}\big(y_i - f(x_i;\theta)\big)^2
$$

（读法：`arg min` 是"使后面这个表达式取最小值的那个 `θ`"；`yi` 是第 `i` 个观测值，`f(xi; θ)` 是模型对它的预测，两者之差叫**残差**。）

**为什么要有这个准则**：`n` 个观测、几个参数，不可能让每条残差都为 0，只能定一个"总体最好"的标准再去找最优点。

**为什么不把残差直接相加**：残差有正有负，直接相加会互相抵消——一条离所有点都很远的直线，残差和也可能是 0。

**为什么取平方而不取绝对值**：两者都能避免抵消。但 `|e|` 在 0 处有个尖角、不可导，难以求解析解；`e²` 处处光滑，令导数为 0 就能解出公式。"最小二乘"的"二乘"就是平方。

**和概率的关系**：如果噪声服从高斯分布（D.7），"让这批数据出现的概率最大"恰好等价于"让平方误差之和最小"。所以最小二乘不是随手选的，它是高斯噪声下最有依据的估计方法。

**手算：用最小二乘拟合直线**

模型 `y = kx + b` 有 2 个参数。已知 4 个点 `(0, 1), (1, 3), (2, 5), (3, 20)`。闭式解是

$$
k = \frac{n\sum x_iy_i - \sum x_i \sum y_i}{n\sum x_i^2 - \left(\sum x_i\right)^2},\qquad b = \frac{\sum y_i - k\sum x_i}{n}
$$

先算统计量：`n = 4`，`∑x = 0 + 1 + 2 + 3 = 6`，`∑y = 1 + 3 + 5 + 20 = 29`，`∑xy = 0 + 3 + 10 + 60 = 73`，`∑x² = 0 + 1 + 4 + 9 = 14`。代入：

$$
k = \frac{4\times 73 - 6\times 29}{4\times 14 - 6^2} = \frac{292 - 174}{56 - 36} = \frac{118}{20} = 5.9,\qquad b = \frac{29 - 5.9\times 6}{4} = -1.6
$$

得到直线 `y = 5.9x - 1.6`。

**问题出在哪**：前三个点其实正好在 `y = 2x + 1` 上，第 4 个点 `(3, 20)` 是一个离群点（outlier，比如一次误匹配）。比较两条直线在这 4 个点上的表现：

| 直线 | 各点残差 `(观测 - 预测)` | 平方误差和 |
|---|---|---|
| 真实直线 `y = 2x + 1` | 0, 0, 0, 13 | 169 |
| 最小二乘解 `y = 5.9x - 1.6` | 2.6, -1.3, -5.2, 3.9 | 50.7 |

一个离群点的残差是 13，平方后是 169，远大于其它三个"完美点"的贡献（0）。最小二乘老老实实选了平方和更小的那条——**它被一个错误匹配拉歪了**。这就是"最小二乘对离群点极敏感"的根源：平方放大了大误差。

**② RANSAC：随机采样一致（RANdom SAmple Consensus）**

思路：与其让所有点一起投票（最小二乘），不如**假设大多数点是对的**——先随机抽最少几个点算出模型，看有多少点同意它；重复多次，同意者最多的模型胜出。

1. 随机抽"刚好能确定模型"的 `m` 个点（直线 2 个、仿射 3 对、单应 4 对），用它们算出模型；
2. 用模型预测所有点，误差小于阈值 `t` 的算**内点**（inlier），其余是**离群点**（outlier）；
3. 重复 `N` 次，保留内点最多的那个模型；
4. 用全部内点再做一次最小二乘，精化参数。

**手算**（还是这 4 个点，阈值 `t = 1`）：

- 抽到 `(1, 3)` 和 `(2, 5)`：两点连线是 `y = 2x + 1`。各点残差 `0, 0, 0, 13` → **3 个内点**；
- 抽到 `(2, 5)` 和 `(3, 20)`：斜率 `(20 - 5)/(3 - 2) = 15`，连线是 `y = 15x - 25`。各点残差 `26, 13, 0, 0` → 2 个内点。

RANSAC 保留 `y = 2x + 1`，再用 3 个内点重新拟合，得到精确的 `y = 2x + 1`——离群点被自动剔除。

**为什么要重复多次：成功率公式**

内点所占比例记为 `w`，一次抽样 `m` 个点**全是内点**的概率是 `w^m`；抽 `N` 次，至少有一次全内点的概率是

$$
P = 1 - \left(1 - w^m\right)^{N}
$$

（`1 - w^m` 是"这一次失败"的概率，`N` 次全失败就是它的 `N` 次方，再用 1 减掉。）

以单应为例（`m = 4`）：

| 内点比例 `w` | 单次全内点 `w⁴` | `N = 100` 时的 `P` | `N = 2000` 时的 `P`（`findHomography` 的默认迭代次数） |
|---|---|---|---|
| 80% | 0.41 | ≈ 100% | ≈ 100% |
| 50% | 0.0625 | 99.8% | ≈ 100% |
| 20% | 0.0016 | 14.8% | 95.9% |

手算其中一行（`w = 50%`，`N = 100`）：`w⁴ = 0.5⁴ = 0.0625`；`P = 1 - 0.9375¹⁰⁰ ≈ 1 - 0.0016 = 99.84%`。

这张表解释了两件事：**为什么 RANSAC 能扛离群点**——只要内点够多，多试几次几乎必然抽到一组干净样本；以及 W7 说的**"内点比例太低（<20%）时可能失败"**——同样的迭代次数下，`w` 从 50% 降到 20%，成功率就从 99.8% 跌到 14.8%。

**在 OpenCV 里**：`cv::findHomography(src, dst, cv::RANSAC, 3.0, mask, 2000, 0.995)`（阈值 3 像素、最多 2000 次、置信度 0.995）、`cv::findFundamentalMat`（基础矩阵）、`cv::solvePnPRansac`（位姿）都是这套流程；`cv::estimateAffine2D` 是仿射版本。`mask` 中为 1 的就是内点，可以直接拿来复核。

### D.7 概率直觉

📖 **一句话**：图像里的噪声、直方图、检测器的分数都是"随机量"。不需要会算积分，但对几个数量级要有感觉。

**① 高斯分布：大部分值落在均值 ±1σ（约 68%）、±2σ（约 95%）**

把 D.4 的 `G(x)` 看成"随机变量取值 `x` 的可能性密度"，曲线下方、某段区间上方的面积就是"落在这段区间里的概率"：

$$
P(\mu-\sigma \le X \le \mu+\sigma) \approx 0.683,\qquad
P(\mu-2\sigma \le X \le \mu+2\sigma) \approx 0.954,\qquad
P(\mu-3\sigma \le X \le \mu+3\sigma) \approx 0.997
$$

**为什么是这几个固定的数**：它们就是把 D.4 的钟形曲线在 `[-σ, σ]`、`[-2σ, 2σ]`、`[-3σ, 3σ]` 上积分得到的面积。曲线形状只由 `σ` 决定，所以这些比例是定值，与 `μ`、`σ` 的具体大小无关。

**在 OpenCV 里意味着什么**：`cv::randn(noise, 0, 25)` 生成均值 0、`σ = 25` 的高斯噪声（W3）。于是 95% 的噪声落在 `±50` 以内，只有 5% 更大；对 8 位图像来说，暗部和平坦区被这层"细砂纸"盖住，这就是高斯噪声的样子。换成 `σ = 15`，95% 在 `±30` 以内，砂粒明显更细。

**3σ 法则**：落在 `±3σ` 之外的只有 0.3%，所以"离均值超过 3σ"常被当作异常。很多阈值本质上是"几倍噪声宽度"，例如 `findHomography` 把重投影误差超过 3 像素的匹配当作离群点，背后假设就是正常匹配的误差远小于 3 像素。

**② 直方图双峰：两个类别，适合 OTSU**

**为什么双峰 = 两类**：黑字白纸的扫描件，像素要么很暗（字）要么很亮（纸），直方图出现两个峰，中间的**谷底**就是天然的分界线。

**OTSU 怎么找谷底**：遍历阈值 `T`，把像素分成"暗类 0"和"亮类 1"，选让**类间方差**最大的 `T`：

$$
\sigma_B^2(T) = w_0(T)\,w_1(T)\,\big(\mu_0(T) - \mu_1(T)\big)^2
$$

（`w0, w1`：两类的像素占比；`μ0, μ1`：两类的平均亮度。）

**为什么最大化它**：总方差 = 类内方差 + 类间方差，而总方差与 `T` 无关，所以类间方差最大 ⇔ 类内方差最小，即"同一类里越像、两类之间越不像"。公式里 `w0·w1` 防止把个别极端像素单独分成一类（那样均值差很大，但 `w` 太小，乘积不大）；`(μ0 - μ1)²` 要求两类离得远。

**手算**：8 个像素 `{10, 10, 12, 12, 200, 200, 202, 202}`。

| 阈值位置 | 暗类 / 亮类 | `w0, μ0` | `w1, μ1` | `σB² = w0·w1·(μ0 - μ1)²` |
|---|---|---|---|---|
| 10 与 12 之间 | {10, 10} / 其余 6 个 | 0.25, 10 | 0.75, 138 | `0.1875 × 128² = 3072` |
| **12 与 200 之间** | {10, 10, 12, 12} / {200, 200, 202, 202} | 0.5, 11 | 0.5, 201 | `0.25 × 190² = 9025` |
| 200 与 202 之间 | 前 6 个 / {202, 202} | 0.75, 74 | 0.25, 202 | `0.1875 × 128² = 3072` |

谷底的阈值类间方差最大（9025），OTSU 选它。如果直方图只有一个峰（比如一张全是渐变背景的图），OTSU 只能把一座山硬切成两半，结果没有物理意义——这是 `THRESH_TRIANGLE` 或自适应阈值出场的时候（W4）。

**③ 置信度：检测器输出的"有多确定"，不是校准过的真实概率**

**为什么"0.9"不等于"90% 是对的"**：检测器（Haar、DNN）输出的分数是训练时学到的排序信号。训练数据和你的实际场景分布不同、正负样本比例不同，都会让分数偏离真实概率。要让"0.9"真的表示"100 个里有 90 个对"，需要额外的**概率校准（calibration）**，OpenCV 的检测器默认不做这一步。

**所以阈值要按业务调**：调高阈值 → 误检少、漏检多；调低阈值 → 漏检少、误检多。门禁、支付这类"认错人代价高"的场景用高阈值；安防巡查、找物这类"漏掉代价高"的场景用低阈值。

**量化这个权衡的两个数**：

$$
\text{查准率} = \frac{TP}{TP + FP},\qquad \text{查全率} = \frac{TP}{TP + FN}
$$

（`TP` 真阳性：检出且正确；`FP` 假阳性：检出了但不是目标；`FN` 假阴性：是目标却没检出。）

**手算**：画面里有 10 个真实目标，检测器报了 8 个框，其中 6 个是对的。`TP = 6`，`FP = 8 - 6 = 2`，`FN = 10 - 6 = 4`。查准率 = `6/8 = 75%`，查全率 = `6/10 = 60%`。把置信度阈值从 0.5 提到 0.9，通常会再删掉几个 `FP`（查准率上升），但也可能删掉几个 `TP`（查全率下降）。

### D.8 公式速查

复习或做实验时，先在这张表里找到公式，再回上面看推导和算例。

| 名称 | 公式 | 一句话含义 | 用在 |
|---|---|---|---|
| 向量长度 | `√(v1² + … + vn²)` | 两个东西差多远 | `cv::norm`、描述子距离 |
| 矩阵乘向量 | `yi = ∑j Aij·xj` | 第 `i` 行与 `x` 做点积 | 所有几何变换、内参 `K` |
| 2×2 求逆 | `A⁻¹ = [d, -b; -c, a] / (ad - bc)`（按行书写） | 撤销变换，要求 `ad - bc ≠ 0` | 反向映射、`cv::invert` |
| 透视除法 | `(u, v) = (x'/w', y'/w')` | 齐次坐标变回普通坐标 | `warpPerspective`、`perspectiveTransform` |
| 中心差分 | `f'(x) ≈ (f(x + 1) - f(x - 1)) / 2` | 离散图像的导数 | Sobel、Canny |
| 梯度幅值 | `√(gx² + gy²)` | 亮度变化多剧烈 | `cv::magnitude`、边缘阈值 |
| 一维高斯 | `G(x) = exp(-x² / (2σ²)) / (σ√(2π))` | 钟形权重 / 噪声分布 | `GaussianBlur`、`randn` |
| 归一化直方图 | `p(v) = h(v)/N` | 亮度为 `v` 的概率 | `calcHist`、OTSU |
| 累积分布 | `CDF(v) = p(0) + p(1) + … + p(v)` | 亮度不超过 `v` 的概率 | `equalizeHist` |
| 最小二乘 | `∑(yi - f(xi; θ))² 取最小` | 让平方误差总和最小 | `findHomography`（不用 RANSAC 时）、`solvePnP` |
| RANSAC 成功率 | `P = 1 - (1 - w^m)^N` | 试 `N` 次至少一次抽到全内点 | `findHomography`、`solvePnPRansac` |
| 类间方差 | `w0·w1·(μ0 - μ1)²` | 两类分得开不开 | `THRESH_OTSU` |
| 查准率 / 查全率 | `TP/(TP + FP)`、`TP/(TP + FN)` | 报的有多准 / 漏了多少 | 检测器评估 |

[↑ 回到目录](#toc)

---

<a id="appendix-e"></a>

## 附录 E：怎么读官方文档（Doxygen）

本地镜像和官网都是 Doxygen 生成的，页面结构固定：

1. **首页 `index.html`**：模块列表，先从这里进入；
2. **Modules**：按模块（core、imgproc…）分组，适合"我知道要做什么，但不知道用哪个函数"；
3. **Classes**：`Mat`、`VideoCapture`、`ORB` 等类的成员函数；
4. **函数页**：每个函数有：
   - 函数签名（参数类型、默认值）；
   - `Parameters` 表：每个参数的含义；
   - `Returns`：返回值；
   - `Detailed Description`：算法原理、公式、注意事项；
   - 示例代码（部分函数有）。
5. **搜索**：页面左上角搜索框，输入 `GaussianBlur` 直接跳转；
6. **版本**：确认你看的是 4.x 文档；不同版本的枚举名/行为可能变（如 ArUco 4.7 的 API 迁移）。

**读函数页的顺序**：先看签名和参数表 → 再看 Detailed Description 的"坑" → 最后看示例。不要从第一行逐字读到尾。

[↑ 回到目录](#toc)

---

<a id="progress"></a>

## 进度打卡

- [x] W1 图像与 Mat
- [ ] W2 像素遍历、通道与混合
- [ ] W3 滤波与直方图
- [ ] W4 阈值、边缘与形态学
- [ ] W5 几何变换与插值
- [ ] W6 轮廓分析与模板匹配
- [ ] W7 特征点与匹配
- [ ] W8 视频流与光流
- [ ] W9 检测器与 NMS
- [ ] W10 相机标定与位姿
- [ ] W11 复习与综合挑战
- [ ] W12 毕业项目

> 全部打勾后，用附录 A 自测；≥16 题通过，再进入《OpenGL 学习手册》。OpenCV 阶段的目标不是"背完 API"，而是：**看到一个新需求，能拆成"读入 → 预处理 → 核心算法 → 后处理 → 输出"的流水线，并知道每步该查哪个函数。**

[↑ 回到顶部](#top)

