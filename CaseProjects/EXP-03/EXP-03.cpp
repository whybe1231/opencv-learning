#include <opencv2/opencv.hpp>
#include <iostream>
#include <iomanip>

using namespace std;
using namespace cv;

struct BenchResult
{
	double totalMs;   // n 帧总耗时（毫秒）
	double avgMs;     // 平均每帧用时（毫秒）
};

template <class F>
BenchResult bench(F f, int n = 10) 
{
    //f();
	TickMeter tm;
    tm.start();
	for (int i = 0; i < n; ++i) f();
    tm.stop();
	double totalMs = tm.getTimeMilli();
	return { totalMs, totalMs / n };   // 总耗时、平均每帧用时（毫秒）
}

void myFunction(Mat mSampleImage, const string& title)
{
	if (mSampleImage.empty())
	{
		return;
	}

	// 方案 B：入口不 clone，四种方法直接面对输入（整图连续；ROI 视图不连续）
	cout << "# " << title << "  " << mSampleImage.cols << 'x' << mSampleImage.rows
		<< "  isContinuous=" << (mSampleImage.isContinuous() ? 1 : 0) << '\n';

	// at 方法
	BenchResult r1 = bench([&] {
		for (int y = 0; y < mSampleImage.rows; ++y)
		{
			for (int x = 0; x < mSampleImage.cols; ++x)
			{
				mSampleImage.at<Vec3b>(y, x) = Vec3b(255, 255, 255) - mSampleImage.at<Vec3b>(y, x);
			}
		}
		});

	// 行指针方法
	BenchResult r2 = bench([&] {
		for (int y = 0; y < mSampleImage.rows; ++y)
		{
			Vec3b* rowPtr = mSampleImage.ptr<Vec3b>(y);
			for (int x = 0; x < mSampleImage.cols; ++x)
			{
				rowPtr[x] = Vec3b(255, 255, 255) - rowPtr[x];
			}
		}
		});

	// MatIterator 方法
	BenchResult r3 = bench([&] {
		MatIterator_<Vec3b> It = mSampleImage.begin<Vec3b>();
		MatIterator_<Vec3b> endIt = mSampleImage.end<Vec3b>();
		for (; It != endIt; ++It)
		{
			*It = Vec3b(255, 255, 255) - *It;
		}
		});

	// CSV 表格：方法 / 总耗时 / 每帧耗时 / 相对倍数
	// 相对倍数以 at 为基准（1.00）：数值 = at 每帧耗时 / 该方法每帧耗时，即比 at 快多少倍
	struct Row { const char* name; BenchResult r; };
	const Row rows[] = { {"at", r1}, {"ptr", r2}, {"MatIterator_", r3} };
	const double atAvg = r1.avgMs;

	cout << "方法,总耗时(ms),每帧耗时(ms),相对倍数\n";
	for (const Row& row : rows)
	{
		cout << row.name << ',' << fixed << setprecision(3) << row.r.totalMs << ',' << row.r.avgMs
			<< ',' << setprecision(2) << atAvg / row.r.avgMs << '\n';
	}

	// 连续内存一维遍历：只对连续内存成立。ROI 视图行与行之间夹着别的像素，直接一维会写错
	if (mSampleImage.isContinuous())
	{
		BenchResult r4 = bench([&] {
			Vec3b* ptrLianxu = mSampleImage.ptr<Vec3b>(0);
			size_t n = mSampleImage.total();
			for (size_t j = 0; j < n; ++j)
			{
				ptrLianxu[j] = Vec3b(255, 255, 255) - ptrLianxu[j];
			}
			});

		cout << "one-dimen" << ',' << fixed << setprecision(3) << r4.totalMs << ',' << r4.avgMs
			<< ',' << setprecision(2) << atAvg / r4.avgMs << '\n';
	}
	else
	{
		cout << "one-dimen,skipped(non-continuous)\n";
	}

}

int main()
{
	const string path = "../../picture/EXP-03/greater1080p.png";
	Mat SampleImage = imread(path).clone();
	if (SampleImage.empty())
	{
		cerr << "imread failed: " << path << endl;   // 图没读到时耗时全为 0，相对倍数会除零
		return -1;
	}

	myFunction(SampleImage, "full image");

	// ROI 直接用父图的视图（不 clone），isContinuous() 才能反映真实情况
	Mat mROI = SampleImage(cv::Range(0, 600), cv::Range(0, 800));
	if (mROI.empty())
	{
		cerr << "ROI is empty" << endl;
		return -1;
	}
	myFunction(mROI, "ROI");

	return 0;
}

