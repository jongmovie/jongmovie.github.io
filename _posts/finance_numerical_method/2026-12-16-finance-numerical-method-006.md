---
title: "1.6 포인터"
date: 2026-12-16 09:46:14 +0900
categories: ["수치해석"]
course_title: "Numerical Methods in Finance with C++"
course_path: ["1장 이항 가격평가기", "1.6 포인터"]
tags: [포인터, 역참조, 배열, CRR, "C++"]
math: true
series_id: finance-numerical-method
series_index: 6
source_book: "Numerical Methods in Finance with C++"
source_chapter: "1. Binomial pricer"
source_section_id: "1.6"
source_section: "Pointers"
source_print_start: 18
source_print_end: 21
source_pdf_start: 18
source_pdf_end: 21
---

## 본문 | 원문을 바탕으로 한 한국어 해설

이 절은 직전의 유럽형 콜 가격평가기에 포인터를 적용한다. 만기 단계 수와 행사가격을 읽는 함수는 호출자 변수의 주소를 받고, 후방 계산에서는 배열의 각 원소에 주소로 접근한다. 가격평가와 만기 보수는 이전과 같은 CRR 식을 사용한다. 이 코드의 목적은 주소와 역참조를 익히는 데 있으며, 이어지는 함수 포인터의 준비가 된다. [1.5 CRR 가격평가기](/posts/finance-numerical-method-005/)

포인터는 객체의 주소를 담을 수 있다. 예를 들어 `double*`은 `double`을 가리키는 포인터 형식이다. 살아 있는 `double` 객체 `x`에 `&x`를 적용하면 그 주소를 얻는다. `p`에 `&x`를 저장한 상태에서 `*p`에 대입하면 주소에 있는 `x`가 바뀐다. `*p`처럼 주소에서 객체에 접근하는 연산을 역참조라고 한다. 역참조하려면 먼저 유효한 객체의 주소를 지정해야 한다.

교재의 계약 입력 함수에서는 참조 매개변수 두 개를 `int*`와 `double*`로 바꾼다. 호출자는 만기 단계 수와 행사가격 변수 각각에 주소 연산자 `&`를 적용한다. 함수 본문이 각 포인터를 역참조해 입력을 저장하므로, 함수가 끝난 뒤 호출자도 새 값을 읽을 수 있다. 헤더의 선언, 구현 파일의 정의, 호출 부분이 모두 같은 인터페이스를 따른다. 앞 절의 참조 버전 역시 호출자 변수를 갱신한다. [1.3 함수의 참조 전달](/posts/finance-numerical-method-003/)

배열 이름은 이 절의 계산에 쓰이는 식에서 흔히 첫 원소를 가리키는 포인터로 변환된다. 첫 원소의 주소가 `p`이면 `p + i`는 같은 배열 안에서 `i`번째 원소의 주소다. 따라서 `*(p + i)`로 `p[i]`와 같은 원소를 읽거나 갱신할 수 있다. 교재는 이 표기법으로 만기 보수를 저장하고 각 노드의 할인 가중평균을 덮어쓴 뒤 `*p`를 반환한다. 포인터에 정수를 더할 때 한 단위는 가리키는 형식의 원소 한 개에 해당한다. 이 계산에서 접근할 수 있는 원소는 $0,\ldots,N$에 있다.

## C++ 예제

아래 프로그램은 입력에서 읽은 $N$과 $K$를 각각 포인터를 통해 돌려준다. 가격 배열의 저장 공간은 `std::vector`가 관리하고, `data()`로 얻은 첫 원소 주소를 만기 보수와 후방 계산에 사용한다. 포인터를 얻은 뒤 계산이 끝날 때까지 배열 크기를 유지한다. 모형은 $S(0)=64$, $U=0.25$, $D=-0.25$, $R=0$으로 고정했다.

```cpp
#include <algorithm>
#include <cmath>
#include <iomanip>
#include <iostream>
#include <vector>

bool read_option(std::istream& in, int* steps, double* strike) {
    if (steps == nullptr || strike == nullptr) {
        return false;
    }
    int count{};
    double exercise_price{};
    if (!(in >> count >> exercise_price) ||
        count <= 0 || !std::isfinite(exercise_price) || exercise_price <= 0.0) {
        return false;
    }
    *steps = count;
    *strike = exercise_price;
    return true;
}

double price_at_root(int steps, double strike) {
    constexpr double spot = 64.0;
    constexpr double up = 0.25;
    constexpr double down = -0.25;
    constexpr double rate = 0.0;
    constexpr double q = (rate - down) / (up - down);

    std::vector<double> storage(static_cast<std::size_t>(steps) + 1);
    double* const first = storage.data();
    for (int i = 0; i <= steps; ++i) {
        const double terminal =
            spot * std::pow(1.0 + up, i) * std::pow(1.0 + down, steps - i);
        *(first + i) = std::max(terminal - strike, 0.0);
    }

    for (int width = steps; width > 0; --width) {
        for (double* node = first; node != first + width; ++node) {
            *node = ((1.0 - q) * *node + q * *(node + 1)) / (1.0 + rate);
        }
    }
    return *first;
}

int main() {
    int steps{};
    double strike{};
    if (!read_option(std::cin, &steps, &strike)) {
        std::cerr << "Invalid contract input\n";
        return 1;
    }
    std::cout << std::fixed << std::setprecision(2)
              << price_at_root(steps, strike) << '\n';
}
```

