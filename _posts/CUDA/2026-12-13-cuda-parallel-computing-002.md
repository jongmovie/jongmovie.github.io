---
title: "3.2 CUDA 기초메모리 API"
date: 2026-12-13 02:29:45 +0900
categories: ["병렬 컴퓨팅 (CUDA)"]
course_title: "CUDA 병렬 컴퓨팅"
tags: [CUDA, 디바이스 메모리, CUDA Runtime API]
series_id: cuda-parallel-computing
series_index: 2
source_chapter: "3장 CUDA 프로그램의 기본 흐름"
source_section: "3.2 CUDA 기초메모리 API"
source_pdf_start: 1
source_pdf_end: 5
course_path: ["3.2 CUDA 기초메모리 API"]
---

디바이스 메모리로 데이터를 복사하기 위해서는 디바이스 메모리에 사용할 공간을 할당 받아야 한다. 이는 C++언어에서 new()함수를 통해 호스트 메모리상에 공간을 할당 받는 것과 동일한 개념으로 이해하면 된다. 하나 차이점은 메모리가 할당되는 공간이 호스트 메모리인지 디바이스 메모리인지 여부다.

CUDA에서는 GPU 사용을 위해 NVIDIA가 제공하는 공식 함수들을 사용해서 프로그램을 작성하기 위한 중요 정의들이 들어 있는 아래 헤더파일을 이용한다.

```cpp
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
```

## 가. 디바이스 메모리 할당—cudaMalloc()

디바이스 메모리 공간을 할당받기 위해 사용하는 CUDA API는 cudaMalloc()함수이며, 원형은 다음과 같다.

```cpp
cudaError_t cudaMalloc (void **ptr, size_t size)
```

cudaMalloc()함수의 반환값은 cudaError_t 열거형으로 API호출에 성공하면 cudaSuccess(=0)가 반환된다. 만약 API호출에 문제가 있다면 메모리 할당과 관련된 에러코드 cudaErrorMemoryAllocation(=2)가 반환된다. cudaMalloc() 함수의 첫 번째 인자인 ptr은 void**형으로 할당된 디바이스 메모리 공간의 시작주소를 담을 포인터 변수의 주소다. 그리고 두 번째 인자인 size는 할당할 공간의 크기로 단위는 byte다.

예를 들어 디바이스 메모리 공간에 int형 데이터 32개를 담을 공간이 필요하다면 아래와 같이 사용한다.

```cpp
#include "cuda_runtime.h"
#include "device_launch_parameters.h"

int main()
{
    int* dDataPtr;
    cudaMalloc(&dDataPtr, sizeof(int) * 32);
}
```

[원문 코드 이미지](/assets/img/cuda-parallel-computing/3-2/page2-image1.png)

위 코드와 같이 디바이스 메모리를 할당하면 할당된 메모리 공간의 시작 주소가 dDataPtr 포인터 변수에 저장된다. 즉, dDataPtr 포인터 변수를 통해 할당된 메모리 영역에 접근할 수 있다. 한 가지 주의할 점은 dDataPtr이 가리키는 주소는 디바이스 메모리상의 주소이기에 호스트 코드에서 dDataPtr을 통해 디바이스 메모리에 직접 접근할 수는 없다. 만약 호스트 코드에서 dDataPtr로 데이터에 접근하면 에러가 발생하거나 호스트 메모리상에 있는 엉뚱한 데이터를 건드릴 수 있다.

```cpp
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <iostream>

int main()
{
    int* dDataPtr;
    cudaMalloc(&dDataPtr, sizeof(int) * 32);

    std::cout << dDataPtr[0];
}
```

![호스트 코드의 읽기 액세스 위반을 보여 주는 원문 캡처](/assets/img/cuda-parallel-computing/3-2/page2-image2.png)

## 나. 디바이스 메모리 해제—cudaFree()

할당 받은 디바이스 메모리의 사용을 마치면 메모리를 해제함으로써 메모리 자원을 반환해주어야 한다. 메모리를 해제하지 않고 할당만 한다면 사용 가능한 메모리가 점점 줄어들게 된다. 이는 C++언어에서 동적 할당한 메모리 공간을 delete[] 함수로 해제해주는 것과 동일한 개념이다.

디바이스 메모리 반환에 사용하는 CUDA API는 cudaFree() 함수로 원형은 아래와 같다.

```cpp
cudaError_t cudaFree (void* ptr)
```

