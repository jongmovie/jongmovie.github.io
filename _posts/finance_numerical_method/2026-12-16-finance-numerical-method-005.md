---
title: "1.5 CRR 가격평가기"
date: 2026-12-16 09:46:14 +0900
categories: ["수치해석"]
course_title: "Numerical Methods in Finance with C++"
course_path: ["1장 이항 가격평가기", "1.5 CRR 가격평가기"]
tags: [이항모형, CRR, 유럽형 콜옵션, 후방 계산, "C++"]
math: true
series_id: finance-numerical-method
series_index: 5
source_book: "Numerical Methods in Finance with C++"
source_chapter: "1. Binomial pricer"
source_section_id: "1.5"
source_section: "CRR pricer"
source_print_start: 13
source_print_end: 18
source_pdf_start: 13
source_pdf_end: 18
---

## 본문 | 원문을 바탕으로 한 한국어 해설

Cox–Ross–Rubinstein(CRR) 이항모형으로 유럽형 콜옵션의 현재 가격을 계산한다. 교재는 계약 조건의 입력, 콜의 만기 보수, 가격 계산을 옵션 모듈에 두고 인터페이스를 별도 헤더에 선언한다. 기존 이항모형 모듈은 위험중립 상승확률과 각 노드의 주가를 계속 제공한다. `main()`은 모형 데이터를 확인한 뒤 만기까지의 단계 수 $N$과 행사가격 $K$를 받아 가격 함수를 호출한다. [1.4 분할 컴파일](/posts/finance-numerical-method-004/)

모형 입력 함수와 옵션 입력 함수는 같은 이름을 쓴다. 모형 쪽은 인수 네 개, 옵션 쪽은 $N$과 $K$ 두 개를 받으므로 컴파일러가 호출 대상을 고를 수 있다. 이 방식이 함수 오버로딩이다. 옵션 구현 파일도 자신의 헤더를 포함한다. 가격 함수의 본문에서 만기 보수 함수를 먼저 사용하는 순서라면, 헤더의 선언을 읽은 컴파일러가 파일 뒤쪽에 나오는 함수 정의를 기다리지 않고 해당 호출을 처리할 수 있다.

초기 주가는 $S(0)>0$이고 한 기간의 하락률 $D$, 무위험 수익률 $R$, 상승률 $U$는 $-1<D<R<U$를 만족한다. 무차익 조건에서 $q=(R-D)/(U-D)$는 0과 1 사이에 있다. 유럽형 콜의 만기 보수는 $h(z)=(z-K)^+$이고, $z$에 만기 노드의 주가를 넣는다. 계산은 만기부터 현재 방향으로 진행한다. [1.1 프로그램 뼈대의 CRR 유도](/posts/finance-numerical-method-001/) · [1.2 데이터 입력의 무차익 조건](/posts/finance-numerical-method-002/)

$$
\begin{aligned}
H(N,i)&=h(S(N,i)), & i&=0,\ldots,N,\\
H(n,i)&=\frac{(1-q)H(n+1,i)+qH(n+1,i+1)}{1+R},
   & i&=0,\ldots,n.
\end{aligned}
$$

크기가 $N+1$인 연속 배열에 만기 값을 먼저 채운다. 바깥쪽 반복은 $n=N-1$에서 0까지 내려오고, 안쪽 반복은 $i=0$부터 $n$까지 올라간다. 각 갱신 직전에 배열의 $i$와 $i+1$ 칸에는 아직 다음 시점의 두 값이 들어 있다. 현재 값을 $i$에 덮어써도 이어지는 계산은 $i+1$부터 읽으므로, 한 배열을 모든 시점에서 재사용할 수 있다. 배열의 유효 인덱스는 $0,\ldots,N$이다. 범위를 벗어나는 접근은 C++에서 정의되지 않은 동작을 일으킬 수 있다. 교재의 실행 시점 길이 배열 표기는 일부 컴파일러의 확장 기능이므로, 아래 C++17 예제는 같은 저장 방식에 `std::vector`를 쓴다.

