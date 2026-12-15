---
title: "1.3 함수"
date: 2026-12-15 09:25:10 +0900
categories: ["수치해석"]
course_title: "Numerical Methods in Finance with C++"
course_path: ["1장 이항 가격평가기", "1.3 함수"]
tags: [이항모형, 함수, 값 전달, 참조 전달, "C++"]
math: true
series_id: finance-numerical-method
series_index: 3
source_book: "Numerical Methods in Finance with C++"
source_chapter: "1. Binomial pricer"
source_section_id: "1.3"
source_section: "Functions"
source_print_start: 7
source_print_end: 10
source_pdf_start: 7
source_pdf_end: 10
---

## 본문 | 원문을 바탕으로 한 한국어 해설

앞 절의 프로그램은 한 함수 안에서 모형 입력을 검사하고, 위험중립 상승확률과 특정 노드의 주가를 계산했다. 이 절에서는 같은 계산을 세 함수로 나눈다. 계산식이 의미를 드러내는 이름 아래 모여 있으면 여러 곳에서 재사용할 수 있고, 계산 방식이 바뀔 때 해당 함수의 본문만 찾아 고치면 된다.

상승확률 함수는 한 기간의 상승률 $U$, 하락률 $D$, 무위험 수익률 $R$을 받아 하나의 `double`을 반환한다. 노드 주가 함수는 초기 주가 $S(0)$과 $U,D$를 실수로, 시점 $n$과 상승 횟수 $i$를 정수로 받는다. 계산 결과는 역시 `double`이다. 두 함수의 `return` 문은 각각 다음 값을 호출한 곳에 전달한다.

$$
q=\frac{R-D}{U-D},
\qquad
S(n,i)=S(0)(1+U)^i(1+D)^{n-i},
\qquad
0\le i\le n.
$$

모형에 쓰는 값은 $S(0)>0$, $-1<D<R<U$를 만족해야 한다. 이 조건은 $1+U$, $1+D$, $1+R$의 양수성과 무차익 조건을 함께 보장한다. 확률을 구하는 유도와 상승·하락 횟수로 노드 주가를 계산하는 이유는 앞 절에서 다뤘다. [1.2 데이터 입력](/posts/finance-numerical-method-002/)

계산 함수의 실수·정수 매개변수는 **값 전달**을 사용한다. 예를 들어 호출자가 $U$를 넘기면 함수의 `double` 매개변수가 그 값으로 초기화된다. 함수 안에서 이 매개변수에 새 값을 대입해도 호출자의 $U$는 그대로 남으므로, 같은 $U$를 노드 주가 계산에 다시 쓸 수 있다. 큰 객체를 값으로 여러 번 넘기는 경우에는 실제 복사 비용도 고려할 수 있다. 이 절에서 사용하는 값은 개별 `double`과 `int`다.

입력 함수는 여러 값을 읽어 호출자에게 전달해야 하므로 **참조 전달**을 사용한다. 예를 들어 `double&` 매개변수는 호출자가 넘긴 변수의 다른 이름처럼 동작한다. 함수에서 참조에 값을 대입하면 호출자도 그 값을 읽을 수 있다. 교재 예제는 모형 입력값 네 개를 참조를 통해 전달하고, 반환값으로 성공 여부를 알린다. 이런 전달에는 포인터를 사용하는 방법도 있으며, 교재는 그 방법을 뒤의 §1.6에서 다룬다.

이 구조에서 `main()`은 입력 함수를 호출한 뒤 상태를 검사하고, 성공한 경우에만 나머지 두 함수를 호출한다. 교재 예제에서 입력 함수가 반환하는 정수 `1`은 실패를 뜻한다. 호출문에 쓰인 `==`는 두 값이 같은지 비교하고, `=`는 왼쪽 변수에 값을 대입한다. 인자 없이 작성한 `int main()`도 정수 종료 상태를 돌려주는 함수다. 이 절에서는 입력 검사와 노드 계산의 구조까지 다룬다.

## C++ 예제

아래 예제에서는 모형 입력을 `Market` 한 객체에 모았다. 입력 함수는 성공 여부를 `bool`로 돌려주고 검증에 성공하면 참조 매개변수 `market`에 읽은 값을 써 넣는다. 변수 변경을 검증 뒤로 미루면 입력이 중간에 끊겨도 일부 값만 바뀐 상태가 남지 않는다. 계산 함수의 수치 매개변수는 값으로 전달한다.

