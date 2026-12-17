---
title: "이자율 모형 I · 06 | 4.2. 편미분방정식을 도출하기 위한 첫 번째 단계"
date: 2026-12-17 10:43:27 +0900
categories: ["이자율 모형"]
course_title: "이자율 모형 I"
course_path:
- 제4절 금융상품가치의 편미분방정식
- 4.2. 편미분방정식을 도출하기 위한 첫 번째 단계
tags: [편미분방정식, 할인채, 확률미분방정식, 브라운 운동, 확산계수]
math: true
series_id: interest-rate-models
series_index: 6
source_volume: 1
source_chapter: "제4절 금융상품가치의 편미분방정식"
source_section: "4.2. 편미분방정식을 도출하기 위한 첫 번째 단계"
source_print_start: 7
source_print_end: 7
source_pdf_start: 14
source_pdf_end: 14
---

## 4.2. 편미분방정식을 도출하기 위한 첫 번째 단계

이자율의 변동에 민감한 금융상품가치의 편미분방정식을 도출하기 위한 첫 번째 단계는 문제의 구조(framework)를 설정하는 것이다. 할인채가치들 $B(t,T_1)$과 $B(t,T_2)$의 동적특성을 기술하는 두 확률미분방정식들이 주어졌다고 가정하자. 여기서 $T_1$과 $T_2(>T_1)$는 할인채들의 만기시점들을 나타낸다. 이 할인채가치들은 동일한 Brown운동 $\{W(u)\}$에 따라 변동한다. 편의상 다음과 같은 표기법을 사용하기로 하자.

$$
B_t^{(1)}\doteq B(t,T_1),\qquad B_t^{(2)}\doteq B(t,T_2)
\tag{4.1}
$$

이 할인채가치들이 다음 확률미분방정식들을 만족한다고 가정하자.

$$
dB_t^{(1)}=\mu_1(t,T_1)B_t^{(1)}\,dt+\sigma_1(t,T_1)B_t^{(1)}\,dW(t)
\tag{4.2}
$$

$$
dB_t^{(2)}=\mu_2(t,T_2)B_t^{(2)}\,dt+\sigma_2(t,T_2)B_t^{(2)}\,dW(t)
\tag{4.3}
$$

편의상, $\mu_1\doteq\mu_1(t,T_1)$, $\mu_2\doteq\mu_2(t,T_2)$, $\sigma_1\doteq\sigma_1(t,T_1)$ 그리고 $\sigma_2\doteq\sigma_2(t,T_2)$로 표기하자. 식 (4.2)의 확산항과 식 (4.3)의 확산항은 동일한 Brown운동 $\{W(t)\}$에 의존하지만, 또한 서로 다른 확산모수들 $\sigma_1$과 $\sigma_2$에 의존한다. 각 확률미분방정식에서 추세모수와 확산모수는 $B_t^{(1)}$ 또는 $B_t^{(2)}$에 의존할 수도 있다. 즉, 할인채가치과정이 기하Brown과정일 필요는 없다.

**출처** · 최병선, 《이자율 모형 I》, SIRFE Technical Report Series No. 1, 제4절 「금융상품가치의 편미분방정식」 중 4.2 「편미분방정식을 도출하기 위한 첫 번째 단계」, 인쇄본 7쪽. [서울대학교 S-Space 공식 서지](https://s-space.snu.ac.kr/handle/10371/174877)

## 최신 이론·기술 보충

QuantLib 1.44(2026년 10월)의 Vasicek 구현에서는 평균회귀 속도 $a>0$에 대해 만기 $T$인 할인채 가격이 $A(t,T)\exp[-b(t,T)R(t)]$ 꼴이고, $b(t,T)=(1-e^{-a(T-t)})/a$다. 채권 가격을 단기이자율 $R(t)$로 미분하면 가격의 $-b(t,T)$배가 된다. 단기이자율의 확산항을 $\eta\,dB_t$로 쓰면, 채권 가격의 상대 변화 $dB(t,T)/B(t,T)$의 확산항은 $-b(t,T)\eta\,dB_t$다. 모든 만기가 같은 $dB_t$를 공유하면서도 만기가 길수록 $b(t,T)$가 커진다. 식 (4.2)와 (4.3)의 두 할인채가 같은 충격에 서로 다른 크기로 반응하는 한 사례다. [QuantLib 1.44 릴리스](https://github.com/lballabio/QuantLib/releases/tag/v1.44) · [Vasicek 만기 계수](https://github.com/lballabio/QuantLib/blob/v1.44/ql/models/shortrate/onefactormodels/vasicek.cpp) · [할인채 공식 구현](https://github.com/lballabio/QuantLib/blob/v1.44/ql/models/shortrate/onefactormodel.hpp)
