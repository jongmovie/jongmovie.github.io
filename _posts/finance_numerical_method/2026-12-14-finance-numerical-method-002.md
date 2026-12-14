---
title: "1.2 데이터 입력"
date: 2026-12-14 09:39:47 +0900
categories: ["수치해석"]
course_title: "Numerical Methods in Finance with C++"
course_path: ["1장 이항 가격평가기", "1.2 데이터 입력"]
tags: [이항모형, 무차익, 위험중립확률, "C++"]
math: true
series_id: finance-numerical-method
series_index: 2
source_book: "Numerical Methods in Finance with C++"
source_chapter: "1. Binomial pricer"
source_section_id: "1.2"
source_section: "Entering data"
source_print_start: 4
source_print_end: 6
source_pdf_start: 4
source_pdf_end: 6
---

앞 절에서 만든 프로그램 뼈대에 입력값을 읽고 검사하는 코드를 넣는다. 이어서 위험중립 상승확률 $q$와 시점 $n$의 노드 $i$에서 주가 $S(n,i)$를 계산한다. 이번 목록에서 계산하는 값은 이 두 가지다.

## 목록 1.2 `Main02.cpp`

```cpp
#include <iostream>
#include <cmath>

using namespace std;

int main()
{
   double S0,U,D,R;

   //entering data
   cout << "Enter S0: "; cin >> S0;
   cout << "Enter U: "; cin >> U;
   cout << "Enter D: "; cin >> D;
   cout << "Enter R: "; cin >> R;
   cout << endl;

   //making sure that 0<S0, -1<D<U, -1<R
   if (S0<=0.0 || U<=-1.0 || D<=-1.0 || U<=D
                                         || R<=-1.0)
   {
      cout << "Illegal data ranges" << endl;
      cout << "Terminating program" << endl;
      return 1;
   }

   //checking for arbitrage
   if (R>=U || R<=D)
   {
      cout << "Arbitrage exists" << endl;
      cout << "Terminating program" << endl;
      return 1;
   }

   cout << "Input data checked" << endl;
   cout << "There is no arbitrage" << endl << endl;

   //compute risk-neutral probability
   cout << "q = " << (R-D)/(U-D) << endl;

   //compute stock price at node n=3,i=2
   int n=3; int i=2;
   cout << "n = " << n << endl;
   cout << "i = " << i << endl;
   cout << "S(n,i) = " << S0*pow(1+U,i)*pow(1+D,n-i)
                       << endl;

   return 0;
}
```

### 코드 해설

1. `#include <cmath>`은 C++ 표준 라이브러리의 수학 함수 선언을 포함한다. 이 프로그램에서는 거듭제곱 함수 `pow()`를 사용한다. 교재 5쪽 설명의 헤더 이름 `cmath.h`는 오기이며, 목록에 쓰인 표준 헤더는 `<cmath>`다.
2. `double S0,U,D,R;`은 초기 현물가격 $S(0)$, 한 기간의 상승률 $U$와 하락률 $D$, 무위험 수익률 $R$을 저장할 부동소수점 변수를 선언한다. C++에서는 변수를 쓰기 전에 선언해야 한다. 정수는 `int`에 저장하며, 앞 절의 목록 1.1에서는 문자 하나를 저장하는 데 `char`를 사용했다.
3. `cout << "Enter S0: "; cin >> S0;`의 첫 문장은 초기 현물가격을 입력하라는 문구를 출력하고, 둘째 문장은 표준 입력에서 값을 읽어 `S0`에 저장한다. $U$, $D$, $R$도 같은 방식으로 차례대로 읽는다.
4. 첫 번째 `if`는 $0<S(0)$, $-1<D<U$, $-1<R$을 검사한다. `||`는 논리합 연산자다. 괄호 안의 비교 중 하나라도 참이면 전체 조건이 참이 된다. `<=`는 왼쪽 값이 오른쪽 값보다 작거나 같은지 확인하는 비교 연산자다. 조건이 참이면 중괄호 안에서 오류를 알리고 실패를 뜻하는 종료 상태 `1`을 반환한다. 조건이 거짓이면 블록을 건너뛰고 다음 검사로 넘어간다. 이 목록은 네 값이 숫자로 입력되었다고 가정하며 `cin`의 읽기 실패 여부는 별도로 검사하지 않는다.
5. `if (R>=U || R<=D)`는 무차익 조건 $D<R<U$를 검사한다. $R$은 열린 구간 안에 있어야 하므로 $R=U$와 $R=D$도 이 조건에 걸린다. 앞선 범위 검사와 이번 검사를 통과하면 각각의 확인 메시지를 출력하고 다음 계산으로 넘어간다.
6. `cout << "q = " << (R-D)/(U-D) << endl;`은 위험중립 상승확률 $q=(R-D)/(U-D)$를 계산해 출력한다.
7. 마지막 계산은 식 (1.1)의 주가 $S(n,i)=S(0)(1+U)^i(1+D)^{n-i}$를 출력한다. 교재는 동작을 보여 주기 위해 `int` 변수 `n`과 `i`를 각각 $3$, $2$로 초기화하고 그 값도 출력한다.

### 보충 유도 | 입력 범위와 무차익 조건

