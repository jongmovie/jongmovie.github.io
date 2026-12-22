---
title: "이자율 모형 I · 11 | 4.7. 이자율위험의 시장가치"
date: 2026-12-22 10:46:39 +0900
categories: ["이자율 모형"]
course_title: "이자율 모형 I"
course_path:
- 제4절 금융상품가치의 편미분방정식
- 4.7. 이자율위험의 시장가치
tags: [이자율위험의 시장가치, 기르사노프 정리, 위험중립확률측도, 할인채, 현물이자율]
math: true
series_id: interest-rate-models
series_index: 11
source_volume: 1
source_chapter: "제4절 금융상품가치의 편미분방정식"
source_section: "4.7. 이자율위험의 시장가치"
source_print_start: 11
source_print_end: 12
source_pdf_start: 18
source_pdf_end: 19
---

## 4.7. 이자율위험의 시장가치

현물이자율모형 (4.4)의 추세계수 $\alpha(t,R(t))$와 확산계수 $\beta(t,R(t))$를 알고 있다고 가정해도, 실제로 편미분방정식 (4.23)를 이용하기 위해서는 이자율위험의 시장가치 $\lambda_t$를 추정할 필요가 있다. 다음 식을 만족하는 확률변수 $W^Q(t)$를 정의하자.

$$
dW^Q(t)\doteq dW(t)+\lambda_t\,dt
\tag{4.25}
$$

Girsanov정리에서 알 수 있듯이, 확률과정 $\{W^Q(t)\}$가 Brown운동이 되는 합성확률측도 $Q$가 존재한다. 이 $Q$를 위험중립확률측도라 한다. 즉, 위험중립확률측도 $Q$ 하에서 $\{W^Q(t)\}$는 Brown운동이다. 식 (4.4)에 식 (4.25)를 대입하면, 다음과 같이 현물이자율 $R(t)$에 대한 새로운 확률미분방정식을 얻는다.

$$
dR(t)=[\alpha(t,R(t))-\beta(t,R(t))\lambda_t]dt+\beta(t,R(t))\,dW^Q(t)
\tag{4.26}
$$

확률미분방정식 (4.26)의 추세계수는 이자율위험이 조정된 것이다. 또한, 식 (4.15)에 식 (4.25)를 대입하면, 다음 식을 얻는다.

$$
dB(t,T)=[\mu_B-\sigma_B\lambda_t]B(t,T)\,dt+\sigma_B B(t,T)\,dW^Q(t)
\tag{4.27}
$$

이자율위험의 시장가치식 (4.14)를 식 (4.27)에 대입하면, 다음 식을 얻는다.

$$
dB(t,T)=R(t)B(t,T)\,dt+\sigma_B(t,T)B(t,T)\,dW^Q(t)
\tag{4.28}
$$

할인채가치 $B(t,T)$의 추세계수를 $\mu_B=\mu_B(t,T)$에서 현물이자율 $R(t)$로 치환하면, Brown운동은 $\{W(t)\}$에서 $\{W^Q(t)\}$로 바뀐다. 따라서, 현물이자율 $R(t)$의 동적특성의 추세계수를 $\alpha(t,R(t))$에서 $[\alpha(t,R(t))-\beta(t,R(t))\lambda_t]$로 치환해야 한다. 식 (4.26)에서 알 수 있듯이, 편미분방정식 (4.23)에서 $B_R(t,T)$의 계수 $[\alpha(t,R(t))-\beta(t,R(t))\lambda_t]$는 현물이자율의 동적특성에서 위험이 조정된 추세계수이다.

**출처** · 최병선, 《이자율 모형 I》, SIRFE Technical Report Series No. 1, 제4절 「금융상품가치의 편미분방정식」 중 4.7 「이자율위험의 시장가치」, 인쇄본 11–12쪽(PDF 18–19쪽). [서울대학교 S-Space 공식 서지](https://s-space.snu.ac.kr/handle/10371/174877)

## 최신 이론·기술 보충

바시첵 모형에서 $\alpha(t,R(t))=a(b-R(t))$, $\beta(t,R(t))=\sigma$로 두고 $a>0$과 일정한 $\lambda$를 가정하면, 식 (4.26)의 위험 조정 추세는 $a[(b-\sigma\lambda/a)-R(t)]$다. 따라서 이 표기에서는 위험 조정이 장기 평균을 $b-\sigma\lambda/a$로 이동시킨다.

QuantLib 1.44(2026년 10월)의 할인채 가격식은 통상적인 양의 평균회귀 계수에서 장기 평균 항을 $b+\sigma\lambda_{\mathrm{QL}}/a$로 구성한다. 같은 $a,b,\sigma$와 확산 부호에서 이 구현의 장기 평균을 위 식과 맞추면 $\lambda_{\mathrm{QL}}=-\lambda$다. 위험의 시장가치 추정치를 이 구현에 넣을 때는 해당 추정치가 어느 부호로 정의됐는지 확인해야 한다. [QuantLib 1.44 릴리스](https://github.com/lballabio/QuantLib/releases/tag/v1.44) · [Vasicek 할인채 가격 구현](https://github.com/lballabio/QuantLib/blob/v1.44/ql/models/shortrate/onefactormodels/vasicek.cpp)
