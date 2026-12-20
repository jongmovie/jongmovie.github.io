---
title: "2.4 정리"
date: 2026-12-20 09:46:07 +0900
categories: ["수치해석"]
course_title: "Numerical Methods in Finance with C++"
course_path: ["2장 이항 가격평가기 다시 보기", "2.4 정리"]
tags: [이항모형, CRR, 더블 디지털 옵션, 스트랭글, 버터플라이, 분할 컴파일, "C++"]
math: true
series_id: finance-numerical-method
series_index: 12
source_book: "Numerical Methods in Finance with C++"
source_chapter: "2. Binomial pricer revisited"
source_section_id: "2.4"
source_section: "Summing up"
source_print_start: 49
source_print_end: 52
source_pdf_start: 22
source_pdf_end: 25
---

## 본문 | 원문을 바탕으로 한 한국어 해설

2장에서 이항 시장 모형은 하나의 클래스로 모였고, 유럽형 계약은 공통 가격 계산을 가진 추상 클래스로 표현됐다. 기존 가격평가기에 새 계약을 연결하려면 만기 보수를 계산하는 파생 클래스를 추가하고 호출부에서 그 객체를 만들면 된다. 파생 클래스는 시장 모형의 내부나 CRR 평가 함수의 구현을 건드리지 않고, 공개된 기본 클래스 선언을 사용한다. [2.3 가상 함수](/posts/finance-numerical-method-011/)

교재의 Listings 2.12–2.14는 더블 디지털 옵션을 이 방식으로 추가한다. 두 경계 $K_1<K_2$를 객체의 멤버로 저장하고, 만기 주가 $z$가 열린 구간 $(K_1,K_2)$ 안에 있을 때 1을 지급한다. 양쪽 경계에서 지급액은 0이다.

$$
h(z)=\mathbf{1}_{\{K_1<z<K_2\}}.
$$

1장에서는 두 경계를 배열과 함수 포인터로 가격평가기에 전달했다. 여기서는 두 경계가 새 계약 객체에 함께 있고, 평가기는 다른 유럽형 계약과 똑같이 $z$를 전달한다. 교재는 새 계약의 선언과 구현을 각각 헤더와 소스에 두고, 실행 진입점에 가격 출력만 추가한다. 이미 빌드한 객체 파일의 의존 파일에 변경이 없다면 그 객체 파일을 다시 써서 새 실행 파일을 링크할 수 있다. 계약 구현과 가격평가기의 작업을 나누어 진행할 수 있는 이유다. [1.8의 더블 디지털 풀이](/posts/finance-numerical-method-008/)

## C++ 예제

세 파일을 앞 회차의 `european_option.hpp`와 `binomial_market.hpp`가 있는 폴더에 둔다. 두 경계는 104와 136이고, 두 단계 뒤 세 노드 중 중간 노드 $116.16$에서만 보수를 지급한다. 상승 가중치를 $q$라 하면 가격은 $2q(1-q)/(1+R)^2$다. 코드는 두 경계에서의 보수와 구간 내부 보수를 확인한다. [공통 옵션 헤더](/posts/finance-numerical-method-011/) · [시장 모형 헤더](/posts/finance-numerical-method-009/)

### corridor_digital.hpp

```cpp
#ifndef FINANCE_CORRIDOR_DIGITAL_HPP
#define FINANCE_CORRIDOR_DIGITAL_HPP

#include "european_option.hpp"

class CorridorDigital final : public EuropeanOption {
public:
    CorridorDigital(int steps, double low, double high);
    double payoff(double stock) const override;

private:
    double low_;
    double high_;
};

#endif
```

### corridor_digital.cpp

```cpp
#include "corridor_digital.hpp"

#include <stdexcept>

CorridorDigital::CorridorDigital(int steps, double low, double high)
    : EuropeanOption(steps), low_(low), high_(high) {
    if (!(low_ < high_)) {
        throw std::invalid_argument("strikes must be ordered");
    }
}

double CorridorDigital::payoff(double stock) const {
    return low_ < stock && stock < high_ ? 1.0 : 0.0;
}
```

### digital_demo.cpp

```cpp
#include "corridor_digital.hpp"

#include <cassert>
#include <iomanip>
#include <iostream>

int main() {
    const BinomialMarket market(120.0, 0.10, -0.12, 0.02);
    const CorridorDigital contract(2, 104.0, 136.0);
    assert(contract.payoff(104.0) == 0.0 && contract.payoff(136.0) == 0.0);
    assert(contract.payoff(120.0) == 1.0);

    std::cout << std::fixed << std::setprecision(6)
              << "Double digital: " << contract.price(market) << '\n';
}
```

```sh
g++ -std=c++17 -Wall -Wextra -Wpedantic -c corridor_digital.cpp
g++ -std=c++17 -Wall -Wextra -Wpedantic digital_demo.cpp corridor_digital.o -o digital_demo
./digital_demo
```

```text
Double digital: 0.444838
```

