---
title: "QuantLib 01 | 할인곡선에서 무이표채 가격까지"
date: 2026-12-13 01:28:00 +0900
categories: ["금융수학"]
course_title: "QuantLib Python 강의"
tags: [QuantLib, Python, 할인계수, 무이표채, 기간구조]
math: true
series_id: youtube-lecture-notes
series_index: 1
source_channel: "@dk_consulting"
source_video_id: BMBp_GuN4SE
source_video_url: "https://www.youtube.com/watch?v=BMBp_GuN4SE"
---

무이표채는 만기에 한 번만 현금을 지급한다. 따라서 만기 날짜의 할인계수를 얻으면 가격을 바로 검산할 수 있다. 이 단순한 채권에서 먼저 입력 곡선, 평가 날짜, 결제 조건이 제대로 연결되었는지 확인해 두면, 이후 이표채나 스왑으로 넘어갔을 때 가격 차이의 원인을 좁히기 쉽다.

dkc의 첫 강의는 Python 환경 설정에서 출발해 월별 금리 자료를 할인계수로 변환하고, QuantLib에서 할인곡선과 채권 평가 엔진을 연결한다. [원본 영상 「Quantlib Python 강의 개요」](https://www.youtube.com/watch?v=BMBp_GuN4SE)

## 금리 자료를 할인계수로 바꾸기

$P(t,T)$를 시점 $T$에서 받는 1원의 시점 $t$ 가격이라 하자. 강의는 2025년 8월 말 기준의 IFRS 17·K-ICS 관련 할인율 자료에서 월별 현물이자율과 1개월 선도이자율을 읽는다. 두 계열은 같은 기간구조에 맞추어 산출되므로, 할인계수로 변환했을 때 서로 일치하는지 확인할 수 있다.

평가일을 $t_0$라 하고, $m$개월 만기 $t_m$에 대한 연 유효 현물이자율이 $s_m$라고 하자. 자료가 월수를 연수로 바꾸는 약정 $m/12$를 사용하면

$$
P(t_0,t_m)(1+s_m)^{m/12}=1
\quad\Longrightarrow\quad
P(t_0,t_m)=(1+s_m)^{-m/12}.
$$

같은 자료에서 $f_j$가 $t_{j-1}$부터 $t_j$까지 적용되는 연 유효 선도이자율이면 그 한 달의 할인계수는 $(1+f_j)^{-1/12}$이다. 이를 이어 붙이면

$$
P(t_0,t_m)=\prod_{j=1}^{m}(1+f_j)^{-1/12}.
$$

두 계산이 왜 일치하는지는 할인계수의 비율로 볼 수 있다. 동일한 곡선에서 산출한 선도금리라면 $(1+f_j)^{-1/12}=P(t_0,t_j)/P(t_0,t_{j-1})$이다. 비율을 곱할 때 중간 만기의 할인계수가 차례로 소거되고, $P(t_0,t_0)=1$이므로 $P(t_0,t_m)$만 남는다. 검산할 때는 두 금리 계열의 복리 방식과 적용 구간을 먼저 맞춘다.

## 할인곡선에서 채권 가격까지

QuantLib의 `DiscountCurve`는 월수 대신 날짜를 받는다. 월말 곡선이면 입력 데이터의 첫 날짜와 평가일을 맞추고, 월말 규칙으로 만기 날짜를 생성한 뒤 각각의 할인계수와 짝을 맞춘다. 곡선 시작점에는 평가일과 할인계수 1을 둔다. 아래 예제는 흐름을 확인하기 위해 월별 자료 대신 평가일과 1·2·3년 만기의 네 점을 사용한다.

1. `Settings.instance().evaluationDate`에 평가일을 설정한다.
2. `DiscountCurve`를 만들고 `discount(만기)`로 입력 노드가 재현되는지 확인한다.
3. `YieldTermStructureHandle`로 곡선을 감싸 `DiscountingBondEngine`에 연결한다.
4. `ZeroCouponBond`에 평가 엔진을 연결하고 가격을 계산한다.

만기 $T$에 액면 $F$를 받으면 무이표채의 가치는 $V(t_0)=FP(t_0,T)$이다. 여기서는 결제일을 평가일과 같게 하고 영업일 조정을 끈다. 이 조건에서 액면을 100으로 두면 `NPV()`와 액면 100당 `cleanPrice()`를 둘 다 손계산과 비교할 수 있다.

## Python 예제

```bash
python -m pip install QuantLib
```

```python
from math import isclose

import QuantLib as ql


evaluation_date = ql.Date(31, ql.August, 2025)
maturity = ql.Date(31, ql.August, 2028)
calendar = ql.NullCalendar()
face = 100.0

ql.Settings.instance().evaluationDate = evaluation_date

dates = [
    evaluation_date,
    ql.Date(31, ql.August, 2026),
    ql.Date(31, ql.August, 2027),
    maturity,
]
# 앞의 중간 노드는 예제용 값이고, 3년 노드는 강의의 예와 같은 수준이다.
discount_factors = [1.0, 0.975, 0.951, 0.930163376337]
curve = ql.DiscountCurve(dates, discount_factors, ql.Actual365Fixed(), calendar)
handle = ql.YieldTermStructureHandle(curve)

bond = ql.ZeroCouponBond(
    0, calendar, face, maturity, ql.Unadjusted, 100.0, evaluation_date
)
bond.setPricingEngine(ql.DiscountingBondEngine(handle))

discount = curve.discount(maturity)
expected = face * discount_factors[-1]
npv = bond.NPV()
clean_price = bond.cleanPrice()

assert isclose(discount, discount_factors[-1], abs_tol=1e-12)
assert isclose(npv, expected, abs_tol=1e-10)
assert isclose(clean_price, expected, abs_tol=1e-10)

print(f"3년 할인계수 = {discount:.9f}")
print(f"현재가치 = {npv:.6f}")
print(f"액면 100당 클린 가격 = {clean_price:.6f}")
```

```text
3년 할인계수 = 0.930163376
현재가치 = 93.016338
액면 100당 클린 가격 = 93.016338
```

실제 채권에서 결제일이나 영업일 규칙을 바꾸면 평가일 현재가치와 결제일 기준 가격이 달라질 수 있다. 실무 입력을 붙이기 전에 만기 날짜와 결제 날짜가 의도한 값인지 확인하고, 가장 단순한 현금흐름부터 할인계수와 대조하면 곡선과 평가 엔진을 따로 점검할 수 있다.

## 영상에서 다시 볼 부분

| 내용 | 타임스탬프 |
| --- | --- |
| 강의 목표와 QuantLib 활용 범위 | [0:01](https://www.youtube.com/watch?v=BMBp_GuN4SE&t=1s) |
| 금융감독원 할인율 자료 소개 | [14:21](https://www.youtube.com/watch?v=BMBp_GuN4SE&t=861s) |
| 현물금리와 선도금리에서 할인계수 계산 | [17:37](https://www.youtube.com/watch?v=BMBp_GuN4SE&t=1057s) |
| 날짜를 만들고 할인곡선의 만기 값 확인 | [24:50](https://www.youtube.com/watch?v=BMBp_GuN4SE&t=1490s) |
| 무이표채와 평가 엔진 연결 및 가격 검산 | [36:47](https://www.youtube.com/watch?v=BMBp_GuN4SE&t=2207s) |
