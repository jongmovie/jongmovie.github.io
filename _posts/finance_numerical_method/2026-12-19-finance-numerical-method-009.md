---
title: "2.1 첫 클래스"
date: 2026-12-19 09:08:47 +0900
categories: ["수치해석"]
course_title: "Numerical Methods in Finance with C++"
course_path: ["2장 이항 가격평가기 다시 보기", "2.1 첫 클래스"]
tags: [이항모형, CRR, 클래스, 캡슐화, "C++"]
math: true
series_id: finance-numerical-method
series_index: 9
source_book: "Numerical Methods in Finance with C++"
source_chapter: "2. Binomial pricer revisited"
source_section_id: "2.1"
source_section: "Our first class"
source_print_start: 28
source_print_end: 36
source_pdf_start: 1
source_pdf_end: 9
---

## 본문 | 원문을 바탕으로 한 한국어 해설

1장에서는 주가와 수익률을 각각 인수로 넘겨 이항 트리를 계산했다. 2장은 이 계산에 필요한 시장 데이터와 동작을 객체로 묶고, 그 위에 옵션의 공통 구조를 얹는 순서로 진행한다. 첫 절에서 다루는 객체는 주식과 머니마켓 계좌로 이루어진 이항모형이다. 만기와 행사가격, 보수 함수는 옵션 가격평가 쪽에 둔다. [1.5 CRR 가격평가기](/posts/finance-numerical-method-005/)

이항모형을 정하는 값은 초기 주가 $S(0)$, 한 기간의 상승률 $U$, 하락률 $D$, 무위험 수익률 $R$이다. 교재의 첫 클래스는 네 값을 `private`으로 보관한다. 객체를 사용하는 코드는 `public`으로 제공되는 연산을 호출한다. 예를 들어 노드 주가를 요청할 때 단계 $n$과 상승 횟수 $i$는 인수로 전달한다. 네 시장 변수는 그 객체의 멤버이므로 호출할 때마다 전달할 필요가 없다. 같은 클래스에서 다른 값을 가진 객체를 만들면, 같은 멤버 함수라도 호출한 객체의 데이터로 계산한다.

$$
S(n,i)=S(0)(1+U)^i(1+D)^{n-i},\qquad
q=\frac{R-D}{U-D}.
$$

교재의 모형은 $S(0)>0$과 $-1<D<U$, $R>-1$을 검사하고, 무차익 조건 $D<R<U$를 추가로 확인한다. 이 조건이면 $0<q<1$이고 $1+R>0$이다. CRR 가격 함수는 노드 주가와 $q$를 요청하고, 할인에 필요한 $R$은 공개 조회 함수로 받는다. 이 조회 함수는 $R$을 값으로 돌려준다. 호출자는 복사된 값을 쓸 수 있고, 객체의 내부 상태를 바꾸는 권한은 클래스가 가진다. 같은 방식으로 $S(0),U,D$에 대한 조회 함수를 추가할 수 있으나, 교재의 가격평가기에 필요한 공개 연산만 두어도 계산은 충분하다.

헤더에는 클래스의 멤버와 접근 범위가 선언된다. 함수의 본문을 별도의 소스 파일에 두면 `클래스명::함수명`으로 어느 클래스에 속하는지 밝힌다. 객체 밖에서 공개 함수를 부를 때는 `객체.함수()` 형태를 쓴다. 교재의 Listings 2.1–2.2는 이 방식으로 시장 데이터의 입력과 검사, 노드 주가, $q$ 계산, 금리 조회를 한 클래스에 모은다.

Listings 2.3–2.4에서는 CRR 가격 함수가 시장 변수 네 개를 개별 인수로 받던 자리에 이항모형 객체를 한 개 받는다. 만기 $N$, 행사가격 $K$, 보수 함수 포인터는 여전히 별도 인수다. 가격 함수는 $S(N,i)$로 만기 보수를 채우고, 각 단계에서 다음 값으로 한 기간씩 후방 계산한다.

$$
V(n,i)=\frac{qV(n+1,i+1)+(1-q)V(n+1,i)}{1+R}.
$$

마지막 Listing 2.5는 같은 모형 객체를 콜과 풋의 가격평가에 전달한다. 호출마다 옵션의 만기와 행사가격을 줄 수 있고, 보수 함수 포인터로 콜과 풋을 고른다. 시장을 객체로 묶은 뒤에도 만기 보수와 후방 계산의 관계는 앞 절과 같다. [1.7 함수 포인터](/posts/finance-numerical-method-007/)

## C++ 예제

