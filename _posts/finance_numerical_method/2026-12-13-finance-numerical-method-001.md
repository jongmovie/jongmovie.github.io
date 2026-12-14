---
title: "1.1 프로그램 뼈대"
date: 2026-12-13 20:16:35 +0900
categories: ["수치해석"]
course_title: "Numerical Methods in Finance with C++"
course_path: ["1장 이항 가격평가기", "1.1 프로그램 뼈대"]
tags: [이항모형, CRR, "C++"]
math: true
series_id: finance-numerical-method
series_index: 1
source_book: "Numerical Methods in Finance with C++"
source_chapter: "1. Binomial pricer"
source_section_id: "1.1"
source_section: "Program shell"
source_print_start: 1
source_print_end: 4
source_pdf_start: 1
source_pdf_end: 4
---

## 1장 이항 가격평가기

이항모형에서 자산 가격은 이산적인 시점 $n=0,1,2,\ldots$에 움직인다. 주가의 초기 현물가격을 $S(0)$이라고 하자. 매 시점 주가는 독립적으로 $1+U$배로 상승하거나 $1+D$배로 하락한다. 따라서 $n$번 중 $i$번 상승한 노드의 주가는 다음과 같다.

$$
S(n,i)=S(0)(1+U)^i(1+D)^{n-i},
\qquad n\ge i\ge 0.
$$

같은 횟수만큼 상승하고 하락한 경로들은 한 노드에서 다시 만난다. 아래 이항 트리에서 각 노드는 다음 시점의 오른쪽 위 $i+1$ 노드와 오른쪽 아래 $i$ 노드로 이어진다.

![이항 트리. 시점 n의 노드 i에서 다음 시점의 노드 i와 i+1로 이어진다.](/assets/img/finance-numerical-method/001-binomial-tree.png)

식 (1.1)의 이항 트리를 다시 그렸다.

$S(0)>0$이고 $U>D>-1$이라 하자. 한 시점마다 $1+R>0$배로 불어나는 무위험 자산인 단기금융계정도 있다. $D<R<U$이면 이 모형에는 차익거래가 없다.

만기가 $N$인 유럽형 옵션의 보수를 $h(S(N))$이라 하자. 시점 $n$의 노드 $i$에서 옵션 가격 $H(n,i)$는 Cox–Ross–Rubinstein(CRR) 절차에 따라 뒤에서부터 계산할 수 있다.

만기에는 모든 $i=0,1,\ldots,N$에 대해 보수가 옵션의 가치다.

$$
H(N,i)=h(S(N,i)). \tag{1.2}
$$

어떤 $n=0,\ldots,N-1$에서 다음 시점의 모든 노드 $i=0,1,\ldots,n+1$의 가치가 알려졌다면, 현재 시점의 각 $i=0,1,\ldots,n$에 대해 다음을 계산한다.

$$
H(n,i)=\frac{qH(n+1,i+1)+(1-q)H(n+1,i)}{1+R}. \tag{1.3}
$$

여기서 $q=(R-D)/(U-D)$는 위험중립 상승확률이다. 행사가격이 $K$이고 만기 주가가 $z>0$일 때 콜옵션과 풋옵션의 보수는 각각 다음과 같다.

$$
h^{\mathrm{call}}(z)=
\begin{cases}
z-K & z>K,\\
0 & z\le K
\end{cases}
=(z-K)^+.
$$

$$
h^{\mathrm{put}}(z)=
\begin{cases}
K-z & z<K,\\
0 & z\ge K
\end{cases}
=(K-z)^+.
$$

유럽형 옵션의 이항 가격결정에 관해 교재는 참고문헌 [DMFM]을 안내한다. 이 장에서는 위 식을 바탕으로 C++ 이항 가격평가기의 여러 버전을 만들며 기능을 한 단계씩 추가한다.

### 보충 유도 | 왜 $D<R<U$여야 하는가?

현재 주가를 $S=S(0)>0$이라 하자. 한 기간 뒤 주가는 상승 상태에서 $S(1+U)$, 하락 상태에서 $S(1+D)$이다. 두 상태 모두 가능하고 $U>D>-1$, $1+R>0$이라 가정한다. 처음에 투자한 돈이 없고, 어느 상태에서도 손해를 보지 않으며, 적어도 한 상태에서 이익이 나는 거래를 차익거래라고 한다.

