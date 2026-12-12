---
title: "금융 수치해석 01 | 이항모형과 유럽형 옵션의 가격"
date: 2026-12-13 00:37:00 +0900
categories: ["논문 및 서적", "금융 수치해석"]
tags: [이항모형, CRR, "C++"]
math: true
series_id: finance-numerical-method
series_index: 1
---

이항모형에서는 한 기간이 지나면 주가가 상승하거나 하락한다고 가정한다. 만기에서 옵션의 지급액을 계산한 뒤 한 단계씩 현재로 돌아오면, 이 두 가지 움직임만으로도 유럽형 옵션의 가격을 구할 수 있다. 이 글에서는 각 노드에서 사용하는 후방 계산식을 주식과 무위험 계좌의 복제 포트폴리오로부터 유도한다.

## 이항모형의 주가

초기 주가를 $S_0>0$이라 하고, 한 기간의 상승률과 하락률을 각각 $U,D$라고 하자. $U>D>-1$이라 가정한다. 시점 $n$까지 주가가 $i$번 상승했다면 나머지 $n-i$번은 하락했으므로 노드 $(n,i)$의 주가는

$$
S(n,i)=S_0(1+U)^i(1+D)^{n-i},\qquad 0\le i\le n.
$$

곱셈 순서를 바꾸어도 값이 같으므로 상승과 하락의 횟수가 같으면 동일한 노드에 도달한다. 예를 들어 한 번 상승한 다음 하락한 경우와 한 번 하락한 다음 상승한 경우 모두 시점 $2$의 주가는 $S_0(1+U)(1+D)$이다.

무위험 계좌의 한 기간 수익률을 $R>-1$이라 하자. 상승과 하락이 모두 일어날 수 있고 주식과 무위험 계좌의 차입 및 공매도가 가능하다면, 차익거래가 없기 위한 조건은

$$
D<R<U
$$

이다. $R\le D$이면 현재 주가 $S$를 빌려 주식을 한 주 매수했을 때, 다음 시점의 순가치는 상승 시 $S(U-R)$, 하락 시 $S(D-R)$이다. 두 값은 모두 음이 아니고 상승 시에는 양수이다. $R\ge U$이면 주식을 공매도하고 매도 대금 $S$를 무위험 계좌에 예치해서 같은 방식으로 차익거래를 만들 수 있다. 이 경우 순가치는 상승 시 $S(R-U)$, 하락 시 $S(R-D)$가 된다.

## 한 기간의 복제와 가격

노드 $(n,i)$에서 $S=S(n,i)$라 하자. 다음 시점의 옵션 가치가 상승 시 $H_u=H(n+1,i+1)$, 하락 시 $H_d=H(n+1,i)$라고 하자. 현재 주식 $\Delta$주와 무위험 계좌에 금액 $M$을 보유하여 두 상태의 가치를 복제하면 다음 연립방정식을 얻는다.

$$
\begin{aligned}
\Delta S(1+U)+M(1+R)&=H_u,\\
\Delta S(1+D)+M(1+R)&=H_d.
\end{aligned}
$$

첫 번째 식에서 두 번째 식을 빼면 무위험 계좌 항이 소거된다. 따라서

$$
\Delta S(U-D)=H_u-H_d,
\qquad
\Delta=\frac{H_u-H_d}{S(U-D)}.
$$

이 값을 하락 상태 식에 대입하여 $M$을 구하면

$$
\begin{aligned}
M
&=\frac{H_d-\Delta S(1+D)}{1+R}\\
&=\frac{H_d-\dfrac{1+D}{U-D}(H_u-H_d)}{1+R}.
\end{aligned}
$$

두 상태에서 복제 포트폴리오와 옵션 가치가 같으므로 무차익 조건에 의해 현재 가격 $H(n,i)$는 복제 비용 $\Delta S+M$과 같다. 위 식을 대입하여 정리하면

$$
\begin{aligned}
H(n,i)
&=\frac{H_u-H_d}{U-D}
+\frac{H_d}{1+R}
-\frac{(1+D)(H_u-H_d)}{(1+R)(U-D)}\\
&=\frac{1}{1+R}\left[H_d+\frac{R-D}{U-D}(H_u-H_d)\right]\\
&=\frac{qH_u+(1-q)H_d}{1+R},
\qquad q=\frac{R-D}{U-D}.
\end{aligned}
$$

여기서 $D<R<U$이므로 $0<q<1$이다. 또한 $qU+(1-q)D=R$이므로, 같은 가중치로 계산한 다음 주가를 $1+R$로 할인하면 현재 주가 $S$가 된다. $q$가 이항모형의 위험중립 상승확률로 불리는 이유이다. 이 계산에서는 복제식에서 얻은 가중치 $q$와 $1-q$만으로 가격을 구할 수 있다. 두 가중치가 모두 양수이므로, 주식과 무위험 계좌만으로 만든 다음 시점의 가치가 두 상태에서 모두 음이 아니고 어느 한 상태에서 양수라면 그 현재 비용도 양수이다. 따라서 $D<R<U$이면 차익거래가 없다.

