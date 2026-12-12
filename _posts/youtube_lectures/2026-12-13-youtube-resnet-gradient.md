---
title: "딥러닝 | ResNet의 건너뛰기 연결과 기울기"
date: 2026-12-13 01:39:00 +0900
categories: ["AI"]
course_title: "Deep Learning 101"
tags: ["ResNet","역전파","기울기 소실","Python"]
math: true
series_id: youtube-lecture-notes
series_index: 4
source_channel: "신박Ai"
source_playlist_id: "PLfGJDDf2OqlQkHqKB7uonQGeNRfUo_TMe"
source_video_id: "Yf_-bj2Zaq4"
source_video_url: "https://www.youtube.com/watch?v=Yf_-bj2Zaq4"
---

신박Ai의 강의는 작은 시그모이드 신경망을 두 번 계산한다. 먼저 은닉층을 차례대로 통과하는 경우를 계산하고, 다음으로 첫 번째 은닉층에서 출력층으로 이어지는 경로를 하나 더 둔다. 입력에 가까운 가중치의 기울기가 어떻게 바뀌는지 숫자로 비교하는 것이 핵심이다. [원본 영상](https://www.youtube.com/watch?v=Yf_-bj2Zaq4) · [Deep Learning 101](https://www.youtube.com/playlist?list=PLfGJDDf2OqlQkHqKB7uonQGeNRfUo_TMe)

## 역전파에서 기울기가 작아지는 과정

시그모이드 $\sigma(z)$의 도함수는 $\sigma(z)(1-\sigma(z))$이고 최댓값은 $1/4$이다. 가중치가 작고 여러 층의 도함수를 연속으로 곱하면 입력에 가까운 층에서 손실의 변화율이 매우 작아질 수 있다. 강의의 예제에서 시그모이드 은닉층을 $h_1=\sigma(w_1x)$, $h_2=\sigma(w_2h_1)$라 하고, 출력의 활성화 전 값을 $z$라 두자.

$$
\begin{aligned}
z_{\text{기본}}&=w_3h_2,\\
z_{\text{추가 경로}}&=w_3h_2+w_sh_1.
\end{aligned}
$$

기본 경로에서 $\partial z/\partial h_1=w_3w_2h_2(1-h_2)$이다. 추가 경로가 있으면 이 값에 $w_s$가 더해진다. 첫 번째 가중치에 대한 기울기는 두 경우 모두 다음처럼 계산한다.

$$
\frac{\partial L}{\partial w_1}
=2(y-1)y(1-y)
\,\frac{\partial z}{\partial h_1}
\,h_1(1-h_1)x,
\qquad y=\sigma(z),\quad L=(y-1)^2.
$$

추가 경로의 항은 두 번째 은닉층의 도함수를 거치지 않는다. 이 예제에서 앞쪽 가중치에 전달되는 기울기가 커지는 이유이다. 실제 ResNet의 항등 건너뛰기 연결은 $x+F(x)$의 형태이고 도함수에 항등항이 더해진다. 강의의 가중치가 있는 스칼라 예제는 경로가 더해지는 효과를 보여 준다.

## Python으로 확인

```python
from math import exp


def sigmoid(z):
    return 1.0 / (1.0 + exp(-z))


def first_weight_gradient(skip_weight):
    x = 0.5
    w1 = w2 = w3 = 0.1
    h1 = sigmoid(w1 * x)
    h2 = sigmoid(w2 * h1)
    y = sigmoid(w3 * h2 + skip_weight * h1)

    dz_dh1 = w3 * w2 * h2 * (1 - h2) + skip_weight
    gradient = 2 * (y - 1) * y * (1 - y) * dz_dh1 * h1 * (1 - h1) * x
    return y, gradient


for name, weight in (("기본 경로", 0.0), ("추가 경로", 0.1)):
    output, gradient = first_weight_gradient(weight)
    print(f"{name}: 출력={output:.6f}, dL/dw1={gradient:.8f}")
```

실행 결과는 다음과 같다.

```text
기본 경로: 출력=0.512817, dL/dw1=-0.00007597
추가 경로: 출력=0.525610, dL/dw1=-0.00302914
```

- 시그모이드 네트워크와 손계산 설정 [3:12](https://www.youtube.com/watch?v=Yf_-bj2Zaq4&t=192s)
- 추가 경로가 있는 출력 계산 [9:18](https://www.youtube.com/watch?v=Yf_-bj2Zaq4&t=558s)
- 두 경로에서 온 기울기 합산 [14:19](https://www.youtube.com/watch?v=Yf_-bj2Zaq4&t=859s)