## 연습문제 2.4 풀이

인쇄본 52쪽의 문제는 스트랭글과 버터플라이를 새 파생 클래스로 추가하도록 한다. 기존 평가기와 더블 디지털 소스는 같은 상태에서 두 보수를 연결한다.

1. 스트랭글은 아래쪽 행사가격의 풋과 위쪽 행사가격의 콜을 더한다. $K_1\le z\le K_2$이면 0이고, 바깥에서는 가까운 경계로부터의 거리만큼 지급한다.
2. 버터플라이는 두 경계 사이에서만 지급한다. 중간점 $M=(K_1+K_2)/2$까지는 $z-K_1$, 중간점 이후에는 $K_2-z$가 지급액이다. 두 거리의 최솟값을 0 아래로 내리지 않으면 구간 전체에서 같은 보수를 얻는다.

$$
h_{\mathrm{strangle}}(z)=(K_1-z)^+ + (z-K_2)^+,\qquad
h_{\mathrm{butterfly}}(z)=\max\{0,\min(z-K_1,K_2-z)\}.
$$

3. 앞 예제의 시장을 그대로 쓴다. 만기 주가 $92.928,116.16,145.2$에서 스트랭글 보수는 $11.072,0,9.2$이고, 버터플라이 보수는 $0,12.16,0$이다. 세 노드의 보수를 두 기간 할인한 이항 기댓값으로 가격을 검산했다. 코드에서는 양쪽 경계 보수와 버터플라이 중간점의 보수 16도 확인한다.
4. 새 계약을 각각 별도의 파일에 추가한다. `more_payoffs.cpp`에서 두 계약을 만들고, 예제에서 빌드한 `corridor_digital.o`를 다시 링크해 더블 디지털 가격도 함께 확인한다.

### strangle.hpp

```cpp
#ifndef FINANCE_STRANGLE_HPP
#define FINANCE_STRANGLE_HPP

#include "european_option.hpp"

#include <algorithm>
#include <stdexcept>

class Strangle final : public EuropeanOption {
public:
    Strangle(int steps, double low, double high)
        : EuropeanOption(steps), low_(low), high_(high) {
        if (!(low_ < high_)) {
            throw std::invalid_argument("strikes must be ordered");
        }
    }

    double payoff(double stock) const override {
        return std::max(low_ - stock, 0.0) + std::max(stock - high_, 0.0);
    }

private:
    double low_;
    double high_;
};

#endif
```

### butterfly.hpp

```cpp
#ifndef FINANCE_BUTTERFLY_HPP
#define FINANCE_BUTTERFLY_HPP

#include "european_option.hpp"

#include <algorithm>
#include <stdexcept>

class Butterfly final : public EuropeanOption {
public:
    Butterfly(int steps, double low, double high)
        : EuropeanOption(steps), low_(low), high_(high) {
        if (!(low_ < high_)) {
            throw std::invalid_argument("strikes must be ordered");
        }
    }

    double payoff(double stock) const override {
        return std::max(0.0, std::min(stock - low_, high_ - stock));
    }

private:
    double low_;
    double high_;
};

#endif
```

### more_payoffs.cpp

```cpp
#include "butterfly.hpp"
#include "corridor_digital.hpp"
#include "strangle.hpp"

#include <cassert>
#include <iomanip>
#include <iostream>

int main() {
    const BinomialMarket market(120.0, 0.10, -0.12, 0.02);
    const CorridorDigital digital(2, 104.0, 136.0);
    const Strangle strangle(2, 104.0, 136.0);
    const Butterfly butterfly(2, 104.0, 136.0);

    assert(strangle.payoff(104.0) == 0.0 && strangle.payoff(136.0) == 0.0);
    assert(strangle.payoff(100.0) == 4.0 && strangle.payoff(140.0) == 4.0);
    assert(butterfly.payoff(104.0) == 0.0 && butterfly.payoff(136.0) == 0.0);
    assert(butterfly.payoff(120.0) == 16.0);

    std::cout << std::fixed << std::setprecision(6)
              << "Double digital: " << digital.price(market) << '\n'
              << "Strangle:       " << strangle.price(market) << '\n'
              << "Butterfly:      " << butterfly.price(market) << '\n';
}
```

```sh
g++ -std=c++17 -Wall -Wextra -Wpedantic more_payoffs.cpp corridor_digital.o -o more_payoffs
./more_payoffs
```

```text
Double digital: 0.444838
Strangle:       4.988164
Butterfly:      5.409235
```

## 출처

Maciej J. Capiński와 Tomasz Zastawniak, 《Numerical Methods in Finance with C++》, Cambridge University Press, 2012. 2장 *Binomial pricer revisited*의 §2.4 *Summing up*과 연습문제 2.4, 인쇄본 49–52쪽. [Cambridge University Press 공식 교재 페이지](https://www.cambridge.org/core/books/numerical-methods-in-finance-with-c/97CD376C1AB7325C640A7A9C87259E79)