```cpp
#include <cmath>
#include <iomanip>
#include <iostream>

struct Market {
    double spot;
    double up;
    double down;
    double risk_free;
};

double up_weight(double up, double down, double risk_free) {
    return (risk_free - down) / (up - down);
}

double node_spot(double spot, double up, double down, int step, int rises) {
    return spot * std::pow(1.0 + up, rises) *
           std::pow(1.0 + down, step - rises);
}

bool read_market(std::istream& input, Market& market) {
    Market candidate{};
    if (!(input >> candidate.spot >> candidate.up >> candidate.down
                >> candidate.risk_free)) {
        return false;
    }
    if (!std::isfinite(candidate.spot) || !std::isfinite(candidate.up) ||
        !std::isfinite(candidate.down) || !std::isfinite(candidate.risk_free) ||
        candidate.spot <= 0.0 || candidate.down <= -1.0 ||
        candidate.down >= candidate.risk_free || candidate.risk_free >= candidate.up) {
        return false;
    }
    market = candidate;
    return true;
}

int main() {
    Market market{};
    if (!read_market(std::cin, market)) {
        std::cerr << "Invalid market inputs\n";
        return 1;
    }

    int step{};
    int rises{};
    if (!(std::cin >> step >> rises) || step < 0 || rises < 0 || rises > step) {
        std::cerr << "Invalid node\n";
        return 1;
    }

    const double weight = up_weight(market.up, market.down, market.risk_free);
    const double price = node_spot(market.spot, market.up, market.down, step, rises);
    std::cout << std::fixed << std::setprecision(4)
              << "Up weight = " << weight << '\n'
              << "S(" << step << ", " << rises << ") = " << price << '\n';
}
```

코드를 `binomial_functions.cpp`에 저장한다. 입력 순서는 $S(0),U,D,R,n,i$이며 수익률은 소수로 입력한다. 검증 사례에서는 초기 주가가 80이고 상승 배율이 1.25, 하락 배율이 0.80이다. 네 단계 중 세 번 상승한 노드의 주가는 $80(1.25)^3(0.80)=125$다.

```bash
g++ -std=c++17 -Wall -Wextra -pedantic binomial_functions.cpp -o binomial_functions
printf '80 0.25 -0.20 0.025 4 3\n' | ./binomial_functions
```

```text
Up weight = 0.5000
S(4, 3) = 125.0000
```

같은 모형의 $(0,0)$에서는 초기 주가 80이 출력됐다. $R=U$를 입력하면 모형 검사가, $(n,i)=(2,3)$을 입력하면 노드 검사가 실패해 각각 종료 상태 1을 반환했다.

## 연습문제 1.2 풀이

인쇄본 10쪽의 연습문제 1.2는 두 `double` 변수의 값을 호출한 곳에서 서로 바꾸는 연습이다.

1. 두 매개변수를 `double&`로 선언해 각각 호출자의 변수에 연결한다.
2. 첫 변수를 덮어쓰기 전에 그 값을 임시 변수에 저장한다.
3. 둘째 변수의 값을 첫째에 대입하고, 임시 변수의 값을 둘째에 넣는다. 입력이 $(4.75,-1.5)$라면 호출이 끝난 뒤 두 값은 $(-1.5,4.75)$다.

```cpp
#include <cassert>
#include <iostream>

void interchange(double& first, double& second) {
    const double first_before = first;
    first = second;
    second = first_before;
}

int main() {
    double a = 4.75;
    double b = -1.5;
    interchange(a, b);
    assert(a == -1.5 && b == 4.75);
    interchange(a, a);
    assert(a == -1.5);
    std::cout << a << ' ' << b << '\n';
}
```

이 코드를 별도의 C++17 프로그램으로 컴파일했다. 서로 다른 변수의 교환과 같은 변수를 두 인수로 넘긴 경우를 확인했고, 출력은 `-1.5 4.75`였다.

**출처** · Maciej J. Capiński·Tomasz Zastawniak, *Numerical Methods in Finance with C++*, Cambridge University Press, 2012, 제1장 「Binomial pricer」 §1.3 「Functions」, 인쇄본 7–10쪽. [Cambridge University Press 공식 교재 페이지](https://www.cambridge.org/core/books/numerical-methods-in-finance-with-c/97CD376C1AB7325C640A7A9C87259E79)
