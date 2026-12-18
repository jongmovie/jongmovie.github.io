---
title: "6장. CUDA 실행 모델"
date: 2026-12-18 11:56:26 +0900
categories: ["병렬 컴퓨팅 (CUDA)"]
course_title: "CUDA 병렬 컴퓨팅"
course_path: ["6장. CUDA 실행 모델"]
tags: [CUDA, GPU, SM, CUDA 코어, 페르미]
series_id: cuda-parallel-computing
series_index: 12
source_chapter: "6장. CUDA 실행 모델"
source_section: "6장. CUDA 실행 모델"
source_pdf_start: 31
source_pdf_end: 31
---

![페르미 스트리밍 멀티프로세서 및 CUDA 코어 도식](/assets/img/cuda-parallel-computing/6/page31-fermi-sm.jpg)

하나의 GPU는 여러 개의 SM을 포함한다. 위 사진은 SM 내부의 모습이다. SM은 여러 개의 CUDA 코어를 가진 연산 장치다. 페르미 아키텍처의 경우 하나의 SM에 32개의 CUDA 코어를 가지고 있다.

## 6.1.2. CUDA 코어

CUDA 코어는 GPU의 가장 기본적인 프로세싱 유닛으로 연산을 수행하는 기본 단위다. CUDA 코어를 확대한 모습을 보면 내부에 FP unit, INT unit과 실제 연산 유닛을 확인할 수 있다.

**출처** · 《3장(수정본).pdf》, 「6장. CUDA 실행 모델」 도입 및 「6.1.2. CUDA 코어」, PDF 31쪽.

## 최신 이론·기술 보충

NVIDIA의 Blackwell Tuning Guide에서는 SM당 동시 상주 워프와 스레드 블록 한도를 CUDA 코어 수와 별개로 제시한다. 예를 들어 컴퓨트 능력 10.0과 12.0은 SM당 최대 상주 워프가 각각 64개와 48개다. 본문의 페르미 도식이 한 SM의 연산 장치를 보여준다면, 이 상주 한도는 각 아키텍처에서 한 SM에 동시에 배치할 수 있는 작업량을 설명한다. [NVIDIA Blackwell Tuning Guide 13.5, Occupancy](https://docs.nvidia.com/cuda/blackwell-tuning-guide/index.html#occupancy)
