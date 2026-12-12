---
title: "CUDA 병렬 컴퓨팅 01 | 호스트와 디바이스 사이의 데이터 흐름"
date: 2026-12-13 00:54:00 +0900
categories: ["CUDA 병렬 컴퓨팅"]
tags: [CUDA, 호스트와 디바이스, 커널, "CUDA C++"]
math: true
series_id: cuda-parallel-computing
series_index: 1
source_chapter: "3장 CUDA 프로그램의 기본 흐름"
source_section: "3.1 CUDA 프로그램의 구조 및 흐름"
source_pdf_start: 1
source_pdf_end: 1
---

벡터의 합을 GPU에서 계산하려면 먼저 두 입력 벡터를 GPU가 읽을 수 있는 위치에 준비해야 한다. 결과를 CPU에서 사용하려면 계산이 끝난 뒤 다시 읽어 와야 한다. 이 글에서는 메모리 복사와 커널 실행이 어떤 순서로 이어지는지 길이가 1,000인 두 벡터를 더하면서 살펴본다.

## 호스트 코드와 디바이스 코드

CPU에서 실행되는 호스트 코드는 입력을 만들고 메모리를 준비하고 커널을 호출한다. 커널은 GPU의 여러 스레드에서 실행되는 함수이다. 여기서는 호스트 메모리와 디바이스 메모리 사이에 데이터를 명시적으로 복사하는 방식을 사용한다.

1. **입력을 보낸다.** 호스트 배열 $a,b$를 각각 디바이스 배열로 복사하고 결과를 쓸 디바이스 배열을 준비한다.
2. **커널을 실행한다.** 각 스레드는 자신이 맡은 인덱스 $i$에 대해 $c_i=a_i+b_i$를 계산해 디바이스에 기록한다.
3. **결과를 가져온다.** 디바이스의 결과 배열을 호스트로 복사한 뒤 CPU에서 계산한 값과 비교한다.

원소가 서로 독립적이므로 스레드끼리 중간 결과를 기다릴 필요가 없다. 한 원소에 하나의 스레드를 배정하는 이유이다.

## 배열 인덱스 계산

블록당 스레드 수를 $L$, 블록 번호를 $b$, 블록 안의 스레드 번호를 $\ell$이라 하자. 블록 $b$ 앞에는 각각 $L$개씩, 총 $bL$개의 스레드가 있다. 따라서 전체 배열에서 담당하는 인덱스는

$$
i=bL+\ell,\qquad 0\le \ell<L
$$

로 계산한다. 반대로 임의의 인덱스 $i$를 $L$로 나누면 몫 $b$와 나머지 $\ell$이 유일하게 정해지므로, 유효한 원소마다 담당 스레드가 하나씩 있다.

길이 $N$인 배열을 모두 처리하려면 $G=\lceil N/L\rceil$개의 블록이 필요하다. $N=1000$, $L=128$이면 $G=8$이고 전체 스레드는 1,024개이다. 배열 인덱스는 0부터 999까지이므로, 인덱스가 1,000 이상인 24개 스레드는 메모리를 읽거나 쓰지 않고 종료해야 한다.

## CUDA C++로 실행하기

호스트 배열은 `std::vector<float>`로 만들고, 디바이스 배열은 `cudaMalloc`으로 할당한다. 각 배열의 크기는 원소 수에 `sizeof(float)`를 곱한 바이트 수이다. `cudaMemcpy`의 마지막 인자로 복사 방향을 지정한다. 입력 두 개는 `cudaMemcpyHostToDevice`로 복사하고 결과는 `cudaMemcpyDeviceToHost`로 가져온다.

다음 코드를 `vector_add.cu`로 저장한다. 빌드에는 NVIDIA CUDA Toolkit이 필요하고, 실행에는 호환 NVIDIA GPU와 드라이버가 필요하다.

```bash
nvcc -std=c++17 vector_add.cu -o vector_add
./vector_add
```

