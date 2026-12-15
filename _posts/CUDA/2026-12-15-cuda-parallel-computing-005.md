---
title: "3.4 CUDA 알고리즘의 성능 측정"
date: 2026-12-15 11:08:58 +0900
categories: ["병렬 컴퓨팅 (CUDA)"]
course_title: "CUDA 병렬 컴퓨팅"
course_path: ["3.4 CUDA 알고리즘의 성능 측정"]
tags: [CUDA, 성능 측정, cudaDeviceSynchronize, "C++"]
series_id: cuda-parallel-computing
series_index: 5
source_chapter: "3장 CUDA 프로그램의 기본 흐름"
source_section: "3.4 CUDA 알고리즘의 성능 측정"
source_pdf_start: 9
source_pdf_end: 12
---

GPU를 이용해 병렬 처리를 수행하는 이유는 연산 성능 향상, 즉 동일한 연산에 소요되는 시간을 줄이기 위함이다. 따라서 우리가 어떤 CUDA 프로그램을 작성했다면 소요 시간으로 그 성능을 측정해 봐야 한다.

GPU 연산은 커널 호출을 통해 진행된다. 따라서 CUDA 알고리즘 성능 측정을 위한 주요 지점 중 하나는 커널 부분이다. 따라서 커널 호출 전에 시간을 측정하고 커널 실행이 종료된 후 시간을 측정하면 수행에 소요된 시간, 즉 GPU의 연산 시간을 측정할 수 있다.

하지만 커널 수행 시간을 측정할 때는 주의할 점이 있다. 커널 호출 시 디바이스에게 명령을 전달한 후 프로그램 흐름의 제어권을 바로 호스트에게 반환한다는 것이다. 즉 호스트는 디바이스에게 커널 수행을 요청하고 바로 다음 작업으로 진행한다. 이는 호스트와 디바이스의 비동기적 수행이 가능하도록 하는 특징으로 두 장치를 동시에 사용 가능하다는 의미이다. 그래서 호스트와 디바이스의 비동기적 실행 특성에 따라 커널 호출 전과 후에 시간 측정 시작과 종료를 배치해서 시간을 측정하면 0에 가깝게 측정될 것이다. 따라서 연산이 종료될 때까지 대기한 후 시간 측정을 종료해야 한다. 디바이스가 수행 중인 작업이 끝날 때까지 대기하는 CUDA동기화 함수 cudaDeviceSynchronize()다. 커널 호출 다음에 이 함수를 넣고 그다음에 시간 측정을 종료해야 커널의 수행 시간을 측정할 수 있다.

```cpp
vecAdd <<<1, NUM_DATA >>> (da, db, dc);
cudaDeviceSynchronize();
```

호스트와 디바이스의 비동기적 특징에 의해 장치 간 데이터 복사가 완료되지 않은 상태에서 커널이 실행되지 않을까 걱정할 수 있다. 하지만 CUDA API 호출은 stream이라는 일종의 queue를 통해 관리된다. 따라서 호스트 코드를 디바이스 코드 제어에만 사용하는 경우에는 cudaDeviceSynchronize()와 같은 동기화 함수를 사용하지 않아도 된다. 그렇지만 만약 호스트와 디바이스 모두를 이용해 연산을 하는 경우 서로 순서를 맞추거나 정보를 주고받을 때는 동기화가 필요하다.

CUDA 알고리즘의 성능을 측정할 때 데이터 전송 시간을 간과하기 쉽다. CUDA 프로그램의 일반적인 흐름은 크게 1) 호스트 → 디바이스 2) GPU연산 3) 디바이스 → 호스트로 이루어져 있다. 이 중에서 1)과 3)의 장치 간 데이터 복사는 호스트 프로그램에는 없는 부분이다. 즉, GPU를 이용하기 위해서 발생하는 추가 작업으로 CUDA 알고리즘에서 발생하는 부하다. 따라서 CUDA 알고리즘의 성능을 판단할 때는 반드시 데이터 전송 시간도 함께 고려해야 한다.

장치 간 데이터 복사를 수행하는 cudaMemcpy() 함수는 호스트 코드와 동기적으로 수행된다. 즉, 해당 복사가 끝날 때까지 호스트가 대기했다가 진행된다. 따라서 cudaDeviceSynchronize() 함수를 사용하지 않고도 소요 시간을 측정할 수 있다. 만약 이외에도 CUDA를 통해 GPU를 사용하기 위해 데이터 변환 등과 같은 추가 작업이 있다면 해당 작업에 소요된 시간도 포함해 성능을 측정해야 CUDA 알고리즘의 성능을 알 수 있다.

