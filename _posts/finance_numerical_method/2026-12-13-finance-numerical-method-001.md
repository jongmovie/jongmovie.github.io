---
title: "금융 수치해석 01 | 이항모형과 유럽형 옵션의 가격"
date: 2026-12-13 00:37:00 +0900
categories: ["수치해석"]
course_title: "Finance_Numercial_Method"
tags: [이항모형, CRR, "C++"]
math: true
series_id: finance-numerical-method
series_index: 1
source_pdf_start: 1
source_pdf_end: 2
source_section: "도입 및 방법 1. 하나의 main 함수에 코드를 구현한다."
course_path:
- 이항모형
- 이항모형과 유럽형 옵션의 가격
course_sections:
- title: 방법 1. 하나의 main 함수에 코드를 구현한다
  anchor: method-1
---

이항 모델에서 자산의 가격은 이산적인 시간 스텝 $n=0,1,2,\ldots$로 변화한다.

주식의 가격이 각 단계에 대해서 랜덤하게 $1+U$만큼 오르거나 $1+D$만큼 내려가는 주식이 있다고 하자. 이 주식의 초기 가격은 $S(0)$이다. 결과적으로 그 주식 가격은 다음과 같다.

$$
S(n,i)=S(0)(1+U)^i(1+D)^{n-i}
$$

이항 트리에서 $n$은 단계이고 $i$는 노드이다. $(n\ge i\ge 0)$

![PDF 1쪽의 이항 트리](/assets/img/finance-numerical-method/001-binomial-tree.png)

여기서 기초자산 초기 가격 $S(0)>0$이어야 하고 $U>D>-1$이어야 한다. 또한 매 시점마다 $1+R$의 비율로 증가하는 무위험 자산인 money market 계좌가 존재한다. 이 모델은 $D<R<U$일 때 차익거래가 발생하지 않는다.

이항 모형 내에서 만기가 $N$이고 payoff가 $h(S(N,i))$인 유럽형 옵션의 각 단계 $n$과 노드 $i$에서 가격 $H(n,i)$는 Cox–Ross–Rubinstein(CRR) 절차를 사용하여 계산할 수 있으며, 이는 후방 유도법(backward induction)을 통해 진행된다.

$$
H(N,i)=h(S(N,i)),
\qquad \text{for each node } i=0,1,\ldots,N.
$$

만약 특정 시점 $n=0,1,\ldots,N-1$에 각 노드 $i=0,1,\ldots,n+1$에서 $H(n+1,i)$가 알려져 있다면

$$
H(n,i)=\frac{qH(n+1,i+1)+(1-q)H(n+1,i)}{1+R}
\qquad(i=0,1,2,\ldots,n)
$$

여기서 $q$는 risk-neutral probability(위험 중립 확률)로 다음과 같이 계산된다.

$$
q=\frac{R-D}{U-D}
$$

옵션 payoff 함수에 대해 알아보자. 옵션은 콜옵션과 풋옵션이 있고 각각의 보수 함수는 다음과 같다.

$$
h_{\mathrm{call}}(S(n,i))=
\begin{cases}
S(n,i)-K & \text{if } S(n,i)>K,\\
0 & \text{else}
\end{cases}
=(S(n,i)-K)^+
$$

$$
h_{\mathrm{put}}(S(n,i))=
\begin{cases}
K-S(n,i) & \text{if } S(n,i)<K,\\
0 & \text{else}
\end{cases}
=(K-S(n,i))^+,
\qquad \text{where } K \text{ is the strike price.}
$$

이제 우리는 이러한 공식을 바탕으로 간단한 이항 모형 가격 결정 모형을 코드로 작성해 보자. 여러 가지 방법으로 구현해 보고 가장 최적의 코드를 구현해 보자.

## 방법 1. 하나의 main 함수에 코드를 구현한다 {#method-1}

코드의 흐름은 다음과 같다. 데이터 입력 → 정상적인 값인지 check → 차익거래가 존재하는지 check → 위험중립확률 계산 → 내가 원하는 시점의 노드에서의 주식의 가격 출력

```cpp
#include <iostream>
#include <cmath>
using namespace std;

int main()
{
    double S0, U, D, R;

    // 1단계 데이터 입력
    cout << "S0 입력: "; cin >> S0;
    cout << "U 입력: "; cin >> U;
    cout << "D 입력: "; cin >> D;
    cout << "R 입력: "; cin >> R;
    cout << endl;

    // 2단계 입력된 데이터가 정상인지 확인
    if (S0 <= 0.0 || U <= -1.0 || U <= D || R <= -1.0)
    {
        cout << "잘못된 데이터 입력되었습니다" << endl;
        cout << "프로그램을 종료하겠습니다" << endl;
        return 1;
    }

    // 3단계 차익거래 확인
    if (R >= U || R <= D)
    {
        cout << "차익거래가 존재합니다" << endl;
        cout << "프로그램을 종료하겠습니다" << endl;
        return 1;
    }

    cout << "입력된 데이터가 잘 확인 되었습니다" << endl;
    cout << "차익거래가 존재하지 않습니다" << endl;

    // 4단계 위험중립확률 계산
    cout << "위험 중립확률 q= " << (R - D) / (U - D) << endl;

    // 5단계 내가 원하는 시점의 해당 노드에서의 주식가격 출력
    int n, i;
    cout << "시점 n 입력: " << endl; cin >> n;
    cout << "노드 i 입력: " << endl; cin >> i;

    cout << "S(" << n << ", " << i << ")= "
         << S0 * pow(1 + U, i) * pow(1 + D, n - i) << endl;

    return 0;
}
```

프로그램의 각 부분은 데이터 입력 및 확인, 위험중립 확률 계산, 특정 노드에서의 주가 계산 등 서로 다른 작업을 수행한다. 이러한 작업들을 별도의 함수로 나누는 것이 바람직한 방법이기에 이제 그렇게 구현해 보자.
