# cv::imread 支持哪些图片格式（OpenCV 4.14.0 实测）

> **实测环境**：OpenCV 4.14.0 官方 Windows 预编译版（`E:\OpenCV\opencv\build`，链接 `opencv_world4140.lib`），VS 2022（MSVC 14.38），Windows x64，2026-11-30。
>
> `imread` 支持哪些格式取决于 OpenCV 是怎么编译的。换版本、换平台或自己编译之后，请按[自己复查](#自己复查)一节重新确认。

## 问题

1. JPEG 格式可以吗？
2. `cv::imread` 都接受什么格式的图片？

## 结论

**JPEG 可以。** `.jpg`、`.jpeg`、`.jpe` 都能读。

其余格式逐个实测的结果如下。"样本来源"一列中，"OpenCV 写出"指用 `cv::imwrite` 生成再读回；"Windows 生成"指用系统自带的 GDI+ 生成，是与 OpenCV 无关的独立来源。

| 格式 | 扩展名 | 结果 | 样本来源 |
| --- | --- | --- | --- |
| JPEG | `.jpg` `.jpeg` `.jpe` | 可读 | OpenCV 写出、Windows 生成 |
| PNG | `.png` | 可读 | OpenCV 写出、Windows 生成 |
| BMP | `.bmp` `.dib` | 可读 | OpenCV 写出、Windows 生成 |
| TIFF | `.tif` `.tiff` | 可读 | OpenCV 写出、Windows 生成 |
| WebP | `.webp` | 可读 | OpenCV 写出 |
| GIF | `.gif` | 可读 | Windows 生成 |
| JPEG 2000 | `.jp2` | 可读 | OpenCV 写出 |
| PNM 系列 | `.pgm` `.ppm` `.pbm` `.pnm` `.pxm` | 可读 | OpenCV 写出 |
| PFM | `.pfm` | 可读 | OpenCV 写出 |
| Radiance HDR | `.hdr` `.pic` | 可读 | OpenCV 写出 |
| Sun Raster | `.sr` `.ras` | 可读 | OpenCV 写出 |
| OpenEXR | `.exr` | 默认关闭，开启后可读 | OpenCV 写出 |
| ICO | `.ico` | 不支持，返回空 Mat | 手工构造、从 `explorer.exe` 导出 |

补充说明：

- JPEG 2000（`.jp2`）和 JPEG（`.jpg`）是两种不同的格式。
- GIF 可读是 4.14.0 的行为，官方文档也把它列为"始终支持"。较早的 OpenCV 版本不支持 GIF，老教程里的说法对这个版本不适用。
- HEIC（iPhone 的默认格式）和 AVIF 在这个构建里不支持。依据是构建信息里 `AVIF` 为 `NO`，也没有 HEIC 解码器。这两种没有样本，未做读取实测。官方文档列出了 AVIF，说明支持它的构建是存在的，本机这份不是。
- `.pxm` 是 PNM 家族的统称，文件内容其实是 PGM、PPM 或 PBM。`imread` 能读，`imwrite` 不认这个扩展名。

## OpenCV 自己报告的编解码器

`cv::getBuildInformation()` 的输出里有一节 `Media I/O`，列出这个构建启用了哪些编解码器。本机的实际输出：

```text
Media I/O: 
    ZLib:                        build (ver 1.3.2)
    JPEG:                        build-libjpeg-turbo (ver 3.1.2-70)
      SIMD Support Request:      YES
      SIMD Support:              NO
    WEBP:                        build (ver decoder: 0x0210, encoder: 0x0210, demux: 0x0107)
    AVIF:                        NO
    PNG:                         build (ver 1.6.57)
      SIMD Support Request:      YES
      SIMD Support:              YES (Intel SSE)
      Metadata Support:          EXIF XMP ICC cICP
    TIFF:                        build (ver 42 - 4.7.1)
    JPEG 2000:                   build (ver 2.5.3)
    OpenEXR:                     build (ver 2.3.0)
    GIF:                         YES
    HDR:                         YES
    SUNRASTER:                   YES
    PXM:                         YES
    PFM:                         YES
```

表里的结果与这一节一致。`GIF`、`HDR`、`SUNRASTER`、`PXM`、`PFM` 是 OpenCV 内置的实现，其余由对应的第三方库提供。`OpenEXR` 虽然编进去了，但运行时默认关闭，见[开启 OpenEXR](#开启-openexr)。

## 实测到的三个行为

### 1. 按文件内容识别格式，不看扩展名

| 样本文件 | 实际内容 | 读取方式 | 结果 |
| --- | --- | --- | --- |
| `renamed_png.jpg` | PNG，后缀改成了 `.jpg` | `IMREAD_UNCHANGED` | 读出 40×30，4 通道 |
| `renamed_png.bmp` | PNG，后缀改成了 `.bmp` | `IMREAD_UNCHANGED` | 读出 40×30，4 通道 |
| `renamed_png_noext` | PNG，没有后缀 | `IMREAD_UNCHANGED` | 读出 40×30，4 通道 |
| `garbage.jpg` | 一段普通文本 | `IMREAD_UNCHANGED` | 空 Mat |
| `photo.dat` | PNG，后缀改成了 `.dat` | 默认标志 | 读出 30×20，3 通道 |

后缀写错不要紧，文件内容不对才是问题。

### 2. 默认一律转成 8 位 3 通道 BGR

`cv::imread(path)` 不传第二个参数时，默认标志是 `IMREAD_COLOR`：

| 文件 | 文件里实际存的 | `cv::imread(path)` | `cv::imread(path, cv::IMREAD_UNCHANGED)` |
| --- | --- | --- | --- |
| `alpha.png` | 8 位 4 通道 | 8 位 3 通道 | 8 位 4 通道 |
| `bgr16.png` | 16 位 3 通道 | 8 位 3 通道 | 16 位 3 通道 |
| `bgr16.tif` | 16 位 3 通道 | 8 位 3 通道 | 16 位 3 通道 |
| `gray.jpg` | 8 位单通道 | 8 位 3 通道 | 8 位 1 通道 |

也就是说，透明通道会被丢弃，16 位会被压成 8 位，灰度图会被复制成 3 通道。需要保留原样时传 `cv::IMREAD_UNCHANGED`。

### 3. 读不了的时候有两种表现

| 情况 | `imread` 的表现 | 不做处理会怎样 | 怎么处理 |
| --- | --- | --- | --- |
| 文件不存在、内容损坏、格式不支持（例如 `.ico`） | 返回空 Mat，不抛异常 | 程序带着空 Mat 继续往下跑 | 用 `img.empty()` 判断 |
| 读 `.exr`，但没有开启 OpenEXR（默认就是没开） | 抛出 `cv::Exception`，错误码 -213 | 程序直接终止，退出码 `0xC0000409` | 用 `try/catch` 接住，或开启 OpenEXR |

"imread 失败只返回空 Mat"这个说法只有一个例外，就是 `.exr`，只靠 `img.empty()` 挡不住它。开启 OpenEXR 之后，同一个 `.exr` 文件正常解码。`cv::haveImageReader` 对未开启 OpenEXR 的 `.exr` 同样会抛这个异常，不能当作安全的预检查。

## 推荐的读取写法

下面的程序同时处理了两种失败情况。它在本文的实测环境里编译运行通过，源文件保存为 UTF-8 带 BOM，和现有的 `OpencvWorld.cpp` 一样。

```cpp
#include <opencv2/opencv.hpp>
#include <iostream>

int main(int argc, char** argv)
{
    // 相对路径以运行时的工作目录为基准，在 VS 里运行时默认是项目目录
    const std::string path = argc > 1 ? argv[1] : "test.jpg";

    cv::Mat img;
    try {
        img = cv::imread(path);
    }
    catch (const cv::Exception& e) {
        // 几乎所有失败都不会走到这里，唯一的例外是未开启 OpenEXR 时读取 .exr
        std::cerr << "imread 抛出异常：" << e.what() << std::endl;
        return 1;
    }
    if (img.empty()) {
        // 文件不存在、内容损坏或格式不支持时，imread 不抛异常，只返回空 Mat
        std::cerr << "读取失败：" << path << std::endl;
        return 1;
    }

    // 默认标志 IMREAD_COLOR：一定是 8 位、3 通道、BGR
    std::cout << img.cols << "x" << img.rows << " channels=" << img.channels() << std::endl;
    return 0;
}
```

预期输出（文件路径通过命令行参数传入。除最后一行外，都没有设置 `OPENCV_IO_ENABLE_OPENEXR`）：

| 传入的文件 | 标准输出或标准错误 | 退出码 |
| --- | --- | --- |
| `test.jpg` | `30x20 channels=3` | 0 |
| `photo.dat`（内容是 PNG） | `30x20 channels=3` | 0 |
| `no_such_file.jpg` | OpenCV 的一行警告，然后是 `读取失败：no_such_file.jpg` | 1 |
| `x.exr` | OpenCV 的一行警告，然后是 `imread 抛出异常：OpenCV(4.14.0) ...` | 1 |
| `x.exr`，已设置 `OPENCV_IO_ENABLE_OPENEXR=1` | `30x20 channels=3` | 0 |

OpenCV 的警告来自它自己的日志，形如 `[ WARN:0@0.001] global loadsave.cpp:278 cv::findDecoder imread_('no_such_file.jpg'): can't open/read file: check file path/integrity`。

## 开启 OpenEXR

OpenCV 因为 OpenEXR 库的安全漏洞，把这个编解码器默认关闭了，说明见 [opencv/opencv#21326](https://github.com/opencv/opencv/issues/21326)。要用的话，在程序启动前设置环境变量：

```text
OPENCV_IO_ENABLE_OPENEXR=1
```

在 VS 里调试运行时，可以填在：项目属性 → 配置属性 → 调试 → 环境。只对可信的文件开启。

## 自己复查

把下面两行放进任意一个能编译的 OpenCV 程序：

```cpp
std::cout << cv::getBuildInformation() << std::endl;        // 找到输出里的 "Media I/O:" 一节
std::cout << cv::haveImageReader("test.jpg") << std::endl;  // 1 = 能解码，0 = 不能
```

第一行输出整个构建信息，看 `Media I/O:` 一节即可。第二行按文件内容判断某个具体文件能否解码，本机对一张存在的 JPEG 输出 `1`。

## 官方文档补充（未实测）

以下两条来自 [OpenCV 4.14.0 的 `imread` 文档](https://docs.opencv.org/4.14.0/d4/da8/group__imgcodecs.html#gaffb68fce322c6e52841d7d9357b9ad2d)，本文没有实测：

- JPEG 里如果带有 EXIF 方向信息（手机照片常见），`imread` 会按它自动旋转图像，除非传入 `IMREAD_IGNORE_ORIENTATION` 或 `IMREAD_UNCHANGED`。
- 支持的格式随构建而变。官方列表里的 AVIF 和 GDAL 在本机这份构建里都没有。

