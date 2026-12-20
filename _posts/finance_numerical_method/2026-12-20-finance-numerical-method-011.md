---
title: "2.3 가상 함수"
date: 2026-12-20 09:46:07 +0900
categories: ["수치해석"]
course_title: "Numerical Methods in Finance with C++"
course_path: ["2장 이항 가격평가기 다시 보기", "2.3 가상 함수"]
tags: [이항모형, CRR, 가상 함수, 추상 클래스, 수치적분, "C++"]
math: true
series_id: finance-numerical-method
series_index: 11
source_book: "Numerical Methods in Finance with C++"
source_chapter: "2. Binomial pricer revisited"
source_section_id: "2.3"
source_section: "Virtual functions"
source_print_start: 43
source_print_end: 49
source_pdf_start: 16
source_pdf_end: 22
---

## 본문 | 원문을 바탕으로 한 한국어 해설

2.2절의 유럽형 가격평가기는 보수 함수 포인터와 행사가격 하나를 전달받았다. 2.3절에서는 각 옵션 객체가 자신의 계약 조건을 가지고, 공통 평가기는 만기 주가만 넘겨 보수를 요청한다. 콜의 보수 계산은 콜 객체가 가지고 있는 행사가격을 꺼내 쓰고, 풋의 보수 계산은 풋 객체의 행사가격을 꺼내 쓴다. 보수 연산에서 필요한 행사가격의 개수나 타입은 파생 클래스가 결정한다. [2.2 상속](/posts/finance-numerical-method-010/)

교재의 Listings 2.9–2.11에서 기본 클래스가 관리하는 계약 데이터는 만기 단계 수 $N$이다. 보수 포인터와 이를 등록하는 함수, 파생 클래스 생성자에서 포인터를 등록하는 호출이 사라진다. 공통 CRR 평가 함수에는 시장 모형만 전달한다. 평가기는 만기 주가 $S(N,i)$를 구해 해당 객체의 보수 함수에 넘기고, 받은 값을 [앞 절의 CRR 후방 계산](/posts/finance-numerical-method-009/)으로 현재까지 되돌린다.

$$
V(N,i)=h\bigl(S(N,i)\bigr),\qquad
h_{\rm call}(z)=(z-K)^+,\qquad
h_{\rm put}(z)=(K-z)^+.
$$

교재는 처음에 기본 클래스의 보수 함수가 0을 반환하도록 정의하고, 콜과 풋이 각자의 보수로 이를 재정의하게 만든다. 상속한 가격 함수 안에서 보수를 부를 때 수신 객체는 암시적으로 `this`를 통해 전달된다. 기본 클래스의 보수 함수가 가상 함수이면 실제 객체의 클래스에 따라 콜 또는 풋 구현이 선택된다. 기본 클래스 함수의 가상 지정이 빠지면 가격 평가 함수에 적힌 호출은 기본 클래스 구현으로 정해지고, 모든 만기 노드가 0이어서 가격도 0이 된다.

공통 유럽형 계약에서 구체적인 보수식은 계약별로 정해진다. 기본 클래스의 보수 선언에 `= 0`을 붙이면 순수 가상 함수가 된다. 기본 클래스가 추상 클래스가 되어, 그 클래스의 객체를 직접 만들려 하면 컴파일러가 오류를 낸다. 콜과 풋처럼 보수를 구현한 파생 클래스의 객체는 기본 클래스 참조를 통해 공통 평가기에 전달할 수 있다.

## C++ 예제

`european_option.hpp`는 2.1절의 시장 헤더와 함께 사용한다. `call_put.cpp`는 콜과 풋을 각각 만들고 기본 클래스 참조로 가격을 요청한다. 코드는 파생 클래스 구현에 `override`를 붙여 보수 함수의 반환형, 매개변수 및 `const` 지정이 기본 클래스 선언과 맞는지 컴파일 시 확인한다. [2.1의 binomial_market.hpp](/posts/finance-numerical-method-009/)

### european_option.hpp

