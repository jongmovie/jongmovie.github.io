---
title: "이자율 모형 I · 04 | 제3절 Black-Scholes환경과 이자율의 변동"
date: 2026-12-15 10:38:12 +0900
categories: ["이자율 모형"]
course_title: "이자율 모형 I"
course_path: ["제3절 Black-Scholes환경과 이자율의 변동"]
tags: [Black-Scholes, 이자율의 변동, 할인채, 편미분방정식, Feynman-Kac]
math: true
series_id: interest-rate-models
series_index: 4
source_volume: 1
source_chapter: "제3절 Black-Scholes환경과 이자율의 변동"
source_section: "제3절 Black-Scholes환경과 이자율의 변동"
source_print_start: 5
source_print_end: 5
source_pdf_start: 12
source_pdf_end: 12
---

## 제3절 Black-Scholes환경과 이자율의 변동

표준적 Black-Scholes환경에서, 원자산을 $S(u)$로 하는 금융파생상품의 시점 $t$에서 무재정가치 $F(t,S(t))$는 다음 Black-Scholes방정식을 만족한다.

$$
-rF+\frac{\partial F}{\partial t}
+rS(t)\frac{\partial F}{\partial S}
+\frac{1}{2}\sigma^2 S^2(t)\frac{\partial^2 F}{\partial S^2}=0
\tag{3.1}
$$

여기서 상수 $r$은 무위험이자율이다. 편미분방정식 (3.1)에 해당하는 말기조건은 만기시점 $T$에서 지불금액 $F(T,S(T))$이다. 예를 들어, 만기시점 $T$에 행사가격이 $K$인 유럽형콜옵션인 경우에, 말기조건은 다음과 같다.

$$
F(T,S(T))=[S(t)-K]^+
\tag{3.2}
$$

편미분방정식 (3.1)의 해는 다음과 같이 위험중립확률측도 $Q$에서 계산된 조건부기대값이다.

$$
F(t,S(t))=E_t^Q\bigl(e^{-r\tau}F(T,S(T))\bigr)
\tag{3.3}
$$

여기서 $\tau\doteq T-t$이다.

지금부터는 이자율의 변동에 민감한 금융상품의 가치평가에 대해서 생각해보자. 이자율의 변동에 민감한 금융상품의 경우에도 식 (3.1)과 비슷한 편미분방정식을 얻을 수 있다. 예를 들어, Black-Scholes방정식의 도출하는 방법과 비슷한 방법으로 할인채가치에 대한 편미분방정식을 유도할 수 있다. 우선 무위험포트폴리오를 구축하고, 이 무위험포트폴리오의 결정적 수익률이 단기금융계좌(money market account)에 순간적으로 투자한 수익률과 동일하다고 하면, 원하는 편미분방정식이 도출된다. 또한, 이자율의 변동에 민감한 금융상품가치를 식 (3.3)과 비슷하게 조건부기대값을 사용해서 나타낼 수도 있다. 예를 들어, 현물이자율이 시점 $u$에서 $R(u)$인 만기시점이 $T$인 할인채의 시점 $t$에서 가치 $B(t,T)$는 다음 식을 만족한다.

$$
B(t,T)=E_t^Q\left(\exp\left(-\int_t^T R(s)\,ds\right)\right)
\tag{3.4}
$$

식 (3.1)과 같은 편미분방정식의 해와 식 (3.3)의 기대값이 동일한 금융상품가치를 나타내므로, 이 편미분방정식의 해와 이 기대값 사이에는 어떤 연관성이 있어야 한다. 이 연관성은 확률해석에서 이미 잘 알려져 있다. 확률해석에서는 Ito확산과정의 생성연산자(generator), Kolmogorov의 후진방정식(backward equation), 그리고 Feynman-Kac식을 사용해서 이러한 문제를 다루고 있다. 이러한 기법들을 이용해서, 식 (3.4)와 같은 형태의 조건부기대값이 주어졌을 때, 이에 대응하는 편미분방정식을 얻을 수 있다. 또한, 그 역도 가능하다.

**출처** · 최병선, 《이자율 모형 I》, SIRFE Technical Report Series No. 1, 제3절 「Black-Scholes환경과 이자율의 변동」, 인쇄본 5쪽. [서울대학교 S-Space 공식 서지](https://s-space.snu.ac.kr/handle/10371/174877)

## 최신 이론·기술 보충

QuantLib 1.44(2026년 10월)의 단요인 Hull–White 유한차분 연산자는 원문이 설명하는 생성연산자와 할인항의 역할을 코드에서 보여 준다. 상태변수 $x$에서 1차·2차 공간 미분을 유한차분으로 근사하고, 평가 함수에 곱하는 할인항에는 해당 상태의 단기이자율을 사용한다. 구현에서는 시간 격자의 한 구간 $[t_1,t_2]$에서 $R(t,x)=x+\varphi(t)$의 시간 의존 부분 $\varphi(t)$를 두 끝점의 평균으로 근사한다. 이렇게 하면 원문 식 (3.4)의 경로별 할인과 대응되는 편미분방정식의 할인항을 시간 격자에 반영할 수 있다. [QuantLib 1.44 릴리스](https://github.com/lballabio/QuantLib/releases/tag/v1.44) · [Hull–White 유한차분 연산자](https://github.com/lballabio/QuantLib/blob/v1.44/ql/methods/finitedifferences/operators/fdmhullwhiteop.cpp)
