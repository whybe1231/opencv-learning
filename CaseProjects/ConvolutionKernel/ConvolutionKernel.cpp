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