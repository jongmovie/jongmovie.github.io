---
title: "2.2 상속"
date: 2026-12-19 09:08:47 +0900
categories: ["수치해석"]
course_title: "Numerical Methods in Finance with C++"
course_path: ["2장 이항 가격평가기 다시 보기", "2.2 상속"]
tags: [이항모형, CRR, 상속, 함수 포인터, 수치적분, "C++"]
math: true
series_id: finance-numerical-method
series_index: 10
source_book: "Numerical Methods in Finance with C++"
source_chapter: "2. Binomial pricer revisited"
source_section_id: "2.2"
source_section: "Inheritance"
source_print_start: 36
source_print_end: 43
source_pdf_start: 9
source_pdf_end: 16
---

## 본문 | 원문을 바탕으로 한 한국어 해설

유럽형 옵션은 만기에서 받는 보수 $h(z)$로 정의할 수 있다. 여기서 $z$는 만기 주가다. CRR 계산은 이 보수가 주어지면 같은 후방 계산을 적용한다. 콜과 풋은 각각 다음 보수를 가지며, 이 두 계약에는 행사가격 $K$가 필요하다.

$$
h_{\rm call}(z)=(z-K)^+,\qquad
h_{\rm put}(z)=(K-z)^+,\qquad x^+=\max(x,0).
$$

교재는 공통 만기 단계 수 $N$과 보수 함수 포인터를 `EurOption`에 두고, `Call`과 `Put`이 이를 공개 상속하도록 설계한다. 상속 관계는 교재 그림 2.1에 나와 있다. 기본 클래스는 `SetN`, `SetPayoff`, `PriceByCRR`을 공개한다. `N`과 보수 함수 포인터는 기본 클래스의 비공개 멤버다. 파생 객체 안에도 기본 클래스 부분이 들어 있지만 파생 클래스가 그 비공개 멤버의 이름에 직접 접근할 수는 없다. 따라서 교재에서는 파생 클래스의 입력 함수가 `SetN`을 호출한다. 공개 상속에서는 기본 클래스의 공개 함수도 파생 객체에서 공개된다. 비공개 상속을 사용하면 그 공개 인터페이스에 대한 외부 접근이 달라진다.

각 파생 클래스는 자체적으로 $K$를 보관하고, 조회 함수를 통해 가격평가 호출부에 전달한다. 생성자는 객체가 만들어질 때 실행된다. 교재의 `Call` 생성자는 콜 보수 함수의 주소를, `Put` 생성자는 풋 보수 함수의 주소를 등록한다. 생성자에 반환형을 선언하지 않는다. Listings 2.6–2.8에서 두 객체는 같은 이름의 입력 함수를 각각 호출하고, 그 호출은 객체의 클래스에 따라 구별된다. 두 옵션의 가격은 기본 클래스에 한 번 정의된 `PriceByCRR`에서 계산한다. 이 메서드는 객체에 등록된 함수로 만기 노드의 보수를 채운 뒤, [앞 절의 후방 계산](/posts/finance-numerical-method-009/)으로 초기 노드까지 값을 되돌린다.

이 설계에서 기본 클래스의 가격 함수는 시장 객체와 행사가격 하나를 인수로 받는다. 같은 형식의 디지털 옵션은 보수 함수를 추가해 연결할 수 있다. 하지만 더블 디지털이나 강세·약세 스프레드처럼 두 경계가 필요한 계약의 조건을 행사가격 하나로 전달할 수는 없다. 계약별 변수를 보수 함수가 속한 객체에 두고 그 보수 연산을 호출하는 설계가 이 제약을 줄여 준다. 교재는 다음 절에서 가상 함수로 이 문제를 다룬다.

## C++ 예제

`inheritance.cpp`는 [2.1에 실은 `binomial_market.hpp`](/posts/finance-numerical-method-009/)와 같은 폴더에서 빌드한다. 아래 예제는 입력 함수와 설정 함수의 역할을 생성자 호출에 옮겼다. 콜과 풋의 생성자는 만기 단계 수와 자기 보수 함수의 주소를 기본 클래스에 넘긴다. 각 계약은 자신의 $K$를 보관하며, 기본 클래스의 가격 함수는 두 계약에서 공유한다.

### inheritance.cpp

```cpp
#include "binomial_market.hpp"

#include <algorithm>
#include <cmath>
#include <iomanip>
#include <iostream>
#include <stdexcept>
#include <vector>

class EuropeanOption {
public:
    double price(const BinomialMarket& market, double strike) const {
        if (!std::isfinite(strike) || strike < 0.0) {
            throw std::invalid_argument("invalid strike");
        }

        const double q = market.up_weight();
        const double discount = 1.0 / (1.0 + market.period_rate());
        std::vector<double> row(static_cast<std::size_t>(steps_) + 1);
        for (std::size_t i = 0; i < row.size(); ++i) {
            row[i] = payoff_(market.stock_at(steps_, static_cast<int>(i)), strike);
        }
        for (int step = steps_; step > 0; --step) {
            for (int i = 0; i < step; ++i) {
                row[i] = discount * ((1.0 - q) * row[i] + q * row[i + 1]);
            }
        }
        return row.front();
    }

protected:
    using Payoff = double (*)(double, double);

    EuropeanOption(int steps, Payoff payoff) : steps_(steps), payoff_(payoff) {
        if (steps_ <= 0 || !payoff_) {
            throw std::invalid_argument("invalid option");
        }
    }

private:
    int steps_;
    Payoff payoff_;
};

class EuropeanCall : public EuropeanOption {
public:
    EuropeanCall(int steps, double strike)
        : EuropeanOption(steps, payout), strike_(strike) {}

    double strike() const { return strike_; }

private:
    static double payout(double stock, double strike) {
        return std::max(stock - strike, 0.0);
    }

    double strike_;
};

class EuropeanPut : public EuropeanOption {
public:
    EuropeanPut(int steps, double strike)
        : EuropeanOption(steps, payout), strike_(strike) {}

    double strike() const { return strike_; }

private:
    static double payout(double stock, double strike) {
        return std::max(strike - stock, 0.0);
    }

    double strike_;
};

int main() {
    const BinomialMarket market(120.0, 0.10, -0.12, 0.02);
    const EuropeanCall call(2, 122.0);
    const EuropeanPut put(2, 122.0);

    std::cout << std::fixed << std::setprecision(6)
              << "Call: " << call.price(market, call.strike()) << '\n'
              << "Put:  " << put.price(market, put.strike()) << '\n';
}
```

