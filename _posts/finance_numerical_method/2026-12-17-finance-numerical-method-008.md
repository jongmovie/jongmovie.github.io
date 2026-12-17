---
title: "1.8 정리"
date: 2026-12-17 09:15:28 +0900
categories: ["수치해석"]
course_title: "Numerical Methods in Finance with C++"
course_path: ["1장 이항 가격평가기", "1.8 정리"]
tags: [CRR, 함수 포인터, 더블 디지털 옵션, 절차적 프로그래밍, "C++"]
math: true
series_id: finance-numerical-method
series_index: 8
source_book: "Numerical Methods in Finance with C++"
source_chapter: "1. Binomial pricer"
source_section_id: "1.8"
source_section: "Taking stock"
source_print_start: 26
source_print_end: 27
source_pdf_start: 26
source_pdf_end: 27
---

## 본문 | 원문을 바탕으로 한 한국어 해설

1장의 이항 가격평가기에는 만기 보수가 서로 다른 유럽형 계약을 추가할 수 있다. 보수 함수가 약속된 형에 맞으면 같은 CRR 후방 계산을 재사용한다. 이 절은 그 구조를 바탕으로 더 복잡한 요구가 들어왔을 때 인터페이스가 어디까지 확장될 수 있는지 살펴본다. [1.7 함수 포인터](/posts/finance-numerical-method-007/)

교재가 제시한 다음 과제는 더블 디지털 옵션, 미국형 옵션, 배리어·아시안 옵션과 같은 경로 의존형 옵션의 평가다. 가격과 함께 헤지 포트폴리오를 구하는 기능, Black–Scholes 공식에 따른 가격 계산, CRR 가격으로 Black–Scholes 가격을 근사하는 계산, 몬테카를로 가격평가기 역시 확장 과제다. 과제마다 중복 코드를 추가하면 후속 변경의 범위가 커지므로, 프로그램 규모에 맞는 설계가 필요해진다.

더블 디지털 옵션은 두 경계 $K_1<K_2$ 사이에 만기 주가 $z$가 들어오면 1을 지급한다. 양쪽 경계점에서 보수는 0이다.

$$
h(z)=\mathbf{1}_{\{K_1<z<K_2\}}.
$$

앞 절의 보수 함수는 만기 주가와 행사가격 한 개를 인수로 받는다. 두 경계를 직접 받는 더블 디지털 함수에는 실수 인수가 세 개 필요하므로, 기존 함수 포인터에 연결하려면 보수 함수의 형을 조정해야 한다. 계약에 필요한 수치를 배열에 담아 넘기면 하나의 보수 인터페이스에서 두 경우를 처리할 수 있다.

이 방식까지는 함수와 데이터를 조합하는 절차적 프로그래밍이다. 교재는 다음 장에서 계약의 데이터와 관련 동작을 함께 다루는 클래스를 도입한다.

## 연습문제 1.11 풀이

인쇄본 27쪽의 연습문제는 보수 인터페이스에서 단일 행사가격을 배열로 바꿔 콜·풋과 더블 디지털을 모두 처리한다. 배열의 첫 원소 주소와 원소 수를 함께 전달하면 보수 함수가 계약에 필요한 원소 수를 확인할 수 있다.

1. 콜과 풋은 배열의 첫 원소 하나를 행사가격으로 읽는다.
2. 더블 디지털은 배열 원소 두 개의 순서를 검사하고, 두 값의 열린 구간에 만기 주가가 있는지 확인한다.
3. 만기의 각 노드에서 선택된 함수를 같은 방식으로 호출하고, CRR 후방 계산으로 현재 가격을 구한다.

아래 프로그램은 1.7의 후방 계산을 배열 인수를 받는 보수 함수에 연결한다. 초기 주가 128, 상승률 0.25, 하락률 -0.25, 무위험 수익률 0인 두 단계 모형의 세 만기 주가는 $72,120,200$이다. 콜과 풋의 행사가격은 120이다. 더블 디지털의 하한과 상한은 72와 200이다.

```cpp
#include <algorithm>
#include <array>
#include <cmath>
#include <iomanip>
#include <iostream>
#include <stdexcept>
#include <vector>

using ArrayPayoff = double (*)(double, const double*, std::size_t);

double plain_call(double z, const double* strikes, std::size_t size) {
    if (size != 1 || strikes == nullptr) {
        throw std::invalid_argument("Call requires one strike");
    }
    return std::max(0.0, z - strikes[0]);
}

double plain_put(double z, const double* strikes, std::size_t size) {
    if (size != 1 || strikes == nullptr) {
        throw std::invalid_argument("Put requires one strike");
    }
    return std::max(0.0, strikes[0] - z);
}

double corridor_cash(double z, const double* levels, std::size_t size) {
    if (size != 2 || levels == nullptr || !(levels[0] < levels[1])) {
        throw std::invalid_argument("Double digital requires ordered bounds");
    }
    return levels[0] < z && z < levels[1] ? 1.0 : 0.0;
}

double price(int steps, ArrayPayoff payoff, const double* levels, std::size_t size) {
    constexpr double spot = 128.0;
    constexpr double up = 0.25;
    constexpr double down = -0.25;
    constexpr double rate = 0.0;
    constexpr double q = (rate - down) / (up - down);
    std::vector<double> row(static_cast<std::size_t>(steps) + 1);
    for (int i = 0; i <= steps; ++i) {
        const double terminal = spot * std::pow(1.0 + up, i) *
                                std::pow(1.0 + down, steps - i);
        row[i] = payoff(terminal, levels, size);
    }
    for (int width = steps; width > 0; --width) {
        for (int i = 0; i < width; ++i) {
            row[i] = ((1.0 - q) * row[i] + q * row[i + 1]) / (1.0 + rate);
        }
    }
    return row.front();
}

int main() {
    const std::array<double, 1> strike{120.0};
    const std::array<double, 2> bounds{72.0, 200.0};
    constexpr int steps = 2;
    std::cout << std::fixed << std::setprecision(2);
    std::cout << "Call: " << price(steps, plain_call, strike.data(), strike.size()) << '\n';
    std::cout << "Put: " << price(steps, plain_put, strike.data(), strike.size()) << '\n';
    std::cout << "Double digital: "
              << price(steps, corridor_cash, bounds.data(), bounds.size()) << '\n';
}
```

`array_payoff.cpp`로 저장한 뒤 C++17로 컴파일하고 실행했다.

```bash
g++ -std=c++17 -Wall -Wextra -pedantic array_payoff.cpp -o array_payoff
./array_payoff
```

```text
Call: 20.00
Put: 12.00
Double digital: 0.50
```

콜과 풋은 각각 한쪽 끝 노드의 보수 $80$과 $48$에 확률 $1/4$를 곱한 값이다. 더블 디지털은 가운데 노드에서만 지급되므로 현재 가치가 $1/2$다. C++ 테스트에서 양쪽 경계의 보수가 0이고, 경계가 역순으로 주어지거나 원소가 하나뿐인 경우 예외가 발생하는 것을 확인했다.

**출처** · Maciej J. Capiński·Tomasz Zastawniak, *Numerical Methods in Finance with C++*, Cambridge University Press, 2012, 제1장 「Binomial pricer」 §1.8 「Taking stock」, 인쇄본 26–27쪽. [Cambridge University Press 공식 교재 페이지](https://www.cambridge.org/core/books/numerical-methods-in-finance-with-c/97CD376C1AB7325C640A7A9C87259E79)
