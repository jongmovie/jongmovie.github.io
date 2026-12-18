---
title: "5.2 스레드 인덱싱"
date: 2026-12-18 11:56:26 +0900
categories: ["병렬 컴퓨팅 (CUDA)"]
course_title: "CUDA 병렬 컴퓨팅"
course_path: ["5.2 스레드 인덱싱"]
tags: [CUDA, 스레드 인덱싱, 행렬 합, 행 우선 저장, "C++"]
series_id: cuda-parallel-computing
series_index: 11
source_chapter: "5. 스레드 레이아웃과 인덱싱"
source_section: "5.2 스레드 인덱싱"
source_pdf_start: 21
source_pdf_end: 30
---

각 스레드가 원하는 데이터에 접근하도록 인덱스를 설계하려면 데이터가 메모리에 어떤 형태로 저장되어 있는지 알아야 한다. 커널에서 접근하는 데이터는 일반적으로 배열 또는 벡터 형태를 취하기에 메모리 속 배열 저장의 형태를 알아보자.

우선 가장 간단한 1차원 배열을 살펴보면 다음과 같이 각 원소가 순서대로 연속된 메모리 공간에 저장된다. 즉, 우리가 생각하는 논리적인 배열의 모습과 일치한다.

![1차원 배열의 논리적 형태와 메모리 배치](/assets/img/cuda-parallel-computing/5-2/page21-array-1d.jpg)

하지만 2차원 이상 고차원 배열의 경우 우리가 생각하는 논리적인 배열의 모습과 메모리 속 모습에 차이가 있다. 다음 그림은 2차원 배열의 논리적 형태와 메모리에 저장된 모습을 보여준다. 논리적 형태는 차원이 있어 보이지만 메모리에는 차원 개념이 없으며, 저장 공간이 일렬로 나열된 형태다. 즉, 논리적 형태는 2차원이지만 물리적 메모리 공간은 1차원이라고 말할 수 있다. 저장 규칙은 논리적 형태에서의 0행부터 순서대로 저장된다.

![2차원 배열의 논리적 형태와 메모리 배치](/assets/img/cuda-parallel-computing/5-2/page22-array-2d.jpg)

3차원 배열의 경우 2차원 배열과 유사하며 단 저장순서는 x, y, z 축 순서대로 저장된다.

![3차원 배열의 논리적 형태와 메모리 배치](/assets/img/cuda-parallel-computing/5-2/page22-array-3d.jpg)

## 스레드 인덱싱 연습1 (1개의 블록 안에서 스레드의 전역 ID 계산)

### 가. 1차원 블록

1차원 블록의 경우 스레드는 x-차원의 번호만 갖기에 `threadIdx.x`가 스레드의 전역 번호와 동일하다.

### 나. 2차원 블록

다음으로 2차원 블록에서의 스레드 전역 번호를 생각해보자. 그림과 같이 2차원 블록은 1차원 형태의 하위 블록 여러 개가 y-차원으로 나열되어 있다. 따라서 2차원 블록에서 스레드의 전역 번호를 알기 위해서는 다음 정보가 필요하다.

① 자신이 속한 1차원 하위 블록 앞까지의 스레드 개수 = `blockDim.x*threadIdx.y`<br>
② 자신이 속한 2차원 하위 블록 안에서 자신의 스레드 번호 = `threadIdx.x`

그러므로 thread의 전역 번호는 `(blockDim.x*threadIdx.y)+threadIdx.x`이고 이후 전역 번호 계산을 간소화하기 위해 지금 계산한 2차원 블록에서 스레드의 전역 번호를 `2D_BLOCK_TID`로 정의하자.

### 다. 3차원 블록

다음으로 3차원 블록에서의 스레드 전역 번호를 생각해보자. 그림과 같이 3차원 블록은 2차원 형태의 하위 블록 여러 개가 z-차원으로 나열되어 있다. 따라서 3차원 블록에서 스레드의 전역 번호를 알기 위해서는 다음 정보가 필요하다.

① 자신이 속한 2차원 하위 블록 앞까지의 스레드 개수 = `(blockDim.x*blockDim.y)*threadIdx.z`<br>
② 자신이 속한 2차원 하위 블록 안에서 자신의 스레드 번호 = `2D_BLOCK_TID`

