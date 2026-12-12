---
title: "1단원"
date: 2026-12-13 02:10:00 +0900
categories: ["병렬 컴퓨팅 (CUDA)"]
course_title: "수치컴퓨팅및 GPU프로그래밍"
course_unit: "1단원"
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

이 글은 서강대학교 CSEG437 「수치컴퓨팅 및 GPU 프로그래밍」의 1단원 네 강의를 순서대로 정리한 것이다. 과목 소개에서 시작해 수치컴퓨팅이 필요한 이유, GPU가 병렬 계산에 쓰이는 이유, 부동소수점 연산에서 실제로 생기는 문제를 차례로 살펴본다. [원본 재생목록](https://www.youtube.com/playlist?list=PLZtMMLWNjLqlTFGHsPDmLG2XgoV1iBJ6L)

## 1-1. 과목 소개

[원본 영상 「Introduction to CSEG437」](https://www.youtube.com/watch?v=A9plk9Uw3p4)

### 과목의 구성과 목표

이 과목은 학부·대학원 연계 과목이다. 수치컴퓨팅과 GPU 프로그래밍은 각각 한 학기에 다뤄도 분량이 많은 주제라, 강의에서는 두 분야에서 어떤 문제를 만나는지 이해하는 데 초점을 둔다. 수치해석의 수학적 방법을 컴퓨터공학의 프로그래밍 문제와 연결하고, GPU의 구조와 사용 방법을 응용 프로그램 개발자의 관점에서 살펴본다. 강의에서 예고한 두 주제의 비중은 대략 절반씩이며, 실제 진도와 수강생의 이해도에 따라 조정할 수 있다고 안내한다. [과목 목표 1:40](https://www.youtube.com/watch?v=A9plk9Uw3p4&t=100s) · [주제 비중 14:56](https://www.youtube.com/watch?v=A9plk9Uw3p4&t=896s)

### 연속 공간과 유한한 컴퓨터 표현

정수 열 개를 크기 순으로 정렬하는 문제와 공간 속 위치나 시간에 따라 변하는 현상을 계산하는 문제는 출발점이 다르다. 후자를 모델링할 때는 연속적인 공간과 시간을 실수로 표현한다. 그러나 컴퓨터는 유한한 비트로 값을 저장한다. 그래서 강의에서 예로 든 10진수 $0.2$도 일반적인 이진 부동소수점에 정확히 담을 수 없다. 연속 문제를 수치적으로 푸는 일에는 문제에 적합한 알고리즘을 고르는 일과, 유한 정밀도에서도 그 알고리즘을 안정적이고 빠르게 구현하는 일이 함께 들어간다. [연속 공간 4:49](https://www.youtube.com/watch?v=A9plk9Uw3p4&t=289s) · [0.2와 알고리즘 선택 7:20](https://www.youtube.com/watch?v=A9plk9Uw3p4&t=440s)

### GPU와 OpenCL의 역할

일기예보를 예로 들면 연속적인 물리 현상을 모델링하고 대량의 수치 계산을 해야 한다. 그중 동시에 수행할 수 있는 계산에 병렬 프로세서인 GPU를 활용할 수 있다. 수업에서 선택한 실습 API는 **OpenCL**이다. 강의는 NVIDIA GPU에 맞춰 설계된 CUDA와, 지원 구현이 있는 여러 업체의 CPU·GPU 등 이기종 장치를 대상으로 하는 OpenCL의 지향점을 비교한다. OpenGL·DirectX·Metal 같은 그래픽스 인터페이스도 셰이더를 통해 GPU에서 계산을 실행할 수 있다는 점을 소개한다. [일기예보 10:05](https://www.youtube.com/watch?v=A9plk9Uw3p4&t=605s) · [OpenCL과 CUDA 11:17](https://www.youtube.com/watch?v=A9plk9Uw3p4&t=677s) · [그래픽스 API 14:07](https://www.youtube.com/watch?v=A9plk9Uw3p4&t=847s)

### 선수 지식, 당시 운영 방식과 자료

대학 미적분·선형대수·응용수학 수준의 지식과 C/C++ 프로그래밍 경험을 수강 배경으로 든다. 관련 소프트웨어 실습 경험은 도움이 되지만 필수로 안내하지는 않는다. 당시에는 온라인 강의를 기본으로 하고 중간·기말고사를 대면으로 치를 계획이었다. 강의에서 제시한 배점은 중간·기말 각각 30%, 프로그래밍 숙제 25%, 과제물 10%, 참여도 5%이며 변경될 수 있다고 안내한다.

수치컴퓨팅에서는 선형방정식과 행렬, 미분방정식을 예고한다. 시간이 허락하면 최적화와 최소제곱 근사 등도 다룬다. 강의 자료는 한 권의 교재 순서를 그대로 따르지 않으므로 필요한 주제는 수치해석 교재를 함께 읽도록 권한다. OpenCL은 Khronos Group의 규격·레퍼런스 문서를 찾아보도록 안내한다. 이 수업은 당시 **OpenCL 1.2를 실습 기준**으로 삼고, 2.0 교재를 참고할 때는 두 버전의 차이를 구별하라고 설명한다. [선수 지식과 운영 17:48](https://www.youtube.com/watch?v=A9plk9Uw3p4&t=1068s) · [강의 주제와 교재 20:07](https://www.youtube.com/watch?v=A9plk9Uw3p4&t=1207s) · [OpenCL 버전 24:16](https://www.youtube.com/watch?v=A9plk9Uw3p4&t=1456s)

## 1-2. 수치컴퓨팅과 GPU 컴퓨팅 소개 (1)

[원본 영상 「Introduction to Numerical and GPU Computing (1)」](https://www.youtube.com/watch?v=OPW2or7YHw4)

### 수학적 모델부터 프로그램 구현까지

강의는 사람을 식별번호에 따라 정렬하는 이산 문제와 실수로 현상을 나타내는 연속 문제를 비교한다. 이어 소수점의 위치가 고정된 표현과, 지수에 따라 위치가 바뀌는 부동소수점 표현의 차이를 설명한다. 정수형을 사용할 때는 소수점이 맨 오른쪽에 있다고 생각할 수 있다. 부동소수점에서는 더 넓은 크기의 값을 표현할 수 있지만, 연속적인 값을 근사해서 저장하므로 정확히 표현되지 않는 실수가 생긴다.

자연과학에서는 수학으로 현상을 표현하고, 응용수학에서는 그 모델을 수치적으로 푸는 알고리즘을 만든다. 프로그램을 작성할 때는 표현 가능한 자료형을 써서 알고리즘을 안정적이고 효율적으로 실행하는 방법을 결정한다. 계산량이 큰 문제에서는 코드를 최적화하고 병렬 처리할 부분을 찾는다. 강의는 해당 과목에서 그 병렬 처리를 GPU와 OpenCL을 통해 살펴본다는 점을 다시 짚는다. [고정소수점과 부동소수점 2:08](https://www.youtube.com/watch?v=OPW2or7YHw4&t=128s) · [수학과 구현 4:10](https://www.youtube.com/watch?v=OPW2or7YHw4&t=250s) · [병렬 처리 8:53](https://www.youtube.com/watch?v=OPW2or7YHw4&t=533s)

### 표현 오차, 반복 절삭, 형 변환

강의는 세 사례를 순서대로 든다.

1. 걸프전 당시의 시스템 사례에서는 시간 단위를 근사 표현한 오차가 누적돼 신뢰성 문제가 생겼다. 단일 변환의 상대오차가 작아도 장시간 운영 결과에는 큰 차이가 생길 수 있다는 설명이다.
2. 밴쿠버 증권거래소 지수 사례에서는 갱신할 때마다 소수점 아래 일부를 버렸다. 절삭이 매번 같은 방향으로 작용했기 때문에, 반복 계산 뒤에는 지수가 크게 낮아졌다. 한 번의 차이뿐 아니라 계산을 반복하는 횟수와 오차 방향을 살펴봐야 한다.
3. 아리안 5 발사 실패 사례에서는 64비트 부동소수점 값을 16비트 정수로 바꾸는 중 표현 범위를 초과했다. 값을 저장할 때의 유효 자릿수와, 다른 자료형으로 변환할 때 허용되는 범위는 각각 따져야 한다.

[시간 표현 오류 9:45](https://www.youtube.com/watch?v=OPW2or7YHw4&t=585s) · [지수 절삭 18:27](https://www.youtube.com/watch?v=OPW2or7YHw4&t=1107s) · [형 변환 20:31](https://www.youtube.com/watch?v=OPW2or7YHw4&t=1231s)

### 강의에서 든 응용 문제

GPS는 위성 관측을 이용해 위치와 관련된 비선형 식을 푸는 문제로 소개한다. 영화의 유체 효과에서는 물의 속도나 움직임을 방정식으로 모델링하고, 나비에–스토크스 방정식의 수치해를 영상 효과에 활용한다. 강의자는 수치 모델을 직접 구현하며 다른 분야의 개념과 알고리즘을 이해했던 경험도 설명한다. 이어 자율주행 경로 계획을 제약이 있는 최적화 문제로, 차량 동작을 물리 모델의 응용으로 든다. 데이터 분석에서는 행렬 연산과 차원 축소가 데이터의 특징을 탐색하는 데 쓰인다고 설명한다. [GPS 23:28](https://www.youtube.com/watch?v=OPW2or7YHw4&t=1408s) · [유체 효과 25:15](https://www.youtube.com/watch?v=OPW2or7YHw4&t=1515s) · [경로 계획 33:52](https://www.youtube.com/watch?v=OPW2or7YHw4&t=2032s) · [행렬과 차원 축소 37:50](https://www.youtube.com/watch?v=OPW2or7YHw4&t=2270s)

## 1-3. 수치컴퓨팅과 GPU 컴퓨팅 소개 (2)

[원본 영상 「Introduction to Numerical and GPU Computing (2)」](https://www.youtube.com/watch?v=V3I4KgaNoPk)

### 연산 비용과 고정소수점 근사

더하기·곱하기·나누기의 비용은 연산 종류와 프로세서에 따라 다르다. 부동소수점 유닛이 있는 고성능 CPU의 특성을 그 유닛이 없는 임베디드 프로세서에 그대로 적용할 수는 없다. 강의 예제에서는 구형 ARM 프로세서에서 로그를 구하기 위해 32비트 부호 있는 정수에 소수 비트 26개를 두는 고정소수점 표현을 사용한다. 저장된 정수 $n$이 $n2^{-26}$을 나타내는 방식이다. 입력을 분해하고 일부는 미리 계산한 표로, 나머지는 테일러 급수 근사로 평가한다. 또 배열 인덱싱과 포인터 연산처럼 소스 코드가 달라질 때 실행 비용의 차이도 대상 기기에 따라 달라질 수 있다고 설명한다. [프로세서별 연산 비용 1:37](https://www.youtube.com/watch?v=V3I4KgaNoPk&t=97s) · [고정소수점 로그 4:08](https://www.youtube.com/watch?v=V3I4KgaNoPk&t=248s) · [코드 최적화 8:41](https://www.youtube.com/watch?v=V3I4KgaNoPk&t=521s)

### 렌더링 파이프라인과 데이터 병렬성

GPU는 그래픽스 처리에서 출발했다. 그래픽스 예제에서는 장면의 꼭짓점을 가상 카메라 기준으로 변환하고, 삼각형을 화면의 픽셀 후보로 바꾸는 래스터화가 진행된 뒤, 각 조각의 색을 계산한다. 같은 단계의 서로 다른 꼭짓점이나 조각에 같은 종류의 계산을 적용할 수 있으므로 데이터 병렬성이 생긴다. 강의는 이 패턴을 SIMD 관점에서 소개하고, 여러 작업이 서로 다른 파이프라인 단계를 동시에 지나가는 처리 방식도 함께 설명한다. 한 단계에 데이터가 많이 몰리는 렌더링 작업이 GPU 발전의 중요한 배경이 된다. [GPGPU 도입 12:00](https://www.youtube.com/watch?v=V3I4KgaNoPk&t=720s) · [꼭짓점 변환과 SIMD 17:16](https://www.youtube.com/watch?v=V3I4KgaNoPk&t=1036s) · [래스터화와 픽셀 처리 24:15](https://www.youtube.com/watch?v=V3I4KgaNoPk&t=1455s)

### 메모리 접근, 통합 셰이더와 이론 처리량

메모리에서 값을 한 번 가져와 여러 연산에 활용하는 작업과, 계산보다 데이터 이동이 많은 작업은 병목이 다르다. 강의는 서로 독립적으로 같은 커널을 실행할 수 있고 읽어 온 값당 연산량이 많은 작업을 GPU에 적합한 예로 든다. 초기 GPU에서는 꼭짓점과 픽셀을 처리하는 연산기가 분리돼 있었고, 통합 셰이더 구조에서는 비슷한 실행 자원을 여러 그래픽스 단계에 나눠 쓸 수 있게 됐다. 이렇게 발전한 연산 자원을 범용 수치 계산에도 활용할 수 있다는 것이 GPGPU의 배경이다. [메모리 접근과 계산량 30:19](https://www.youtube.com/watch?v=V3I4KgaNoPk&t=1819s) · [통합 셰이더 36:30](https://www.youtube.com/watch?v=V3I4KgaNoPk&t=2190s)

범용 계산에서는 초당 부동소수점 연산 수인 FLOP/s로 성능을 표현한다. 강의의 GTX 1080 Ti 예에서는 3584개의 연산 코어, 1480 MHz의 기본 클럭과 클럭당 곱셈·덧셈 두 연산이라는 가정으로 이론값을 계산한다.

$$
3584\times(1480\times10^6)\times 2
= 1.060864\times 10^{13}\ \mathrm{FLOP/s}
\approx 10.61\ \mathrm{TFLOP/s}.
$$

이 값은 코어가 그 연산을 지속해서 처리한다는 가정의 최고 처리량이다. 실제 프로그램은 메모리 접근 방식과 연산 구성에 따라 처리량이 달라진다. 강의 후반에는 당시의 GPU와 과거 슈퍼컴퓨터 사례를 들어 연산 장치가 어떻게 발전했는지 설명하고, OpenGL·Vulkan·Metal·DirectX의 그래픽스 계열 환경과 CUDA·OpenCL의 범용 계산 환경을 비교한다. [GTX 1080 Ti 예와 계산 42:00](https://www.youtube.com/watch?v=V3I4KgaNoPk&t=2520s) · [연산 수의 계산 43:44](https://www.youtube.com/watch?v=V3I4KgaNoPk&t=2624s) · [프로그래밍 인터페이스 49:42](https://www.youtube.com/watch?v=V3I4KgaNoPk&t=2982s)

## 1-4. 부동소수점 수치컴퓨팅 예제 (1)

[원본 영상 「Examples of Numerical Computing Using Floating-Point Numbers (1)」](https://www.youtube.com/watch?v=_gFdU4w4m0k)

### 전진 차분에서 간격을 줄여 본 결과

도함수는 차분 몫의 $h\to0$ 극한으로 정의된다. 컴퓨터에서는 극한 자체 대신 유한한 $h$에서 값을 계산한다. 강의는 $f(x)=x^2$, $x=1.2$로 정해 정확한 도함수 $2.4$와 비교한다. $h=1$에서 출발해 매번 절반으로 줄이는 실험이다. 실수 산술의 차분 몫은 다음과 같이 전개된다.

$$
\frac{f(x+h)-f(x)}{h}
= \frac{x^2+2xh+h^2-x^2}{h}
= 2x+h.
$$

이 식에서 실제 도함수와 차분의 차이는 $h$다. 그러나 프로그램에서 분자부터 계산하면, $h$가 작아질수록 두 값 $f(x+h)$와 $f(x)$가 가까워져 유효 자릿수가 소거된다. 더 작아지면 $x+h$와 $x$가 같은 부동소수점 값으로 반올림돼 분자가 0이 된다. 강의 결과는 단정밀도에서 처음에는 $2.4$에 가까워지다가 흔들리고 결국 0이 되는 구간을 보여 준다. 배정밀도에서는 더 작은 간격까지 버티지만 결국 같은 문제가 드러난다. 출력 자릿수를 늘리는 것만으로 연산에서 잃은 정밀도를 복구할 수는 없다. [정의와 예제 0:50](https://www.youtube.com/watch?v=_gFdU4w4m0k&t=50s) · [간격을 절반으로 줄이기 3:16](https://www.youtube.com/watch?v=_gFdU4w4m0k&t=196s) · [결과와 정밀도 4:41](https://www.youtube.com/watch?v=_gFdU4w4m0k&t=281s) · [배정밀도 6:57](https://www.youtube.com/watch?v=_gFdU4w4m0k&t=417s)

### 같은 식의 두 구현과 이차방정식 근

이어 강의는 작은 매개변수가 들어간 등식의 양변을 계산하는 비교를 보여 준다. 매개변수가 0에 가까워질수록 양변 중 가까운 두 값을 빼는 쪽의 오차가 더 커질 수 있다. 당시 두 프로세서에서 관찰된 결과 양상도 비교한다. 화면의 비교표와 식의 모든 계수는 자막만으로 읽을 수 없어, 확인 가능한 비교의 취지를 적었다. [같은 식의 계산 비교 8:43](https://www.youtube.com/watch?v=_gFdU4w4m0k&t=523s) · [프로세서별 결과 11:28](https://www.youtube.com/watch?v=_gFdU4w4m0k&t=688s)

이차방정식 $ax^2+bx+c=0$의 예에서는 $a\ne0$, $b>0$, 판별식 $D=b^2-4ac\ge0$로 놓고, $|4ac|$가 $b^2$에 비해 작아 $\sqrt D$가 $b$에 가까워지는 경우를 본다. 근의 공식 중 $-b+\sqrt D$를 직접 계산하는 쪽은 소거 오차가 생길 수 있다. 분자·분모에 $b+\sqrt D$를 곱하면 다음과 같이 정리된다.

$$
\frac{-b+\sqrt D}{2a}
= \frac{(-b+\sqrt D)(b+\sqrt D)}{2a(b+\sqrt D)}
= \frac{D-b^2}{2a(b+\sqrt D)}
= \frac{-2c}{b+\sqrt D}.
$$

오른쪽 식은 이 조건에서 비슷한 두 수를 직접 빼지 않는다. 연산 횟수와 수치 안정성을 따로 평가해야 하는 이유다. [이차방정식 12:02](https://www.youtube.com/watch?v=_gFdU4w4m0k&t=722s) · [소거가 커지는 조건 13:10](https://www.youtube.com/watch?v=_gFdU4w4m0k&t=790s)

### 중간값의 실제 자료형

강의는 배정밀도 계산을 기준으로 놓고, 두 식을 각각 두 방식으로 구현한 네 결과를 비교한다. 같은 식이어도 제곱근의 배정밀도 반환값을 먼저 `float` 변수에 저장하면 반올림이 먼저 일어난다. 그 반환값을 후속 산술식에 직접 쓰면, 함께 쓰이는 `float` 피연산자가 `double`로 변환되어 그 연산이 배정밀도로 수행될 수 있다. 선언된 저장 변수의 형과 식의 중간 계산 형을 따로 추적해야 한다. [구현별 비교 14:40](https://www.youtube.com/watch?v=_gFdU4w4m0k&t=880s) · [제곱근 반환값과 형 변환 23:11](https://www.youtube.com/watch?v=_gFdU4w4m0k&t=1391s)

## CUDA C++ 실습

1-4 강의의 전진 차분을 CUDA C++로 옮겼다. $h_k=2^{-k}$를 쓰므로 강의와 같이 $h_0=1$에서 시작해 매 단계 절반으로 줄인다. CUDA에서는 스레드 하나가 $k$ 하나를 맡아 FP32와 FP64 결과를 계산한다. `--fmad=false`는 이 예제에서 곱셈과 뺄셈이 한 연산으로 결합되는 것을 피하기 위한 컴파일 옵션이다.

```cpp
#include <cuda_runtime.h>

#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <cstring>

constexpr int steps = 61;
constexpr int threads_per_block = 32;

struct Measurement {
    double h;
    float fp32;
    double fp64;
};

void check(cudaError_t result)
{
    if (result != cudaSuccess) {
        std::fprintf(stderr, "%s\n", cudaGetErrorString(result));
        std::exit(EXIT_FAILURE);
    }
}

template <typename T>
__host__ __device__ T forward_difference(T x, T h)
{
    const T shifted = x + h;
    return (shifted * shifted - x * x) / h;
}

__host__ __device__ Measurement measure(int k)
{
    const double h = ::ldexp(1.0, -k);
    return {h, forward_difference(1.2f, static_cast<float>(h)),
               forward_difference(1.2, h)};
}

__global__ void evaluate(Measurement* results)
{
    const int k = blockIdx.x * blockDim.x + threadIdx.x;
    if (k < steps) {
        results[k] = measure(k);
    }
}

int main(int argc, char** argv)
{
    Measurement results[steps];

    if (argc == 2 && std::strcmp(argv[1], "--cpu") == 0) {
        for (int k = 0; k < steps; ++k) {
            results[k] = measure(k);
        }
    } else {
        Measurement* device_results = nullptr;
        check(cudaMalloc(&device_results, sizeof(results)));
        const int blocks = (steps + threads_per_block - 1) / threads_per_block;
        evaluate<<<blocks, threads_per_block>>>(device_results);
        check(cudaGetLastError());
        check(cudaMemcpy(results, device_results, sizeof(results), cudaMemcpyDeviceToHost));
        check(cudaFree(device_results));
    }

    std::printf(" k           h           FP32            FP64\n");
    for (int k = 0; k < steps; ++k) {
        const Measurement& row = results[k];
        std::printf("%2d  %12.5e  % .9f  % .9f\n",
                    k, row.h, row.fp32, row.fp64);
    }
}
```

```bash
nvcc -std=c++17 --fmad=false forward_difference.cu -o forward_difference
./forward_difference --cpu
./forward_difference
```

빌드 후 CPU 경로에서 확인한 값 일부를 표에 담았다. 정확한 도함수는 $2.4$다.

| $k$ | $h=2^{-k}$ | FP32 | FP64 |
| ---: | ---: | ---: | ---: |
| 0 | `1.00000e+00` | 3.400000095 | 3.400000000 |
| 8 | `3.90625e-03` | 2.403930664 | 2.403906250 |
| 16 | `1.52588e-05` | 2.406250000 | 2.400015259 |
| 24 | `5.96046e-08` | 0.000000000 | 2.400000058 |
| 40 | `9.09495e-13` | 0.000000000 | 2.399902344 |
| 52 | `2.22045e-16` | 0.000000000 | 2.000000000 |
| 56 | `1.38778e-17` | 0.000000000 | 0.000000000 |

단정밀도는 $k=24$에서 이미 0이 됐고, 배정밀도도 $k=52$에서 오차가 커져 $k=56$에서는 0이 됐다. GPU 실행은 이 환경의 CUDA 드라이버와 런타임 버전 차이로 확인하지 못했다.

## 최신 이론·기술 보충

현행 CUDA 문서는 곱셈과 덧셈을 결합한 FMA가 결과를 한 번만 반올림한다고 설명한다. 별도의 곱셈과 덧셈은 두 번 반올림하므로, CPU와 GPU의 값을 비교할 때는 자료형뿐 아니라 FMA 결합 여부도 확인해야 한다. 위 실습은 이 변수를 고정해 전진 차분 간격과 표현 정밀도의 영향을 보여 준다. [NVIDIA CUDA 13.2 Programming Guide — Fused Multiply-Add](https://docs.nvidia.com/cuda/archive/13.2.0/cuda-programming-guide/05-appendices/mathematical-functions.html#fused-multiply-add-fma)
