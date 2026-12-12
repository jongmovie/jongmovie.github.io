---
title: "수치컴퓨팅 및 GPU 프로그래밍 1-1 | 과목 소개"
date: 2026-12-13 02:10:00 +0900
categories: ["병렬 컴퓨팅 (CUDA)"]
course_title: "수치컴퓨팅및 GPU프로그래밍"
course_unit: "1-1: Introduction to CSEG437"
tags: [수치컴퓨팅, GPU 프로그래밍, OpenCL, 부동소수점]
series_id: youtube-lecture-notes
series_index: 1
source_channel: "서강대학교 AI중심대학사업단"
source_playlist_id: "PLZtMMLWNjLqlTFGHsPDmLG2XgoV1iBJ6L"
source_video_id: "A9plk9Uw3p4"
source_video_url: "https://www.youtube.com/watch?v=A9plk9Uw3p4"
---

서강대학교 CSEG437의 첫 영상은 수치컴퓨팅과 GPU 프로그래밍을 한 과목에서 배우는 이유를 설명한다. 수치컴퓨팅에서는 연속적인 문제를 컴퓨터로 계산할 방법을 정하고, GPU 프로그래밍에서는 그 계산량을 병렬로 처리할 방법을 살펴본다. [원본 영상 「1-1: Introduction to CSEG437」](https://www.youtube.com/watch?v=A9plk9Uw3p4)

## 연속적인 문제를 컴퓨터에서 다루기

현실의 공간과 시간을 실수로 모델링하는 문제가 많다. 컴퓨터는 유한한 비트로 수를 저장하므로 계산 중에 필요한 모든 실수를 정확하게 표현할 수 없다. 강의는 10진수 0.2를 예로 든다. 0.2는 10진수로 짧게 적을 수 있어도, 일반적인 이진 부동소수점에서는 근삿값으로 저장된다.

이 차이 때문에 두 가지를 함께 생각해야 한다. 먼저 연속적인 문제에 적용할 수치 알고리즘을 고른다. 다음으로 유한한 정밀도에서 그 알고리즘을 안정적이고 빠르게 구현할 방법을 결정한다. 이산적인 자료를 처리할 때 익힌 프로그래밍에 더해, 숫자의 표현과 계산 과정에서 생기는 오차를 살펴보는 이유다.

## 수치컴퓨팅에 GPU가 연결되는 이유

일기예보를 예로 들면 연속적인 현상을 모델링하고 미분방정식이 관여하는 계산을 수행해야 한다. 계산량이 큰 문제에는 고성능 컴퓨팅이 쓰인다. 강의는 GPU를 이 계산들을 병렬로 처리할 수 있는 장치의 하나로 소개한다. 수치적인 풀이를 정한 뒤 그 풀이에서 어떤 작업을 동시에 수행할 수 있는지 살펴보는 것이 두 주제의 연결점이다.

## 이 과목의 실습 도구와 범위

수업에서 사용할 API는 **OpenCL**이다. 목표는 애플리케이션 프로그래머의 관점에서 GPU의 구조를 이해하고, API를 통해 계산 작업을 장치에서 실행할 때 필요한 개념을 익히는 것이다. 강의에서는 CUDA와 OpenCL을 함께 언급한다. CUDA는 NVIDIA GPU를 대상으로 하고, OpenCL은 구현이 제공되는 CPU·GPU 등 서로 다른 장치에서 계산할 수 있도록 설계된 표준이다. 수업은 OpenCL을 중심으로 진행한다.

수치컴퓨팅 쪽에서는 선형방정식과 행렬, 미분방정식을 주제로 예고한다. 강의 진행에 따라 최적화나 최소제곱 근사 같은 주제도 다룰 수 있다고 소개한다. 수강 배경으로는 미적분과 선형대수, 응용수학 및 컴퓨터 구조 지식이 도움이 된다.

## 영상에서 다시 볼 부분

| 내용 | 구간 |
| --- | --- |
| 수치컴퓨팅과 GPU 프로그래밍을 함께 배우는 목표 | [2:00](https://www.youtube.com/watch?v=A9plk9Uw3p4&t=120s) |
| 유한한 비트와 0.2의 표현 | [7:20](https://www.youtube.com/watch?v=A9plk9Uw3p4&t=440s) |
| 일기예보 사례와 GPU를 연결하는 이유 | [10:05](https://www.youtube.com/watch?v=A9plk9Uw3p4&t=605s) |
| OpenCL 실습 계획과 대상 장치 | [11:17](https://www.youtube.com/watch?v=A9plk9Uw3p4&t=677s) |
| 선형방정식, 미분방정식과 이후 학습 주제 | [20:41](https://www.youtube.com/watch?v=A9plk9Uw3p4&t=1241s) |

## CUDA C++ 실습 | 0.2의 FP32 표현 확인

영상에서 다룬 0.2를 CUDA C++의 `float`로 저장하고 CPU와 GPU에서 같은 비트 패턴을 읽어 본다. GPU는 한 블록의 한 스레드에서 `__float_as_uint`로 비트를 읽는다. `cudaMemcpy`로 그 결과를 호스트에 가져와 CPU에서 읽은 값과 비교한다.

```cpp
#include <cuda_runtime.h>

#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>

void check(cudaError_t status)
{
    if (status != cudaSuccess) {
        std::fprintf(stderr, "%s\n", cudaGetErrorString(status));
        std::exit(EXIT_FAILURE);
    }
}

__global__ void read_float_bits(float value, unsigned int* bits)
{
    *bits = __float_as_uint(value);
}

int main()
{
    const float value = 0.2f;
    std::uint32_t cpu_bits;
    static_assert(sizeof(cpu_bits) == sizeof(value));
    std::memcpy(&cpu_bits, &value, sizeof(cpu_bits));

    unsigned int* device_bits = nullptr;
    check(cudaMalloc(&device_bits, sizeof(*device_bits)));
    read_float_bits<<<1, 1>>>(value, device_bits);
    check(cudaGetLastError());

    unsigned int gpu_bits = 0;
    check(cudaMemcpy(&gpu_bits, device_bits, sizeof(gpu_bits), cudaMemcpyDeviceToHost));
    check(cudaFree(device_bits));

    std::printf("CPU: 0x%08x\nGPU: 0x%08x\n",
                static_cast<unsigned int>(cpu_bits), gpu_bits);
    return cpu_bits == gpu_bits ? EXIT_SUCCESS : EXIT_FAILURE;
}
```

파일을 `fp32_bits.cu`로 저장하고 빌드한다.

```bash
nvcc -std=c++17 fp32_bits.cu -o fp32_bits
./fp32_bits
```

0.2를 가장 가까운 IEEE 754 단정밀도 값으로 반올림하면 비트 패턴은 `0x3e4ccccd`이다. CPU 기준값과 CUDA C++ 빌드를 확인했다. GPU의 예상 결과도 같은 패턴이며, 이 환경에서는 CUDA 드라이버와 런타임 버전이 맞지 않아 커널 실행을 확인하지 못했다.

## 최신 이론·기술 보충 | 연산의 반올림

같은 FP32 값을 저장해도 계산 결과는 연산을 어떻게 묶느냐에 따라 달라질 수 있다. NVIDIA의 CUDA 13.2 가이드에서는 곱셈과 덧셈을 하나로 수행하는 FMA가 결과를 한 번 반올림한다고 설명한다. 두 연산을 별도로 수행하면 각각 반올림하므로, CPU와 GPU의 수치 결과를 비교할 때는 자료형과 함께 FMA 사용 여부도 확인한다. [NVIDIA CUDA 13.2 Programming Guide — Fused Multiply-Add](https://docs.nvidia.com/cuda/archive/13.2.0/cuda-programming-guide/05-appendices/mathematical-functions.html#fused-multiply-add-fma)