## C++ 예제

다음 예제는 모형과 계약 조건을 구조체에 담고, 만기 보수 배열을 만든 뒤 한 칸씩 덮어쓴다. $S(0)=100$, $U=0.20$, $D=-0.10$, $R=0.02$, $N=2$, $K=105$를 사용한다. 만기 주가는 $81,108,144$이고 콜의 만기 보수는 $0,3,39$다.

```cpp
#include <algorithm>
#include <cmath>
#include <iomanip>
#include <iostream>
#include <vector>

struct CallInputs {
    double spot, up, down, rate, strike;
    int steps;
};

double rise_probability(const CallInputs& c) {
    return (c.rate - c.down) / (c.up - c.down);
}

double terminal_payoff(const CallInputs& c, int rises) {
    const double terminal = c.spot * std::pow(1.0 + c.up, rises) *
                            std::pow(1.0 + c.down, c.steps - rises);
    return std::max(0.0, terminal - c.strike);
}

double call_price(const CallInputs& c) {
    const double q = rise_probability(c);
    const double discount = 1.0 / (1.0 + c.rate);
    std::vector<double> row(static_cast<std::size_t>(c.steps) + 1);
    for (int i = 0; i <= c.steps; ++i) {
        row[i] = terminal_payoff(c, i);
    }
    for (int width = c.steps; width > 0; --width) {
        for (int i = 0; i < width; ++i) {
            row[i] = discount * ((1.0 - q) * row[i] + q * row[i + 1]);
        }
    }
    return row.front();
}

int main() {
    const CallInputs contract{100.0, 0.20, -0.10, 0.02, 105.0, 2};
    std::cout << std::fixed << std::setprecision(8) << call_price(contract) << '\n';
}
```

`crr.cpp`로 저장해 `g++ -std=c++17 -Wall -Wextra -pedantic crr.cpp -o crr`로 컴파일했다. `./crr`의 출력은 `7.38177624`였다. 예제의 바깥쪽 반복에서 `width`는 이번에 쓸 노드 수 $n+1$이다. 시간 복잡도는 $O(N^2)$이고 배열 크기는 $N+1$이다.

## 연습문제 풀이

### 1.3 · 인쇄본 17쪽

만기 채우기와 후방 갱신을 `while` 문으로 구성한다. 만기 인덱스를 0에서 시작해 한 칸씩 늘리고, 후방 계산에서는 각 단계마다 인덱스를 0으로 되돌린다. 한 줄을 갱신한 뒤 다음 줄의 노드 수를 하나 줄인다. 아래 함수는 위의 `CallInputs`, `rise_probability()`, `terminal_payoff()`를 사용한다.

```cpp
double call_price_while(const CallInputs& c) {
    const double q = rise_probability(c);
    const double discount = 1.0 / (1.0 + c.rate);
    std::vector<double> row(static_cast<std::size_t>(c.steps) + 1);
    int i = 0;
    while (i <= c.steps) {
        row[i] = terminal_payoff(c, i);
        ++i;
    }
    int width = c.steps;
    while (width > 0) {
        i = 0;
        while (i < width) {
            row[i] = discount * ((1.0 - q) * row[i] + q * row[i + 1]);
            ++i;
        }
        --width;
    }
    return row.front();
}
```

같은 계약의 가격은 `7.38177624`로, `for` 구현과 같다.

### 1.4 · 인쇄본 17쪽

계약 입력에는 $N>0$과 $K>0$을 적용한다. 먼저 임시 변수 두 개에 읽고, 읽기 실패나 범위 위반을 확인한다. 모두 성공한 경우에 호출자의 변수를 갱신한다.

```cpp
bool read_contract(std::istream& in, int& steps, double& strike) {
    int proposed_steps{};
    double proposed_strike{};
    if (!(in >> proposed_steps >> proposed_strike) ||
        proposed_steps <= 0 || !std::isfinite(proposed_strike) || proposed_strike <= 0.0) {
        return false;
    }
    steps = proposed_steps;
    strike = proposed_strike;
    return true;
}
```