그러므로 thread의 전역 번호는 `(blockDim.x*blockDim.y)*threadIdx.z + 2D_BLOCK_TID`이고 이후 전역 번호 계산을 간소화하기 위해 지금 계산한 3차원 블록에서 스레드의 전역 번호를 `TID_IN_BLOCK`로 정의하자.

## 스레드 인덱싱 연습2 (여러 개의 블록 안에서 스레드의 전역 ID 계산)

만약 그리드 내에 블록이 하나라면 `TID_IN_BLOCK`이 그리드 내에서 각 스레드의 전역 번호를 표현하게 된다. 하지만 블록이 여러 개라면 각 블록 번호를 고려해서 전역 스레드 번호를 계산해야 한다. 그리드 내 전역 번호 계산도 블록 내 전역 번호 계산처럼 한 단계씩 쌓아가면, 쉽게 계산할 수 있으며, 계산을 위해 필요한 정보는 다음과 같다.

① 자신이 속한 블록의 앞 블록까지의 스레드 개수<br>
② 자신이 속한 블록 내에서 자신이 몇 번째 스레드인가? -> `TID_IN_BLOCK`

### 가. 1차원 그리드

먼저 1차원 그리드를 생각해보자. 첫 번째 질문인 자신이 속한 블록의 앞 블록까지 존재하는 스레드 개수에 답하려면 다음 정보가 필요하다.

① 블록 하나에 속한 스레드의 개수 `(NUM_THREAD_IN_BLOCK)=(blockDim.z * blockDim.y * blockDim.x)`<br>
② 자신이 속한 블록 내에서 자신이 몇 번째 스레드인가? = `blockIdx.x`

그러므로 1차원 그리드에서 스레드 전역 번호는<br>
`1D_GRID_TID = (blockIdx.x * (NUM_THREAD_IN_BLOCK)) + TID_IN_BLOCK`이다.

### 나. 2차원 그리드

다음으로 2차원 그리드의 경우를 생각해보자. 2차원 그리드는 1차원 형태의 하위 그리드 여러 개가 y-차원으로 나열되어 있다고 생각할 수 있다. 따라서 다음 정보가 필요하다.

① 1차원 하위 그리드 안의 스레드 개수 = `gridDim.x * (NUM_THREAD_IN_BLOCK)`<br>
② 자신이 속한 1차원 하위 그리드의 번호 = `blockIdx.y`<br>
③ 자신이 속한 1차원 하위 그리드 내에서 자신의 스레드 번호 = `1D_GRID_TID`

그러므로 2차원 그리드에서 스레드 전역 번호는<br>
`2D_GRID_TID = (blockIdx.y * (gridDim.x * NUM_THREAD_IN_BLOCK)) + 1D_GRID_TID`

### 다. 3차원 그리드

다음으로 3차원 그리드의 경우를 생각해보자. 3차원 그리드는 2차원 형태의 하위 그리드 여러 개가 z-차원으로 나열되어 있다고 생각할 수 있다. 따라서 다음 정보가 필요하다.

① 2차원 하위 그리드 안의 스레드 개수 = `gridDim.x * gridDim.y * (NUM_THREAD_IN_BLOCK)`<br>
② 자신이 속한 2차원 하위 그리드의 번호 = `blockIdx.z`<br>
③ 자신이 속한 2차원 하위 그리드 내에서 자신의 스레드 번호 = `2D_GRID_TID`

그러므로 2차원 그리드에서 스레드 전역 번호는<br>
`GLOBAL_TID = (blockIdx.z * (gridDim.x * gridDim.y * NUM_THREAD_IN_BLOCK)) + 2D_GRID_TID`

지금까지 배열 형태의 데이터를 다룰 때 자주 사용하는 인덱싱 형태인 스레드의 전역 번호를 구하는 방법을 알아봤다. 매번 인덱싱 계산 코드를 작성하는 것은 비효율적이기에 symbolic constant로 만들어 헤더 파일에 작성하고 사용하는 것이 좋다.

