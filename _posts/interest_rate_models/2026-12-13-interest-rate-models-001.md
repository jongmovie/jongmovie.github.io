---
title: "이자율 모형 I · 01 | 기간구조와 이자율 모형이 필요한 이유"
date: 2026-12-13 00:51:00 +0900
categories: ["이자율 모형"]
course_title: "이자율 모형 I"
tags: [서론, 이자율 기간구조, 할인계수, 채권옵션, Python]
math: true
series_id: interest-rate-models
series_index: 1
source_volume: 1
source_chapter: "제1절 서론"
source_section: "1"
source_print_start: 1
source_print_end: 1
source_pdf_start: 8
source_pdf_end: 8
course_path:
- 제1절 서론
---

만기가 다른 무이표채의 가격을 알면 오늘의 이자율 기간구조를 그릴 수 있다. 이 곡선이 주어지면 지급 시점과 금액이 확정된 채권의 현재가치를 계산할 수 있다. 채권에 옵션이 붙으면 미래의 채권가격에 따라 지급액이 달라진다. 이 글에서는 현재의 할인곡선을 똑같이 설명하는 두 모형에서도 채권옵션의 가격이 달라질 수 있음을 살펴본다.

## 현물이자율과 할인계수

평가시점을 $t$, 만기를 $T$라 하고, 시점 $T$에서 1원을 지급하는 무위험 무이표채의 시점 $t$ 가격을 $P(t,T)$라 하자. 연속복리 현물이자율 $R(t,T)$를 적용하여 $P(t,T)$원을 $T$까지 투자하면

$$
P(t,T)e^{R(t,T)(T-t)}=1
$$

이 된다. 양변에 $e^{-R(t,T)(T-t)}$를 곱하고, 다시 로그를 취해 $R(t,T)$에 대해 정리하면 두 관계를 얻는다.

$$
P(t,T)=e^{-R(t,T)(T-t)},\qquad
R(t,T)=-\frac{\log P(t,T)}{T-t},\quad t<T.
$$

한 시점 $t$에서 만기 $T$를 바꾸어 가며 얻는 $R(t,T)$의 곡선이 현물이자율의 기간구조이다. 만기에 따라 상승하거나 하락할 수 있고, 중간 만기에서 가장 높을 수도 있다. 같은 만기의 금리도 평가시점이 바뀌면 달라진다.

채권이 시점 $T_j$마다 확정된 금액 $C_j$를 지급한다고 하자. 만기가 $T_j$인 무이표채를 $C_j$단위 보유하면 그 시점의 지급액을 복제할 수 있다. 따라서 채권의 현재가치는 할인한 현금흐름의 합이다.

$$
V(t)=\sum_{j=1}^m C_jP(t,T_j).
$$

## 현재 곡선이 같은 두 모형에서의 채권옵션 가격

시점 $0$에서 $T_1=1$, $T_2=2$이고, $P(0,T_1)=0.96$, $P(0,T_2)=0.912$라고 하자. 시점 $T_1$에 지급하는 이표가 $0.04$이고 $T_2$에 원금과 이표를 합쳐 $1.04$를 받는다면, 그 가격은

$$
V(0)=0.04(0.96)+1.04(0.912)=0.98688
$$

이다. 이제 $T_1$에 만기가 도래하는, $T_2$ 만기 무이표채에 대한 콜옵션을 생각하자. 행사가격을 $K=0.95$라 두면 옵션의 지급액은

$$
\bigl(P(T_1,T_2)-K\bigr)^+,\qquad x^+=\max(x,0)
$$

이다. $T_1$의 두 상태를 $\ell,h$라고 하자. 각 상태에서만 1원을 지급하는 증권의 시점 $0$ 가격을 $\pi_\ell=\pi_h=0.48$로 둔다. 두 상태의 증권을 한 단위씩 매수하면 어느 상태에서나 1원을 받으므로 $P(0,T_1)=\pi_\ell+\pi_h=0.96$이다. $P_s$를 상태 $s$에서의 $P(T_1,T_2)$라 하면, $T_1$의 채권 가치를 상태별로 복제하는 비용은

$$
P(0,T_2)=\pi_\ell P_\ell+\pi_h P_h
$$