`2 105`는 성공하고, `0 105`, `2 0`, `2 -1`, 숫자 입력이 끊긴 경우는 실패한다. 테스트에서 실패 전후 두 출력값이 같았다.

### 1.5 · 인쇄본 17쪽

$N$번 중 $i$번 상승하면 모두 같은 $S(N,i)$에 도달한다. 상승 위치를 고르는 방법은 $\binom Ni$개이고, 한 경로의 위험중립 가중치는 $q^i(1-q)^{N-i}$다. 이들을 모아 만기 보수를 가중 합산한 뒤 $N$기간 할인한다.

$$
H(0,0)
=\frac{1}{(1+R)^N}
 \sum_{i=0}^{N}\binom{N}{i}q^i(1-q)^{N-i}h(S(N,i)),
\qquad
\binom{N}{i}=\frac{N!}{i!(N-i)!}.
$$

아래 코드는 팩토리얼을 정수로 만들기 전에 로그 형태로 조합과 가중치를 합친다. $\log(N!)=\log\Gamma(N+1)$을 이용한다. 위의 무차익 조건에서 얻은 $0<q<1$을 전제로 한다.

```cpp
double call_price_terminal_sum(const CallInputs& c) {
    const long double q = rise_probability(c);
    const long double log_up = std::log(q);
    const long double log_down = std::log1p(-q);
    const long double log_factorial = std::lgamma(c.steps + 1.0L);
    long double expected = 0.0L;
    for (int i = 0; i <= c.steps; ++i) {
        const int falls = c.steps - i;
        const long double log_ways =
            log_factorial - std::lgamma(i + 1.0L) - std::lgamma(falls + 1.0L);
        expected += std::exp(log_ways + i * log_up + falls * log_down) *
                    terminal_payoff(c, i);
    }
    return static_cast<double>(expected / std::pow(1.0L + c.rate, c.steps));
}
```

예제의 $q$는 0.4이고 만기 노드 가중치는 $0.36,0.48,0.16$이다. 따라서 할인 전 합은 $0.48\cdot 3+0.16\cdot39=7.68$이며, $1.02^2$로 나눈 값은 후방 계산 결과와 일치한다.

### 1.6 · 인쇄본 17–18쪽

정렬이 끝나지 않은 구간에서 인접한 두 값의 순서를 확인한다. 왼쪽 값이 크면 연습문제 1.2의 참조 전달 교환 함수를 호출한다. 한 번 훑고 나면 구간의 최댓값이 오른쪽 끝에 있으므로 다음 차례에는 구간을 한 칸 줄인다. [연습문제 1.2의 교환 함수](/posts/finance-numerical-method-003/)

```cpp
void interchange(double& first, double& second);

void bubblesort(double numbers[], int count) {
    for (int remaining = count; remaining > 1; --remaining) {
        for (int j = 1; j < remaining; ++j) {
            if (numbers[j - 1] > numbers[j]) {
                interchange(numbers[j - 1], numbers[j]);
            }
        }
    }
}
```

앞 글의 `interchange()`와 연결해 실행했다. `{4.0, -2.0, 4.0, 1.5}`는 `{-2.0, 1.5, 4.0, 4.0}`이 됐다. 1.3–1.6의 네 풀이를 C++17로 컴파일해 정상 입력, 잘못된 계약 입력, 중복값을 포함한 정렬 결과를 확인했다.

**출처** · Maciej J. Capiński·Tomasz Zastawniak, *Numerical Methods in Finance with C++*, Cambridge University Press, 2012, 제1장 「Binomial pricer」 §1.5 「CRR pricer」, 인쇄본 13–18쪽. [Cambridge University Press 공식 교재 페이지](https://www.cambridge.org/core/books/numerical-methods-in-finance-with-c/97CD376C1AB7325C640A7A9C87259E79)
