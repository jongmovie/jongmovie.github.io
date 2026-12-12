---
title: "병렬 컴퓨팅 소개 | 부분합과 CUDA 트리 리덕션"
date: 2026-12-13 02:29:45 +0900
categories: ["병렬 컴퓨팅 (CUDA)"]
course_title: "[Course] Multi-core Programming - (강의)멀티코어 프로그래밍"
course_unit: "[Winter school 2019] Week #1-2. Introduction to parallel computing (Part 1)"
tags: [병렬 컴퓨팅, CUDA, 부분합, 리덕션]
math: true
series_id: youtube-lecture-notes
series_index: 6
source_channel: "SPIN Lab"
source_playlist_id: "PLBrGAFAIyf5pp3QNigbh2hRU5EUD0crgI"
source_video_id: "si3B4mYVWrE"
source_video_url: "https://www.youtube.com/watch?v=si3B4mYVWrE"
---

정수 24개를 더할 때 작업자 8명이 각각 3개씩 맡으면 첫 단계는 동시에 수행할 수 있다. 최종 합을 얻으려면 여덟 개의 부분합을 다시 합쳐야 한다. SPIN Lab 강의는 부분합을 한 작업자가 모두 더하는 방법과 여러 작업자가 두 개씩 짝을 지어 더하는 방법을 비교한다. [원본 영상 「Introduction to parallel computing (Part 1)」](https://www.youtube.com/watch?v=si3B4mYVWrE)

## 왜 한 문제를 여러 작업자에게 나누는가

병렬 컴퓨팅은 하나의 문제에 여러 계산 자원을 함께 투입한다. 강의에서는 서로 다른 작업을 함께 진행하는 동시성도 함께 소개한다. 이 글의 합계 예제에서는 최종 답이 하나이고, 여러 작업자가 그 답을 구하는 데 필요한 일부를 맡는다.

빠른 응답이 필요하거나 더 상세한 입력을 다뤄야 할 때 계산량이 늘어난다. 강의는 기상 계산과 애니메이션 렌더링을 그 예로 든다. 하드웨어 측면에서는 클럭을 높이는 방법에 전력과 발열 제약이 생기면서, 여러 코어를 사용하는 방향이 중요해졌다. 그 자원을 활용하려면 프로그램에서 나눌 수 있는 작업과 합치는 방법을 함께 찾아야 한다.

## 부분합을 한곳에 모으는 경우와 트리로 합치는 경우

24개 입력을 8등분하면 작업자마다 3개 값을 0부터 누적한다. 이때 각각의 부분합은 독립적으로 계산할 수 있다.

- **한 작업자가 모으기.** 첫 번째 부분합을 시작값으로 삼고 나머지 7개를 차례대로 더한다. 의존 관계를 따라가면 각자의 누적 3회 뒤에 직렬 덧셈 7회가 이어진다.
- **트리로 합치기.** 같은 단계에서 서로 겹치지 않는 부분합을 짝지어 더한다. 남는 값의 수는 $8 \to 4 \to 2 \to 1$이다. 마지막 합까지 필요한 결합 단계가 3단계이다.

두 방식 모두 부분합을 합치는 데 총 7번을 더한다. 트리 방식에서는 서로 독립적인 덧셈을 동시에 처리한다. 강의의 단계 계산은 의존 관계를 보는 예시이며, 실제 실행 시간에는 작업 배치·메모리 접근·동기화 비용도 들어간다.

## 보충 실습 | CUDA C++로 합계 계산하기

강의의 계산 순서를 CUDA C++로 구현한다. 한 블록에 스레드 8개를 띄우고, 각 스레드는 자신이 맡은 연속된 세 값을 더한다. 부분합을 공유 메모리에 저장한 뒤, 각 단계가 끝날 때 모든 스레드가 일치하는 지점에서 `__syncthreads()`를 호출한다. 마지막에는 스레드 0이 최종 합계를 기록한다. 이 예제의 커널은 한 블록에서 최대 24개 정수를 처리하도록 작성했다.

```bash
nvcc -std=c++17 parallel_sum.cu -o parallel_sum
./parallel_sum
```

```cpp
#include <cuda_runtime.h>

#include <cstdlib>
#include <iostream>
#include <numeric>
#include <vector>

constexpr int workers = 8;
constexpr int items_per_worker = 3;

void check(cudaError_t status, const char* operation) {
    if (status != cudaSuccess) {
        std::cerr << operation << ": " << cudaGetErrorString(status) << '\n';
        std::exit(EXIT_FAILURE);
    }
}

__global__ void reduce_sum(const int* input, int n, int* result) {
    __shared__ int partial[workers];

    const int tid = threadIdx.x;
    int local_sum = 0;
    for (int j = 0; j < items_per_worker; ++j) {
        const int i = tid * items_per_worker + j;
        if (i < n) local_sum += input[i];
    }

    partial[tid] = local_sum;
    __syncthreads();

    for (int stride = workers / 2; stride > 0; stride /= 2) {
        if (tid < stride) partial[tid] += partial[tid + stride];
        __syncthreads();
    }

    if (tid == 0) *result = partial[0];
}

int main() {
    constexpr int n = workers * items_per_worker;
    std::vector<int> input(n);
    std::iota(input.begin(), input.end(), 1);

    int* device_input = nullptr;
    int* device_result = nullptr;
    const auto input_bytes = input.size() * sizeof(int);

    check(cudaMalloc(&device_input, input_bytes), "allocate input");
    check(cudaMalloc(&device_result, sizeof(int)), "allocate output");
    check(cudaMemcpy(device_input, input.data(), input_bytes, cudaMemcpyHostToDevice),
          "copy input to device");

    reduce_sum<<<1, workers>>>(device_input, n, device_result);
    check(cudaGetLastError(), "launch reduce_sum");
    check(cudaDeviceSynchronize(), "execute reduce_sum");

    int gpu_sum = 0;
    check(cudaMemcpy(&gpu_sum, device_result, sizeof(int), cudaMemcpyDeviceToHost),
          "copy result to host");
    check(cudaFree(device_input), "free input");
    check(cudaFree(device_result), "free output");

    const int cpu_sum = std::accumulate(input.begin(), input.end(), 0);
    std::cout << "GPU sum = " << gpu_sum << '\n';
    std::cout << "CPU sum = " << cpu_sum << '\n';
    return gpu_sum == cpu_sum ? EXIT_SUCCESS : EXIT_FAILURE;
}
```

입력은 $1,2,\ldots,24$이므로 GPU와 CPU의 합계는 모두 $24 \times 25 / 2=300$으로 예상된다. `nvcc` 빌드와 CPU 기준값 300을 확인했다. 이 환경에서는 GPU 드라이버가 CUDA 런타임 버전과 맞지 않아 커널 실행을 확인하지 못했다.

| 영상에서 다시 볼 부분 | 시간 |
| --- | --- |
| 병렬 처리의 정의와 동시성 | [0:36](https://www.youtube.com/watch?v=si3B4mYVWrE&t=36s), [1:44](https://www.youtube.com/watch?v=si3B4mYVWrE&t=104s) |
| 사용자 요구와 하드웨어의 변화 | [2:51](https://www.youtube.com/watch?v=si3B4mYVWrE&t=171s), [7:25](https://www.youtube.com/watch?v=si3B4mYVWrE&t=445s) |
| 배열 합계와 부분합 | [13:02](https://www.youtube.com/watch?v=si3B4mYVWrE&t=782s) |
| 단계별 트리 결합 | [18:07](https://www.youtube.com/watch?v=si3B4mYVWrE&t=1087s) |
