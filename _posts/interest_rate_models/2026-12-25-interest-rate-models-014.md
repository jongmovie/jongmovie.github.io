---
title: "이자율 모형 I · 14 | 5.2. 다요인이자율모형"
date: 2026-12-25 10:46:42 +0900
categories: ["이자율 모형"]
course_title: "이자율 모형 I"
course_path:
- 제5절 이자율모형의 개요
- 5.2. 다요인이자율모형
tags: [다요인이자율모형, 수익률곡선, 스프레드 옵션, 아핀일드모형, CIR]
math: true
series_id: interest-rate-models
series_index: 14
source_volume: 1
source_chapter: "제5절 이자율모형의 개요"
source_section: "5.2. 다요인이자율모형"
source_print_start: 14
source_print_end: 15
source_pdf_start: 21
source_pdf_end: 22
---

## 5.2. 다요인이자율모형

단요인이자율모형은 일드곡선의 움직임을 나타내는 최대요인인 평행이동(parallel shift)을 잘 표현하지만, 기울기의 변화나 곡률(curvature)의 변화와 같은 보다 고차원의 변화를 잘 표현하지 못한다. 따라서, 단요인이자율모형을 사용하면, 서로 다른 만기시점들의 이자율변화를 완전히 같은 방향과 같은 크기로 나타낼 수 밖에 없다는 결점이 있다. 즉, 단요인이자율모형은 spread옵션과 같은 장기이자율과 단기이자율의 차이를 원자산으로 하는 이자율파생상품의 가치평가에는 적합하지 않다. 따라서, 이러한 금융상품의 가치평가를 하기 위해서는 2요인 이상의 다요인이자율모형을 사용할 필요가 있다.

Brennan & Schwartz (1982)는 단기이자율과 장단이자율의 차이를 나타내는 2요인이자율모형을 제안했다. 또한 Longstaff & Schwartz (1992)는 CIR이자율모형을 2요인이자율모형으로 확장했다. 다요인CIR이자율모형이라 불리우는 이 모형은 아핀일드모형(affine yield model)의 특수한 형태라고 할 수 있다. 아핀일드모형이란 일드 $R(t,T)$가 현물이자율 $R(t)$의 아핀함수가 되는 모형으로서, 앞에서 다룬 Merton이자율모형, Vasicek이자율모형, Hull-White이자율모형, CIR이자율모형 등을 포함한다.

**출처** · 최병선, 《이자율 모형 I》, SIRFE Technical Report Series No. 1, 제5절 「이자율모형의 개요」 중 5.2 「다요인이자율모형」, 인쇄본 14–15쪽(PDF 21–22쪽). [서울대학교 S-Space 공식 서지](https://s-space.snu.ac.kr/handle/10371/174877)

## 최신 이론·기술 보충

단요인 모형에서도 하나의 충격에 대한 수익률의 민감도는 만기별로 달라질 수 있다. 예를 들어 평균회귀 계수가 $a>0$인 Vasicek 모형에서, 잔존만기 $\tau=T-t$인 할인채의 연속복리 수익률이 현물이자율에 반응하는 계수는 $(1-e^{-a\tau})/(a\tau)$다. 같은 충격이 각 만기에 전달되는 비율이 이 계수로 정해지고, 가능한 순간적인 곡선 변화는 그 한 방향에 놓인다. [QuantLib 1.44 Vasicek 할인채 계수 구현](https://github.com/lballabio/QuantLib/blob/v1.44/ql/models/shortrate/onefactormodels/vasicek.cpp)

QuantLib 1.44(2026년 10월)의 두 요인 가우시안 모형 `G2`의 할인채 가격식은 두 상태변수에 각자의 평균회귀 계수로 계산한 만기별 민감도를 적용한다. 이에 따라 두 충격은 단기와 장기 금리의 차이에 서로 다른 영향을 줄 수 있다. 같은 버전의 `G2SwaptionEngine`은 이 모형을 실물결제 유럽형 스왑션 평가에 사용한다. [QuantLib 1.44 릴리스](https://github.com/lballabio/QuantLib/releases/tag/v1.44) · [G2 할인채 구현](https://github.com/lballabio/QuantLib/blob/v1.44/ql/models/shortrate/twofactormodels/g2.cpp) · [G2 스왑션 엔진](https://github.com/lballabio/QuantLib/blob/v1.44/ql/pricingengines/swaption/g2swaptionengine.hpp)