cudaFree() 함수의 인자 ptr은 해제할 메모리 공간을 가리키는 포인터 변수이며 반환값은 cudaMalloc()함수와 마찬가지로 cudaError_t 열거형이다. 메모리 해제에 성공한다면 cudaSuccess(=0)을 반환하며, 해제에 문제가 있다면 에러 코드를 반환한다.

예를 들어 위에서 할당한 디바이스 메모리 공간을 해제한다고 하면 다음과 같이 작성한다.

```cpp
int main()
{
    int* dDataPtr;
    cudaMalloc(&dDataPtr, sizeof(int) * 32);
    cudaFree(dDataPtr);
}
```

[원문 코드 이미지](/assets/img/cuda-parallel-computing/3-2/page2-image3.png)

## 다. 디바이스 메모리 초기화—cudaMemset()

cudaMalloc()을 통해 메모리 공간을 할당받으면 해당 메모리 공간에 남아 있던 쓰레기 값이 그대로 남아 있다. CUDA에서 디바이스 메모리 공간을 특정 값으로 초기화하는 API인 cudaMemset()함수를 제공한다.

```cpp
cudaError_t cudaMemset (void* ptr, int value, size_t size)
```

cudaMemset() 함수의 첫 번째 인자 ptr은 값을 초기화할 메모리 공간의 시작 주소이며, 두 번째 인자 value는 해당 공간의 각 바이트를 초기화할 값을 의미하고 마지막 인자 size는 초기화할 메모리 공간의 크기다.

예를 들어어 할당된 메모리 공간의 값을 모두 0으로 초기화하고 싶다면 다음과 같다.

```cpp
int main()
{
    int* dDataPtr;
    cudaMalloc(&dDataPtr, sizeof(int) * 32);
    cudaFree(dDataPtr);
    cudaMemset(dDataPtr, 0, sizeof(int) * 32);
}
```

[원문 코드 이미지](/assets/img/cuda-parallel-computing/3-2/page3-image1.png)

## 라. 에러 코드 확인—cudaGetErrorName()

CUDA API의 반환값 대부분은 에러코드(cudaError_t 열거형)며 에러 코드의 수는 그만큼 많다. 각 에러 코드 번호는 버전에 따라 변경될 수도 있기에 cudaSuceess가 아닌 경우에는 cudaGetErrorName() 함수를 통해 에러의 종류를 확인하면 좋다.

```cpp
const char* cudaErrorName (cudaError_t error)
```

### 디바이스 메모리 할당, 초기화, 해제, 그리고 에로코드 확인절차를 모두 포함한 예제

```cpp
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <iostream>

void checkDeviceMemory()
{
    size_t free, total;
    cudaMemGetInfo(&free, &total);
    std::cout << "Device memory(free/total)= " << free << "/ " << total <<" bytes"<<std::endl;
}

int main()
{
    int* dDataPtr;
    cudaError_t errorCode;

    checkDeviceMemory();
    errorCode = cudaMalloc(&dDataPtr, sizeof(int) * 1024 * 1024);
    std::cout << "cudaMalloc--" << cudaGetErrorName(errorCode) << std::endl;
    checkDeviceMemory();

    errorCode = cudaMemset(dDataPtr, 0, sizeof(int) * 1024 * 1024);
    std::cout << "cudaMemset--" << cudaGetErrorName(errorCode) << std::endl;

    errorCode = cudaFree(dDataPtr);
    std::cout << "cudaFree--" << cudaGetErrorName(errorCode) << std::endl;
    checkDeviceMemory();
}
```

[원문 코드 이미지](/assets/img/cuda-parallel-computing/3-2/page3-image2.png)

![메모리 할당, 초기화와 해제에 성공한 원문 실행 결과](/assets/img/cuda-parallel-computing/3-2/page3-image3.png)

cudaMalloc()을 사용해서 int형 정수(1024\*1024)개를 담을 수 있는 메모리 공간(4MB)을 할당하며, cudaMemset()을 통해 할당된 메모리 공간을 모두 0으로 초기화한다. 그리고 cudaFree를 사용해서 할당된 메모리 공간을 해제한다. 각 CUDA API호출 반환값인 에러 코드는 cudaError_t 열거형의 errorCode 변수로 받아오고있다. 또한, cudaGetErrorName()을 통해 errorCode의 이름을 얻어와 각 API 호출 결과를 출력하도록 하였다. 모든 CUDA API 호출이 정상 작동하였다면 다음 실행 결과와 같이 cudaSuccess를 출력하는 모습을 확인할 수 있다.