```cpp
#pragma once

/* Block Index */
#define BID_X blockIdx.x
#define BID_Y blockIdx.y
#define BID_Z blockIdx.z

/* Thread Index */
#define TID_X threadIdx.x
#define TID_Y threadIdx.y
#define TID_Z threadIdx.z

/* Dimension of a grid */
#define Bdim_X blockDim.x
#define Bdim_Y blockDim.y
#define Bdim_Z blockDim.z

#define TID_IN_BLOCK (TID_Z*Bdim_X*Bdim_Y) + TID_Y*Bdim_X + TID_X
#define NUM_THREAD_IN_BLOCK (Bdim_X*Bdim_Y*Bdim_Z)

#define GRID_1D_TID (BID_X * NUM_THREAD_IN_BLOCK) + TID_IN_BLOCK
#define GRID_2D_TID (BID_Y*(Gdim_X * NUM_THREAD_IN_BLOCK) + GRID_1D_TID)
#define GLOBL_TID (BID_Z*(Gdim_Y*Gdim_X*NUM_THREAD_IN_BLOCK) + GRID_2D_TID)
```

지금까지 살펴본 스레드의 전역 번호는 1차원 형태의 데이터를 다룰 때 많이 사용하는 인덱싱 방법이다. 지금부터는 행렬을 다룰 때 사용하는 대표적인 인덱싱 방법을 다뤄본다.

행렬을 다룰 때 사용하는 대표적인 인덱싱 방법은 2차원 스레드 번호를 사용해 각 스레드가 행렬의 담당 원소를 가리키게 하는 것이다. 따라서 2차원 형태의 스레드 레이아웃을 사용하는 것이 가장 직관적이다. 본 항에서는 우선 하나의 블록을 사용하는 경우를 생각해본다.

2차원 스레드 블록을 사용하면 각 스레드는 (x, y)의 2차원 번호를 가진다. 행렬의 각 원소는 (행, 열)의 2차원 번호를 가지며 스레드의 2차원 번호를 이에 매칭할 수 있다. 스레드 번호를 매칭할 때는 x-차원 번호와 y차원 번호를 각각 행과 열에 대응시켜야 한다. 물론 둘 다 가능하지만 조금 더 직관적이게 **x-차원 스레드 번호를 행렬의 열에, y-차원 스레드 번호를 행렬의 행에 대응시킨다**. (보통 행렬은 우측으로 가면 열이 증가하는데 2차원 스레드 블록을 생각해보면 우측으로 가면 `threadIdx`의 값이 증가한다. 행렬의 transpose 형태이기에 위와 같이 설정하는 것이 조금 더 직관적이다.)

![행렬의 행과 열을 선형 메모리 위치로 변환](/assets/img/cuda-parallel-computing/5-2/page24-matrix-index.jpg)

스레드가 담당할 행렬의 원소를 결정했다면 해당 원소에 접근하기 위한 인덱스를 계산해야 한다. 이전에 언급한 것처럼 고차원 데이터도 메모리에는 1차원 형태로 저장되며, 행렬의 경우 위의 그림처럼 한 행이 다 저장된 후 다음 행이 따라오는 형태로 메모리에 배치된다. 따라서 (row, col) 원소의 메모리 속 위치는 행 번호에 행 길이를 곱한 후, 열 번호만큼 더해준 것과 같다.

`index (row, col) = row * (행의 길이) + col`<br>
`= threadIdx.y * COL_SIZE+ threadIdx.x`

지금까지 스레드의 전역 번호를 사용하는 1차원 인덱싱 방법, 그리고 행렬을 다룰 때 자주 사용하는 2차원 인덱싱을 살펴보았다. 앞서 살펴본 두 인덱싱 방법은 범용적으로 많이 사용되지만 절대적인 기준은 아니다. 스레드 레이아웃 설정 및 인덱싱 방법은 다루는 데이터 및 알고리즘에 따라 달라질 수 있으니 목적에 맞게 설계할 수 있어야 한다.

