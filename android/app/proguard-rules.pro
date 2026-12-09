# ONNX Runtime: giữ nguyên toàn bộ ai.onnxruntime.
#
# Phần native của ONNX Runtime gọi NGƯỢC vào Java qua JNI, tra class và
# phương thức THEO TÊN CHUỖI (FindClass / GetMethodID). R8 không nhìn thấy
# những lời gọi đó nên coi là code chết và cắt đi. Kiểm chứng trong
# build/app/outputs/mapping/release/usage.txt của bản build trước: R8 đã gỡ
# 41 class cùng hàng loạt thành viên mà JNI cần, trong đó có
#   OnnxTensor.<init>(long, TensorInfo)      - dựng tensor đầu ra
#   OrtException.<init>(int, String)         - ném lỗi ngược về Java
#   TensorInfo.<init>(long[], String[], int) - mô tả hình dạng đầu ra
#   TensorInfo.makeCarrier(), OrtUtil.reshape(float[], long[])
# Thiếu một trong số đó là JNI không tra được -> FatalError -> tiến trình
# chết ngay tại chỗ (SIGABRT). Không phải exception Dart, nên mọi try/catch
# trong scan_service.dart đều không đỡ được.
#
# Bản debug không chạy R8 nên không dính; chỉ APK release mới sập.
# Đây cũng là rule mà tài liệu flutter_onnxruntime yêu cầu khai cho Android.
-keep class ai.onnxruntime.** { *; }
-keepclasseswithmembernames class ai.onnxruntime.** {
    native <methods>;
}
-dontwarn ai.onnxruntime.**