이다. 다음 두 경우를 비교하자.

| 모형 | $P_\ell$ | $P_h$ | $P(0,T_2)$ | 콜옵션의 시점 $0$ 가격 |
| --- | ---: | ---: | ---: | ---: |
| 동일한 미래 채권가격 | 0.95 | 0.95 | 0.912 | 0 |
| 상태에 따라 다른 미래 채권가격 | 0.99 | 0.91 | 0.912 | 0.0192 |

두 번째 모형에서 콜의 지급액은 $(0.99-0.95)^+=0.04$와 $(0.91-0.95)^+=0$이다. 따라서 콜의 가치는 $0.48(0.04)+0.48(0)=0.0192$이다. 같은 값을 채권으로도 복제할 수 있다. 장기채를 $\Delta$단위 보유하고 $T_1$ 만기 무이표채를 $M$단위 보유하면 두 상태에서

$$
\begin{aligned}
0.99\Delta+M&=0.04,\\
0.91\Delta+M&=0.
\end{aligned}
$$

두 식을 빼면 $\Delta=0.04/0.08=0.5$이고, 둘째 식에 대입하면 $M=-0.455$이다. 이 포트폴리오의 비용은 $0.5(0.912)-0.455(0.96)=0.0192$로 앞서 구한 가격과 같다. 두 모형에서 오늘의 할인계수가 같아도 옵션 가격이 달라지는 이유는 지급액의 양의 부분을 상태마다 계산하기 때문이다.

## Python 구현

다음 코드는 두 모형의 현재 할인계수와 옵션 가치를 계산한다. 상태가격에는 이미 시점 $0$으로 할인하는 효과가 들어 있으므로 지급액에 상태가격을 곱한 뒤 합하면 된다.

```python
from math import isclose, log


def spot_rate(discount_factor: float, years: float) -> float:
    if discount_factor <= 0.0 or years <= 0.0:
        raise ValueError("discount_factor와 years는 양수여야 합니다.")
    return -log(discount_factor) / years


def value_by_state(
    state_prices: tuple[float, float],
    payouts: tuple[float, float],
) -> float:
    return sum(price * payoff for price, payoff in zip(state_prices, payouts))


def main() -> None:
    state_prices = (0.48, 0.48)
    p_01 = sum(state_prices)
    strike = 0.95

    print(f"1년 연속복리 현물이자율 = {spot_rate(p_01, 1):.4%}")
    for label, future_prices in (
        ("동일한 미래 채권가격", (0.95, 0.95)),
        ("상태별 미래 채권가격", (0.99, 0.91)),
    ):
        low, high = future_prices
        p_02 = value_by_state(state_prices, future_prices)
        coupon_bond = 0.04 * p_01 + 1.04 * p_02
        call = value_by_state(
            state_prices,
            (max(low - strike, 0.0), max(high - strike, 0.0)),
        )
        assert isclose(p_02, 0.912, abs_tol=1e-12)
        if low != high:
            delta = (max(low - strike, 0.0) - max(high - strike, 0.0)) / (low - high)
            short_bond_units = max(high - strike, 0.0) - delta * high
            assert isclose(call, delta * p_02 + short_bond_units * p_01, abs_tol=1e-12)
        print(f"{label} | P(0, 2) = {p_02:.3f}, 채권 = {coupon_bond:.5f}, 콜 = {call:.4f}")


if __name__ == "__main__":
    main()
```

```text
1년 연속복리 현물이자율 = 4.0822%
동일한 미래 채권가격 | P(0, 2) = 0.912, 채권 = 0.98688, 콜 = 0.0000
상태별 미래 채권가격 | P(0, 2) = 0.912, 채권 = 0.98688, 콜 = 0.0192
```

최병선, 《이자율 모형 I》, SIRFE Technical Report Series No. 1, 제1절 「서론」, 인쇄본 1쪽. 본문의 수식과 두 상태 예제는 서론의 논점을 구체화하기 위해 추가했다. [서울대학교 S-Space 서지 및 원문](https://s-space.snu.ac.kr/handle/10371/174877) · [서울대학교 금융경제연구원 발간본](https://sirfe.snu.ac.kr/category/board_13_GN_0pmSoHXb_20201201122620/)