이전에는 `1024 * 1024` 사이즈를 1블록에서 다루었다면 이번에는 행과 열의 크기가 각각 1,024보다 큰 두 행렬 A, B를 더해서 C에 저장해보자. 행렬의 합이기에 세 행렬의 크기는 동일하며 각 원소는 float 형이다.

## 연습1. 2차원 그리드 2차원 블록을 이용한 대규모 사이즈 행렬 합

그리드와 블록 모두 2차원이기 때문에 블록 번호와 스레드 번호 모두 x-차원과 y-차원의 번호를 갖는다. 따라서 x-차원과 y-차원 번호를 행 또는 열로 매칭하는 방식으로 스레드가 행렬의 각 원소를 담당하도록 한다. 여기서는 x-차원의 번호를 열로, y-차원 번호를 행으로 매칭시킨다.

![2차원 그리드와 2차원 블록을 행렬에 대응시키는 도식](/assets/img/cuda-parallel-computing/5-2/page25-grid-matrix.jpg)

이 경우 열은 `(blockIdx.x * blockDim.x) + threadIdx.x`로 유일하게 정해지고<br>
행은 `(blockIdx.y * blockDim.y) + threadIdx.y`로 유일하게 정해진다.

다음으로는 (row, col) 원소의 실제 메모리상 위치를 계산해야 한다. 행렬은 메모리에 행 우선 형태로 저장되며 행렬의 열의 개수가 주어졌을 때 (row, col) 원소의 메모리상 위치는 다음과 같이 계산한다.

`index (row, col) = row * COL_SIZE + col`

커널을 작성하였으니 그리드와 블록의 크기를 결정해보자. 먼저 블록 크기를 결정해야 하며 이전에 언급한 것처럼 블록 내 thread는 1024개를 넘을 수 없기에 각 블록의 크기는 1,024를 넘을 수 없다. 그러므로 블록 크기를 (32 ,32) 크기의 2차원 블록을 사용해 본다.

다음으로 그리드 크기를 결정해야 한다. 그리드 크기는 행렬의 각 행과 열 길이를 생각하면 된다. 앞에서 x-차원을 열로 매칭했으므로 행렬의 `COL_SIZE`를 블록의 x-차원의 길이(`blockDim.x`)로 나누면 x-차원으로 필요한 블록의 개수를 얻을 수 있다. 행은 y-차원으로 매칭했기에 `ROW_SIZE`를 `blockDim.y`로 나누면 필요한 블록의 개수를 알 수 있다. 또한 나누어 떨어지지 않는 경우를 위해 올림 처리해준다.

```cpp
int main()
{
    int COL_SIZE = 1024 * 2;
    int ROW_SIZE = 1024 * 2;
    dim3 blockDim(32, 32);
    dim3 gridDim(ceil((float)COL_SIZE / blockDim.x), ceil((float)ROW_SIZE / blockDim.y));
    matAdd_G2D_B2D <<<gridDim, blockDim>>> (A, B, C, ROW_SIZE, COL_SIZE);
}
```

하지만 올림 처리 때문에 마지막 블록에서 행렬의 크기를 벗어난 위치에 접근하는 오류가 발생할 수 있다. 이러한 잘못된 접근을 방지하기 위해 행렬의 범위를 벗어난 경우 해당 스레드는 아무 일도 하지 않도록 예외 처리하는 코드를 추가해야 한다.

```cpp
__global__ void matAdd_G2D_B2D(float* MatA, float* MatB, float* MatC, int ROW_SIZE, int COL_SIZE)
{
    unsigned int col = threadIdx.x + blockIdx.x * blockDim.x;
    unsigned int row = threadIdx.y + blockIdx.y * blockDim.y;
    unsigned int index = row * COL_SIZE + col;

    if(col<COL_SIZE && row<ROW_SIZE)
        MatC[index] = MatA[index] + MatB[index];
}
```

## 연습2. 1차원 그리드 1차원 블록을 이용한 대규모 사이즈 행렬 합

