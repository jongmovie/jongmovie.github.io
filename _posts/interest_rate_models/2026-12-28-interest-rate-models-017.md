---
title: "이자율 모형 I · 17 | 6.1. 모형"
date: 2026-12-28 10:17:02 +0900
categories: ["이자율 모형"]
course_title: "이자율 모형 I"
course_path:
- 제6절 Merton이자율모형
- 6.1. 모형
tags: [Merton이자율모형, 현물이자율, Brown운동, 조건부 정규분포, MATLAB]
math: true
series_id: interest-rate-models
series_index: 17
source_volume: 1
source_chapter: "제6절 Merton이자율모형"
source_section: "6.1. 모형"
source_print_start: 21
source_print_end: 23
source_pdf_start: 28
source_pdf_end: 30
---

## 제6절 Merton이자율모형

### 6.1. 모형

Merton (1971)은 현물이자율과정 $\{R(u)\}$의 동적특성이 다음과 같은 현물이자율모형을 제안하였다.

$$
dR(u)=a\,du+\beta\,dW^Q(u),\qquad(u\ge 0)
\tag{6.1}
$$

여기서 $a\,(>0)$와 $\beta\,(>0)$는 상수들이고 $\{W^Q(u)\}$는 위험중립확률측도 $Q$ 하에서 Brown운동이다. 이 현물이자율모형에서 $b=0$이고 또한 CEV지수는 $\gamma=0$이다. 이 현물이자율과정은 추세계수가 $a$인 일반화Brown운동이다. 확률변수 $W^Q(t)$는 정규분포를 따르므로, Merton이자율모형에서는 현물이자율 $R(t)$가 음의 값을 가질 확률이 양수이다. 또한, 이 Merton이자율모형에는 평균회귀성이 존재하지 않는다. 이 Merton이자율모형을 Merton의 장난감모형(toy model)이라 부르기도 한다. 각 $t>s$에 대해서 식 (6.1)의 해는 다음과 같다.

$$
R(t)=R(s)+a[t-s]+\beta[W^Q(t)-W^Q(s)]
\tag{6.2}
$$

따라서, 시점 $s$에서 정보집합 $F_s$가 주어진 조건 하에서 $R(t)$의 조건부확률분포는 다음과 같다.

$$
R(t)\mid F_s\overset{d}{\sim}\mathcal{N}\left(R(s)+a[t-s],\beta^2[t-s]\right)
\tag{6.3}
$$

**(예제 6.1)** 다음과 같은 Merton이자율모형을 살펴보자.

$$
dR(u)=0.02\,du+0.06\,dW^Q(u),\qquad(u\ge 0)
\tag{1}
$$

여기서 $\{W^Q(u)\}$는 위험중립확률측도 $Q$ 하에서 Brown운동이다. Merton이자율모형 (1)에서 발생되고 또한 시점 $t=1$에서 현물이자율이 각각 $R(1)=0.003$, $R(1)=0.03$ 그리고 $R(1)=0.12$인 표본경로들이 그림 6.1에 수록되어 있다. 그림 6.1을 그리기 위해서 다음 MATLAB프로그램 MertonSpot101.m을 실행하라.

```matlab
% -------------------------------------------------------------------------
%     Filename: MertonSpot101.m
%     Programmed by CBS
%--------------------------------------------------------------------------
clear all, close all
rng('default')
% Mt = NO of subintrvals of [t,T];
tau = 30; Mt = 500;
sqtau = sqrt(tau);
Deltat = tau/Mt;
sqDeltat = sqrt(Deltat);
ttTT = Deltat:Deltat:tau;
% make sample pathes
a = 0.02;
beta = 0.06;
Rvec003 = 0.003*ones(1,Mt);
for tj=1:Mt-1
    zz = randn(1,1);
    Rvec003(tj+1) = Rvec003(tj) + a*Deltat + beta*sqDeltat*zz;
end
Rvec03 = 0.03*ones(1,Mt);
for tj=1:Mt-1
    zz = randn(1,1);
    Rvec03(tj+1) = Rvec03(tj) + a*Deltat + beta*sqDeltat*zz;
end
Rvec12 = 0.12*ones(1,Mt);
for tj=1:Mt-1
    zz = randn(1,1);
    Rvec12(tj+1) = Rvec12(tj) + a*Deltat + beta*sqDeltat*zz;
end
plot( ttTT, Rvec003,'r',ttTT, Rvec03,'k',ttTT, Rvec12,'b')
legend('R(0) = 0.003','R(0) = 0.03','R(0) = 0.12','location','NW')
text(20, 1.10, 'R(0) = 0.003')
text(20, 0.38, 'R(0) = 0.03')
text(20, -0.05, 'R(0) = 0.12')
title('\bf Merton Spot Rate','fontsize', 12)
ylabel('R(t)'), xlabel('t')
saveas(gcf,'Mertonspot101.png')
% end of program
% -------------------------------------------------------------------------
```

그림 6.1에서 알 수 있듯이, Merton이자율모형에 의한 현물이자율과정의 표본경로들은 시점 $t$가 증가함에 따라 증가하는 추세를 보이며, 또한 현물이자율이 1보다 크거나 0보다 작은 경우가 나타난다. 이는 Merton이자율모형이 현실성을 결여했음을 보여준다. ■

![세 가지 초기 금리에 따른 Merton 이자율 모형의 표본경로](/assets/img/interest-rate-models/6-1/page30-merton-spot-rate.jpg)

[그림 6.1] Merton이자율모형에 의한 현물이자율과정

**출처** · 최병선, 《이자율 모형 I》, SIRFE Technical Report Series No. 1, 제6절 「Merton이자율모형」 중 6.1 「모형」, 인쇄본 21–23쪽(PDF 28–30쪽). [서울대학교 S-Space 공식 서지](https://s-space.snu.ac.kr/handle/10371/174877)

## 최신 이론·기술 보충

원문의 식 (6.3)에서 조건부 평균의 변화량은 경과시간에 비례하고, 조건부 분산도 경과시간에 비례한다. QuantLib 1.44(2026년 10월)의 가우시안 `OrnsteinUhlenbeckProcess`는 평균회귀를 추가할 때 이 두 값이 어떻게 달라지는지 보여준다. 이 구현에서 평균회귀 속도가 양수이면 조건부 평균은 장기 수준에 지수적으로 가까워지고, 조건부 분산은 경과시간이 길어질수록 유한한 한계에 접근한다. 분산 계산은 평균회귀 속도가 0에 가까울 때 원문의 식과 같은 시간 비례 한계를 사용한다. 두 과정 모두 정규분포의 평균과 분산으로 다음 상태를 계산할 수 있다. [QuantLib 1.44 릴리스](https://github.com/lballabio/QuantLib/releases/tag/v1.44) · [조건부 평균 구현](https://github.com/lballabio/QuantLib/blob/v1.44/ql/processes/ornsteinuhlenbeckprocess.hpp) · [조건부 분산 구현](https://github.com/lballabio/QuantLib/blob/v1.44/ql/processes/ornsteinuhlenbeckprocess.cpp)