다음 코드는 시장 객체를 만들 때 네 값과 무차익 조건을 검증한다. 가격 함수는 모형을 `const` 참조로 받아 두 옵션에서 재사용한다. 파일 두 개를 같은 폴더에 둔다.

### binomial_market.hpp

```cpp
#ifndef FINANCE_BINOMIAL_MARKET_HPP
#define FINANCE_BINOMIAL_MARKET_HPP

#include <cmath>
#include <stdexcept>

class BinomialMarket {
public:
    BinomialMarket(double spot, double up, double down, double rate)
        : spot_(spot), up_(up), down_(down), rate_(rate) {
        if (!std::isfinite(spot_) || !std::isfinite(up_) ||
            !std::isfinite(down_) || !std::isfinite(rate_) ||
            spot_ <= 0.0 || !(down_ > -1.0 && down_ < rate_ && rate_ < up_)) {
            throw std::invalid_argument("invalid binomial market");
        }
    }

    double up_weight() const {
        return (rate_ - down_) / (up_ - down_);
    }

    double stock_at(int step, int up_moves) const {
        if (step < 0 || up_moves < 0 || up_moves > step) {
            throw std::invalid_argument("invalid tree node");
        }
        return spot_ * std::pow(1.0 + up_, up_moves) *
               std::pow(1.0 + down_, step - up_moves);
    }

    double period_rate() const {
        return rate_;
    }

private:
    double spot_;
    double up_;
    double down_;
    double rate_;
};

#endif
```

### first_class.cpp

```cpp
#include "binomial_market.hpp"

#include <algorithm>
#include <cmath>
#include <iomanip>
#include <iostream>
#include <stdexcept>
#include <vector>

using Payoff = double (*)(double, double);

double european_price(const BinomialMarket& market, int steps,
                      double strike, Payoff payoff) {
    if (steps <= 0 || !std::isfinite(strike) || strike < 0.0 || !payoff) {
        throw std::invalid_argument("invalid option");
    }

    const double q = market.up_weight();
    const double discount = 1.0 / (1.0 + market.period_rate());
    std::vector<double> values(static_cast<std::size_t>(steps) + 1);
    for (std::size_t i = 0; i < values.size(); ++i) {
        values[i] = payoff(market.stock_at(steps, static_cast<int>(i)), strike);
    }
    for (std::size_t width = values.size(); width > 1; --width) {
        for (std::size_t i = 0; i + 1 < width; ++i) {
            values[i] = discount * (q * values[i + 1] + (1.0 - q) * values[i]);
        }
    }
    return values.front();
}

double call_payoff(double stock, double strike) {
    return std::max(stock - strike, 0.0);
}

double put_payoff(double stock, double strike) {
    return std::max(strike - stock, 0.0);
}

int main() {
    const BinomialMarket market(120.0, 0.10, -0.12, 0.02);
    const int steps = 2;
    const double strike = 122.0;

    std::cout << std::fixed << std::setprecision(6)
              << "Call: " << european_price(market, steps, strike, call_payoff) << '\n'
              << "Put:  " << european_price(market, steps, strike, put_payoff) << '\n';
}
```

예제의 초기 주가는 120, 한 기간 수익률은 $U=0.10$, $D=-0.12$, $R=0.02$다. $N=2$, $K=122$에서 만기 주가는 상승 횟수 순으로 $92.928$, $116.16$, $145.2$다. 따라서 콜은 마지막 노드에서만 23.2를 받고, 풋은 처음 두 노드에서 각각 29.072와 5.84를 받는다. `european_price`는 이 보수들을 저장하고, 배열의 왼쪽부터 이전 단계 값으로 갱신한다. 각 대입은 아직 갱신하지 않은 오른쪽 이웃과 현재 원소를 사용한다.

다음 명령으로 C++17 빌드와 실행을 확인했다. 두 가격은 만기 세 노드의 보수에 이항확률을 곱해 두 기간 할인한 값과 소수점 아래 여섯 자리까지 일치한다.

```sh
g++ -std=c++17 -Wall -Wextra -Wpedantic first_class.cpp -o first_class
./first_class
```

```text
Call: 9.030220
Put:  6.292812
```

## 출처

Maciej J. Capiński와 Tomasz Zastawniak, 《Numerical Methods in Finance with C++》, Cambridge University Press, 2012. 2장 *Binomial pricer revisited*의 §2.1 *Our first class*, 인쇄본 28–36쪽. [Cambridge University Press 공식 교재 페이지](https://www.cambridge.org/core/books/numerical-methods-in-finance-with-c/97CD376C1AB7325C640A7A9C87259E79)