```cpp
#include <cuda_runtime.h>

#include <cstddef>
#include <exception>
#include <iostream>
#include <memory>
#include <stdexcept>
#include <string>
#include <vector>

void check_cuda(cudaError_t status, const char* operation) {
    if (status != cudaSuccess) {
        throw std::runtime_error(
            std::string(operation) + ": " + cudaGetErrorString(status)
        );
    }
}

struct DeviceDeleter {
    void operator()(float* ptr) const noexcept {
        cudaFree(ptr);
    }
};

using DeviceBuffer = std::unique_ptr<float, DeviceDeleter>;

DeviceBuffer allocate_device_buffer(std::size_t bytes) {
    void* ptr = nullptr;
    check_cuda(cudaMalloc(&ptr, bytes), "cudaMalloc");
    return DeviceBuffer(static_cast<float*>(ptr));
}

__global__ void add_vectors(const float* a, const float* b, float* result, int n) {
    const int i = blockIdx.x * blockDim.x + threadIdx.x;
    if (i < n) {
        result[i] = a[i] + b[i];
    }
}

int main() {
    try {
        constexpr int n = 1'000;
        constexpr int threads_per_block = 128;
        constexpr int blocks = (n + threads_per_block - 1) / threads_per_block;
        constexpr std::size_t bytes = n * sizeof(float);

        std::vector<float> a(n), b(n), result(n);
        for (int i = 0; i < n; ++i) {
            a[i] = static_cast<float>(i);
            b[i] = 2.0f * a[i] + 1.0f;
        }

        auto device_a = allocate_device_buffer(bytes);
        auto device_b = allocate_device_buffer(bytes);
        auto device_result = allocate_device_buffer(bytes);

        check_cuda(cudaMemcpy(device_a.get(), a.data(), bytes, cudaMemcpyHostToDevice),
                   "copy a to device");
        check_cuda(cudaMemcpy(device_b.get(), b.data(), bytes, cudaMemcpyHostToDevice),
                   "copy b to device");

        add_vectors<<<blocks, threads_per_block>>>(
            device_a.get(), device_b.get(), device_result.get(), n
        );
        check_cuda(cudaGetLastError(), "launch add_vectors");
        check_cuda(cudaDeviceSynchronize(), "execute add_vectors");

        check_cuda(cudaMemcpy(result.data(), device_result.get(), bytes, cudaMemcpyDeviceToHost),
                   "copy result to host");

        for (int i = 0; i < n; ++i) {
            if (result[i] != a[i] + b[i]) {
                throw std::runtime_error("Result mismatch at index " + std::to_string(i));
            }
        }

        std::cout << "Blocks = " << blocks
                  << ", launched threads = " << blocks * threads_per_block << '\n';
        std::cout << "First = " << result.front()
                  << ", last = " << result.back() << '\n';
    } catch (const std::exception& error) {
        std::cerr << error.what() << '\n';
        return 1;
    }
}
```

`__global__`로 선언한 함수는 호스트 코드에서 `<<<blocks, threads_per_block>>>` 문법으로 실행한다. 커널 안의 `blockIdx.x * blockDim.x + threadIdx.x`는 위에서 구한 전역 인덱스 식이다. `i < n`인 경우에만 배열에 접근하므로 입력 범위를 벗어난 24개 스레드는 아무 원소도 읽거나 쓰지 않는다.

커널 실행 요청이 반환된 시점에 GPU 계산은 진행 중일 수 있다. `cudaGetLastError()`로 실행 요청의 오류를 확인하고, `cudaDeviceSynchronize()`로 계산 완료를 기다리며 실행 중 오류를 확인한다. 결과를 호스트로 가져온 다음 모든 원소를 CPU 계산값과 비교한다. 디바이스 포인터를 관리하는 `std::unique_ptr`는 스코프가 끝나면 `cudaFree`를 호출한다.

예제에서 $a_i=i$, $b_i=2i+1$이므로 $c_i=3i+1$이다. 예상 출력은 다음과 같다.

```text
Blocks = 8, launched threads = 1024
First = 1, last = 2998
```

**자료 범위** · 《3장(수정본)》 PDF 1쪽, 3.1 「CUDA 프로그램의 구조 및 흐름」. 벡터 합과 CUDA C++ 코드는 데이터 흐름을 확인하기 위한 예제이다.
