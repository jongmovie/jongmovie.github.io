---
title: "6.4 GPU 정보 확인하기"
date: 2026-12-20 11:13:20 +0900
categories: ["병렬 컴퓨팅 (CUDA)"]
course_title: "CUDA 병렬 컴퓨팅"
course_path: ["6.4 GPU 정보 확인하기"]
tags: [CUDA, GPU, 장치 속성, cudaGetDeviceProperties, "C++"]
series_id: cuda-parallel-computing
series_index: 15
source_chapter: "6장. CUDA 실행 모델"
source_section: "6.4 GPU 정보 확인하기"
source_pdf_start: 36
source_pdf_end: 37
---

CUDA 프로그램이 GPU의 성능을 최대로 활용하기 위해서는 GPU의 정보를 알아야 한다. GPU의 세부 사양은 제조사에서 제공하는 사양표 등에서 확인할 수 있지만 특정 GPU를 목적으로 CUDA 프로그램을 작성하는 경우에만 사용 가능하다. CUDA 프로그램이 실행되는 순간에 실행되는 GPU의 사양을 파악하고 그에 따라 스레드의 수 등 실행 조건을 조율하기 위해서는 CUDA가 제공하는 구조체 및 API를 사용할 수 있다. 추가적인 함수를 사용하기 위해 `helper_cuda.h`를 이용한다.

[CUDA_Programming/Book_BJ/Chap6/6_2_DeviceQuery/helper_cuda.h at master · bluekds/CUDA_Programming · GitHub](https://github.com/bluekds/CUDA_Programming/blob/master/Book_BJ/Chap6/6_2_DeviceQuery/helper_cuda.h)

```cpp
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include"helper_cuda.h"
#include <iostream>
#include <iomanip>
using namespace std;
#define _1MB (1024*1024)

int main()
{
    int ngpus;
    cudaGetDeviceCount(&ngpus);
    for (int i = 0; i < ngpus; i++)
    {
        cudaDeviceProp devProp;

        cudaGetDeviceProperties(&devProp, i);

        cout << "Device " << i << ": " << devProp.name << endl;
        cout << "\tCompute capability: " << devProp.major << "." << devProp.minor << endl;
        cout << "\tThe number of streaming multiprocessors: " << devProp.multiProcessorCount << endl;
        cout << "\tThe number of CUDA cores: " << _ConvertSMVer2Cores(devProp.major, devProp.minor)* devProp.multiProcessorCount << endl;
        cout << "\tGlobal memory size: " << std::fixed << std::setprecision(2) << static_cast<float>(devProp.totalGlobalMem) / _1MB << " MB" << endl;

        cout << "Shared Memory per Block: " << devProp.sharedMemPerBlock << " bytes" << endl;
        cout << "Shared Memory per SM: " << devProp.sharedMemPerMultiprocessor << " bytes" << endl;
    }
}
```

![NVIDIA GeForce GTX 1650의 컴퓨트 능력, SM 및 코어 수, 전역 및 공유 메모리를 조회한 원문 실행 화면](/assets/img/cuda-parallel-computing/6-4/page37-device-query-output.png)

**출처** · 《3장(수정본).pdf》, 「6장. CUDA 실행 모델」 중 「6.4 GPU 정보 확인하기」, PDF 36–37쪽.

## 최신 이론·기술 보충

CUDA Runtime API 13.5에서는 본문의 `cudaGetDeviceProperties`로 장치 속성 전체를 얻거나, `cudaDeviceGetAttribute`로 필요한 정수 속성을 하나씩 확인할 수 있다. 예를 들어 실행 구성을 결정할 때 블록당 최대 스레드 수가 필요하면 장치 번호와 함께 `cudaDevAttrMaxThreadsPerBlock`을 지정한다. 여러 장치를 열거하는 본문의 흐름에서 장치마다 필요한 실행 한도를 읽어 쓸 수 있다. [NVIDIA CUDA Runtime API 13.5, Device Management](https://docs.nvidia.com/cuda/cuda-runtime-api/group__CUDART__DEVICE.html#group__cudart__device_1ga3559b8cc346511d423b5a6def5fbd3e0)
