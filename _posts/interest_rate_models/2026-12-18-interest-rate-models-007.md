---
title: "이자율 모형 I · 07 | 4.3. 편미분방정식을 도출하기 위한 두 번째 단계"
date: 2026-12-18 10:24:44 +0900
categories: ["이자율 모형"]
course_title: "이자율 모형 I"
course_path:
- 제4절 금융상품가치의 편미분방정식
- 4.3. 편미분방정식을 도출하기 위한 두 번째 단계
tags: [편미분방정식, 현물이자율, 확률미분방정식, 마르코프성, 모수조정]
math: true
series_id: interest-rate-models
series_index: 7
source_volume: 1
source_chapter: "제4절 금융상품가치의 편미분방정식"
source_section: "4.3. 편미분방정식을 도출하기 위한 두 번째 단계"
source_print_start: 7
source_print_end: 8
source_pdf_start: 14
source_pdf_end: 15
---

## 4.3. 편미분방정식을 도출하기 위한 두 번째 단계

이자율의 변동에 민감한 금융상품가치의 편미분방정식을 도출하는 두 번째 단계에서는 이자율모형을 가정한다. 현물이자율 $R(t)$가 다음 확률미분방정식을 만족한다고 하자.

$$
dR(t)=\alpha(t,R(t))\,dt+\beta(t,R(t))\,dW(t)
\tag{4.4}
$$

여기서 추세계수 $\alpha(t,R(t))$와 확산계수 $\beta(t,R(t))$는 기지라고 가정하자. 즉, 이 계수들을 과거의 데이터로부터 추정하거나 또는 시장가격으로부터 측정했다고 가정하자. 또한, $\{W(t)\}$는 진짜확률측도 $P$에서 Brown운동임을 유의하라. 확률미분방정식 (4.4)의 중요한 제약은 추세계수 $\alpha(t,R(t))$와 확산계수 $\beta(t,R(t))$가 시점 $t$의 현물이자율 $R(t)$에만 의존한다는 것이다. 즉, 과거시점 $s(<t)$의 현물이자율 $R(s)$는 추세계수와 확산계수에 영향을 미치지 않는다. 실제시장에서 관찰되는 현물이자율과정 $\{R(t)\}$는 이러한 Markov성을 갖지 못한다. 그럼에도 불구하고, 고전적 접근법에서는 $\{R(t)\}$의 Markov성을 합리적 근사로 가정한다. 다양한 형태의 추세계수 $\alpha(t,R(t))$와 확산계수 $\beta(t,R(t))$, 즉 다양한 현물이자율모형들이 제안되고 있다. 현물이자율모형을 구축하는 가장 큰 목적은 이자율에 민감한 금융상품의 가치를 평가하는 것이다. 지나치게 복잡한 현물이자율모형은 모수추정(parameter estimation)이나 모수조정(parameter calibration)이 어렵고, 따라서 실무에서 사용할 수 없는 경우도 많다. 이 노트에서는 이자율에 민감한 금융상품의 가치평가에 이용되고 있는 대표적인 현물이자율모형들을 다루고자 한다.

**출처** · 최병선, 《이자율 모형 I》, SIRFE Technical Report Series No. 1, 제4절 「금융상품가치의 편미분방정식」 중 4.3 「편미분방정식을 도출하기 위한 두 번째 단계」, 인쇄본 7–8쪽(PDF 14–15쪽). [서울대학교 S-Space 공식 서지](https://s-space.snu.ac.kr/handle/10371/174877)

## 최신 이론·기술 보충

QuantLib 1.44(2026년 10월)의 이요인 가우스 모형 G2++에서는 단기이자율을 $R(t)=\varphi(t)+x_t+y_t$로 둔다. $x_t$와 $y_t$는 각각 평균회귀 속도 $a$와 $b$를 갖는 요인이고, 시간함수 $\varphi(t)$는 현재 수익률곡선에 맞춘다. 단기이자율의 추세에는 $-a x_t-b y_t$가 들어간다. $a$와 $b$가 다르면 같은 시점에 $R(t)$가 같은 두 상태라도 두 요인의 구성에 따라 추세가 달라질 수 있다. 식 (4.4)의 단일 상태 가정을 확장해 두 요인 $(x_t,y_t)$를 함께 추적하는 사례다. [QuantLib 1.44 릴리스](https://github.com/lballabio/QuantLib/releases/tag/v1.44) · [G2++ 공식 구현](https://github.com/lballabio/QuantLib/blob/v1.44/ql/models/shortrate/twofactormodels/g2.hpp)
