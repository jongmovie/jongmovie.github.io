---
title: "이자율 모형 I · 08 | 4.4. 편미분방정식을 도출하기 위한 세 번째 단계"
date: 2026-12-19 10:25:51 +0900
categories: ["이자율 모형"]
course_title: "이자율 모형 I"
course_path:
- 제4절 금융상품가치의 편미분방정식
- 4.4. 편미분방정식을 도출하기 위한 세 번째 단계
tags: [편미분방정식, 할인채, 자기금융, 무재정, 이자율위험의 시장가치]
math: true
series_id: interest-rate-models
series_index: 8
source_volume: 1
source_chapter: "제4절 금융상품가치의 편미분방정식"
source_section: "4.4. 편미분방정식을 도출하기 위한 세 번째 단계"
source_print_start: 8
source_print_end: 9
source_pdf_start: 15
source_pdf_end: 16
---

## 4.4. 편미분방정식을 도출하기 위한 세 번째 단계

이자율의 변동에 민감한 금융상품의 편미분방정식을 도출하는 세 번째 단계에서는 이자율위험의 시장가치(market price of interest rate risk)이라는 개념을 도입한다. 할인채가치의 편미분방정식을 도출하기 위해서는, 시점 $t$에서 두 할인채들로 이루어진 무위험포트폴리오를 구해야 한다. 일반성을 잃지 않고, 첫 번째 할인채 $\Theta_1$단위에 대한 롱포지션을 취하는 동시에 두 번째 할인채 $\Theta_2$단위에 대한 숏포지션을 취한다고 가정하자. 이 포트폴리오의 시점 $t$에서 가치 $P_t$는 다음과 같다.

$$
P_t=\Theta_1B_t^{(1)}-\Theta_2B_t^{(2)}
\tag{4.5}
$$

다음과 같은 포트폴리오무게들을 선택하기로 하자.

$$
\Theta_1=\frac{\sigma_2}{B_t^{(1)}[\sigma_2-\sigma_1]}P_t,\qquad
\Theta_2=\frac{\sigma_1}{B_t^{(2)}[\sigma_2-\sigma_1]}P_t
\tag{4.6}
$$

만일 포트폴리오가치과정 $\{P_t\}$가 자기금융조건(self-financing condition)을 만족하면, 이 포트폴리오가치의 동적특성은 다음과 같다.

$$
dP_t=\Theta_1\,dB_t^{(1)}-\Theta_2\,dB_t^{(2)}
\tag{4.7}
$$

식 (4.2)와 식 (4.3)을 식 (4.7)에 대입하면, 다음 식을 얻는다.

$$
dP_t=\Theta_1[\mu_1 B_t^{(1)}\,dt+\sigma_1 B_t^{(1)}\,dW(t)]
-\Theta_2[\mu_2 B_t^{(2)}\,dt+\sigma_2 B_t^{(2)}\,dW(t)]
\tag{4.8}
$$

다음 식들이 성립한다.

$$
\begin{aligned}
&\Theta_1\sigma_1 B_t^{(1)}-\Theta_2\sigma_2 B_t^{(2)}\\
&=\left\{\frac{\sigma_2}{B_t^{(1)}[\sigma_2-\sigma_1]}\sigma_1 B_t^{(1)}
-\frac{\sigma_1}{B_t^{(2)}[\sigma_2-\sigma_1]}\sigma_2 B_t^{(2)}\right\}P_t=0
\end{aligned}
\tag{4.9}
$$

여기서 첫 번째 등호는 식 (4.6)에 의해서 성립한다. 식 (4.8)과 식 (4.9)에서 알 수 있듯이, 포트폴리오가치의 동적특성은 다음과 같다.

$$
dP_t=[\Theta_1\mu_1B_t^{(1)}-\Theta_2\mu_2B_t^{(2)}]\,dt
\tag{4.10}
$$

식 (4.10)에는 Brown운동의 요인이 없다. 즉, 이 포트폴리오는 완전히 예측가능하다. 식 (4.6)의 포트폴리오무게들은 확률미분방정식 (4.8)에서 확률증분항 $dW(t)$이 삭제되도록 선택되었다. 이것은 Black-Scholes방정식의 도출과 비슷하다. 식 (4.6)을 식 (4.10)에 대입하면, 다음 식을 얻는다.

$$
dP_t=P_t\frac{\sigma_2\mu_1-\sigma_1\mu_2}{\sigma_2-\sigma_1}\,dt
\tag{4.11}
$$

확률미분방정식 (4.11)은 확산항을 포함하지 않으므로, 이 포트폴리오는 무위험이다. 즉, 이 포트폴리오의 수익 $dP_t$는 $R(t)P_t\,dt$와 동일하다. 따라서, 식 (4.11)에서 알 수 있듯이, 다음 식이 성립한다.