**$R\le D$인 경우.** 현재 $S$를 빌려 주식 한 주를 사면 초기 순비용은 0이다. 만기에 주식을 팔고 빚 $S(1+R)$을 갚으면 상태별 순손익은 다음과 같다.

$$
\begin{aligned}
\text{상승:}\quad&S(1+U)-S(1+R)=S(U-R)>0,\\
\text{하락:}\quad&S(1+D)-S(1+R)=S(D-R)\ge 0.
\end{aligned}
$$

$R=D$에서도 하락 시 손익이 0일 뿐 상승 시에는 이익이 난다.

**$R\ge U$인 경우.** 현재 주식 한 주를 공매도하고 받은 $S$를 무위험계정에 예치하면 초기 순비용은 0이다. 만기에 예치금을 찾아 주식을 되사면 상태별 순손익은 다음과 같다.

$$
\begin{aligned}
\text{상승:}\quad&S(1+R)-S(1+U)=S(R-U)\ge 0,\\
\text{하락:}\quad&S(1+R)-S(1+D)=S(R-D)>0.
\end{aligned}
$$

$R=U$에서도 상승 시 손익이 0일 뿐 하락 시에는 이익이 난다. 따라서 차익거래를 배제하려면 엄격한 부등식 $D<R<U$가 필요하다.

### 보충 유도 | 위험중립확률은 왜 이렇게 계산하는가?

$q$는 실제 상승 빈도를 추정한 값이 아니다. 한 기간 뒤 주가의 두 가능한 값을 가중평균하고 무위험수익률로 할인했을 때 현재 주가 $S$가 되도록 정한 상승 가중치이다. 하락 가중치를 $1-q$로 두고 식을 전개한다.

$$
\begin{aligned}
S&=\frac{qS(1+U)+(1-q)S(1+D)}{1+R},\\
1+R&=q(1+U)+(1-q)(1+D)\\
&=1+D+q(U-D),\\
R-D&=q(U-D).
\end{aligned}
$$

$U-D>0$이므로 다음 값을 얻는다.

$$
q=\frac{R-D}{U-D},\qquad 1-q=\frac{U-R}{U-D}.
$$

이제 $D<R<U$가 **충분한 이유**도 확인할 수 있다. 주식 $\Delta$주와 무위험계정에 넣은 금액 $B$로 구성한 포트폴리오의 만기 가치를 각각 $V_u$와 $V_d$라 하면, 위 식에 의해 다음과 같다.

$$
\begin{aligned}
\frac{qV_u+(1-q)V_d}{1+R}
&=\frac{q[\Delta S(1+U)+B(1+R)]+(1-q)[\Delta S(1+D)+B(1+R)]}{1+R}\\
&=\Delta S+B.
\end{aligned}
$$

초기 비용 $\Delta S+B$가 0이면 왼쪽도 0이다. 그런데 $D<R<U$에서 $q$와 $1-q$가 모두 양수이므로, $V_u,V_d$가 모두 음이 아니고 적어도 하나가 양수라면 왼쪽은 반드시 양수이다. 모순이므로 이 한 기간 모형에 차익거래가 없다. 여러 기간의 이항 트리에서도 각 노드에서 같은 논리를 적용할 수 있다.

### 보충 유도 | 복제 포트폴리오와 후방 유도식

상승·하락 시 옵션 가격을 $H_u,H_d$라 하자. 주식 $\Delta$주와 무위험계정에 넣은 현재 금액 $B$로 한 기간 뒤의 보수를 복제하면

$$
\begin{aligned}
\Delta S(1+U)+(1+R)B&=H_u,\\
\Delta S(1+D)+(1+R)B&=H_d.
\end{aligned}
$$

