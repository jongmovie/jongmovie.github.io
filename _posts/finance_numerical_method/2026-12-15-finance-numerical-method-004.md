---
title: "1.4 분할 컴파일"
date: 2026-12-15 09:25:10 +0900
categories: ["수치해석"]
course_title: "Numerical Methods in Finance with C++"
course_path: ["1장 이항 가격평가기", "1.4 분할 컴파일"]
tags: [이항모형, 분할 컴파일, 헤더, 링크, "C++"]
math: true
series_id: finance-numerical-method
series_index: 4
source_book: "Numerical Methods in Finance with C++"
source_chapter: "1. Binomial pricer"
source_section_id: "1.4"
source_section: "Separate compilation"
source_print_start: 10
source_print_end: 13
source_pdf_start: 10
source_pdf_end: 13
---

## 본문 | 원문을 바탕으로 한 한국어 해설

이 절의 프로그램은 앞 절에서 분리한 계산과 입력 함수를 다른 프로그램에서도 쓸 수 있도록 파일을 나눈다. 모형 입력 및 검증, 위험중립 상승확률, 노드 주가를 계산하는 함수의 정의는 구현 파일로 옮긴다. `main()`이 있는 파일에는 입력 오류를 처리하고 함수를 호출해 결과를 출력하는 흐름이 남는다. 사용하는 이항모형의 조건과 계산식은 앞 절과 같다. [1.3 함수](/posts/finance-numerical-method-003/)

C++ 컴파일러가 호출부를 처리하려면 함수의 반환형과 매개변수의 자료형을 알아야 한다. 호출부와 정의가 다른 `.cpp` 파일에 있으므로 공통 헤더에 **함수 선언**을 두고, 호출부에서 그 헤더를 포함한다. 함수 선언에는 호출에 필요한 이름과 자료형이 들어간다. 컴파일러는 호출하는 파일과 구현하는 파일을 각각 목적 파일로 만들고, 링커가 두 목적 파일을 연결해 실행 파일을 만든다.

하나의 `.cpp` 파일이 여러 헤더를 읽고, 각 헤더가 다시 같은 헤더를 읽을 수 있다. **포함 가드**는 전처리기가 한 번 읽은 헤더의 내용을 같은 번역 단위에서 다시 처리하지 않도록 한다. 첫 포함에서는 `#ifndef` 조건을 통과해 가드 매크로를 정의한다. 같은 번역 단위에서 이후에 같은 헤더가 들어오면 조건이 거짓이 되어 `#endif`까지 건너뛴다. 여러 곳에서 포함되는 헤더라면 프로젝트에서 충돌하지 않을 가드 이름을 쓰는 것이 중요하다.

컴파일 이후에 한 `.cpp` 파일의 구현만 수정하고 공유 헤더와 컴파일 설정을 유지하면, 해당 파일만 다시 컴파일한 뒤 기존 목적 파일과 연결할 수 있다. 프로젝트가 커질수록 이렇게 다시 컴파일하는 범위를 줄이는 효과가 커진다. 공개 헤더와 컴파일된 라이브러리를 함께 제공하면, 사용자는 헤더에서 인터페이스를 읽고 라이브러리를 연결해 프로그램을 만들 수 있다.

## C++ 예제

예제는 헤더 `lattice.hpp`, 구현 `lattice.cpp`, 실행 진입점 `lattice_demo.cpp`를 사용한다. 모형의 입력값을 검증하는 책임은 구현 파일에 둔다. 구현 파일도 자기 헤더를 포함하므로 선언을 불러온 상태에서 정의를 컴파일한다. 앞 절과 같이 $q$와 노드 주가를 계산하며, 이번 예제의 초점은 독립적으로 만든 목적 파일을 링크하는 과정이다.

### lattice.hpp

```cpp
#ifndef FINANCE_LATTICE_HPP
#define FINANCE_LATTICE_HPP

namespace lattice {

struct Terms {
    double spot;
    double up;
    double down;
    double risk_free;
};

bool valid_terms(const Terms& terms);
double up_weight(const Terms& terms);
double node_spot(const Terms& terms, int step, int rises);

}

#endif
```

### lattice.cpp

```cpp
#include "lattice.hpp"

#include <cmath>

namespace lattice {

bool valid_terms(const Terms& terms) {
    return std::isfinite(terms.spot) && std::isfinite(terms.up) &&
           std::isfinite(terms.down) && std::isfinite(terms.risk_free) &&
           terms.spot > 0.0 && terms.down > -1.0 &&
           terms.down < terms.risk_free && terms.risk_free < terms.up;
}

double up_weight(const Terms& terms) {
    return (terms.risk_free - terms.down) / (terms.up - terms.down);
}

double node_spot(const Terms& terms, int step, int rises) {
    return terms.spot * std::pow(1.0 + terms.up, rises) *
           std::pow(1.0 + terms.down, step - rises);
}

}
```

### lattice_demo.cpp

```cpp
#include "lattice.hpp"

#include <iomanip>
#include <iostream>

int main() {
    const lattice::Terms terms{160.0, 0.125, -0.25, 0.0};
    const int step = 3;
    const int rises = 1;

    if (!lattice::valid_terms(terms) || rises < 0 || rises > step) {
        std::cerr << "Invalid lattice input\n";
        return 1;
    }

    std::cout << std::fixed << std::setprecision(6)
              << "Up weight = " << lattice::up_weight(terms) << '\n'
              << "S(" << step << ", " << rises << ") = "
              << lattice::node_spot(terms, step, rises) << '\n';
}
```

### 파일별 빌드와 재컴파일 확인

세 파일을 같은 디렉터리에 저장한다. 첫 두 명령의 `-c` 옵션은 각 파일을 컴파일해 목적 파일을 만든다. 세 번째 명령은 목적 파일 두 개를 입력으로 받아 실행 파일을 만든다.

```bash
g++ -std=c++17 -Wall -Wextra -pedantic -c lattice.cpp -o lattice.o
g++ -std=c++17 -Wall -Wextra -pedantic -c lattice_demo.cpp -o lattice_demo.o
g++ lattice_demo.o lattice.o -o lattice_demo
./lattice_demo
```

```text
Up weight = 0.666667
S(3, 1) = 101.250000
```

이 예에서 상승 가중치는 $2/3$이고, 세 단계 중 한 번 상승한 노드의 주가는 $160(1.125)(0.75)^2=101.25$다. 재컴파일 실험에서는 `lattice.cpp`의 `up_weight()` 반환식을 이미 알고 있는 동치식 $q=1-(U-R)/(U-D)$로 바꿨다. `lattice.o`만 다시 만들고 기존 `lattice_demo.o`를 연결해 같은 출력이 나오는 것을 확인했다.

**출처** · Maciej J. Capiński·Tomasz Zastawniak, *Numerical Methods in Finance with C++*, Cambridge University Press, 2012, 제1장 「Binomial pricer」 §1.4 「Separate compilation」, 인쇄본 10–13쪽. [Cambridge University Press 공식 교재 페이지](https://www.cambridge.org/core/books/numerical-methods-in-finance-with-c/97CD376C1AB7325C640A7A9C87259E79)
