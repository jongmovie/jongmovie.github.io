---
title: "5. 스레드 레이아웃과 인덱싱"
date: 2026-12-17 11:59:25 +0900
categories: ["병렬 컴퓨팅 (CUDA)"]
course_title: "CUDA 병렬 컴퓨팅"
course_path: ["5. 스레드 레이아웃과 인덱싱"]
tags: [CUDA, 스레드 인덱싱, 경계 검사, 벡터 합, "C++"]
series_id: cuda-parallel-computing
series_index: 10
source_chapter: "5. 스레드 레이아웃과 인덱싱"
source_section: "5. 스레드 레이아웃과 인덱싱"
source_pdf_start: 19
source_pdf_end: 21
---

CUDA에서 스레드 레이아웃은 그리드와 블록의 크기에 따라 결정된다. 그리고 블록 크기를 결정할 때는 커널의 성능 특성과 GPU 자원의 제한을 고려해야 한다. 이때, 블록 및 그리드 크기와 레지스터나 공유 메모리 크기 등도 제한이 있는 자원에 속한다. 이러한 제한을 이해하고 있으면 더 효율적인 커널이 구현 가능하다.

이제 1,024보다 큰 벡터의 합을 구하는 문제로 돌아가보자. 한 블록 내 최대 스레드 수는 1,024로 이보다 큰 벡터를 처리하려면 여러 블록이 필요하다. 하나의 1차원 블록을 사용하는 경우는 각 스레드는 자신이 담당하는 원소에 접근하게 된다.

만약, 블록이 여러 개인 경우를 생각해보자. 이 경우 각 블록이 벡터의 서로 다른 영역을 처리해야 한다. 우리의 목표는 0번 블록은 가장 앞의 `blockDim.x`만큼을, 1번 블록은 그 다음 `blockDim.x`만큼을 처리하도록 하는 것이다. 한 블록 내에서는 모두 스레드 번호가 다르지만, 다른 블록에는 번호가 같은 스레드가 존재한다. 따라서 `threadIdx`만 사용해 벡터 내 원소를 지칭하면 모든 블록의 0번 스레드는 동일한 `vector[0]`에 접근하게 된다. 이 경우는 우리가 원하는 모습이 아니다. 우리가 원하는 것은 1번 블록의 스레드들이 1,024~2,047번 데이터를 처리하는 것이다. 즉, n번 블록의 m번째 스레드가 접근할 벡터의 원소는 `(blockIdx.x*blockDim.x + threadIdx.x)`가 된다. 이 방법을 통해 인덱스를 반영하여 커널을 작성해보자.
이때 주의할 점은 벡터의 길이가 블록 크기의 배수가 아닌 경우에는 올림 처리한 만큼의 블록을 사용해야 계산에서 누락되는 원소가 없어진다. 예를 들어 벡터의 길이가 1,025이고 블록의 크기가 512인 경우 1,025개의 원소를 처리하기 위해서는 세 개의 블록이 필요하다. 하지만 마지막 블록의 경우 첫 번째 스레드를 제외하고는 `idx`가 벡터의 크기를 벗어나는 인덱스를 가지게 되고, 잘못된 메모리 영역에 접근하는 문제가 발생한다. 따라서 `idx`가 1,025 이상인 스레드는 작업을 수행하지 않도록 다음과 같이 예외 처리를 해야 한다.

```cpp
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <iostream>
#include<chrono>
#define NUM_DATA 1024*1024*16

__global__ void vecAdd(int* _a, int* _b, int* _c, int _size)
{
    int idx = blockIdx.x*blockDim.x+threadIdx.x;
    if(idx<_size)
        _c[idx] = _a[idx] + _b[idx];
}
```

