---
title: "이자율 모형 I · 10 | 4.6. 편미분방정식을 도출하기 위한 다섯 번째 단계"
date: 2026-12-21 10:41:28 +0900
categories: ["이자율 모형"]
course_title: "이자율 모형 I"
course_path:
- 제4절 금융상품가치의 편미분방정식
- 4.6. 편미분방정식을 도출하기 위한 다섯 번째 단계
tags: [편미분방정식, 할인채, 무재정, 이자율위험의 시장가치, 말기조건]
math: true
series_id: interest-rate-models
series_index: 10
source_volume: 1
source_chapter: "제4절 금융상품가치의 편미분방정식"
source_section: "4.6. 편미분방정식을 도출하기 위한 다섯 번째 단계"
source_print_start: 10
source_print_end: 11
source_pdf_start: 17
source_pdf_end: 18
---

## 4.6. 편미분방정식을 도출하기 위한 다섯 번째 단계

이자율의 변동에 민감한 금융상품가치의 편미분방정식을 도출하는 다섯 번째 단계는 무재정조건을 식 (4.20)과 식 (4.21)에 적용하는 것이다. 식 (4.21)이 미지의 $\mu_B$를 포함하고 있는 것을 제외하면, 식 (4.21) 자체가 편미분방정식이다. 식 (4.21)에서 이 미지의 $\mu_B$를 제거하기 위해서, 무재정조건을 사용하기로 하자. 모든 할인채가치들이 동일한 Brown운동에 의해 움직인다고 가정하고 있으므로, 이 할인채가치들 사이에는 무재정조건이 존재해야 한다. 식 (4.14)에서 알 수 있듯이, 이자율위험의 시장가치 $\lambda_t$가 할인채의 만기시점 $T$에 의존하지 않는다는 것이 무재정조건이다. 표준적 Black-Scholes식을 구할 때는 $\mu_B$를 상수인 현물이자율 $r$로 치환하면 되었다. 그러나, 식 (4.21)의 우변에서 현물이자율의 추세계수 $\alpha(t,R(t))$를 사용하고 있기 때문에, 이러한 단순한 치환은 불가능하다. 만일 식 (4.21)에서 $\mu_B$를 $R(t)$로 치환한다면, 현물이자율의 추세계수 $\alpha(t,R(t))$도 위험중립이 되도록 조정해야만 한다. 그러나, $R(t)$는 시장에서 거래되는 금융상품의 가치가 아니므로, 이러한 조정이 어떻게 이루어져야 하는지가 명확하지 않다. 이러한 문제를 이자율위험의 시장가치 $\lambda_t$를 이용해서 다음과 같이 해결할 수 있다. 식 (4.14)를 식 (4.20)에 대입하면, 다음 식을 얻는다.

$$
\mu_B B(t,T)=R(t)B(t,T)+\beta(t,R(t))B_R(t,T)\lambda_t
\tag{4.22}
$$

식 (4.21)과 식 (4.22)에서 $\mu_B B(t,T)$를 소거하면, 다음 식이 성립한다.

$$
\begin{aligned}
&[\alpha(t,R(t))-\beta(t,R(t))\lambda_t]B_R(t,T)+B_t(t,T)\\
&\quad +\frac{1}{2}\beta^2(t,R(t))B_{RR}(t,T)-R(t)B(t,T)=0
\end{aligned}
\tag{4.23}
$$

식 (4.23)이 할인채가치 $B(t,T)$의 편미분방정식이다. 그러나, 편미분방정식 (4.23)에는 미지인 이자율위험의 시장가치 $\lambda_t$가 모수로 포함되어 있음에 유의하라. 편미분방정식 (4.23)에 대한 말기조건은 표준적 Black-Scholes방정식의 경우보다 훨씬 간단하다. 만기시점 $T$에서 그 때의 현물이자율의 수준에 상관없이 할인채의 가치는 1이다. 즉, 다음 식이 성립한다.

$$
B(T,T)=1
\tag{4.24}
$$

**출처** · 최병선, 《이자율 모형 I》, SIRFE Technical Report Series No. 1, 제4절 「금융상품가치의 편미분방정식」 중 4.6 「편미분방정식을 도출하기 위한 다섯 번째 단계」, 인쇄본 10–11쪽(PDF 17–18쪽). [서울대학교 S-Space 공식 서지](https://s-space.snu.ac.kr/handle/10371/174877)

## 최신 이론·기술 보충

QuantLib 1.44(2026년 10월)의 Hull–White 모형은 단위 액면 할인채의 가격을 $A(t,T)\exp[-b(t,T)R(t)]$로 계산한다. $b(t,T)$는 코드의 `B(t,T)`에 해당하는 만기 계수다. $t=T$에서 $b(T,T)=0$이 되고, $A(T,T)$에 들어가는 할인계수의 비율도 1이 된다. 따라서 현물이자율 $R(T)$의 값에 관계없이 가격이 1이 되어 식 (4.24)의 말기조건을 만족한다. [QuantLib 1.44 릴리스](https://github.com/lballabio/QuantLib/releases/tag/v1.44) · [Hull–White 할인채 계수](https://github.com/lballabio/QuantLib/blob/v1.44/ql/models/shortrate/onefactormodels/hullwhite.cpp) · [만기 계수 구현](https://github.com/lballabio/QuantLib/blob/v1.44/ql/models/shortrate/onefactormodels/vasicek.cpp)
