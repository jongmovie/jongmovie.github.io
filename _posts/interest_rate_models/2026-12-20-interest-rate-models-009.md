---
title: "이자율 모형 I · 09 | 4.5. 편미분방정식을 도출하기 위한 네 번째 단계"
date: 2026-12-20 10:51:42 +0900
categories: ["이자율 모형"]
course_title: "이자율 모형 I"
course_path:
- 제4절 금융상품가치의 편미분방정식
- 4.5. 편미분방정식을 도출하기 위한 네 번째 단계
tags: [편미분방정식, 할인채, 이토–되블린 보조정리, 확률미분방정식, 금리 민감도]
math: true
series_id: interest-rate-models
series_index: 9
source_volume: 1
source_chapter: "제4절 금융상품가치의 편미분방정식"
source_section: "4.5. 편미분방정식을 도출하기 위한 네 번째 단계"
source_print_start: 9
source_print_end: 10
source_pdf_start: 16
source_pdf_end: 17
---

## 4.5. 편미분방정식을 도출하기 위한 네 번째 단계

이자율의 변동에 민감한 금융상품의 편미분방정식을 도출하는 네 번째 단계는 할인채가치 $B(t,T)$에 Ito-Doeblin보조정리를 적용하는 것이다. 만기시점이 $T$인 할인채의 무재정가치 $B(t,T)$가 다음 확률미분방정식을 만족한다.

$$
dB(t,T)=\mu_B(t,T)B(t,T)\,dt+\sigma_B(t,T)B(t,T)\,dW(t)
\tag{4.15}
$$

여기서 $\{W(t)\}$는 진짜확률측도 $P$에서 Brown운동이다. 확률미분방정식 (4.15)는 확률미분방정식 (4.2)와 확률미분방정식 (4.3)을 일반적인 형태로 표현한 것이다. 할인채가치 $B(t,T)$는 현물이자율과정 $\{R(u)\}$의 함수이다. 따라서, 할인채가치 $B(t,T)$에 Ito-Doeblin보조정리를 적용하면, 다음 식이 성립한다.

$$
\begin{aligned}
dB(t,T)&=B_t(t,T)\,dt+B_R(t,R(t))\,dR(t)\\
&\quad+\frac{1}{2}\beta^2(t,R(t))B_{RR}(t,T)\,dt
\end{aligned}
\tag{4.16}
$$

여기서 다음 식들이 성립한다.

$$
B_t(t,T)\doteq\frac{\partial B(t,T)}{\partial t}
\tag{4.17}
$$

$$
B_R(t,T)\doteq\frac{\partial B(t,T)}{\partial R(t)},\qquad
B_{RR}(t,T)\doteq\frac{\partial^2 B(t,T)}{\partial R^2(t)}
\tag{4.18}
$$

식 (4.4)를 식 (4.16)에 대입하면, 다음 식을 얻는다.

$$
\begin{aligned}
dB(t,T)
&=\left[B_t(t,T)+\alpha(t,R(t))B_R(t,T)
+\frac{1}{2}\beta^2(t,R(t))B_{RR}(t,T)\right]dt\\
&\quad+\beta(t,R(t))B_R(t,T)\,dW(t)
\end{aligned}
\tag{4.19}
$$

식 (4.15)와 식 (4.19)로부터, 다음 식들이 성립함을 알 수 있다.

$$
\sigma_B B(t,T)=\beta(t,R(t))B_R(t,T)
\tag{4.20}
$$

$$
\mu_B B(t,T)=B_t(t,T)+\alpha(t,R(t))B_R(t,T)
+\frac{1}{2}\beta^2(t,R(t))B_{RR}(t,T)
\tag{4.21}
$$

여기서 $\mu_B\doteq\mu_B(t,T)$이고 $\sigma_B\doteq\sigma_B(t,T)$이다.

**출처** · 최병선, 《이자율 모형 I》, SIRFE Technical Report Series No. 1, 제4절 「금융상품가치의 편미분방정식」 중 4.5 「편미분방정식을 도출하기 위한 네 번째 단계」, 인쇄본 9–10쪽(PDF 16–17쪽). [서울대학교 S-Space 공식 서지](https://s-space.snu.ac.kr/handle/10371/174877)

## 최신 이론·기술 보충

QuantLib 1.44(2026년 10월)의 Hull–White 유한차분 연산자는 단기금리를 시간에 따른 이동항과 상태변수 $x$의 합으로 나타낸다. 격자에서 1차 미분에는 추세계수 $-ax$를, 2차 미분에는 확산분산의 절반인 $\sigma^2/2$를 곱한다. 식 (4.19)의 추세항에서는 현물이자율에 대한 1차 미분과 2차 미분에 각각 같은 역할의 계수가 붙는다. 이 구현은 그 두 항을 수치 격자에 옮긴 사례다. [QuantLib 1.44 릴리스](https://github.com/lballabio/QuantLib/releases/tag/v1.44) · [Hull–White 유한차분 연산자 구현](https://github.com/lballabio/QuantLib/blob/v1.44/ql/methods/finitedifferences/operators/fdmhullwhiteop.cpp)