```cpp
#ifndef FINANCE_EUROPEAN_OPTION_HPP
#define FINANCE_EUROPEAN_OPTION_HPP

#include "binomial_market.hpp"

#include <stdexcept>
#include <vector>

class EuropeanOption {
public:
    explicit EuropeanOption(int steps) : steps_(steps) {
        if (steps_ <= 0) {
            throw std::invalid_argument("steps must be positive");
        }
    }

    virtual ~EuropeanOption() = default;
    virtual double payoff(double stock) const = 0;

    double price(const BinomialMarket& market) const {
        const double q = market.up_weight();
        const double discount = 1.0 / (1.0 + market.period_rate());
        std::vector<double> row(static_cast<std::size_t>(steps_) + 1);
        for (std::size_t i = 0; i < row.size(); ++i) {
            row[i] = payoff(market.stock_at(steps_, static_cast<int>(i)));
        }
        for (std::size_t width = row.size(); width > 1; --width) {
            for (std::size_t i = 0; i + 1 < width; ++i) {
                row[i] = discount * ((1.0 - q) * row[i] + q * row[i + 1]);
            }
        }
        return row.front();
    }

private:
    int steps_;
};

#endif
```

### call_put.cpp

```cpp
#include "european_option.hpp"

#include <algorithm>
#include <iomanip>
#include <iostream>

class Call final : public EuropeanOption {
public:
    Call(int steps, double strike) : EuropeanOption(steps), strike_(strike) {}

    double payoff(double stock) const override {
        return std::max(stock - strike_, 0.0);
    }

private:
    double strike_;
};

class Put final : public EuropeanOption {
public:
    Put(int steps, double strike) : EuropeanOption(steps), strike_(strike) {}

    double payoff(double stock) const override {
        return std::max(strike_ - stock, 0.0);
    }

private:
    double strike_;
};

int main() {
    const BinomialMarket market(120.0, 0.10, -0.12, 0.02);
    const Call call(2, 122.0);
    const Put put(2, 122.0);
    const EuropeanOption& first = call;
    const EuropeanOption& second = put;

    std::cout << std::fixed << std::setprecision(6)
              << "Call: " << first.price(market) << '\n'
              << "Put:  " << second.price(market) << '\n';
}
```

```sh
g++ -std=c++17 -Wall -Wextra -Wpedantic call_put.cpp -o call_put
./call_put
```

```text
Call: 9.030220
Put:  6.292812
```

예제는 2.1과 2.2의 시장과 계약 조건을 써서 같은 가격을 얻었다. 검증용 빌드에서는 기본 보수 함수를 0을 반환하는 일반 멤버 함수로 두고 파생 클래스의 해당 `override`를 제거했다. 이 경우 두 출력이 모두 0이었다.

## 연습문제 2.2 풀이

인쇄본 49쪽의 문제는 두 행사가격 $K_1<K_2$를 저장하는 강세·약세 스프레드를 추가한다. $x^+=\max(x,0)$로 쓰면 각 보수는 다음과 같다.

$$
h_{\rm bull}(z)=(z-K_1)^+-(z-K_2)^+,\qquad
h_{\rm bear}(z)=(K_2-z)^+-(K_1-z)^+.
$$

1. 강세 스프레드는 $z\le K_1$이면 0, 두 행사가격 사이에서는 $z-K_1$, $z\ge K_2$이면 폭 $K_2-K_1$을 지급한다.
2. 약세 스프레드는 $z\le K_1$이면 같은 폭을 지급하고, 중간에서는 $K_2-z$로 감소한다. 인쇄본의 약세 보수 표기는 $z=K_2$를 따로 포함하지 않으므로, 중간 구간의 극한과 풋 스프레드의 정의가 일치하는 0을 적용했다.
3. 두 보수의 합은 모든 만기 주가에서 $K_2-K_1$이다. 따라서 두 가격의 합은 만기 지급액 $K_2-K_1$을 같은 기간 금리로 할인한 값이다. 코드에서 양쪽 행사가격과 가격 합을 검사한다.

### spread_demo.cpp

```cpp
#include "european_option.hpp"

#include <algorithm>
#include <cassert>
#include <cmath>
#include <iomanip>
#include <iostream>
#include <stdexcept>

class BullSpread final : public EuropeanOption {
public:
    BullSpread(int steps, double low, double high)
        : EuropeanOption(steps), low_(low), high_(high) {
        if (!(low_ < high_)) {
            throw std::invalid_argument("strikes must be ordered");
        }
    }

    double payoff(double stock) const override {
        return std::clamp(stock - low_, 0.0, high_ - low_);
    }

private:
    double low_;
    double high_;
};

class BearSpread final : public EuropeanOption {
public:
    BearSpread(int steps, double low, double high)
        : EuropeanOption(steps), low_(low), high_(high) {
        if (!(low_ < high_)) {
            throw std::invalid_argument("strikes must be ordered");
        }
    }

    double payoff(double stock) const override {
        return std::clamp(high_ - stock, 0.0, high_ - low_);
    }

private:
    double low_;
    double high_;
};

int main() {
    const BinomialMarket market(120.0, 0.10, -0.12, 0.02);
    const BullSpread bull(2, 104.0, 136.0);
    const BearSpread bear(2, 104.0, 136.0);

    assert(bull.payoff(104.0) == 0.0 && bull.payoff(136.0) == 32.0);
    assert(bear.payoff(104.0) == 32.0 && bear.payoff(136.0) == 0.0);
    const double sum = bull.price(market) + bear.price(market);
    const double bond = 32.0 / std::pow(1.0 + market.period_rate(), 2);
    assert(std::abs(sum - bond) < 1e-12);

    std::cout << std::fixed << std::setprecision(6)
              << "Bull spread: " << bull.price(market) << '\n'
              << "Bear spread: " << bear.price(market) << '\n';
}
```

