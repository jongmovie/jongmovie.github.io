---
title: "이자율 모형 I · 15 | 5.3. 선도이자율모형"
date: 2026-12-26 10:13:09 +0900
categories: ["이자율 모형"]
course_title: "이자율 모형 I"
course_path:
- 제5절 이자율모형의 개요
- 5.3. 선도이자율모형
tags: [선도이자율모형, HJM, BGM, LIBOR, SOFR, 이자율기간구조]
math: true
series_id: interest-rate-models
series_index: 15
source_volume: 1
source_chapter: "제5절 이자율모형의 개요"
source_section: "5.3. 선도이자율모형"
source_print_start: 15
source_print_end: 16
source_pdf_start: 22
source_pdf_end: 23
---

## 5.3. 선도이자율모형

현물이자율이 아닌 선도이자율을 모형화하는 것이 선도이자율모형이다.

첫째, HJM이자율모형은 이자율의 이자율기간구조 전체의 변동을 직접 표현하는 모형으로서, 선도이자율 $F(t,T)$는 다음 확률미분방정식을 만족한다.

$$
dF(t,T)=\alpha_F(t,T)\,dt+\sum_{i=1}^N\beta_i(t,T)\,dB_i^Q(t),\qquad(0\le t\le T)
\tag{5.1}
$$

여기서 $\{B_1^Q(t)\}$, $\{B_2^Q(t)\}$, $\cdots$, $\{B_N^Q(t)\}$는 위험중립확률측도 $Q$ 하에서 Brown운동들이다. 변동성 $\beta_i(t,T)$가 선물이자율 $F(t,T)$에 의존하는 경우도 있다. HJM이자율모형을 따르는 선도이자율을 원자산으로 하는 이자율파생상품의 가치평가에서 특수한 경우를 제외하고는 해석해가 얻어지지 않는다. 또한, HJM이자율모형으로부터 도출되는 현물이자율과정이나 할인채가치과정이 Markov성을 갖지 않기 때문에, 계산재무적기법을 적용하는 것이 쉽지 않다. Carverhill (1994)은 현물이자율과정이 Markov성을 갖도록 변동성에 제약을 가하는 방법을 제시하였다.

둘째, Brace & Gatarek & Musiela (1997)이 제시한 선도LIBOR모형인 BGM이자율모형은 이자율이 복리가 아닌 단리라는 가정을 바탕으로 한 것이다. 스왑션, 캪릿, 플로어릿, 캪, 그리고 플로어 등 이른바 LIBOR상품의 평가에는 Black공식이 널리 사용되어 왔다. 이 Black공식은 LIBOR가 기하Brown운동을 따른다고 가정하는 가치평가식으로서 이자율파생상품의 가치평가식을 해석적으로 구할 수 있다는 장점이 있다. 그러나, 이 Black모형에서는 선도LIBOR의 변동성이 일정하다고 가정하고 있기 때문에, 실제시장에서 추정한 변동성이 이자율기간구조를 보이는 경우, 즉 변동성이 만기시점 $T$의 함수인 경우에는 재정기회가 발생할 수 있다. BGM모형은 선도LIBOR모형의 변동성이 HJM이자율모형과 정합성을 갖도록 만든 것이다.

**출처** · 최병선, 《이자율 모형 I》, SIRFE Technical Report Series No. 1, 제5절 「이자율모형의 개요」 중 5.3 「선도이자율모형」, 인쇄본 15–16쪽(PDF 22–23쪽). [서울대학교 S-Space 공식 서지](https://s-space.snu.ac.kr/handle/10371/174877)

## 최신 이론·기술 보충

영국 금융행위감독청(FCA)에 따르면 마지막 합성 미국 달러 LIBOR는 2024년 9월 30일에 최종 공시됐다. 미국 달러 시장에서 쓰이는 SOFR는 미국 국채를 담보로 한 익일물 자금 조달 비용을 나타낸다. 뉴욕 연방준비은행의 SOFR 지수는 영업일마다 SOFR를 복리로 누적해, 지정한 기간의 복리평균을 계산할 수 있게 한다. [FCA · LIBOR 종료](https://www.fca.org.uk/markets/libor) · [뉴욕 연방준비은행 · SOFR](https://www.newyorkfed.org/markets/reference-rates/sofr) · [SOFR 평균과 지수](https://www.newyorkfed.org/markets/reference-rates/sofr-averages-and-index)

원문의 BGM에서 다루는 기간 LIBOR는 이자기간 초에 관측되는 단리 금리다. 계약이 후행 복리 SOFR를 사용하면 이자기간에 걸쳐 관측된 익일 금리가 지급액에 누적된다. 이자기간 도중에 상품을 평가할 때는 이미 확정된 일별 금리와 남은 기간의 금리 변동을 함께 반영해야 한다. 선도금리의 만기별 움직임에 정합성을 부여한다는 원문의 문제는 이처럼 계약이 정한 관측·누적 방식에도 적용된다.
