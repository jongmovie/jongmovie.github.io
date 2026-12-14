---
title: "호스트-디바이스 메모리 데이터 복사 API"
date: 2026-12-14 11:43:38 +0900
categories: ["병렬 컴퓨팅 (CUDA)"]
course_title: "CUDA 병렬 컴퓨팅"
course_path: ["호스트-디바이스 메모리 데이터 복사 API"]
tags: [CUDA, CUDA Runtime API, cudaMemcpy]
series_id: cuda-parallel-computing
series_index: 3
source_chapter: "3장 CUDA 프로그램의 기본 흐름"
source_section: "호스트-디바이스 메모리 데이터 복사 API"
source_pdf_start: 5
source_pdf_end: 6
---

호스트 메모리와 디바이스 메모리는 서로 독립된 공간으로 다른 장치에 있는 데이터가 필요하다면 명시적인 데이터 복사 과정이 필요하다. 여기에서는 CUDA 프로그램에서 장치 간 또는 디바이스 내 데이터 복사를 위한 CUDA API를 알아보자.

## 가. 장치 간 데이터 복사 – cudaMemcpy()

CUDA 프로그램에서 장치 간 데이터 복사를 위해 사용하는 API는 cudaMemcpy() 함수이며 그 원형은 다음과 같다.

```cpp
cudaError_t cudaMemcpy(void* dst, const void* src, size_t size, enum cudaMemcpyKind Kind)
```

반환값은 대부분의 CUDA API가 그렇듯 cudaError_t 열거형으로 API 실행 결과 또는 에러 코드를 반환한다. 첫 번째 인자 dst는 데이터가 복사될 메모리 공간의 시작 주소를 담고 있는 포인터 변수다. 두 번째 인자인 src는 복사할 원본 데이터가 들어 있는 메모리 공간의 시작 주소를 담고 있는 포인터 변수다. 세 번째 인자인 size는 복사할 데이터의 크기다. 즉, src에서 size만큼 dst로 복사한다고 말할 수 있다. 마지막 인자인 kind는 cudaMemcpyKind 열거형 변수로 데이터 복사의 방향을 설정하는 인자다. cudaMemcpyKind 열거형에 정의된 항목들과 의미는 다음과 같다.

<table aria-label="cudaMemcpyKind 원문 표">
  <tbody>
    <tr><td>&nbsp;</td><td>&nbsp;</td></tr>
    <tr><td>&nbsp;</td><td>&nbsp;</td></tr>
    <tr><td>&nbsp;</td><td>&nbsp;</td></tr>
    <tr><td>&nbsp;</td><td>&nbsp;</td></tr>
    <tr><td>&nbsp;</td><td>&nbsp;</td></tr>
    <tr><td>&nbsp;</td><td>&nbsp;</td></tr>
  </tbody>
</table>

### 장치 간 데이터 복사 예제

```cpp
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <iostream>
#include<stdio.h>

__global__ void printData(int* _dDataPtr)
{
    printf("%d", _dDataPtr[threadIdx.x]);
}

__global__ void setData(int* _dDataPtr)
{
    _dDataPtr[threadIdx.x] = 2;
}

int main()
{
    int data[10] = { 0 };
    for (int i = 0; i < 10; i++) data[i] = 1;

    int* dDataPtr;
    cudaMalloc(&dDataPtr, sizeof(int) * 10);

    cudaMemset(dDataPtr, 0, sizeof(int) * 10);
    std::cout << "Data in device: ";
    printData << <1, 10 >> > (dDataPtr);


    cudaMemcpy(dDataPtr, data, sizeof(int) * 10, cudaMemcpyHostToDevice);
    std::cout<<std::endl << "Host -> Device: ";
    printData << <1, 10 >> > (dDataPtr);

    setData << <1, 10 >> > (dDataPtr);

    cudaMemcpy(data, dDataPtr, sizeof(int) * 10, cudaMemcpyDeviceToHost);
    std::cout << std::endl << "Device -> Host: ";
    for (int i = 0; i < 10; i++) std::cout << data[i];
}
```

![Data in device: 0000000000. Host -> Device: 1111111111. Device -> Host: 2222222222.](/assets/img/cuda-parallel-computing/host-device-copy/page6-output.png)

호스트 메모리에 길이가 10인 int형 배열 data를 만들고, 그 값을 모두 1로 초기화한다. data배열은 호스트 코드에서 선언했기 때문에 호스트 메모리에 있는 데이터다. 디바이스 메모리에 int 형 변수 10개가 들어갈 수 있는 메모리 공간을 할당하고 그 값을 0으로 초기화하고 있다. 할당된 메모리의 시작주소는 dDataPtr 포인터 변수에 저장된다. 즉, dDataPtr은 디바이스 메모리에 있는 길이가 10인 int형 배열이라고 생각할 수 있다.

printData() 커널 함수는 10개의 thread가 각각 dDataPtr 배열의 원소를 하나씩 담당하며, 자신이 담당하는 원소 번호가 threadIdx.x가 되고 dDataPtr 배열의 값을 출력하는 역할을 한다. 자세한 내용은 4장에서 다룬다.

cudaMemcpy()를 이용해서 data배열의 값을 dDataPtr 배열로 복사한다. 복사의 방향이 호스트 메모리에서 디바이스 메모리를 향하기 때문에 마지막 인자를 cudaMemcpyHostToDevice로 주었다. 그리고 잘 복사되었는지 확인하기위해 printData를 통해 확인해본다. 잘 복사되었다면 dDataPtr의 값모두 1로 출력될 것이다.

setData() 커널 함수는 dDataPtr 배열의 모든 원소의 값을 2로 바꾸어주는 커널함수이다. setData() 커널함수 호출 후 dDataPtr 배열의 값을 data로 다시 복사해준다. 이번에는 디바이스 메모리에서 호스트 메모리로 복사하기에 cudaMemcpyDeviceToHost임을 확인할 수 있다. 복사를 마치고 data 배열의 값을 출력한다.

**출처** · 《3장(수정본).pdf》, 3장 「CUDA 프로그램의 기본 흐름」 중 「호스트-디바이스 메모리 데이터 복사 API」, PDF 5–6쪽.

## 최신 이론·기술 보충

CUDA Runtime API 13.5 문서에 따르면 `cudaMemcpy()`가 호스트로 제어를 돌려주는 시점은 복사 방향과 호스트 메모리의 종류에 따라 달라진다. 페이지 고정되지 않은 호스트 메모리에서 디바이스로 복사할 때는, 중간 버퍼에 대한 복사가 끝나면 최종 목적지로의 DMA가 진행 중이어도 함수가 반환될 수 있다. 원문의 마지막 복사처럼 디바이스에서 호스트로 가져올 때는 복사가 완료된 뒤 함수가 반환되므로, 그다음 호스트 코드에서 `data` 배열을 읽을 수 있다. [NVIDIA CUDA Runtime API 13.5 동기화 동작](https://docs.nvidia.com/cuda/cuda-runtime-api/api-sync-behavior.html#api-synchronization-behavior)