```sh
g++ -std=c++17 -Wall -Wextra -Wpedantic spread_demo.cpp -o spread_demo
./spread_demo
```

```text
Bull spread: 17.864712
Bear spread: 12.892689
```

## 연습문제 2.3 풀이

인쇄본 49쪽의 문제는 2.1번에서 구현한 수치적분의 피적분함수 포인터를 가상 함수로 바꾸도록 한다. 기본 적분 객체에는 구간 $[a,b]$와 적분 공식을 두고, 파생 클래스가 표본점에서의 함숫값을 계산한다.

1. 기본 클래스는 순수 가상 함수 `evaluate(x)`를 통해 각 표본점의 값을 요청한다.
2. 사다리꼴과 심프슨 계산은 기존 가중치와 분할 간격을 유지한다. 심프슨 계산에는 양의 짝수 분할 수가 필요하다. [연습문제 2.1의 적분 공식](/posts/finance-numerical-method-010/)
3. `SquareIntegral`은 $f(x)=x^2$를 구현한다. $[0,1]$에서 4등분하면 사다리꼴은 $11/32$, 심프슨은 정확한 이차함수 적분값 $1/3$을 준다.

### virtual_integral.cpp

```cpp
#include <cmath>
#include <iomanip>
#include <iostream>
#include <stdexcept>

class DefInt {
public:
    DefInt(double a, double b) : a_(a), b_(b) {
        if (!std::isfinite(a_) || !std::isfinite(b_)) {
            throw std::invalid_argument("integration bounds must be finite");
        }
    }

    virtual ~DefInt() = default;

    double ByTrapezoid(int subdivisions) const {
        if (subdivisions <= 0) {
            throw std::invalid_argument("subdivisions must be positive");
        }
        const double h = (b_ - a_) / subdivisions;
        double total = 0.5 * (evaluate(a_) + evaluate(b_));
        for (int i = 1; i < subdivisions; ++i) {
            total += evaluate(a_ + i * h);
        }
        return h * total;
    }

    double BySimpson(int subdivisions) const {
        if (subdivisions <= 0 || subdivisions % 2 != 0) {
            throw std::invalid_argument("subdivisions must be positive and even");
        }
        const double h = (b_ - a_) / subdivisions;
        double total = evaluate(a_) + evaluate(b_);
        for (int i = 1; i < subdivisions; ++i) {
            const int weight = i % 2 == 0 ? 2 : 4;
            total += weight * evaluate(a_ + i * h);
        }
        return (h / 3.0) * total;
    }

protected:
    virtual double evaluate(double x) const = 0;

private:
    double a_;
    double b_;
};

class SquareIntegral final : public DefInt {
public:
    using DefInt::DefInt;

private:
    double evaluate(double x) const override {
        return x * x;
    }
};

int main() {
    const SquareIntegral square(0.0, 1.0);
    const DefInt& integral = square;
    std::cout << std::fixed << std::setprecision(9)
              << "Trapezoid: " << integral.ByTrapezoid(4) << '\n'
              << "Simpson:   " << integral.BySimpson(4) << '\n';
}
```

```sh
g++ -std=c++17 -Wall -Wextra -Wpedantic virtual_integral.cpp -o virtual_integral
./virtual_integral
```

```text
Trapezoid: 0.343750000
Simpson:   0.333333333
```

## 출처

Maciej J. Capiński와 Tomasz Zastawniak, 《Numerical Methods in Finance with C++》, Cambridge University Press, 2012. 2장 *Binomial pricer revisited*의 §2.3 *Virtual functions*와 연습문제 2.2–2.3, 인쇄본 43–49쪽. [Cambridge University Press 공식 교재 페이지](https://www.cambridge.org/core/books/numerical-methods-in-finance-with-c/97CD376C1AB7325C640A7A9C87259E79)
