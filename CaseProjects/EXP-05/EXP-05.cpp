#include <opencv2/opencv.hpp>
#include <iostream>

using namespace std;
using namespace cv;

int dRate = 90;
Mat aImage, bImage;

void update(int pos, void*)
{
	Mat dst;
	addWeighted(aImage, (double)pos / 100, bImage, 1 - ((double)pos / 100), 20, dst);
	imshow("Fix", dst);
}


int main()
{
	string sPath = "../../picture/EXP-05/";
	aImage = imread(sPath + "a.png");
	bImage = imread(sPath + "b.png");
	
	namedWindow("Fix", WINDOW_NORMAL);          // createTrackbar 之前必须先建窗口
	resizeWindow("Fix", 1024, 640);

	createTrackbar("Fix Rate", "Fix", nullptr, 100, update);
	setTrackbarPos("Fix Rate", "Fix", dRate);                   // 先显示一次初始状态
	

	// 准备一个小 logo（黑底），用 ROI + mask 无缝贴到大图指定位置
	Mat aBackground = bImage.clone();
	Mat aLogo  = imread(sPath + "logo.png");
	Rect dstRect(200, 300, aLogo.cols, aLogo.rows);
	Mat aROI = aBackground(dstRect);

	Mat logoMask;
	cvtColor(aLogo, logoMask, cv::COLOR_BGR2GRAY);
	threshold(logoMask, logoMask, 10, 255, THRESH_BINARY);   // 阈值处理

	aLogo.copyTo(aROI, logoMask);

	//aLogo.copyTo(aROI);    // 不带 "mask"的话，图片背景底色（黑色）,也会粘进去
	imshow("logoshow", aBackground);

	waitKey(0);
	return 0;
}
