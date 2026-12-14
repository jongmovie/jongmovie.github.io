---
title: "CUDA로 작성하는 벡터의 합 프로그램"
date: 2026-12-14 11:43:38 +0900
categories: ["병렬 컴퓨팅 (CUDA)"]
course_title: "CUDA 병렬 컴퓨팅"
course_path: ["CUDA로 작성하는 벡터의 합 프로그램"]
tags: [CUDA, CUDA C++, 벡터 합, cudaMemcpy]
series_id: cuda-parallel-computing
series_index: 4
source_chapter: "3장 CUDA 프로그램의 기본 흐름"
source_section: "CUDA로 작성하는 벡터의 합 프로그램"
source_pdf_start: 7
source_pdf_end: 9
---

우선, 벡터 합을 구하는 호스트 프로그램은 다음과같이 구현할 수 있다.

```cpp
#include <iostream>
#define NUM_DATA 1024

int main()
{
    int* a, * b, * c;

    int memSize = sizeof(int) * NUM_DATA;
    a = new int[NUM_DATA]; memset(a, 0, memSize);
    b = new int[NUM_DATA]; memset(b, 0, memSize);
    c = new int[NUM_DATA]; memset(c, 0, memSize);

    for (int i = 0; i < NUM_DATA; i++)
    {
        a[i] = rand() % 10;
        b[i] = rand() % 10;
    }

    for (int i = 0; i < NUM_DATA; i++)
    {
        c[i] = a[i] + b[i];
    }

    delete[] a, b, c;
    return 0;
}
```

벡터 크기는 symbolic constant NUM_DATA로 정의했고 a, b, c 벡터를 선언하고 메모리를 할당한다. 그후 임의의 수를 a, b에 부여하고 for문을 통해 두 벡터 합의 결과를 c 벡터에 저장한다.

위 벡터 합 코드를 이제 CUDA에서 구현해보자.

호스트 메모리상의 a, b, c와 구분하기 위해 d를 붙여서 디바이스 메모리상에 벡터를 저장할 공간의 이름을 da, db, dc로 선언하고 cudaMalloc() 함수를 통해 메모리공간을 할당하고 cudaMemset() 함수를 이용해서 메모리 공간의 값을 모두 0으로 초기화한다.

```cpp
cudaMalloc(&da, memsize); cudaMemset(da, 0, memsize);
cudaMalloc(&db, memsize); cudaMemset(db, 0, memsize);
cudaMalloc(&dc, memsize); cudaMemset(dc, 0, memsize);
```

메모리 공간이 마련된 후 호스트 메모리에서 디바이스 메모리로 입력 벡터들을 복사해야 한다.

```cpp
cudaMemcpy(da, a, memsize, cudaMemcpyHostToDevice);
cudaMemcpy(db, b, memsize, cudaMemcpyHostToDevice);
```

입력 벡터의 복사가 끝나면 다음 단계로 CUDA 코어를 이용해서 벡터 합 연산을 수행한다. 각 CUDA 코어는 da, db 벡터에서 자신에게 할당된 성분을 읽고 두 값을 더한 후 dc벡터에 저장한다.

```cpp
__global__ void vecAdd(int* _a, int* _b, int* _c)
{
    int idx = threadIdx.x;
    _c[idx] = _a[idx] + _b[idx];
}
```

```cpp
vecAdd <<<1, NUM_DATA >>> (da, db, dc);
```

커널 연산이 완료된 후에는 dc 벡터에 연산 결과가 저장된다. 그리고 계산된 결과를 다시 호스트로 복사하는 과정이 필요하다.

```cpp
cudaMemcpy(hc, dc, memsize, cudaMemcpyDeviceToHost);
```

연산 결과를 호스트에게 전달해주면 GPU의 역할은 끝난다. 연산을 위해 할당한 메모리도 더 이상 불필요하므로 해제해준다.

```cpp
cudaFree(da); cudaFree(db); cudaFree(dc);
```

다음 코드는 최종 코드이며 GPU연산을 통한 계산이 잘 되었는지 확인하기위해 검산 코드까지 추가했다.

```cpp
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <iostream>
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

    for (int i = 0; i < NUM_DATA; i++)
    {
        c[i] = a[i] + b[i];
    }

    cudaMalloc(&da, memsize); cudaMemset(da, 0, memsize);
    cudaMalloc(&db, memsize); cudaMemset(db, 0, memsize);
    cudaMalloc(&dc, memsize); cudaMemset(dc, 0, memsize);

    cudaMemcpy(da, a, memsize, cudaMemcpyHostToDevice);
    cudaMemcpy(db, b, memsize, cudaMemcpyHostToDevice);

    vecAdd <<<1, NUM_DATA >>> (da, db, dc);

    cudaMemcpy(hc, dc, memsize, cudaMemcpyDeviceToHost);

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

    delete[] a, b, c, hc;
    return 0;
}
```

**출처** · 《3장(수정본).pdf》, 3장 「CUDA 프로그램의 기본 흐름」 중 「CUDA로 작성하는 벡터의 합 프로그램」, PDF 7–9쪽. 9쪽은 「3.4 CUDA 알고리즘의 성능 측정」 직전까지다.

## 최신 이론·기술 보충

NVIDIA의 CUDA C++ Best Practices Guide 13.5는 후속 연산이 GPU에서 이어질 때 중간 데이터를 디바이스 메모리에 유지하고, 호스트로 되가져오는 횟수를 줄이도록 권고한다. 원문 예제에서 `dc`를 호스트로 복사하는 이유는 CPU에서 결과를 검산하기 위해서다. 합의 결과를 다음 GPU 커널에 바로 넘기는 프로그램이라면 `dc`를 디바이스에 둔 채 다음 연산에 사용하고, 호스트에서 결과가 필요한 시점에 가져올 수 있다. [NVIDIA CUDA C++ Best Practices Guide 13.5 §10.1](https://docs.nvidia.com/cuda/cuda-c-best-practices-guide/index.html#data-transfer-between-host-and-device)