시간 측정은 `#include<chrono>`를 이용하였고 ①CPU Total, ②Host to Device Data Trans, ③Kernel function, ④Device to Host Data Trans, ⑤CUDA Total 총 5가지의 시간을 측정했다.

```cpp
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <iostream>
#include<chrono>
#define NUM_DATA 1024

__global__ void vecAdd(int* _a, int* _b, int* _c)
{
    int idx = threadIdx.x;
    _c[idx] = _a[idx] + _b[idx];
}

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
    vecAdd <<<1, NUM_DATA >>> (da, db, dc);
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

    /*검산*/
    bool result = true;
    for (int i = 0; i < NUM_DATA; i++)
    {
        if (hc[i] != c[i])
        {
            std::cout << "[" << i << "]th result is not matched!" << std::endl;
            std::cout << "c[" << i << "]: " << c[i] << ",  " << "hc[" << i << "]: " << hc[i] << std::endl;
            result = false;
        }
    }

    if (result) std::cout << "GPU works well!" << std::endl;

    std::cout << "CPU Total: "<< duration1.count() << " us" << std::endl;
    std::cout << "Host to Device Data Trans: " << duration2.count() << " us" << std::endl;
    std::cout << "Kernel function: " << duration3.count() << " us" << std::endl;
    std::cout << "Device to Host Data Trans: " << duration4.count() << " us" << std::endl;
    std::cout << "CUDA Total: " << duration5.count() << " us" << std::endl;

    delete[] a, b, c, hc;
    return 0;
}
```

![원문 실행 화면. GPU works well! CPU Total 22 us, Host to Device Data Trans 183 us, Kernel function 799 us, Device to Host Data Trans 60 us, CUDA Total 1044 us.](/assets/img/cuda-parallel-computing/3-4/page11-output.png)

결과를 보면 CPU에 비해 CUDA가 느린 것을 알 수 있다. 이유는 간단하다. 현재 벡터의 크기는 1024이며 두 벡터의 합은 덧셈 연산을 1024번 하는 것과 같다. CPU는 수백~수 천개의 코어를 가지고 있는데 1024는 GPU가 가진 대규모 병렬 처리 능력을 발휘하기 턱없이 부족한 크기다. 또한 CUDA 함수 사용은 CUDA API 호출을 위한 기본 비용이 존재하기에 벡터의 크기와 무관하게 일정 시간을 필요로 한다. 하지만 지금 현재 코드에서 단순히 사이즈를 키우면 다음과 같이 값이 일치하지 않는 것을 알 수 있다. 이 부분은 추후에 스레드 인덱싱 방법을 학습하고 다뤄본다.

![벡터 크기를 늘렸을 때 인덱스 1019~1024에서 값이 일치하지 않는 원문 실행 화면. CPU Total 21 us, Host to Device Data Trans 169 us, Kernel function 700 us, Device to Host Data Trans 56 us, CUDA Total 927 us.](/assets/img/cuda-parallel-computing/3-4/page12-output.png)

**출처** · 《3장(수정본).pdf》, 3장 「CUDA 프로그램의 기본 흐름」 중 「3.4 CUDA 알고리즘의 성능 측정」, PDF 9–12쪽.

## 최신 이론·기술 보충

CUDA Runtime API 13.5의 이벤트를 사용하면 커널 전후의 GPU 작업 구간을 측정할 수 있다. 같은 스트림에서 커널의 앞뒤에 `cudaEventRecord()`로 이벤트를 기록하고, 종료 이벤트가 완료된 뒤 `cudaEventElapsedTime()`으로 두 이벤트 사이의 시간을 밀리초 단위로 읽는다. 원문의 호스트 시계로 잰 시간에는 커널 제출과 동기화 대기 비용도 들어간다. 데이터 전송과 호스트 처리를 포함한 전체 응답 시간과 GPU의 커널 구간을 각각 측정하면 어느 구간에서 시간이 드는지 알 수 있다. [NVIDIA CUDA Runtime API 13.5 이벤트 관리](https://docs.nvidia.com/cuda/cuda-runtime-api/group__CUDART__EVENT.html)
