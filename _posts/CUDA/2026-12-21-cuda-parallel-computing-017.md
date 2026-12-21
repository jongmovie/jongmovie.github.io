---
title: "7.2 스레드 인덱싱"
date: 2026-12-21 11:18:04 +0900
categories: ["병렬 컴퓨팅 (CUDA)"]
course_title: "CUDA 병렬 컴퓨팅"
course_path: ["7.2 스레드 인덱싱"]
tags: [CUDA, 행렬 곱셈, 스레드 인덱싱]
series_id: cuda-parallel-computing
series_index: 17
source_chapter: "7장. 행렬 곱셈"
source_section: "7.2 스레드 인덱싱"
source_pdf_start: 39
source_pdf_end: 39
---

스레드 레이아웃을 결정한 후에는 커널에서 각 스레드가 접근할 데이터의 위치를 결정하는 스레드 인덱싱 작업을 해야 한다. 결과 행렬 C를 기준으로 스레드 레이아웃을 설정함에 따라, 각 스레드가 접근해야 하는 데이터는 다음과 같다.

① 결과 행렬 C 중 스레드가 담당하는 원소<br>
② 담당하는 C의 원소를 계산하기 위한 입력 행렬 A의 한 행과 B의 한 열

**출처** · 《3장(수정본).pdf》, 「7장. 행렬 곱셈」 중 「7.2 스레드 인덱싱」, PDF 39쪽의 7.3절 직전까지.

## 최신 이론·기술 보충

CUDA Runtime API 13.5의 `cudaMallocPitch`는 2차원 배열을 할당할 때 행 사이에 정렬용 여백을 둘 수 있다. 이 경우 행의 시작 주소는 배열의 시작 주소에 행 번호와 `pitch`의 곱을 더해 구한다. `pitch`는 바이트 단위다. 본문에서 스레드가 읽거나 쓸 행과 열을 결정한 뒤, 실제 메모리 주소를 구할 때는 해당 배열을 할당할 때 받은 행 간격을 적용한다. [NVIDIA CUDA Runtime API 13.5, cudaMallocPitch](https://docs.nvidia.com/cuda/cuda-runtime-api/group__CUDART__MEMORY.html#group__cudart__memory_1ga32bd7a39135594788a542ae72217775c)