두 식을 빼면 $\Delta=(H_u-H_d)/[S(U-D)]$다. 첫째 식에 $q$, 둘째 식에 $1-q$를 곱해 더하면 우변은 $qH_u+(1-q)H_d$이고 좌변은 $(1+R)(\Delta S+B)$가 된다. 복제 포트폴리오의 현재 비용 $\Delta S+B$를 구하면 식 (1.3)이 나온다. 이 계산을 만기의 보수부터 $n=0$까지 반복한다.

## 1.1 프로그램 뼈대

처음에는 화면에 짧은 메시지를 띄운 뒤 사용자가 읽을 수 있도록 입력을 기다리는 간단한 프로그램을 작성한다.

**목록 1.1 `Main01.cpp`**

```cpp
#include <iostream>
using namespace std;

int main()
{
   //display message
   cout << "Hi there" << endl;

   //pause program
   char x; cin >> x;

   return 0;
}
```

1. **`#include <iostream>`**은 컴파일에 필요한 표준 입출력 헤더를 포함한다. 이 프로그램은 화면에 메시지를 쓰고 문자를 읽기 위해 이 헤더를 쓴다. 교재 설명에 `iostream.h`라는 표기가 나오지만, 목록과 표준 C++ 헤더 이름은 `<iostream>`이다.
2. **`using namespace std;`**는 표준 라이브러리 이름을 이 파일에서 바로 찾을 수 있게 한다. 네임스페이스는 관련 이름을 묶고 같은 이름이 우연히 충돌하는 것을 방지한다. 이 줄을 지우고 `std::cout`, `std::endl`, `std::cin`으로 바꾸어도 같은 결과를 얻는다.
3. **`int main()`**은 프로그램의 진입점이다. 실행은 본문의 여는 중괄호에서 시작하며, C++ 프로그램에는 이 진입점이 하나 있다. 반환형 `int`는 운영체제에 돌려줄 종료 상태의 자료형이다.
4. **`//`**는 한 줄 주석을 시작한다. 그 줄 끝까지의 주석은 실행 코드에서 제외된다. 여기서는 출력과 일시 정지의 목적을 표시한다.
5. **`cout << "Hi there" << endl;`**은 삽입 연산자 `<<`로 문자열을 표준 출력에 보낸다. 터미널에서 직접 실행하면 보통 화면에서 읽을 수 있다. `endl`은 줄바꿈을 쓰고 출력 버퍼를 비운다.
6. **`char x; cin >> x;`**에서 첫 문장은 문자 하나를 담을 변수 `x`를 선언한다. 둘째 문장은 추출 연산자 `>>`로 표준 입력의 문자 하나를 읽어 `x`에 저장한다. 일반적인 터미널에서는 문자를 입력하고 Enter를 누른다. `x`의 값은 뒤에서 다시 사용하지 않는다. 실행이 끝날 때 창이 닫히는 환경에서 메시지를 읽을 시간을 주는 코드다. 입력이 파일이나 파이프로 이미 공급되었거나 입력 끝에 도달한 경우 기다리는 동작은 달라진다. 교재의 후속 예제에서는 이 두 문장을 생략하며, 필요하면 다시 넣을 수 있다.
7. **`return 0;`**은 프로그램을 종료하고 성공을 나타내는 값 0을 운영체제에 돌려준다. 0이 아닌 종료 상태는 일반적으로 실패를 나타내는 데 쓴다.

### 빌드와 실행

```bash
g++ -std=c++17 -Wall -Wextra -pedantic Main01.cpp -o main01
printf 'x\n' | ./main01
```

표준 출력에서 `Hi there` 한 줄과 종료 상태 0을 확인했다. 이번 목록은 가격을 계산하기 위한 프로그램 진입점과 입출력의 뼈대까지 보여준다. 다음 절에서는 모형 입력값을 받아 검증하고 위험중립확률과 노드의 주가를 계산한다.

출처는 Maciej J. Capiński·Tomasz Zastawniak, [*Numerical Methods in Finance with C++* (Cambridge University Press 공식 교재 페이지)](https://www.cambridge.org/core/books/numerical-methods-in-finance-with-c/97CD376C1AB7325C640A7A9C87259E79), Cambridge University Press, 2012, Chapter 1 “Binomial pricer” 도입부와 §1.1 “Program shell”, 인쇄본 1–4쪽이다.