```cpp
int main()
{
    int* a, * b, * c, * hc;
    int* da, * db, * dc;

    int memsize = sizeof(int) * NUM_DATA;
    a = new int[NUM_DATA]; memset(a, 0, memsize);
    b = new int[NUM_DATA]; memset(b, 0, memsize);
    c = new int[NUM_DATA]; memset(c, 0, memsize);
    hc = new int[NUM_DATA]; memset(c, 0, memsize);

    for (int i = 0; i < NUM_DATA; i++)
    {
        a[i] = rand() % 10;
        b[i] = rand() % 10;
    }

    auto start1 = std::chrono::high_resolution_clock::now();
    for (int i = 0; i < NUM_DATA; i++)
    {
        c[i] = a[i] + b[i];
    }
    auto end1 = std::chrono::high_resolution_clock::now();
    auto duration1 = std::chrono::duration_cast<std::chrono::microseconds>(end1 - start1);

    cudaMalloc(&da, memsize); cudaMemset(da, 0, memsize);
    cudaMalloc(&db, memsize); cudaMemset(db, 0, memsize);
    cudaMalloc(&dc, memsize); cudaMemset(dc, 0, memsize);

    auto start5 = std::chrono::high_resolution_clock::now();

    auto start2 = std::chrono::high_resolution_clock::now();
    cudaMemcpy(da, a, memsize, cudaMemcpyHostToDevice);
    cudaMemcpy(db, b, memsize, cudaMemcpyHostToDevice);
    auto end2 = std::chrono::high_resolution_clock::now();
    auto duration2 = std::chrono::duration_cast<std::chrono::microseconds>(end2 - start2);

    auto start3 = std::chrono::high_resolution_clock::now();
    dim3 dimGrid(ceil(NUM_DATA / 1024), 1, 1);
    dim3 dimBlock(1024, 1, 1);
    vecAdd <<<dimGrid, dimBlock >>> (da, db, dc,NUM_DATA);
    cudaDeviceSynchronize();
    auto end3 = std::chrono::high_resolution_clock::now();
    auto duration3 = std::chrono::duration_cast<std::chrono::microseconds>(end3 - start3);

    auto start4 = std::chrono::high_resolution_clock::now();
    cudaMemcpy(hc, dc, memsize, cudaMemcpyDeviceToHost);
    auto end4 = std::chrono::high_resolution_clock::now();
    auto duration4 = std::chrono::duration_cast<std::chrono::microseconds>(end4 - start4);

    auto end5 = std::chrono::high_resolution_clock::now();
    auto duration5 = std::chrono::duration_cast<std::chrono::microseconds>(end5 - start5);

    cudaFree(da); cudaFree(db); cudaFree(dc);

    std::cout << "CPU Total: " << duration1.count() << " us" << std::endl;
    std::cout << "Host to Device Data Trans: " << duration2.count() << " us" << std::endl;
    std::cout << "Kernel function: " << duration3.count() << " us" << std::endl;
    std::cout << "Device to Host Data Trans: " << duration4.count() << " us" << std::endl;
    std::cout << "CUDA Total: " << duration5.count() << " us" << std::endl;

    /*검산*/
    bool result = true;
    for (int i = 0; i < NUM_DATA; i++)
    {
        if (hc[i] != c[i])
        {
            std::cout << "[" << i << "]th result is not matched!" << std::endl;
            std::cout << "c[" << i << "]: " << c[i] << ", " << "hc[" << i << "]: " << hc[i] << std::endl;
            result = false;
        }
    }

    if (result) std::cout << "GPU works well!" << std::endl;

    delete[] a, b, c, hc;
    return 0;
}
```

![원문 벡터 합 실행 화면](/assets/img/cuda-parallel-computing/5/page21-vector-output.png)

**출처** · 《3장(수정본).pdf》, 「5. 스레드 레이아웃과 인덱싱」, PDF 19–21쪽(5.2절 직전까지).

## 최신 이론·기술 보충

NVIDIA Compute Sanitizer 2026.4.0의 `memcheck`는 실행 중 전역·지역·공유 메모리의 범위 밖 접근과 정렬 위반을 검출한다. 이 예제처럼 올림한 블록 수로 커널을 실행할 때, 벡터 길이가 블록 크기의 배수가 아닌 입력으로 검사하면 마지막 블록의 경계 검사에서 놓친 메모리 접근을 찾는 데 도움이 된다. [NVIDIA Compute Sanitizer 2026.4.0, Memcheck](https://docs.nvidia.com/compute-sanitizer/ComputeSanitizer/index.html#memcheck-tool)
