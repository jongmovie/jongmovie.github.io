---
title: "이자율 모형 I · 13 | 5.1. 단요인이자율모형"
date: 2026-12-24 10:12:06 +0900
categories: ["이자율 모형"]
course_title: "이자율 모형 I"
course_path:
- 제5절 이자율모형의 개요
- 5.1. 단요인이자율모형
tags: [단요인이자율모형, 현물이자율, Vasicek, Hull-White, CIR, BDT]
math: true
series_id: interest-rate-models
series_index: 13
source_volume: 1
source_chapter: "제5절 이자율모형의 개요"
source_section: "5.1. 단요인이자율모형"
source_print_start: 14
source_print_end: 14
source_pdf_start: 21
source_pdf_end: 21
---

## 제5절 이자율모형의 개요

이자율모형은 현물이자율모형과 선도이자율모형으로 나눌 수 있고, 현물이자율모형은 단요인이자율모형(single factor interest model)과 다요인이자율모형(multi factor interest model)으로 나눌 수 있다.

### 5.1. 단요인이자율모형

앞에서 간단히 언급한 Vasicek이자율모형, Hull-White이자율모형 그리고 CIR이자율모형이 대표적인 단요인이자율모형들이다. 이러한 현물이자율모형은 Markov모형이기 때문에, 이 현물이자율과정을 원자산으로 하는 이자율파생상품가치의 해석해가 얻어지는 경우가 많다. 해석해가 얻어지지 않는 경우에도, 계산재무적 기법들을 적용하기가 쉽다는 장점을 갖고 있다. Hull-White이자율모형은 Vasicek이자율모형의 추세계수인 상수 $a$ 대신에 시간함수 $a(t)$를 사용해서 확장한 이자율모형이다. Vasicek이자율모형이나 Hull-White이자율모형을 따르는 현물이자율은 정규분포를 따르기 때문에, 이자율이 음수가 될 확률이 양수인 구조적인 문제를 포함하고 있다. 이에 반해, CIR이자율모형은 확산계수가 현물이자율의 제곱근으로 주어져서, 현물이자율이 음수가 될 확률이 0이라는 장점을 지니고 있다.

현물이자율이 대수정규분포에 따른다고 가정함으로써, 이자율이 음수가 될 수 있는 가능성을 제거한 이자율모형으로서 Black & Derman & Toy (1990)가 제시한 이산시간형 이자율모형인 BDT이자율모형, 그리고 이 BDT이자율모형의 연속시간형인 Dothan이자율모형 (1978)이 있다. 이 Dothan이자율모형을 기하Brown운동이자율모형이라 한다. 기하Brown운동이자율모형을 확장한 것으로는 Black-Karasinski이자율모형 (1991) 등이 있다. 그 외에, 초창기 모형인 Merton이자율모형 (1971), Brennan-Schwartz이자율모형 (1979) 등이 알려져 있다.

**출처** · 최병선, 《이자율 모형 I》, SIRFE Technical Report Series No. 1, 제5절 「이자율모형의 개요」 도입과 5.1 「단요인이자율모형」, 인쇄본 14쪽(PDF 21쪽). [서울대학교 S-Space 공식 서지](https://s-space.snu.ac.kr/handle/10371/174877)

## 최신 이론·기술 보충

QuantLib 1.44(2026년 10월)의 단요인 `HullWhite` 구현에서 추세항은 $\theta(t)-aR(t)$다. 이 구현은 평균회귀 계수 $a$와 변동성 $\sigma$를 상수로 두고, 시간에 따라 달라지는 추세를 통해 입력 이자율기간구조에 맞춘다. 내부에서는 가우시안 상태변수 $x_t$에 결정론적 이동항 $\varphi(t)$를 더해 $R(t)=x_t+\varphi(t)$를 구성한다. 입력 곡선에서 얻은 순간 선도이자율은 이 이동항의 계산에 쓰인다. 교재가 설명한 Vasicek 모형의 시간 의존적 확장을 구현에서 확인할 때는 추세항의 어느 부분에 시간이 들어가는지와 어떤 계수를 상수로 두는지를 확인할 수 있다. [QuantLib 1.44 릴리스](https://github.com/lballabio/QuantLib/releases/tag/v1.44) · [Hull–White 모형 구현](https://github.com/lballabio/QuantLib/blob/v1.44/ql/models/shortrate/onefactormodels/hullwhite.hpp)
