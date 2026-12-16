---
title: "4.1.2 CUDA 스레드 계층을 위한 내장 변수들"
date: 2026-12-16 11:58:25 +0900
categories: ["병렬 컴퓨팅 (CUDA)"]
course_title: "CUDA 병렬 컴퓨팅"
course_path: ["4.1.2 CUDA 스레드 계층을 위한 내장 변수들"]
tags: [CUDA, gridDim, blockIdx, blockDim, threadIdx]
series_id: cuda-parallel-computing
series_index: 7
source_chapter: "4장. CUDA 스레드 계층"
source_section: "4.1.2 CUDA 스레드 계층을 위한 내장 변수들"
source_pdf_start: 14
source_pdf_end: 16
---

스레드들이 자신이 처리할 데이터가 무엇인지 알기 위해서는 자신이 어떤 블록에 속해 있는지, 블록 내 자신의 스레드 번호를 알아야 한다. CUDA는 현재 그리드 및 블록의 형태와 각 스레드가 자신이 속한 블록 번호, 그리고 자신의 스레드 번호를 확인할 수 있는 내장 변수를 제공한다. 내장 변수의 값은 커널이 실행될 때 결정되며 각 스레드는 자신에게 할당된 내장 변수 값을 참조할 수 있다.

![그리드 크기 (3, 3, 1)과 블록 인덱스 (2, 2, 0)를 표시한 원문 도식.](/assets/img/cuda-parallel-computing/4-1-2/page15-grid-dim.png)

## 가. gridDim

gridDim은 그리드의 형태 정보를 담고 있는 구조체형 내장 변수로 x, y, z 멤버가 각각 첫 번째 차원부터 마지막 세 번째 차원의 크기를 담고 있다. 각 차원의 길이는 자연수로 정의된다. 위 그림은 첫 번째 차원(x-차원)의 크기가 3, 두 번째 차원(y-차원)의 크기가 3, 세 번째 차원(z-차원)의 크기가 1인 그리드의 예다. 즉, 실제로는 2차원 형태 그리드지만 사용하지 않는 차원의 크기는 1로 표현한다. 따라서 위의 예시의 경우 gridDim.x, gridDim.y, gridDim.z는 각각 3, 3, 1의 값을 가진다. gridDim 내장 변수는 커널 내 모든 스레드가 공유한다.

## 나. blockIdx

blockIdx는 현재 스레드가 속한 블록의 번호를 담고 있는 구조체형 내장 변수다. 그리드 내 블록들은 서로 다른 블록 번호를 가지며, 그리드의 형태에 따라 최대 3차원의 번호를 가질 수 있다. 그리고 gridDim에서와 마찬가지로 각 차원은 x, y, z 멤버 변수로 표현된다. blockIdx 내장 변수는 한 블록에 속한 스레드들이 모두 공유하게 된다.

## 다. blockDim

blockDim은 블록의 형태 정보를 담고 있는 구조형 내장 변수로 x, y, z 멤버 변수가 각 차원의 크기를 담고 있다. 각 차원의 길이는 자연수로 정의된다. 다음의 경우 blockDim.x, blockDim.y, blockDim.z는 각각 4, 3, 1의 값을 가진다. 커널이 실행될 때 그리드 및 블록 형태가 결정되며, 한 그리드 내 모든 블록은 동일한 형태를 가진다. 따라서 blockDim은 그리드 내 모든 스레드가 공유하게 된다.

![블록 (1, 1) 안에서 스레드가 4열 3행으로 배치된 원문 도식.](/assets/img/cuda-parallel-computing/4-1-2/page16-thread-dim.jpg)

## 라. threadIdx

threadIdx는 블록 내에서 현재 스레드가 부여받은 스레드 번호를 담고 있는 구조체형 내장 변수다. 한 블록 내 스레드들은 서로 다른 스레드 번호를 가지며 블록 형태에 따라 최대 3차원의 번호를 가질 수 있다. 위 그림은 2차원 블록의 예로 블록에 포함된 스레드들이 2차원의 스레드 번호를 가지는 것을 확인할 수 있다. 스레드 번호는 블록 번호와 마찬가지로 0번부터 시작한다. 2차원 블록으로 z-차원 번호는 사용되지 않으며, 이 경우 모든 스레드의 z-차원 번호가 0이 된다. 즉 위의 예시에서 마지막 스레드를 예로 들면 threadIdx.x, threadIdx.y, threadIdx.z는 각각 3, 2, 0이 된다.

**출처** · 《3장(수정본).pdf》, 「4장. CUDA 스레드 계층」 중 「4.1.2 CUDA 스레드 계층을 위한 내장 변수들」, PDF 14–16쪽. 16쪽의 4.2 제목 직전까지다.

## 최신 이론·기술 보충

CUDA Programming Guide 13.5에 따르면 컴퓨트 능력 9.0 이상에서는 여러 스레드 블록을 **스레드 블록 클러스터**로 묶을 수 있다. 블록에 클러스터 내 위치가 추가되어도 그리드 크기와 각 블록의 그리드 내 인덱스는 유지된다. 따라서 원문의 `gridDim`과 `blockIdx`를 사용한 그리드 좌표 계산은 클러스터를 지정한 경우에도 같은 의미를 갖는다. 클러스터 내 블록은 같은 GPC에서 함께 스케줄되며, 클러스터 단위로 동기화하거나 통신할 수 있다. [NVIDIA CUDA Programming Guide 13.5 · Thread Block Clusters](https://docs.nvidia.com/cuda/cuda-programming-guide/01-introduction/programming-model.html#thread-block-clusters)
