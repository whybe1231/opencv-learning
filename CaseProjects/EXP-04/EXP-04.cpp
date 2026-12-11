#include <opencv2/opencv.hpp>
#include <iostream>

using namespace std;
using namespace cv;

// 颜色范围集中定义。trackbar 只能绑定 int，所以直接绑这几个变量
int hLow = 100, hHigh = 140;     // OpenCV 8 位 HSV 里 H 的范围是 0~179
int sLow = 80, vLow = 80;

Mat gImage, gHsv;                // 回调签名固定、不能传参，所以要用的图放在全局

// 拖动 trackbar 时被调用：只重算 mask 并刷新显示（不要在这里建窗口、写死循环）
void update(int, void*)
{
	Mat mask, result;
	inRange(gHsv, Scalar(hLow, sLow, vLow), Scalar(hHigh, 255, 255), mask);   // hLow > hHigh 时是全 0 的空 mask
	gImage.copyTo(result, mask);                                              // 背景置黑

	// 把当前参数和覆盖率写在 mask 上，方便截图记录
	double ratio = 100.0 * countNonZero(mask) / mask.total();
	putText(mask, cv::format("H %d~%d  S>=%d  V>=%d   mask %.1f%%", hLow, hHigh, sLow, vLow, ratio),
		Point(20, 50), FONT_HERSHEY_SIMPLEX, 1.2, Scalar(255), 2);

	imshow("mask", mask);
	imshow("result", result);
}


int main()
{
    string dir = "../../picture/EXP-04/";
	Mat mImage = imread(dir + "sky.png");
	if (mImage.empty())                          // 图没读到时 rows/cols 为 0，后面全是空操作
	{
		cerr << "imread failed: " << dir + "sky.png" << endl;
		return -1;
	}
	gImage = mImage;
	cvtColor(mImage, gHsv, COLOR_BGR2HSV);       // 只转一次，之后拖动只重算 inRange

    // 读一张彩色图，`split` 出 B/G/R 三个通道，分别显示（灰度显示即可）
    Mat onlyB(mImage.rows, mImage.cols, CV_8UC1);
    Mat onlyG(mImage.rows, mImage.cols, CV_8UC1);
    Mat onlyR(mImage.rows, mImage.cols, CV_8UC1);

    extractChannel(mImage, onlyB, 0);
    extractChannel(mImage, onlyG, 1);
    extractChannel(mImage, onlyR, 2);


	imshow("B", onlyB);
	imshow("G", onlyG);
	imshow("R", onlyR);

	// 只设置窗口初始大小，运行后仍可随意拖动
	resizeWindow("B", 2048, 1152);
	resizeWindow("G", 2048, 1152);
	resizeWindow("R", 2048, 1152);

	namedWindow("mask", WINDOW_NORMAL);          // createTrackbar 之前必须先建窗口
	namedWindow("result", WINDOW_NORMAL);
	resizeWindow("mask", 1024, 640);
	resizeWindow("result", 1024, 640);

	createTrackbar("H low", "mask", &hLow, 179, update);     // H 的最大值是 179，不是 255
	createTrackbar("H high", "mask", &hHigh, 179, update);
	createTrackbar("S low", "mask", &sLow, 255, update);
	createTrackbar("V low", "mask", &vLow, 255, update);

	update(0, nullptr);                          // 先显示一次初始状态
	waitKey(0);                                  // 回调在 waitKey 处理窗口事件时触发，这句必须有




    return 0;
}

