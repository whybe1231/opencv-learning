#include <opencv2/opencv.hpp>
#include <opencv2/core/utils/filesystem.hpp>
#include <iostream>

using namespace std;
using namespace cv;

int main()
{
	Mat imageJPG = imread("E:/Learning/opencv-learning/picture/EXP-01/EXP-01.jpg");
	Mat imagePNG = imread("E:/Learning/opencv-learning/picture/EXP-01/EXP-01.png");
	Mat imageBMP = imread("E:/Learning/opencv-learning/picture/EXP-01/EXP-01.bmp");
	
	cout << "imageJPG: rows are " << imageJPG.rows << ", "
		<< "cols are " << imageJPG.cols << ", "
		<< "channels are " << imageJPG.channels() << ", "
		<< "type are " << imageJPG.type() << ", "
		<< "total are " << imageJPG.total() << ", "
		<< "elemSize are " << imageJPG.elemSize() << ", "
		<< "step are " << imageJPG.step << ", "
		<< "depth are " << imageJPG.depth() << ", "
		<< "isContinuous are " << (imageJPG.isContinuous() ? "true" : "false") << endl;

	cout << "imagePNG: rows are " << imagePNG.rows << ", "
		<< "cols are " << imagePNG.cols << ", "
		<< "channels are " << imagePNG.channels() << ", "
		<< "type are " << imagePNG.type() << ", "
		<< "total are " << imagePNG.total() << ", "
		<< "elemSize are " << imagePNG.elemSize() << ", "
		<< "step are " << imagePNG.step << ", "
		<< "depth are " << imagePNG.depth() << ", "
		<< "isContinuous are " << (imagePNG.isContinuous() ? "true" : "false") << endl;

	cout << "imageBMP: rows are " << imageBMP.rows << ", "
		<< "cols are " << imageBMP.cols << ", "
		<< "channels are " << imageBMP.channels() << ", "
		<< "type are " << imageBMP.type() << ", "
		<< "total are " << imageBMP.total() << ", "
		<< "elemSize are " << imageBMP.elemSize() << ", "
		<< "step are " << imageBMP.step << ", "
		<< "depth are " << imageBMP.depth() << ", "
		<< "isContinuous are " << (imageBMP.isContinuous() ? "true" : "false") << endl;

	string dir = "../../picture/EXP-01/";

	string quality10 = dir + "quality10.jpg";
	if (!cv::utils::fs::exists(quality10))
	{
		bool ok = imwrite(quality10, imageJPG, { IMWRITE_JPEG_QUALITY, 10 });		// jpg quality 10
		cout << "quality10: " << (ok ? "written" : "write failed") << endl;
	}
	else
	{
		cout << "quality10: exists, skip" << endl;
	}

	string quality95 = dir + "quality95.jpg";
	if (!cv::utils::fs::exists(quality95))
	{
		bool ok = imwrite(quality95, imageJPG, { IMWRITE_JPEG_QUALITY, 95 });		// jpg quality 95
		cout << "quality95: " << (ok ? "written" : "write failed") << endl;
	}
	else
	{
		cout << "quality95: exists, skip" << endl;
	}

	string jpgToPng = dir + "JpgtoPng.png";
	if (!cv::utils::fs::exists(jpgToPng))
	{
		bool ok = imwrite(jpgToPng, imageJPG);
		cout << "JpgtoPng: " << (ok ? "written" : "write failed") << endl;
	}
	else
	{
		cout << "JpgtoPng: exists, skip" << endl;
	}

	Mat imageJPG10 = imread(quality10);

	// 放大观察的区域（原图坐标：左上角 x=40, y=40，宽高 192）；想换地方看就改这行
	Rect roi(40, 40, 192, 192);
	const double scale = 4.0;

	// 先把两块区域裁出来，再在原图上画红框标出位置
	Mat crop10 = imageJPG10(roi).clone();
	Mat crop100 = imageJPG(roi).clone();
	rectangle(imageJPG10, roi, Scalar(0, 0, 255), 2);
	rectangle(imageJPG, roi, Scalar(0, 0, 255), 2);

	// 最近邻放大 4 倍：一个像素变成一个清晰的方块，JPEG 的 8×8 块边界一眼可见
	Mat zoom10, zoom100;
	resize(crop10, zoom10, Size(), scale, scale, INTER_NEAREST);
	resize(crop100, zoom100, Size(), scale, scale, INTER_NEAREST);

	putText(zoom10, "JPG10", Point(12, 44), FONT_HERSHEY_SIMPLEX, 1.4, Scalar(0, 0, 255), 3);
	putText(zoom100, "JPG100", Point(12, 44), FONT_HERSHEY_SIMPLEX, 1.4, Scalar(0, 0, 255), 3);

	// WINDOW_NORMAL：窗口边缘可拖动改变大小，图像随窗口等比缩放
	namedWindow("JPG10", WINDOW_NORMAL);
	namedWindow("JPG100", WINDOW_NORMAL);
	namedWindow("JPG10 vs JPG100 zoom 4x", WINDOW_NORMAL);

	imshow("JPG10", imageJPG10);
	imshow("JPG100", imageJPG);

	Mat compare;
	hconcat(zoom10, zoom100, compare);
	imshow("JPG10 vs JPG100 zoom 4x", compare);

	// 只设置窗口初始大小，运行后仍可随意拖动
	resizeWindow("JPG10", 600, 600);
	resizeWindow("JPG100", 600, 600);
	resizeWindow("JPG10 vs JPG100 zoom 4x", 1536, 768);

	waitKey(0);
	return 0;
}