## 만기 지급액과 후방 계산

만기가 $N$이고 행사가격이 $K$인 유럽형 콜과 풋의 만기 지급액은 각각

$$
\begin{aligned}
H_{\mathrm{call}}(N,i)&=(S(N,i)-K)^+,\\
H_{\mathrm{put}}(N,i)&=(K-S(N,i))^+,
\end{aligned}
\qquad x^+=\max(x,0)
$$

이다. 만기의 $N+1$개 값을 먼저 채운 뒤 $n=N-1,\ldots,0$의 순서로 각 노드에 위의 복제 가격식을 적용한다.

예를 들어 $S_0=100$, $U=0.20$, $D=-0.10$, $R=0.05$, $K=100$, $N=2$라 하자. $q=(0.05+0.10)/(0.20+0.10)=1/2$이고, 만기 주가는 $i=0,1,2$ 순으로 $81,108,144$이다. 따라서 콜의 만기 지급액은 $0,8,44$이고,

$$
\begin{aligned}
H_{\mathrm{call}}(1,0)&=\frac{(0+8)/2}{1.05}=\frac{4}{1.05},\\
H_{\mathrm{call}}(1,1)&=\frac{(8+44)/2}{1.05}=\frac{26}{1.05},\\
H_{\mathrm{call}}(0,0)&=\frac{15}{1.05^2}\approx13.605442.
\end{aligned}
$$

풋의 만기 지급액은 $19,0,0$이다. 첫 단계에서 $H_{\mathrm{put}}(1,0)=9.5/1.05$, $H_{\mathrm{put}}(1,1)=0$이므로 현재 가격은 $4.75/1.05^2\approx4.308390$이다.

## C++ 구현

배열의 $i$번째 값에 각 노드의 옵션 가치를 저장한다. $n+1$단계에서 $n$단계로 이동할 때 작은 인덱스부터 갱신하면, $i$번째 값을 계산하는 시점에 필요한 두 자식 값 `value[i]`와 `value[i+1]`이 아직 남아 있다. 이 방법은 $O(N^2)$번의 연산과 $O(N)$의 메모리를 사용한다.

```cpp
#include <algorithm>
#include <cmath>
#include <iomanip>
#include <iostream>
#include <stdexcept>
#include <vector>

enum class OptionType { Call, Put };

double price_european(
    double initial_stock,
    double up_return,
    double down_return,
    double risk_free_return,
    double strike,
    int steps,
    OptionType type
) {
    if (!std::isfinite(initial_stock) || !std::isfinite(up_return) ||
        !std::isfinite(down_return) || !std::isfinite(risk_free_return) ||
        !std::isfinite(strike) || initial_stock <= 0.0 || strike < 0.0 ||
        steps < 1 || down_return <= -1.0 ||
        !(down_return < risk_free_return && risk_free_return < up_return)) {
        throw std::invalid_argument("Require S0 > 0, K >= 0, N >= 1 and -1 < D < R < U.");
    }

    const double q = (risk_free_return - down_return) / (up_return - down_return);
    const double gross_risk_free = 1.0 + risk_free_return;
    std::vector<double> value(static_cast<std::size_t>(steps) + 1);

    for (std::size_t i = 0; i < value.size(); ++i) {
        const double stock = initial_stock *
            std::pow(1.0 + up_return, static_cast<double>(i)) *
            std::pow(1.0 + down_return, static_cast<double>(steps) - i);
        if (!std::isfinite(stock)) {
            throw std::overflow_error("Terminal stock price overflowed.");
        }
        const double payoff = type == OptionType::Call ? stock - strike : strike - stock;
        value[i] = std::max(payoff, 0.0);
    }

    for (int n = steps - 1; n >= 0; --n) {
        for (int i = 0; i <= n; ++i) {
            value[i] = (q * value[i + 1] + (1.0 - q) * value[i]) / gross_risk_free;
        }
    }
    return value.front();
}

int main() {
    const double call = price_european(100.0, 0.20, -0.10, 0.05, 100.0, 2, OptionType::Call);
    const double put = price_european(100.0, 0.20, -0.10, 0.05, 100.0, 2, OptionType::Put);

    std::cout << std::fixed << std::setprecision(6);
    std::cout << "Call = " << call << '\n';
    std::cout << "Put  = " << put << '\n';
}
```

```text
Call = 13.605442
Put  = 4.308390
```

위 결과는 손으로 계산한 가격과 일치한다. 두 가격의 차는 $S_0-K/(1+R)^N$이므로 배당이 없는 유럽형 옵션의 풋-콜 패리티로도 결과를 확인할 수 있다.

자료 범위는 《Finance_Numercial_Method》 PDF 1~2쪽의 이항모형, 무차익 조건, CRR 후방 계산과 유럽형 옵션의 만기 지급액이다.