가장 쉬운 전략은 메모리에 저장되는 모습이 1차원 형태라는 점을 활용하는 것이다. 즉, 스레드 개수가 행렬 크기(전체 원소 개수)와 같도록 블록과 그리드의 크기를 잡는다. 그리고 벡터의 합과 유사하게 각 스레드가 하나의 원소를 담당하도록 한다. 스레드의 x-차원 전역 번호를 행렬의 열에 매칭하면 스레드 번호는 행을 구분할 수 없게 된다. 이는 각 스레드가 본인 담당 열에 대한 모든 행을 처리하도록 하는 방법으로 해결한다.

```cpp
__global__ void matAdd_G1D_B1D(float* MatA, float* MatB, float* MatC, int ROW_SIZE, int COL_SIZE)
{
    unsigned int col = blockIdx.x * blockDim.x + threadIdx.x;
    if (col < COL_SIZE)
    {
        for (int row = 0; row < ROW_SIZE; row++)
        {
            int index = row * COL_SIZE + col;
            MatC[index] = MatA[index] + MatB[index];
        }
    }
}
```

(1차원 그리드, 1차원 블록) 스레드 레이아웃에서 스레드의 전역 번호는 `blockIdx.x * blockDim.x + threadIdx.x`다. 아래 반복문은 각 스레드가 자신이 담당하는 열에 대한 모든 행을 처리하는 부분이다. 예를 들어 스레드가 담당하는 열의 번호가 3인 3 by 5 행렬이라면 (0,3)=3, (1,3)=8, (2,3)=13 인덱스를 순차적으로 계산한다.

```cpp
/*matAdd_G1D_B1D*/
int main()
{
    int COL_SIZE = 1024 * 2;
    int ROW_SIZE = 1024 * 2;
    dim3 blockDim(32);
    dim3 gridDim(ceil((float)COL_SIZE / blockDim.x));
    matAdd_G2D_B2D <<< gridDim, blockDim >>> (A, B, C, ROW_SIZE, COL_SIZE);
}
```

## 연습3. 2차원 그리드 1차원 블록을 이용한 대규모 사이즈 행렬 합

이번 스레드 레이아웃에서는 스레드는 x-차원만 갖고 블록은 x-차원과 y-차원 번호를 모두 갖는다. 따라서 각 차원을 행렬의 행과 열로 대응시키는 전략을 사용할 수 있다.

`Col=(blockIdx.x * blockDim.x) + threadIdx.x`<br>
`row=blockIdx.y`

```cpp
__global__ void matAdd_G2D_B1D(float* MatA, float* MatB, float* MatC, int ROW_SIZE, int COL_SIZE)
{
    unsigned int col = threadIdx.x + blockIdx.x * blockDim.x;
    unsigned int row = blockIdx.y;
    unsigned int index = row * COL_SIZE + col;

    if (col < COL_SIZE && row < ROW_SIZE)
        MatC[index] = MatA[index] + MatB[index];
}
```

```cpp
int main()
{
    int COL_SIZE = 1024 * 2;
    int ROW_SIZE = 1024 * 2;

    dim3 blockDim(32);
    dim3 gridDim(ceil((float)COL_SIZE / blockDim.x), ROW_SIZE);
    matAdd_G2D_B2D <<<gridDim, blockDim>>> (A, B, C, ROW_SIZE, COL_SIZE);
}
```