$$
P_t\frac{\sigma_2\mu_1-\sigma_1\mu_2}{\sigma_2-\sigma_1}\,dt=R(t)P_t\,dt
\tag{4.12}
$$

식 (4.12)를 정리하면, 다음과 같다.

$$
\frac{\mu_1-R(t)}{\sigma_1}=\frac{\mu_2-R(t)}{\sigma_2}
\tag{4.13}
$$

식 (4.13)에서 알 수 있듯이, 만기시점이 서로 다른 할인채들의 위험프리미엄들을 각 할인채의 변동성으로 나눈 값들은 동일하다. 즉, 변동성 당(per volatility) 위험프리미엄은 할인채의 만기시점에 관계없이 동일하다. 이를 달리 말하면, 할인채들의 Sharpe비(Sharpe ratio)들이 동일하다. 즉, 변동성이 높은 할인채에는 그에 걸맞은 높은 위험프리미엄이 있다. 만일 어떤 할인채가치의 변동이 다른 추가적인 Brown운동 $\{W^*(t)\}$에 의존한다면, 무재정조건 하에서 이 할인채의 변동성 당 위험프리미엄은 다른 할인채의 것과는 다를 것이다. 할인채의 만기시점은 임의로 선택되었으므로, 동일한 Brown운동 $\{W(t)\}$에 의해 움직이는 모든 할인채가치들에 대하여 식 (4.13)이 성립한다. 따라서, 임의의 만기시점 $T(>t)$에 대해서, 다음 식을 만족하는 $\lambda(t,R(t))$가 존재한다.

$$
\frac{\mu_B-R(t)}{\sigma_B}=\lambda(t,R(t))
\tag{4.14}
$$

여기서 $\mu_B\doteq\mu_B(t,T)$와 $\sigma_B\doteq\sigma_B(t,T)$는 각각 만기시점 $T$인 할인채가치의 시점 $t$에서 확률미분방정식의 추세모수와 확산모수이다. 앞에서도 언급했듯이, 이 $\lambda(t,R(t))$를 이자율위험의 시장가치라 한다. 이자율위험의 시장가치 $\lambda(t,R(t))$는 $R(t)$와 $t$의 함수이다. 이후 이 종속관계를 염두에 두면서, $\lambda(t,R(t))$를 간단히 $\lambda_t$로 표기하자. 이 $\lambda_t$가 할인채의 만기시점에 의존하지 않는다는 것이 이자율모형의 무재정조건이다. Black-Scholes환경에서도 같은 형태의 주식위험의 시장가치(market price of equity risk)가 존재했지만, 이를 명시적으로 Black-Scholes방정식에 사용하지는 않았다. 그러나, 이자율의 변동에 민감한 금융상품가치에 대한 편미분방정식을 도출하는데는 이자율위험의 시장가치 $\lambda_t$를 명시적으로 사용해야만 한다.

**출처** · 최병선, 《이자율 모형 I》, SIRFE Technical Report Series No. 1, 제4절 「금융상품가치의 편미분방정식」 중 4.4 「편미분방정식을 도출하기 위한 세 번째 단계」, 인쇄본 8–9쪽(PDF 15–16쪽). [서울대학교 S-Space 공식 서지](https://s-space.snu.ac.kr/handle/10371/174877)

## 최신 이론·기술 보충

뉴욕 연은은 Adrian, Crump, Moench의 기간구조 모형(2013년)을 이용해 미국 국채의 1~10년 만기별 적합 수익률, 해당 기간의 평균 단기금리 기대치, 기간프리미엄 추정치를 공개한다. 공개 차트 데이터에는 2026년 11월 말 관측치가 포함되어 있다. [뉴욕 연은 국채 기간프리미엄](https://www.newyorkfed.org/research/data_indicators/term-premia-tabs#/interactive) · [ACM 모형 연구, 2013년 개정](https://www.newyorkfed.org/research/staff_reports/sr340.html)

식 (4.14)의 $\lambda_t$는 단일 공통 충격에 대한 할인채의 순간 초과수익률을 그 충격의 노출로 나눈 값이다. 뉴욕 연은이 제공하는 기간프리미엄은 채권 만기까지의 금리 변동 위험에 대한 보상을 수익률 수준에서 추정한 값이다. 같은 충격을 공유하는 채권의 $\lambda_t$가 만기에 무관하더라도, 채권마다 충격에 대한 노출과 만기까지의 기간이 다르므로 수익률에 반영되는 위험 보상은 서로 다를 수 있다. [뉴욕 연은 차트 원자료](https://www.newyorkfed.org/medialibrary/media/research/data_indicators/acmPlot_data.csv)
