# 온디바이스 번역 AI(Hy-MT3 GGUF)용 llama.cpp 런타임 (NA-24).
# llama.cpp는 git submodule(고정 태그)로 두고 같이 빌드한다. CPU 백엔드는 변형(dotprod · i8mm …)별 .so로 만들어
# 실행할 때 기기에 맞는 것을 고른다 (GGML_BACKEND_DL). 그래서 앱은 .so를 풀어 두는 패키징(useLegacyPackaging)을 쓴다.
cmake_minimum_required(VERSION 3.22)
project("hymt_jni" LANGUAGES C CXX)

set(CMAKE_C_STANDARD 11)
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

set(BUILD_SHARED_LIBS ON CACHE BOOL "" FORCE)
set(LLAMA_BUILD_COMMON OFF CACHE BOOL "" FORCE)
set(LLAMA_BUILD_TESTS OFF CACHE BOOL "" FORCE)
set(LLAMA_BUILD_EXAMPLES OFF CACHE BOOL "" FORCE)
set(LLAMA_BUILD_TOOLS OFF CACHE BOOL "" FORCE)
set(LLAMA_BUILD_SERVER OFF CACHE BOOL "" FORCE)
set(LLAMA_OPENSSL OFF CACHE BOOL "" FORCE)
set(GGML_NATIVE OFF CACHE BOOL "" FORCE)
set(GGML_BACKEND_DL ON CACHE BOOL "" FORCE)
set(GGML_CPU_ALL_VARIANTS ON CACHE BOOL "" FORCE)
set(GGML_LLAMAFILE OFF CACHE BOOL "" FORCE)
set(GGML_OPENMP OFF CACHE BOOL "" FORCE)

add_subdirectory(${CMAKE_CURRENT_LIST_DIR}/llama.cpp llama-build)

add_library(hymt_jni SHARED hymt_jni.cpp)
target_include_directories(hymt_jni PRIVATE
        ${CMAKE_CURRENT_LIST_DIR}/llama.cpp/include
        ${CMAKE_CURRENT_LIST_DIR}/llama.cpp/ggml/include)
target_compile_options(hymt_jni PRIVATE -Wno-deprecated-declarations)
target_link_libraries(hymt_jni llama ggml android log)