```cpp
#include "cuda_runtime.h"
#include "device_launch_parameters.h"
#include <iostream>
#include<chrono>
#include <iomanip>

#define ROW (8192)
#define COL (8192)
#define MAT_SIZE (ROW*COL)
#define ID2INDEX(_row,_col) (_row*COL + _col)

using namespace std;
using namespace chrono;

__global__ void matAdd_G2D_B2D(float* MatA, float* MatB, float* MatC, int ROW_SIZE, int COL_SIZE)
{
    unsigned int col = threadIdx.x + blockIdx.x * blockDim.x;
    unsigned int row = threadIdx.y + blockIdx.y * blockDim.y;
    unsigned int index = row * COL_SIZE + col;

    if(col<COL_SIZE && row<ROW_SIZE)
        MatC[index] = MatA[index] + MatB[index];
}

__global__ void matAdd_G1D_B1D(float* MatA, float* MatB, float* MatC, int ROW_SIZE, int COL_SIZE)
{
    unsigned int col = blockIdx.x * blockDim.x + threadIdx.x;
    if (col < COL_SIZE)
    {
        for (int row = 0; row < ROW_SIZE; row++)
        {
            int index = row * COL_SIZE + col;
            MatC[index] = MatA[index] + MatB[index];
        }
    }
}

__global__ void matAdd_G2D_B1D(float* MatA, float* MatB, float* MatC, int ROW_SIZE, int COL_SIZE)
{
    unsigned int col = threadIdx.x + blockIdx.x * blockDim.x;
    unsigned int row = blockIdx.y;
    unsigned int index = row * COL_SIZE + col;

    if (col < COL_SIZE && row < ROW_SIZE)
        MatC[index] = MatA[index] + MatB[index];
}

bool check(const float* hc, const float* dc)
{
    for (size_t i = 0; i < MAT_SIZE; ++i)
    {
        if (hc[i] != dc[i]) return false;
    }
    return true;
}

int main()
{
    // 1) Host 메모리 할당 (첫 코드의 allocNinitMem 대체)
    float* A = new float[MAT_SIZE]; float* B = new float[MAT_SIZE]; float* hC = new float[MAT_SIZE];
    float* C1 = new float[MAT_SIZE]; float* C2= new float[MAT_SIZE]; float* C3 = new float[MAT_SIZE];
    float* dA, * dB, * dC1,*dC2,*dC3;

    // 2) 입력 행렬 생성
    for (size_t i = 0; i < MAT_SIZE; i++)
    {
        A[i] = (float)(rand() % 100);
        B[i] = (float)(rand() % 100);
    }
    // 3) CPU에서 계산
    for (int row = 0; row < ROW; row++)
    {
        for (int col = 0; col < COL; col++)
        {
            hC[ID2INDEX(row, col)] = A[ID2INDEX(row, col)] + B[ID2INDEX(row, col)];
        }
    }

    // 4) Device 메모리 할당
    cudaMalloc(&dA, sizeof(float) * MAT_SIZE); cudaMemset(dA, 0, sizeof(float) * MAT_SIZE);
    cudaMalloc(&dB, sizeof(float) * MAT_SIZE); cudaMemset(dB, 0, sizeof(float) * MAT_SIZE);
    cudaMalloc(&dC1, sizeof(float) * MAT_SIZE); cudaMemset(dC1, 0, sizeof(float) * MAT_SIZE);
    cudaMalloc(&dC2, sizeof(float) * MAT_SIZE); cudaMemset(dC2, 0, sizeof(float) * MAT_SIZE);
    cudaMalloc(&dC3, sizeof(float) * MAT_SIZE); cudaMemset(dC3, 0, sizeof(float) * MAT_SIZE);

    // 5) 예열
    cudaFree(0);
    cudaDeviceSynchronize();

    // 6) Host -> Device 복사
    auto start0 = high_resolution_clock::now();
    cudaMemcpy(dA, A, sizeof(float) * MAT_SIZE, cudaMemcpyHostToDevice);
    cudaMemcpy(dB, B, sizeof(float) * MAT_SIZE, cudaMemcpyHostToDevice);
    auto end0 = high_resolution_clock::now();
    auto duration0 = duration_cast<microseconds>(end0 - start0);

    // 7) kernel 함수 실행

    /*matAdd_G2D_B2D*/
    auto start1 = high_resolution_clock::now();
    dim3 blockDim1(32, 32);
    dim3 gridDim1(ceil((float)COL / blockDim1.x), ceil((float)ROW / blockDim1.y));
    matAdd_G2D_B2D <<<gridDim1, blockDim1>>> (dA, dB, dC1, ROW, COL);
    cudaDeviceSynchronize();
    auto end1 = high_resolution_clock::now();
    auto duration1 = duration_cast<microseconds>(end1 - start1);

    /*matAdd_G1D_B1D*/
    auto start2 = high_resolution_clock::now();
    dim3 blockDim2(512);
    dim3 gridDim2(ceil((float)COL / blockDim2.x));
    matAdd_G1D_B1D <<< gridDim2, blockDim2 >>> (dA, dB, dC2, ROW, COL);
    cudaDeviceSynchronize();
    auto end2 = high_resolution_clock::now();
    auto duration2 = duration_cast<microseconds>(end2 - start2);

    /*matAdd_G2D_B1D*/
    auto start3 = high_resolution_clock::now();
    dim3 blockDim3(512);
    dim3 gridDim3(ceil((float)COL / blockDim3.x), ROW);
    matAdd_G2D_B1D <<<gridDim3, blockDim3>>> (dA, dB, dC3, ROW, COL);
    cudaDeviceSynchronize();
    auto end3 = high_resolution_clock::now();
    auto duration3 = duration_cast<microseconds>(end3 - start3);

    // 8) Device -> Host 복사
    auto start4 = high_resolution_clock::now();
    cudaMemcpy(C1, dC1, sizeof(float) * MAT_SIZE, cudaMemcpyDeviceToHost);
    cudaMemcpy(C2, dC2, sizeof(float) * MAT_SIZE, cudaMemcpyDeviceToHost);
    cudaMemcpy(C3, dC3, sizeof(float) * MAT_SIZE, cudaMemcpyDeviceToHost);
    auto end4 = high_resolution_clock::now();
    auto duration4 = duration_cast<microseconds>(end4 - start4);

    // 9) 검산
    if (check(hC, C1)) { cout << "matAdd_G2D_B2D works well" << endl; }
    else {cout << "matAdd_G2D_B2D fails" << endl;}

    if (check(hC, C2)) { cout << "matAdd_G1D_B1D works well" << endl; }
    else {cout << "matAdd_G1D_B1D fails" << endl;}

    if (check(hC, C3)) { cout << "matAdd_G2D_B1D works well" << endl; }
    else {cout << "matAdd_G2D_B1D fails" << endl;}

    // 10) 시간 출력
    std::cout << "Host -> Device: " << duration0.count() / (double)1000 << " ms" << std::endl;
    std::cout << "Device -> Host: " << duration4.count() / (double)1000 << " ms" << std::endl;
    std::cout << "matAdd_G2D_B2D: " << duration1.count()/(double)1000 << " ms" << std::endl;
    std::cout << "matAdd_G1D_B1D: " << duration2.count()/(double)1000 << " ms" << std::endl;
    std::cout << "matAdd_G2D_B1D: " << duration3.count()/(double)1000 << " ms" << std::endl;

    // 11) GPU 메모리 해제
    cudaFree(dA); cudaFree(dB); cudaFree(dC1); cudaFree(dC2); cudaFree(dC3);

    // 12) CPU 메모리 해제
    delete[] A; delete[] B; delete[] hC; delete[] C1; delete[] C2; delete[] C3;
}
```

