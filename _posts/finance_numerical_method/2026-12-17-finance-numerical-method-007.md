---
title: "1.7 함수 포인터"
date: 2026-12-17 09:15:28 +0900
categories: ["수치해석"]
course_title: "Numerical Methods in Finance with C++"
course_path: ["1장 이항 가격평가기", "1.7 함수 포인터"]
tags: [함수 포인터, CRR, 유럽형 옵션, 디지털 옵션, "C++"]
math: true
series_id: finance-numerical-method
series_index: 7
source_book: "Numerical Methods in Finance with C++"
source_chapter: "1. Binomial pricer"
source_section_id: "1.7"
source_section: "Function pointers"
source_print_start: 21
source_print_end: 26
source_pdf_start: 21
source_pdf_end: 26
---

## 본문 | 원문을 바탕으로 한 한국어 해설

앞 절까지는 이항 트리의 만기 값을 계산하는 부분이 콜옵션 보수 함수에 연결되어 있었다. 유럽형 풋을 추가할 때에도 트리의 구성과 후방 계산은 그대로 쓸 수 있다. 가격 함수를 보수 종류마다 복제하면 할인이나 트리 계산을 고칠 때 같은 수정을 여러 곳에 적용해야 한다. 교재는 CRR 가격 함수에 **함수 포인터**를 인수로 받아 이 문제를 해결한다. [1.5 CRR 가격평가기](/posts/finance-numerical-method-005/) · [1.6 포인터](/posts/finance-numerical-method-006/)

콜과 풋은 만기 주가 $z$와 행사가격 $K$를 받아 각각 다음 보수를 반환한다.

$$
h_{\mathrm{call}}(z)=(z-K)^+,
\qquad h_{\mathrm{put}}(z)=(K-z)^+,
\qquad x^+=\max(x,0).
$$

함수 포인터의 형에는 가리키는 함수가 받는 인수의 개수·형·순서와 반환형이 포함된다. 예를 들어 `double (*payoff)(double, double)`은 두 `double`을 받아 `double`을 반환하는 함수에 대한 포인터를 선언한다. 괄호로 `*payoff`를 묶어 포인터의 선언임을 나타낸다. 가격 함수 안에서 `payoff(z, K)`를 호출할 수 있고, 이때 사용할 보수 함수는 실행 중 전달한 주소로 결정된다. 호출부에서는 `call_payoff`처럼 인수 괄호 없는 함수 이름을 넘길 수 있으며, 그 이름은 이 문맥에서 함수 포인터로 변환된다.

이항모형의 조건은 $S(0)>0$과 $-1<D<R<U$다. 만기 노드의 주가 $S(N,i)$와 행사가격을 선택된 보수 함수에 넘겨 $H(N,i)=h(S(N,i))$를 만든다. 이후에는 앞 절과 같은 위험중립 상승확률 $q=(R-D)/(U-D)$와 할인율을 사용해 값을 현재까지 되돌린다. 호출할 때 각 계약의 $N,K$와 보수 함수를 줄 수 있으므로 같은 가격 함수로 콜과 풋을 각각 계산할 수 있다.

이 인터페이스에 맞는 디지털 옵션을 추가하는 방법은 두 가지가 있다. 기존 옵션 모듈에 보수 함수의 선언과 정의를 추가할 수 있고, 별도 소스와 헤더에 보수 함수를 두고 호출부를 연결할 수도 있다. 두 경우 모두 CRR 계산은 한곳에 유지된다. 별도 모듈로 작업하는 개발자에게는 보수 함수의 형과 계약 조건이 필요하다. [1.4 분할 컴파일](/posts/finance-numerical-method-004/)

## C++ 예제

아래 세 파일은 콜과 풋을 하나의 CRR 함수로 계산한다. 예제의 초기 주가는 80이고, 한 기간 상승률과 하락률은 각각 0.25와 -0.25, 무위험 수익률은 0이다. 두 단계 뒤의 주가는 $45,75,125$이고 해당 노드 확률은 $1/4,1/2,1/4$다. 행사가격 75의 콜은 마지막 노드에서 50을, 풋은 첫 노드에서 30을 지급한다.

### crr_callbacks.hpp

```cpp
#ifndef CRR_CALLBACKS_HPP
#define CRR_CALLBACKS_HPP

struct Market {
    double spot;
    double up;
    double down;
    double rate;
};

using Payoff = double (*)(double, double);

double european_price(const Market& market, int steps, double strike, Payoff payoff);
double call_payoff(double spot, double strike);
double put_payoff(double spot, double strike);

#endif
```

### crr_callbacks.cpp

