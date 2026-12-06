#include <opencv2/opencv.hpp>
#include <iostream>

using namespace std;
using namespace cv;

int main()
{
    string dir = "../../picture/EXP-02/";
    // 生成水平渐变灰度图（宽 256、高 256，从左到右 0→255）
    Mat gra(256, 256, CV_8UC1);
    for (int y = 0; y < gra.rows; ++y)
    {
        for (int x = 0; x < gra.cols; ++x)
        {
            gra.at<uchar>(y, x) = static_cast<uchar>(255.0 * x / (gra.cols - 1));
        }
    }

    bool ok = imwrite(dir + "gra.png", gra);


    // 红绿蓝三色竖条纹：宽 300、高 200，三等分
	Mat stripes(200, 300, CV_8UC3, Scalar(0, 0, 0));
	stripes.colRange(0, 100).setTo(cv::Scalar(255, 0, 0));    // 蓝
	stripes.colRange(100, 200).setTo(cv::Scalar(0, 255, 0));  // 绿
	stripes.colRange(200, 300).setTo(cv::Scalar(0, 0, 255));  // 红

    ok = imwrite(dir + "BGR.png", stripes);
    
    // 黑底白色实心圆：半径 80，圆心在图像中心，并用 putText 写上 "OpenCV"
    Mat circleImage(400, 400, CV_8UC3, Scalar(0, 0, 0));
    circle(circleImage, cv::Point(200, 200), 80, cv::Scalar(255, 255, 255), -1);
	putText(circleImage, "OpenCV", cv::Point(120, 360),
		cv::FONT_HERSHEY_SIMPLEX, 1.2, cv::Scalar(0, 255, 0), 2, cv::LINE_AA);  // 抗锯齿

    ok = imwrite(dir + "WhiteCircle.png", circleImage);

    return 0;
}