| ![원문 실행 화면 32](/assets/img/cuda-parallel-computing/5-2/page30-output-32.png) 32 | ![원문 실행 화면 512](/assets/img/cuda-parallel-computing/5-2/page30-output-512.png) 512 |
| --- | --- |
| ![원문 실행 화면 256](/assets/img/cuda-parallel-computing/5-2/page30-output-256.png) 256 | ![원문 실행 화면 1024](/assets/img/cuda-parallel-computing/5-2/page30-output-1024.png) 1024 |

**출처** · 《3장(수정본).pdf》, 「5. 스레드 레이아웃과 인덱싱」 중 「5.2 스레드 인덱싱」, PDF 21–30쪽.

## 최신 이론·기술 보충

CUDA Programming Guide 13.5는 워프가 전역 메모리에 접근할 때 연속 주소에 접근하는 스레드를 배치해 메모리 트랜잭션을 줄이는 방법을 설명한다. 본문의 행 우선 행렬에서 x-차원을 열에 대응시키면, 같은 행의 인접 스레드는 인접한 원소에 접근한다. 열 번호를 고정한 채 행 전체를 반복하는 예제에서도 같은 반복 시점에 인접 스레드가 서로 이웃한 열을 맡으면 이 주소 배열이 유지된다. [NVIDIA CUDA Programming Guide 13.5, Coalesced Global Memory Accesses](https://docs.nvidia.com/cuda/cuda-programming-guide/02-basics/writing-cuda-kernels.html#coalesced-global-memory-access)
