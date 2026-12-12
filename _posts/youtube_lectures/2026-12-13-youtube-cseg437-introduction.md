---
title: "1단원. 수치컴퓨팅과 GPU 프로그래밍 소개"
date: 2026-12-13 02:10:00 +0900
categories: ["병렬 컴퓨팅 (CUDA)"]
course_title: "수치컴퓨팅및 GPU프로그래밍"
course_unit: "1단원. 수치컴퓨팅과 GPU 프로그래밍 소개"
tags: [수치컴퓨팅, GPU 프로그래밍, OpenCL, 부동소수점]
series_id: youtube-lecture-notes
series_index: 1
chapter_complete: true
chapter_completed_on: "2026-12-13"
math: true
source_channel: "서강대학교 AI중심대학사업단"
source_playlist_id: "PLZtMMLWNjLqlTFGHsPDmLG2XgoV1iBJ6L"
source_video_id: "A9plk9Uw3p4"
source_video_ids: ["A9plk9Uw3p4","OPW2or7YHw4","V3I4KgaNoPk","_gFdU4w4m0k"]
source_video_url: "https://www.youtube.com/watch?v=A9plk9Uw3p4"
---

## 1-1. 과목 소개

서강대학교 CSEG437의 첫 영상은 수치컴퓨팅과 GPU 프로그래밍을 한 과목에서 배우는 이유를 설명한다. 수치컴퓨팅에서는 연속적인 문제를 컴퓨터로 계산할 방법을 정하고, GPU 프로그래밍에서는 그 계산량을 병렬로 처리할 방법을 살펴본다. [원본 영상 「1-1: Introduction to CSEG437」](https://www.youtube.com/watch?v=A9plk9Uw3p4)

### 연속적인 문제를 컴퓨터에서 다루기

현실의 공간과 시간을 실수로 모델링하는 문제가 많다. 컴퓨터는 유한한 비트로 수를 저장하므로 계산 중에 필요한 모든 실수를 정확하게 표현할 수 없다. 강의는 10진수 0.2를 예로 든다. 0.2는 10진수로 짧게 적을 수 있어도, 일반적인 이진 부동소수점에서는 근삿값으로 저장된다.

이 차이 때문에 두 가지를 함께 생각해야 한다. 먼저 연속적인 문제에 적용할 수치 알고리즘을 고른다. 다음으로 유한한 정밀도에서 그 알고리즘을 안정적이고 빠르게 구현할 방법을 결정한다. 이산적인 자료를 처리할 때 익힌 프로그래밍에 더해, 숫자의 표현과 계산 과정에서 생기는 오차를 살펴보는 이유다.

### 수치컴퓨팅에 GPU가 연결되는 이유

일기예보를 예로 들면 연속적인 현상을 모델링하고 미분방정식이 관여하는 계산을 수행해야 한다. 계산량이 큰 문제에는 고성능 컴퓨팅이 쓰인다. 강의는 GPU를 이 계산들을 병렬로 처리할 수 있는 장치의 하나로 소개한다. 수치적인 풀이를 정한 뒤 그 풀이에서 어떤 작업을 동시에 수행할 수 있는지 살펴보는 것이 두 주제의 연결점이다.

### 이 과목의 실습 도구와 범위

수업에서 사용할 API는 **OpenCL**이다. 목표는 애플리케이션 프로그래머의 관점에서 GPU의 구조를 이해하고, API를 통해 계산 작업을 장치에서 실행할 때 필요한 개념을 익히는 것이다. 강의에서는 CUDA와 OpenCL을 함께 언급한다. CUDA는 NVIDIA GPU를 대상으로 하고, OpenCL은 구현이 제공되는 CPU·GPU 등 서로 다른 장치에서 계산할 수 있도록 설계된 표준이다. 수업은 OpenCL을 중심으로 진행한다.

수치컴퓨팅 쪽에서는 선형방정식과 행렬, 미분방정식을 주제로 예고한다. 강의 진행에 따라 최적화나 최소제곱 근사 같은 주제도 다룰 수 있다고 소개한다. 수강 배경으로는 미적분과 선형대수, 응용수학 및 컴퓨터 구조 지식이 도움이 된다.

### 영상에서 다시 볼 부분

| 내용 | 구간 |
| --- | --- |
| 수치컴퓨팅과 GPU 프로그래밍을 함께 배우는 목표 | [2:00](https://www.youtube.com/watch?v=A9plk9Uw3p4&t=120s) |
| 유한한 비트와 0.2의 표현 | [7:20](https://www.youtube.com/watch?v=A9plk9Uw3p4&t=440s) |
| 일기예보 사례와 GPU를 연결하는 이유 | [10:05](https://www.youtube.com/watch?v=A9plk9Uw3p4&t=605s) |
| OpenCL 실습 계획과 대상 장치 | [11:17](https://www.youtube.com/watch?v=A9plk9Uw3p4&t=677s) |
| 선형방정식, 미분방정식과 이후 학습 주제 | [20:41](https://www.youtube.com/watch?v=A9plk9Uw3p4&t=1241s) |

### CUDA C++ 실습 | 0.2의 FP32 표현 확인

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

## 1-2. 수치컴퓨팅과 GPU 컴퓨팅 소개 (1)

[원본 영상 「1-2: Introduction to Numerical and GPU Computing (1)」](https://www.youtube.com/watch?v=OPW2or7YHw4)

### 연속 공간의 문제를 유한한 표현으로 푼다

사람을 식별번호 순서대로 정렬하는 일은 이산적인 자료를 다룬다. 반면 이 과목에서 관심을 두는 위치, 시간, 속도 같은 값은 보통 실수로 모델링한다. 강의는 소수점 위치가 고정된 표현과 지수로 자릿수 위치를 표현하는 부동소수점을 비교한다. 10진수 0.2도 이진 부동소수점에 정확하게 들어가지 않으므로, 연속적인 문제를 컴퓨터에서 풀 때는 수학적 모델, 수치 알고리즘, 실제 자료형과 구현을 함께 살펴봐야 한다. 계산량이 커지면 알고리즘과 코드를 최적화하고 독립적인 계산을 병렬로 처리할 수 있는지 판단한다.

### 작은 오차가 누적되는 사례

강의는 걸프전 당시 시스템의 시간 표현 오류를 예로 들어, 한 번의 변환 오차가 오랜 시간 누적되면 결과에 큰 영향을 줄 수 있다고 설명한다. 밴쿠버 증권거래소 지수 사례에서도 매 갱신 때 소수점 아래를 버리는 연산이 반복되면서 추정치가 한쪽 방향으로 틀어진다. 유럽의 아리안 5 발사 실패 사례는 정밀도와 표현 범위가 별개라는 점을 보여 준다. 64비트 부동소수점 값이 16비트 정수의 범위를 넘으면, 큰 자료형에서 계산했다는 사실만으로 좁은 형으로의 변환을 안전하게 만들 수 없다.

### 연속 모델이 쓰이는 곳

GPS 위치 추정에서는 여러 관측값을 바탕으로 위치와 관련된 식을 푼다. 영화의 유체 효과에서는 속도와 압력 등을 모델링하고 나비에–스토크스 방정식과 같은 미분방정식의 수치해를 이용한다. 자율주행 경로 계획은 제약이 주어진 최적화 문제로 다룰 수 있다. 데이터 분석에서는 행렬과 차원 축소가 고차원 데이터의 특징을 파악하는 데 쓰인다. 강의는 이 사례들을 통해 선형대수, 미분방정식과 최적화가 구현 문제로 이어지는 과정을 소개한다.

| 다시 볼 부분 | 영상 구간 |
| --- | --- |
| 이산 공간과 연속 공간 | [0:31](https://www.youtube.com/watch?v=OPW2or7YHw4&t=31s) |
| 수치 표현의 오차와 타입 변환 | [9:45](https://www.youtube.com/watch?v=OPW2or7YHw4&t=585s) |
| GPS, 유체 효과와 응용 사례 | [23:28](https://www.youtube.com/watch?v=OPW2or7YHw4&t=1408s) |
| 선형대수와 차원 축소 | [37:50](https://www.youtube.com/watch?v=OPW2or7YHw4&t=2270s) |

## 1-3. 수치컴퓨팅과 GPU 컴퓨팅 소개 (2)

[원본 영상 「1-3: Introduction to Numerical and GPU Computing (2)」](https://www.youtube.com/watch?v=V3I4KgaNoPk)

### 연산 비용은 프로세서와 구현에 따라 달라진다

강의는 정수·부동소수점 연산의 비용이 프로세서에 따라 달라진다고 설명한다. 부동소수점 유닛이 없는 구형 ARM 프로세서에서 로그를 구하는 사례에서는 32비트 정수에 26개의 소수 비트를 두는 고정소수점 표현을 사용한다. 정수 $n$을 $n\,2^{-26}$으로 해석하는 방식이다. 미리 계산한 표와 테일러 급수 근사를 조합해 처리 속도와 오차를 함께 고려한다. 배열 접근과 포인터 사용 같은 코딩 방식의 효과도 대상 프로세서에 따라 달라질 수 있다.

### 렌더링에서 범용 GPU 계산으로

렌더링 파이프라인에서는 다수의 꼭짓점에 같은 기하 변환을 적용하고, 삼각형을 화면의 조각으로 변환한 뒤 조각별로 색을 계산한다. 한 단계 안의 독립적인 데이터에 같은 연산을 적용하므로 데이터 병렬화가 가능하고, 서로 다른 작업은 파이프라인의 여러 단계를 겹쳐 진행할 수 있다. 강의는 그래픽스용으로 발전한 GPU의 스트림 처리와 통합 셰이더가 범용 GPU 프로그래밍으로 이어지는 과정을 소개한다.

CUDA에서는 같은 커널을 많은 스레드가 서로 다른 입력에 적용한다. 예를 들어 꼭짓점 배열을 변환할 때 스레드의 전역 인덱스를 `blockIdx.x * blockDim.x + threadIdx.x`로 구하고, 하나의 스레드가 그 인덱스의 꼭짓점을 처리하게 할 수 있다. NVIDIA의 CUDA 실행 모델에서는 여러 스레드가 워프 단위로 실행된다. 인접한 스레드의 분기와 메모리 접근 방식도 실제 비용에 영향을 준다.

### 연산량, 메모리 접근과 FLOP/s

강의는 메모리에서 한 번 읽은 자료로 얼마나 많은 계산을 하는지 살펴본다. 읽기·쓰기에 비해 계산이 많으면 연산 능력이 중요하고, 읽기·쓰기가 지배적인 작업은 메모리 대역폭의 영향을 크게 받는다. 이론상 최고 연산량은 활성 연산기의 수, 클럭 주파수와 클럭당 연산량으로 추정한다. 곱셈과 덧셈을 하나로 수행하는 FMA는 처리량을 셀 때 두 부동소수점 연산으로 센다. 이론상 최고치는 개별 프로그램의 실측 시간이나 지속 처리량을 나타내지 않는다.

강의는 OpenGL·Vulkan·Metal·DirectX 등 그래픽스 계열 인터페이스와, CUDA·OpenCL 같은 범용 계산 환경도 비교한다. 원래 수업은 OpenCL을 사용하며, 이 연재의 실습은 NVIDIA GPU를 대상으로 하는 CUDA C++로 구현한다.

| 다시 볼 부분 | 영상 구간 |
| --- | --- |
| 고정소수점 로그의 예 | [4:08](https://www.youtube.com/watch?v=V3I4KgaNoPk&t=248s) |
| GPGPU와 렌더링 파이프라인 | [12:00](https://www.youtube.com/watch?v=V3I4KgaNoPk&t=720s), [17:16](https://www.youtube.com/watch?v=V3I4KgaNoPk&t=1036s) |
| 연산량과 메모리 접근 | [30:19](https://www.youtube.com/watch?v=V3I4KgaNoPk&t=1819s) |
| 통합 셰이더와 FLOP/s | [36:30](https://www.youtube.com/watch?v=V3I4KgaNoPk&t=2190s), [44:17](https://www.youtube.com/watch?v=V3I4KgaNoPk&t=2657s) |
| OpenCL·CUDA와 그래픽스 API | [49:42](https://www.youtube.com/watch?v=V3I4KgaNoPk&t=2982s) |

## 1-4. 부동소수점 수치컴퓨팅 예제 (1)

[원본 영상 「1-4: Examples of Numerical Computing Using Floating-Point Numbers (1)」](https://www.youtube.com/watch?v=_gFdU4w4m0k)

### 전진 차분과 간격 $h$

도함수의 값은 $h\to0$에서 차분 몫의 극한이다. 컴퓨터에서는 0이 아닌 유한한 $h$를 골라 전진 차분을 계산한다. 영상의 예제는 $f(x)=x^2$를 $x=1.2$에서 미분하는 문제이며, 정확한 도함수는 $f'(1.2)=2.4$이다. 실수 산술에서 식을 전개하면 다음과 같다.

$$
\frac{f(x+h)-f(x)}{h}
=\frac{x^2+2xh+h^2-x^2}{h}
=2x+h.
$$

실수 산술에서는 $h$를 줄일수록 차분의 절단 오차가 줄어든다. 부동소수점 계산에서는 $h$가 너무 작을 때 $f(x+h)$와 $f(x)$의 차이가 반올림 오차와 비슷해지거나, 아예 $x+h$가 $x$와 같은 비트값으로 반올림된다. 이때 차분 결과가 흔들리거나 0으로 떨어질 수 있다. 배정밀도는 더 작은 $h$까지 유효한 경우가 많지만 같은 현상이 발생한다.

### 소거 오차와 이차방정식

수학적으로 같은 두 식도 가까운 부동소수점 수를 빼는 과정에서 정밀도가 떨어질 수 있다. 강의는 이차방정식의 근을 구하는 식과 분모를 유리화한 식을 비교한다. $ax^2+bx+c=0$에서 $a\neq0$, $b>0$, $D=b^2-4ac\ge0$라 하자. $|4ac|$가 $b^2$에 비해 작으면 $\sqrt D\approx b$이므로 다음 식의 왼쪽에서 소거가 생긴다.

$$
\frac{-b+\sqrt D}{2a}
=\frac{(-b+\sqrt D)(b+\sqrt D)}{2a(b+\sqrt D)}
=\frac{-2c}{b+\sqrt D}.
$$

이 경우 오른쪽 식은 비슷한 두 수의 뺄셈을 피한다. 연산 수가 적어 보이는 식만 보고 계산 안정성을 판단하기 어려운 예다. 강의는 소스에서 `float`와 `double`을 섞을 때도, 중간 결과가 `float` 변수로 먼저 저장되는지 또는 `double` 연산에 직접 들어가는지에 따라 이후 정밀도가 달라질 수 있다고 설명한다. 화면에만 표시된 비교표의 정확한 입력값과 소스 코드는 자막에서 확인되지 않아, 아래에는 전진 차분을 독립적으로 재현할 수 있는 예제를 실었다.

| 다시 볼 부분 | 영상 구간 |
| --- | --- |
| 전진 차분과 $x=1.2$ 예제 | [0:50](https://www.youtube.com/watch?v=_gFdU4w4m0k&t=50s), [2:34](https://www.youtube.com/watch?v=_gFdU4w4m0k&t=154s) |
| FP32와 FP64의 오차 비교 | [4:41](https://www.youtube.com/watch?v=_gFdU4w4m0k&t=281s), [7:14](https://www.youtube.com/watch?v=_gFdU4w4m0k&t=434s) |
| 이차방정식 근의 소거 오차 | [12:02](https://www.youtube.com/watch?v=_gFdU4w4m0k&t=722s) |
| `float`와 `double`의 중간 연산 | [23:11](https://www.youtube.com/watch?v=_gFdU4w4m0k&t=1391s) |

### CUDA C++ 실습 | 스레드별 전진 차분

각 CUDA 스레드가 하나의 $h$를 맡아 FP32와 FP64 계산을 수행한다. `--fmad=false`로 곱셈과 뺄셈이 결합되는 것을 막아 정밀도와 간격이 미치는 효과를 비교한다.

```cpp
#include <cuda_runtime.h>

#include <cstdio>
#include <cstdlib>
#include <cstring>

constexpr int sample_count = 5;

struct Row {
    double h;
    float forward32;
    double forward64;
};

void check(cudaError_t status)
{
    if (status != cudaSuccess) {
        std::fprintf(stderr, "%s\n", cudaGetErrorString(status));
        std::exit(EXIT_FAILURE);
    }
}

template <typename Real>
__host__ __device__ Real forward_difference(Real x, Real h)
{
    const Real shifted = x + h;
    return (shifted * shifted - x * x) / h;
}

__host__ __device__ Row measure(double h)
{
    return {h, forward_difference(1.2f, static_cast<float>(h)),
               forward_difference(1.2, h)};
}

__host__ __device__ double step_size(int i)
{
    constexpr double steps[sample_count] = {1e-2, 1e-4, 1e-6, 1e-8, 1e-12};
    return steps[i];
}

__global__ void evaluate_steps(Row* rows)
{
    const int i = threadIdx.x;
    if (i < sample_count) {
        rows[i] = measure(step_size(i));
    }
}

int main(int argc, char** argv)
{
    Row rows[sample_count];

    if (argc == 2 && std::strcmp(argv[1], "--cpu") == 0) {
        for (int i = 0; i < sample_count; ++i) {
            rows[i] = measure(step_size(i));
        }
    } else {
        Row* device_rows = nullptr;
        check(cudaMalloc(&device_rows, sizeof(rows)));
        evaluate_steps<<<1, 32>>>(device_rows);
        check(cudaGetLastError());
        check(cudaMemcpy(rows, device_rows, sizeof(rows), cudaMemcpyDeviceToHost));
        check(cudaFree(device_rows));
    }

    std::printf("h           FP32           FP64\n");
    for (const Row& row : rows) {
        std::printf("%.0e       % .8f    % .8f\n",
                    row.h, row.forward32, row.forward64);
    }
}
```

```bash
nvcc -std=c++17 --fmad=false floating_point.cu -o floating_point
./floating_point --cpu
./floating_point
```

빌드 후 `--cpu`로 같은 연산의 CPU 기준값을 확인했다.

| $h$ | FP32 | FP64 |
| --- | ---: | ---: |
| $10^{-2}$ | 2.41000652 | 2.41000000 |
| $10^{-4}$ | 2.40087509 | 2.40010000 |
| $10^{-6}$ | 2.38418579 | 2.40000100 |
| $10^{-8}$ | 0.00000000 | 2.40000000 |
| $10^{-12}$ | 0.00000000 | 2.40008013 |

$h=10^{-8}$일 때 FP32에서는 $1.2+h$가 $1.2$와 같은 값으로 반올림돼 차분의 분자가 0이 됐다. FP64도 $h=10^{-12}$에서는 오차가 다시 커졌다. 이 표는 CPU에서 확인한 결과이며, 이 환경에서는 CUDA 드라이버와 런타임 버전이 맞지 않아 GPU 실행을 검증하지 못했다.

## 최신 이론·기술 보충 | 연산의 반올림

같은 FP32 값을 저장해도 계산 결과는 연산을 어떻게 묶느냐에 따라 달라질 수 있다. NVIDIA의 CUDA 13.2 가이드에서는 곱셈과 덧셈을 하나로 수행하는 FMA가 결과를 한 번 반올림한다고 설명한다. 두 연산을 별도로 수행하면 각각 반올림하므로, CPU와 GPU의 수치 결과를 비교할 때는 자료형과 함께 FMA 사용 여부도 확인한다. [NVIDIA CUDA 13.2 Programming Guide — Fused Multiply-Add](https://docs.nvidia.com/cuda/archive/13.2.0/cuda-programming-guide/05-appendices/mathematical-functions.html#fused-multiply-add-fma)