$S(0)>0$이고 $U,D,R>-1$이면 주가와 무위험계정에 적용되는 한 기간의 배율 $1+U$, $1+D$, $1+R$이 모두 양수다. 또한 $U>D$이므로 상승 상태의 주가는 하락 상태의 주가보다 높다. 코드에서는 입력 범위 조건을 위반하는 경우를 논리합으로 검사한다.

상승과 하락이 모두 가능한 한 기간 모형에서 주식의 현재 가격을 $S>0$이라 하자. $R\le D$이면 금액 $S$를 차입하여 주식을 한 주 매수할 수 있다. 초기 비용은 0이고 종료 시점의 순가치는 두 상태에서 각각

$$
S(1+U)-S(1+R)=S(U-R)>0,\qquad
S(1+D)-S(1+R)=S(D-R)\ge 0
$$

이다. $R\ge U$이면 주식 한 주를 공매도하고 받은 금액 $S$를 무위험계정에 넣는다. 이때 종료 시점의 순가치는 각각

$$
S(1+R)-S(1+U)=S(R-U)\ge 0,\qquad
S(1+R)-S(1+D)=S(R-D)>0
$$

이다. 두 경우 모두 초기 비용이 0이면서 적어도 한 상태에서 이익이 생긴다. 따라서 경계값까지 포함해 $R\le D$ 또는 $R\ge U$이면 프로그램은 차익거래가 있다고 판정한다.

### 보충 유도 | 위험중립확률과 노드의 주가

무위험 수익률로 할인한 한 기간 뒤 주가의 가중평균이 현재 주가와 같도록 상승 가중치 $q$를 구한다.

$$
\begin{aligned}
S&=\frac{qS(1+U)+(1-q)S(1+D)}{1+R},\\
1+R&=q(1+U)+(1-q)(1+D)\\
   &=1+D+q(U-D),\\
q&=\frac{R-D}{U-D},\qquad 1-q=\frac{U-R}{U-D}.
\end{aligned}
$$

$D<R<U$이면 두 가중치가 모두 양수이고 합은 1이다. 이 가중치로 계산한 한 기간 뒤 주식과 무위험계정의 할인값은 각각 현재 가치와 같다. 따라서 두 자산을 섞은 포트폴리오의 현재 비용도 같은 가중치로 계산한 할인값과 같다. 두 상태에서 모두 순가치가 음이 아니고 어느 한 상태에서 양수라면 현재 비용도 양수다. 이로써 $D<R<U$일 때 차익거래가 없음을 확인할 수 있다.

시점 $n$까지의 $n$번 중 상승이 $i$번이면 하락은 $n-i$번이다. 상승할 때마다 $1+U$를, 하락할 때마다 $1+D$를 곱한다. 곱하는 순서는 결과에 영향을 주지 않으므로

$$
S(n,i)=S(0)(1+U)^i(1+D)^{n-i},
\qquad n\ge i\ge 0.
$$

목록의 노드 $(3,2)$에서는 두 번 상승하고 한 번 하락하므로 $S(3,2)=S(0)(1+U)^2(1+D)$다.

## 연습 1.1

`Main02.cpp`를 수정하여 사용자가 키보드로 $n$과 $i$를 입력할 수 있게 하라.

### 코드 해설 | 연습 풀이

목록의 `int n=3; int i=2;` 한 줄을 다음 조각으로 바꾼다. 뒤에 이어지는 `n`, `i`와 주가 출력은 그대로 쓸 수 있다. 입력 실패와 노드 범위 $n\ge i\ge 0$도 검사한다.

```cpp
   int n,i;
   cout << "Enter n: ";
   if (!(cin >> n) || n<0)
   {
      cout << "Illegal node" << endl;
      return 1;
   }

   cout << "Enter i: ";
   if (!(cin >> i) || i<0 || i>n)
   {
      cout << "Illegal node" << endl;
      return 1;
   }
```

## 빌드와 실행 확인

검증에는 $S(0)=100$, $U=0.20$, $D=-0.10$, $R=0.05$를 사용했다. 수익률은 소수로 입력한다. 목록 1.2 전체를 `Main02.cpp`로 저장해 다음과 같이 실행한다.

```bash
g++ -std=c++17 -Wall -Wextra -pedantic Main02.cpp -o main02
printf '100\n0.20\n-0.10\n0.05\n' | ./main02
```

```text
Enter S0: Enter U: Enter D: Enter R:
Input data checked
There is no arbitrage

q = 0.5
n = 3
i = 2
S(n,i) = 129.6
```

위 실행은 파이프로 입력을 넘겼기 때문에 프롬프트가 한 줄에 나온다. 손으로 계산해도 $q=(0.05+0.10)/(0.20+0.10)=0.5$, $S(3,2)=100(1.20)^2(0.90)=129.6$이다. 정상 입력에서는 종료 상태 0, $S(0)=0$일 때는 `Illegal data ranges`와 종료 상태 1을 확인했다. 같은 $U,D$에서 $R=U$ 또는 $R=D$를 입력하면 두 경우 모두 `Arbitrage exists`와 종료 상태 1이 나온다. 연습 풀이를 적용한 프로그램에서는 $(n,i)=(4,1)$에서 $S(4,1)=87.48$이고, $(n,i)=(2,3)$은 범위 검사에서 거부된다.

출처는 Maciej J. Capiński·Tomasz Zastawniak, *Numerical Methods in Finance with C++*, Cambridge University Press, 2012, 제1장 “Binomial pricer” §1.2 “Entering data”, 인쇄본 4–6쪽이다.