checkDeviceMemory() 함수는 디바이스 메모리의 총 크기와 현재 사용 가능한 공간의 크기를 반환해주는 cudaMemGetInfo()함수를 사용하였다. 현재 가용 메모리 크기는 free에, 사용하는 GPU가 가진 총 디바이스 메모리 크기는 total에 바이트 단위로 반환된다. checkDeviceMemory() 함수는 메모리 할당 전, 메모리 할당 후, 그리고 할당된 메모리 해제 후에 배치하였다. 앞의 실행 결과로 GPU의 디바이스 메모리 크기는 4GB(4,294,508,544 byte)이고 현재 사용 가능한 디바이스 메모리 공간은 3,456,892,928 byte임을 알 수 있다. cudaMalloc()을 통해 메모리를 할당한 후의 결과를 보면 가용 메모리 크기가 3,452,698,624 byte로 우리가 할당한 4MB(4,194,304 byte)만큼 줄어 있는 모습을 확인할 수 있다. cudaFree() 이후 다시 메모리 상태를 출력해보면 할당되었던 메모리 공간이 반환됨에 따라 가용 메모리 크기가 다시 3,456,892,928 byte가 된 모습을 확인 할 수 있다.

참고로 현재 CUDA 프로그램을 전혀 실행하지 않은 상태임에도 가용 메모리가 GPU의 총 디바이스 메모리 크기보다 1GB 정도 작은 것을 볼 수 있다. 디바이스 메모리는 CUDA프로그램 외에도 화면 렌더링 등 GPU의 다른 작업에도 사용되기에 사용가능한 디바이스 메모리 크기는 상황에 따라 다를 수 있다.

정상적인 실행 결과를 확인했다면 이번에는 메모리 할당 크기를 디바이스 메모리 크기보다 크게 설정해서 에러를 발생시켜보자. 할당크기를 1024\*1024\*1024\*32로 바꾸게 된다면 장창된 GPU의 디바이스 메모리 크기가 32 GB 이상이 아니라면 다음과 같이 메모리 할당에 실패하고 cudaErrorMemoryAllocation이라는 에러 코드가 출력된다. 또, 메모리 할당에 실패한 영역에 대해 초기화를 수행하려던 cudaMemset() 함수에서도 cudaErrorInvalidValue 에러가 발생한다.

```cpp
int main()
{
    int* dDataPtr;
    cudaError_t errorCode;

    checkDeviceMemory();
    errorCode = cudaMalloc(&dDataPtr, sizeof(int) * 1024 * 1024 * 1024 * 32);
    std::cout << "cudaMalloc--" << cudaGetErrorName(errorCode) << std::endl;
    checkDeviceMemory();

    errorCode = cudaMemset(dDataPtr, 0, sizeof(int) * 1024 * 1024);
    std::cout << "cudaMemset--" << cudaGetErrorName(errorCode) << std::endl;

    errorCode = cudaFree(dDataPtr);
    std::cout << "cudaFree--" << cudaGetErrorName(errorCode) << std::endl;
    checkDeviceMemory();
}
```

[원문 코드 이미지](/assets/img/cuda-parallel-computing/3-2/page4-image1.png)

![디바이스 메모리 할당과 초기화에서 오류가 발생한 원문 실행 결과](/assets/img/cuda-parallel-computing/3-2/page4-image2.png)

```cpp
int main()
{
    int* dDataPtr;
    cudaError_t errorCode;

    checkDeviceMemory();
    errorCode = cudaMalloc(&dDataPtr, sizeof(int) * 1024 * 1024);
    std::cout << "cudaMalloc--" << cudaGetErrorName(errorCode) << std::endl;
    checkDeviceMemory();

    errorCode = cudaMemset(dDataPtr, 0, sizeof(int) * 1024 * 1024 * 1024);
    std::cout << "cudaMemset--" << cudaGetErrorName(errorCode) << std::endl;

    errorCode = cudaFree(dDataPtr);
    std::cout << "cudaFree--" << cudaGetErrorName(errorCode) << std::endl;
    checkDeviceMemory();
}
```

[원문 코드 이미지](/assets/img/cuda-parallel-computing/3-2/page5-image1.png)

![할당 범위를 넘어 초기화를 요청했을 때의 원문 실행 결과](/assets/img/cuda-parallel-computing/3-2/page5-image2.png)

메모리를 4MB 할당하고 4GB를 cudaMemset을 통해 0으로 초기화 하니 할당되지 않은 메모리 영역까지 접근해서 cudaErrorInvalidValue 에러가 발생한다.