```cpp
#include "crr_callbacks.hpp"

#include <algorithm>
#include <cmath>
#include <vector>

double european_price(const Market& m, int steps, double strike, Payoff payoff) {
    const double q = (m.rate - m.down) / (m.up - m.down);
    const double discount = 1.0 / (1.0 + m.rate);
    std::vector<double> nodes(static_cast<std::size_t>(steps) + 1);
    for (int i = 0; i <= steps; ++i) {
        const double spot = m.spot * std::pow(1.0 + m.up, i) *
                            std::pow(1.0 + m.down, steps - i);
        nodes[i] = payoff(spot, strike);
    }
    for (int left = steps; left > 0; --left) {
        for (int i = 0; i < left; ++i) {
            nodes[i] = discount * ((1.0 - q) * nodes[i] + q * nodes[i + 1]);
        }
    }
    return nodes.front();
}

double call_payoff(double spot, double strike) {
    return std::max(0.0, spot - strike);
}

double put_payoff(double spot, double strike) {
    return std::max(0.0, strike - spot);
}
```

### main.cpp

```cpp
#include "crr_callbacks.hpp"

#include <iomanip>
#include <iostream>

int main() {
    const Market market{80.0, 0.25, -0.25, 0.0};
    constexpr int steps = 2;
    constexpr double strike = 75.0;
    std::cout << std::fixed << std::setprecision(2);
    std::cout << "Call: " << european_price(market, steps, strike, call_payoff) << '\n';
    std::cout << "Put: " << european_price(market, steps, strike, put_payoff) << '\n';
}
```

위 코드는 유효한 모형과 계약 조건, 유효한 보수 함수 주소를 전제로 한다. 같은 디렉터리에 세 파일을 저장해 실행했다.

```bash
g++ -std=c++17 -Wall -Wextra -pedantic crr_callbacks.cpp main.cpp -o crr_callbacks
./crr_callbacks
```

```text
Call: 12.50
Put: 7.50
```

## 연습문제 풀이

### 1.9 · 인쇄본 25쪽

디지털 콜은 만기 주가가 행사가격을 엄격하게 초과할 때 1을 지급한다. `crr_callbacks.hpp`의 `#endif` 앞에 아래 선언을 넣고, 정의는 `crr_callbacks.cpp`에 추가한다.

```cpp
// crr_callbacks.hpp
double digital_call(double spot, double strike);
```

```cpp
// crr_callbacks.cpp
double digital_call(double spot, double strike) {
    return spot > strike ? 1.0 : 0.0;
}
```

`main()`에서 기존의 `market`, `steps`, `strike`에 같은 가격 함수를 쓰고 새 보수 함수를 넘긴다.

```cpp
std::cout << "Digital call: "
          << european_price(market, steps, strike, digital_call) << '\n';
```

행사가격 75를 넘는 노드가 $125$ 하나이므로 현재 가치는 0.25다. 만기 주가가 75인 경우의 보수는 0이다.

### 1.10 · 인쇄본 25쪽

디지털 풋은 만기 주가가 행사가격보다 엄격하게 작을 때 1을 지급한다. 아래처럼 별도 파일을 만들고 호출부에서 헤더를 포함하면 디지털 풋을 연결할 수 있다.

```cpp
// digital_put.hpp
#ifndef DIGITAL_PUT_HPP
#define DIGITAL_PUT_HPP

double digital_put(double spot, double strike);

#endif
```

```cpp
// digital_put.cpp
#include "digital_put.hpp"

double digital_put(double spot, double strike) {
    return spot < strike ? 1.0 : 0.0;
}
```

`main.cpp` 맨 위에 `#include "digital_put.hpp"`를 추가하고 `main()`에서 아래 문장을 실행한다. 링크할 때는 `digital_put.cpp`까지 컴파일 명령에 포함한다.

```cpp
std::cout << "Digital put: "
          << european_price(market, steps, strike, digital_put) << '\n';
```

행사가격 75보다 작은 노드는 $45$ 하나이며 이 계약의 현재 가치도 0.25다. 두 디지털 보수를 각각 연결한 C++17 실행에서 0.25와 0.25를 확인했다. `75`를 두 함수에 직접 입력했을 때에는 모두 0이었다.

**출처** · Maciej J. Capiński·Tomasz Zastawniak, *Numerical Methods in Finance with C++*, Cambridge University Press, 2012, 제1장 「Binomial pricer」 §1.7 「Function pointers」, 인쇄본 21–26쪽. [Cambridge University Press 공식 교재 페이지](https://www.cambridge.org/core/books/numerical-methods-in-finance-with-c/97CD376C1AB7325C640A7A9C87259E79)
