---
title: "4.2 CUDA 스레드 구조와 커널 호출"
date: 2026-12-16 11:58:25 +0900
categories: ["병렬 컴퓨팅 (CUDA)"]
course_title: "CUDA 병렬 컴퓨팅"
course_path: ["4.2 CUDA 스레드 구조와 커널 호출"]
tags: [CUDA, dim3, 커널 호출, 스레드 레이아웃, "C++"]
series_id: cuda-parallel-computing
series_index: 8
source_chapter: "4장. CUDA 스레드 계층"
source_section: "4.2 CUDA 스레드 구조와 커널 호출"
source_pdf_start: 16
source_pdf_end: 17
---

스레드 레이아웃은 스레드의 배치 형태를 지칭하는 말로서 그리드와 블록의 형태로 정의된다. 스레드 레이아웃은 커널 호출 시 설정하며, 우리가 커널을 호출할 때 사용한 `Kernel<<<그리드의 형태, 블록의 형태>>>()` 실행 구성 문법을 통해 전달한다.

지금까지 우리가 작성했던 예제는 `<<<1,n>>>`과 같은 형태로 커널에서 사용할 스레드의 수를 n개로 지정했다. 그 정확한 의미는 (1,1,1) 크기의 그리드를 사용하며, 블록의 크기는 (n,1,1)로 설정하라는 것이다. 즉, 하나의 블록을 가지는 그리드를 사용하고 블록은 x-차원의 길이가 n인 1차원 블록을 스레드 레이아웃으로 잡는다.

스레드 레이아웃은 CUDA가 지원하는 구조체 변수형인 dim3를 사용해서 지정할 수 있다. dim3는 x, y, z 멤버 변수를 가지는 구조체로 각각 x-차원, y-차원, z-차원의 크기를 담는 역할을 한다. CUDA 프로그램 작성 시에는 일반적으로 `<<<>>>` 안에 스레드 레이아웃을 바로 적기보다는 dim3 구조체를 사용해서 전달한다.

## 스레드 레이아웃 설정 및 확인 예제

![[그림 4-9] [코드 4-2]에서 생성된 스레드 레이아웃의 모습](/assets/img/cuda-parallel-computing/4-2/page16-layout.jpg)

```cpp
#include "cuda_runtime.h"
#include "device_launch_parameters.h"

#include<stdio.h>
#include<iostream>
using namespace std;

__global__ void checkIndex(void)
{
    printf("threadIdx: (%d, %d, %d) blockIdx: (%d, %d, %d) "
           "blockDim: (%d, %d, %d) gridDim: (%d, %d, %d)\n",
           threadIdx.x, threadIdx.y, threadIdx.z,
           blockIdx.x, blockIdx.y, blockIdx.z,
           blockDim.x, blockDim.y, blockDim.z,
           gridDim.x, gridDim.y, gridDim.z);
}

int main()
{
    dim3 dimBlock(3, 1, 1);
    dim3 dimGrid(2, 1, 1);

    cout << "dimGrid.x= " << dimGrid.x<<", "
         << "dimGrid.y= " << dimGrid.y<<", "
         << "dimGrid.z= " << dimGrid.z << endl;

    cout << "dimBlock.x= " << dimBlock.x << ", "
         << "dimBlock.y= " << dimBlock.y << ", "
         << "dimBlock.z= " << dimBlock.z << endl;

    checkIndex << <dimGrid, dimBlock >> > ();
}
```

![원문 실행 화면. 그리드 크기 (2, 1, 1), 블록 크기 (3, 1, 1), 스레드 6개의 출력.](/assets/img/cuda-parallel-computing/4-2/page17-output.png)

커널 실행 시 여섯 개의 스레드가 생성되었기 때문에 출력이 여섯 줄이며, gridDim과 blockDim 내장 변수 값이 (2, 1, 1)과 (3, 1, 1)로 모든 스레드의 출력값이 동일하다. 즉, 스레드 레이아웃은 커널 실행 시 결정되며 모든 스레드가 같은 값을 공유한다는 것을 알 수 있다.

**출처** · 《3장(수정본).pdf》, 「4장. CUDA 스레드 계층」 중 「4.2 CUDA 스레드 구조와 커널 호출」, PDF 16–17쪽. 17쪽의 4.3 제목 직전까지다.

## 최신 이론·기술 보충

CUDA Programming Guide 13.5의 커널 실행 구성에서는 원문의 그리드·블록 크기에 이어 동적 공유 메모리 크기와 스트림을 지정할 수 있다. 세 번째 인자는 블록당 동적 공유 메모리의 바이트 수이고, 네 번째 인자는 커널을 실행할 CUDA 스트림이다. 원문의 두 인자 호출에서는 동적 공유 메모리를 0바이트로 지정하고 기본 스트림을 사용한다. [NVIDIA CUDA Programming Guide 13.5 · Kernel Configuration](https://docs.nvidia.com/cuda/cuda-programming-guide/05-appendices/cpp-language-extensions.html#kernel-configuration)