2.1과 같은 시장, 만기, 행사가격으로 실행했다. 두 구현의 콜과 풋 출력이 각각 일치하는 것을 확인했다.

```sh
g++ -std=c++17 -Wall -Wextra -Wpedantic inheritance.cpp -o inheritance
./inheritance
```

```text
Call: 9.030220
Put:  6.292812
```

## 연습문제 2.1 풀이

인쇄본 43쪽의 연습문제는 적분 구간과 피적분함수를 한 객체에 보관하고, 분할 수를 받아 수치적분하는 클래스를 구현한다. 아래 구현에서는 메서드 이름을 `ByTrapezoid`로 통일하고, 선택 항목인 심프슨 법칙도 구현했다.

1. 생성자는 적분의 양 끝점 $a,b$와 함수 포인터를 저장한다. 함수 포인터의 형은 `double (*)(double)`이다.
2. $N>0$에 대해 간격을 $h=(b-a)/N$으로 두고, $x_i=a+ih$에서 함숫값을 평가한다. 구간 $[x_i,x_{i+1}]$의 사다리꼴 면적은 $h\bigl(f(x_i)+f(x_{i+1})\bigr)/2$다. 이 면적을 모두 더하면 양 끝값은 한 번씩, 내부 값은 두 번씩 더해져 다음 식을 얻는다.

$$
T_N=h\left(\frac{f(a)+f(b)}{2}+\sum_{i=1}^{N-1}f(x_i)\right).
$$

3. 심프슨 법칙은 인접 구간 두 개를 한 묶음으로 적분한다. $N$은 양의 짝수이며, 가중치는 양 끝점 1, 내부의 홀수 번째 점 4, 내부의 짝수 번째 점 2다. 이 가중합에 $h/3$을 곱하면 근삿값을 얻는다.
4. $f(x)=x^2$, $[a,b]=[0,1]$, $N=4$를 대입하면 사다리꼴 결과는 $11/32=0.34375$다. 심프슨 공식은 이 이차함수의 정확한 적분값 $1/3$을 준다.

### definite_integral.cpp

```cpp
#include <cmath>
#include <iomanip>
#include <iostream>
#include <stdexcept>

class DefInt {
public:
    using Function = double (*)(double);

    DefInt(double a, double b, Function f) : a_(a), b_(b), f_(f) {
        if (!std::isfinite(a_) || !std::isfinite(b_) || !f_) {
            throw std::invalid_argument("invalid integration data");
        }
    }

    double ByTrapezoid(int subdivisions) const {
        if (subdivisions <= 0) {
            throw std::invalid_argument("subdivisions must be positive");
        }
        const double h = (b_ - a_) / subdivisions;
        double total = 0.5 * (f_(a_) + f_(b_));
        for (int i = 1; i < subdivisions; ++i) {
            total += f_(a_ + i * h);
        }
        return h * total;
    }

    double BySimpson(int subdivisions) const {
        if (subdivisions <= 0 || subdivisions % 2 != 0) {
            throw std::invalid_argument("subdivisions must be positive and even");
        }
        const double h = (b_ - a_) / subdivisions;
        double total = f_(a_) + f_(b_);
        for (int i = 1; i < subdivisions; ++i) {
            const int weight = i % 2 == 0 ? 2 : 4;
            total += weight * f_(a_ + i * h);
        }
        return (h / 3.0) * total;
    }

private:
    double a_;
    double b_;
    Function f_;
};

double square(double x) {
    return x * x;
}

int main() {
    const DefInt example(0.0, 1.0, square);
    std::cout << std::fixed << std::setprecision(9)
              << "Trapezoid: " << example.ByTrapezoid(4) << '\n'
              << "Simpson:   " << example.BySimpson(4) << '\n';
}
```

```sh
g++ -std=c++17 -Wall -Wextra -Wpedantic definite_integral.cpp -o definite_integral
./definite_integral
```

```text
Trapezoid: 0.343750000
Simpson:   0.333333333
```

## 출처

Maciej J. Capiński와 Tomasz Zastawniak, 《Numerical Methods in Finance with C++》, Cambridge University Press, 2012. 2장 *Binomial pricer revisited*의 §2.2 *Inheritance*와 연습문제 2.1, 인쇄본 36–43쪽. [Cambridge University Press 공식 교재 페이지](https://www.cambridge.org/core/books/numerical-methods-in-finance-with-c/97CD376C1AB7325C640A7A9C87259E79)
