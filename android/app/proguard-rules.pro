# ONNX Runtime은 네이티브 코드에서 클래스를 이름으로 찾는다 (#239)
-keep class ai.onnxruntime.** { *; }

# MediaPipe(Gemma, #174)가 가리키는 protobuf 표시용 주석. 실행에는 쓰이지 않는데, 없다고 출시용 빌드가 멈춘다.
-dontwarn com.google.protobuf.Internal$ProtoMethodMayReturnNull
-dontwarn com.google.protobuf.Internal$ProtoNonnullApi
-dontwarn com.google.protobuf.ProtoPresenceBits