`crr_pointers.cpp`로 저장해 `g++ -std=c++17 -Wall -Wextra -pedantic crr_pointers.cpp -o crr_pointers`로 컴파일했다. `printf '2 64\n' | ./crr_pointers`의 출력은 `9.00`이다. 만기 주가 $36,60,100$ 중 보수가 양수인 노드는 두 번 상승한 경우뿐이다. 그 노드의 만기 보수는 36이고 위험중립 가중치는 $(1/2)^2$이므로 현재 가치는 9다. 잘못된 $N$ 또는 $K$를 주면 가격을 계산하기 전에 종료한다.

## 연습문제 풀이

### 1.7 · 인쇄본 21쪽

두 주소가 가리키는 값을 교환할 수 있도록 첫째 값을 보관하고, 두 대입문의 대상에 역참조를 적용한다. 버블 정렬의 호출부는 비교한 두 원소의 주소를 넘긴다. 인접 원소를 비교하는 순서와 한 차례마다 검색 범위를 줄이는 규칙은 앞 글과 같다. [연습문제 1.6의 참조 버전](/posts/finance-numerical-method-005/)

```cpp
void interchange(double* left, double* right) {
    const double previous = *left;
    *left = *right;
    *right = previous;
}

void bubblesort(double values[], int count) {
    for (int end = count; end > 1; --end) {
        for (int j = 1; j < end; ++j) {
            if (values[j - 1] > values[j]) {
                interchange(&values[j - 1], &values[j]);
            }
        }
    }
}
```

교환 함수에는 두 유효한 원소의 주소가 필요하다. `{2.5, -1.0, 2.5, 0.0}`에서 포인터 교환을 사용하는 정렬을 실행해 `{-1.0, 0.0, 2.5, 2.5}`를 확인했다.

### 1.8 · 인쇄본 21쪽

모형 입력 함수에도 같은 변경을 적용한다. 헤더와 구현의 매개변수를 `double*` 네 개로 맞추고, 호출할 때 실제 모형 변수 네 개의 주소를 넘긴다. 읽은 값은 $S(0)>0$과 $-1<D<R<U$를 확인한 뒤 해당 주소에 쓴다. 아래의 첫 선언은 헤더에, 함수 본문은 그 헤더를 포함하는 구현 파일에 둘 수 있다.

```cpp
#include <cmath>
#include <istream>

bool read_market(std::istream& in, double* spot, double* up,
                 double* down, double* rate);

bool read_market(std::istream& in, double* spot, double* up,
                 double* down, double* rate) {
    if (!spot || !up || !down || !rate) {
        return false;
    }
    double s{}, u{}, d{}, r{};
    if (!(in >> s >> u >> d >> r) || !std::isfinite(s) ||
        !std::isfinite(u) || !std::isfinite(d) || !std::isfinite(r) ||
        s <= 0.0 || d <= -1.0 || d >= r || r >= u) {
        return false;
    }
    *spot = s;
    *up = u;
    *down = d;
    *rate = r;
    return true;
}
```

호출부에서 사용할 한 가지 형태다. `std::cin`을 쓰는 파일에는 `<iostream>`을 포함한다.

```cpp
double spot{}, up{}, down{}, rate{};
if (!read_market(std::cin, &spot, &up, &down, &rate)) {
    return 1;
}
```

C++17로 정상 입력 `64 0.25 -0.25 0`이 네 변수에 들어가는 것을 확인했다. 차익거래 경계에 해당하는 $R=U$나 널 포인터가 들어오면 실패하며, 검증에 실패한 경우 기존 모형 값은 유지된다.

**출처** · Maciej J. Capiński·Tomasz Zastawniak, *Numerical Methods in Finance with C++*, Cambridge University Press, 2012, 제1장 「Binomial pricer」 §1.6 「Pointers」, 인쇄본 18–21쪽. [Cambridge University Press 공식 교재 페이지](https://www.cambridge.org/core/books/numerical-methods-in-finance-with-c/97CD376C1AB7325C640A7A9C87259E79)
