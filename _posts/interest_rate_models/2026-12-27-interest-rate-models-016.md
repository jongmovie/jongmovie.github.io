---
title: "이자율 모형 I · 16 | 5.4. CEV모형"
date: 2026-12-27 10:58:24 +0900
categories: ["이자율 모형"]
course_title: "이자율 모형 I"
course_path:
- 제5절 이자율모형의 개요
- 5.4. CEV모형
tags: [CEV모형, 평균회귀, 현물이자율, 확률미분방정식, CIR, MATLAB]
math: true
series_id: interest-rate-models
series_index: 16
source_volume: 1
source_chapter: "제5절 이자율모형의 개요"
source_section: "5.4. CEV모형"
source_print_start: 16
source_print_end: 20
source_pdf_start: 23
source_pdf_end: 27
---

## 5.4. CEV모형

앞에서 설명했듯이, 엄밀한 의미에서 순간적 현물이자율을 시장에서 관측하는 것은 불가능하다. 따라서, 실제 이자율모형을 구축하기 위해서는 잔여기간이 비교적 짧은 이자율을 시장에서 관측되는 현물이자율로 간주한다.
그림 5.4.1에는 다음과 같은 이자율모형에서 발생시킨 현물이자율의 표본경로가 그려져 있다.

$$
dR(t)=0.2945[0.2713-R(t)]+0.1005\sqrt{R(t)}\,dW(t)
\tag{5.2}
$$

여기서 $\{W(t)\}$는 Brown운동이다. 그림 5.4.1을 그리기 위해서는 아래 수록한 MATLAB파일 CEVspot101.m을 실행하라.

![현물이자율의 표본경로](/assets/img/interest-rate-models/5-4/page23-spot-rate.jpg)

[그림 5.4.1] 현물이자율의 표본경로

```matlab
% -------------------------------------------------------------------------
%   Filename: CEVspot101.m
%   Sample path of CEV spot interest rate model
%   Programmed by CBS
%--------------------------------------------------------------------------
clear all, close all
rng('default')
% Mt = NO of subintrvals of [t,T];
% N = NO of generating sample paths
N = 1; tau = 30; Mt = 500;
sqtau = sqrt(tau);
Deltat = tau/Mt;
sqDeltat = sqrt(Deltat);
ttTT = Deltat:Deltat:tau;
kk = 0.2945;
theta = 0.2713;
sigma = 0.1005;
aa = kk*theta;
bb = kk;
beta = sigma;
Rt = 0.3;
Rmean = aa/bb;
% make sample pathes
hold on
Rmat = Rt*ones(N,Mt);
for i=1:N
    for tj=1:Mt-1
        zz = randn(1,1);
        Rmat(i,tj+1) = Rmat(i,tj) ...
                    +(aa-bb*Rmat(i,tj) )*Deltat   ...
                    + beta*sqrt( abs(Rmat(i,tj)) )*sqDeltat*zz;
    end
    Rvec = Rmat(i,:);
    plot( ttTT, Rvec,'k', ttTT, Rmean*ones(size(ttTT)), 'r--')
end
title('\bf Sample Path of Spot Rate','fontsize', 12)
ylabel('R(t)'), xlabel('t')
saveas(gcf,'CEVspot101.png')
% end of program
% -------------------------------------------------------------------------
```

그림 5.4.1에서 볼 수 있듯이, 현물이자율과정은 매우 복잡한 움직임을 한다. 이러한 현물이자율과정의 동적특성을 확률미분방정식 (4.4)로 나타내기 위해서는, 추세계수 $\alpha(t,R(t))$를 모형화하는 것이 매우 중요하다. 그림 5.4.1에서처럼, 장기적으로 볼 때 현물이자율과정에는 어떤 수준(level)의 평균이 존재하며, 현물이자율과정은 그 평균 주변을 움직이며 또한 시점이 흐름에 따라 평균으로 회귀(mean-reverting)하는 성질을 갖는다고 가정한다. 이와 같은 가설을 표현하는 가장 단순한 방법은 다음과 같은 추세계수를 상정하는 것이다.

$$
\alpha(t,R(t))=a[\tilde{R}-R(t)]
\tag{5.3}
$$

여기서 상수 $a$는 현물이자율 $R(t)$가 평균 $\tilde{R}$에 회귀하는 속도를 나타낸다. 식 (5.3)처럼 추세계수 $\alpha(t,R(t))$를 현물이자율 $R(t)$의 1차식으로 나타내는 모형을 평균회귀모형(mean-reverting model)이라 부른다. 추세계수 $\alpha(t,R(t))$가 현물이자율 $R(t)$의 1차식이 아닌 모형을 비선형모형이라 한다.

Black-Scholes환경에서 원자산과정 $\{S(t)\}$가 기하Brown운동을 하고 현물이자율이 상수라면, Black-Scholes방정식을 풀어서 Black-Scholes식을 얻을 수 있다. 마찬가지로, 현물이자율과정 $\{R(t)\}$에 대한 적당한 모형이 구축되면, 할인채가치에 대한 편미분방정식을 풀어서 해석해를 구할 수 있는 경우도 있다. 즉, 할인채가치 $B(t,T)$를 시점 $t$, 만기시점 $T$, 현물이자율 $R(t)$, 모수들 $\alpha(t,R(t))$, $\beta(t,R(t))$와 $\lambda_t$로 나타낼 수도 있다.

지금부터는 대표적인 평균회귀모형들을 간단히 살펴보기로 하자. 현물이자율 $R(t)$의 일반적인 평균회귀모형을 다음과 같이 쓸 수 있다.

$$
dR(t)=[a-bR(t)]\,dt+\beta R^\gamma(t)\,dW(t),\qquad(t\ge 0)
\tag{5.4}
$$

여기서 $a$, $b$, $\beta$ 그리고 $\gamma$는 상수들이고, $\{W(t)\}$는 Brown운동이다. 이 평균회귀모형은 단요인모형이다. 확률미분방정식 (5.4)를 만족하는 현물이자율 $R(t)$가 평균회귀성을 갖기 위해서 다음 식들이 성립해야 한다.

$$
a>0,\qquad b>0
\tag{5.5}
$$

예외적으로 식 $a=b=0$이 성립하는 경우를 생각할 수 있으나, 이 경우에 식 $\beta=0$가 성립하지 않으면, 현물이자율과정은 기하Brown운동과 비슷한 형태를 보인다. 즉, 시점 $t$가 커짐에 따라, 현물이자율이 0으로 수렴하거나 무한히 커진다. 식 (5.4)의 확산계수는 다음과 같다.

$$
\beta(t,R(t))=\beta R^\gamma(t)
\tag{5.6}
$$

여기서 $\beta$와 $\gamma$는 비음(nonnegative)인 상수들이다. 이 확산계수 $\beta(t,R(t))$는 시간동질적(time-homogeneous)이다. 즉, 이 확산계수는 현물이자율 $R(t)$를 통해서만 시점 $t$에 의존한다. 식 (5.6)과 같은 확산계수를 갖는 현물이자율모형을 탄력성(elasticity)이 상수인 모형, 즉 CEV모형(constant elasticity of variance model)이라고 하자. 또한, $\gamma$를 CEV지수라 하자. Brigo & Mercurio (2006)에서 알 수 있듯이, 확률미분방정식 (5.4)의 일의적인 해가 존재하기 위해서는 모수 $\gamma$가 다음 식들을 만족해야 한다.

$$
\gamma\in\{0\}\cup\left[\frac{1}{2},1\right]
\tag{5.7}
$$

만약 모수 $\gamma$가 조건 (5.7)을 만족하지 못하면, 확률미분방정식 (5.5)의 해의 존재성을 보증하기 위해서는 0에 가깝거나 1에 가까운 현물이자율 $R(t)$의 값에 대한 확산계수 $\beta(t,R(t))$의 형태를 수정할 필요가 있다. CEV모형에 관한 자세한 내용은 Cox & Ross (1976) 와 Andersen & Andreasen (2000)을 참조하라.

확률미분방정식 (5.4)를 따르는 현물이자율의 기대값 $E(R(t))$를 구해보자. 확률미분방정식 (5.4)를 다음과 같은 확률적분방정식으로 쓸 수 있다.

$$
R(t)=R(0)+\int_0^t[a-bR(s)]\,ds+\beta\int_0^t R^\gamma(s)\,dW(s)
\tag{5.8}
$$

식 (5.8)의 양변에서 기대값을 취하면, 다음 식을 얻는다.

$$
E(R(t))=R(0)+\int_0^t[a-bE(R(s))]\,ds
\tag{5.9}
$$

식 (5.9)는 $E(R(t))$의 상적분방정식이다. 식 (5.9)의 양변을 미분하면, 다음 식을 얻는다.

$$
\frac{dE(R(t))}{dt}=a-bE(R(t))
\tag{5.10}
$$

또한, 초기조건은 다음과 같다.

$$
E(R(0))=R(0)
\tag{5.11}
$$

초기조건 (5.11)을 만족하는 상미분방정식 (5.10)의 해를 구하면, 다음과 같다.

$$
E(R(t))=\frac{a}{b}+\left[R(0)-\frac{a}{b}\right]e^{-bt},\qquad(t\ge 0)
\tag{5.12}
$$

즉, 모형에서 현물이자율 $R(t)$의 기대값은 확산계수와는 독립적이다.

**(예제 5.4.1)** 현물이자율 $R(t)$가 상수 $r$이라고 가정하자. 이 현물이자율 $R(t)$에 대한 확률미분방정식을 다음과 같이 표기하자.

$$
dR(t)=\alpha(t,R(t))\,dt+\beta(t,R(t))\,dW(t)
\tag{1}
$$

확률방정식 (1)의 계수들이 다음 식들을 만족하는 것은 자명하다.

$$
\alpha(t,R(t))=0,\qquad\beta(t,R(t))=0
\tag{2}
$$

즉, 이 현물이자율모형은 CEV모형이며, 다음 식들을 만족한다.

$$
a=0,\qquad b=0,\qquad\beta=0
\tag{3}
$$

더구나, 이자율위험이 존재하지 않으므로, 아무런 위험프리미엄도 지불할 필요가 없다. 즉, 다음 식이 성립한다.

$$
\lambda_t=0
\tag{4}
$$

식 (2)와 식 (4)를 식 (4.23)에 대입하면, 다음 편미분방정식이 성립한다.

$$
B_t(t,T)-R(t)B(t,T)=0
\tag{5}
$$

편미분방정식 (5)의 일반해는 다음과 같다.

$$
B(t,T)=A\exp(-r\tau)
\tag{6}
$$

여기서 $\tau=T-t$이다. 또한, 경계조건은 다음과 같다.

$$
B(T,T)=1
\tag{7}
$$

식 (6)과 식 (7)에 의해서, 다음 식이 성립함을 알 수 있다.

$$
B(t,T)=\exp(-r\tau)
\tag{8}
$$

■

**출처** · 최병선, 《이자율 모형 I》, SIRFE Technical Report Series No. 1, 제5절 「이자율모형의 개요」 중 5.4 「CEV모형」, 인쇄본 16–20쪽(PDF 23–27쪽). [서울대학교 S-Space 공식 서지](https://s-space.snu.ac.kr/handle/10371/174877)

## 최신 이론·기술 보충

그림 5.4.1의 MATLAB 코드는 추세계수에 시간 간격 `Deltat`을 곱하고, 현재 금리의 절댓값에 제곱근을 취해 확산항을 계산한다. 식 (5.2)에는 추세항의 $dt$가 인쇄되어 있지 않다. 코드의 추세항과 일반식 (5.4)를 기준으로 연속시간식을 읽으면, $0.2945[0.2713-R(t)]$가 $dt$에 곱해진다.

QuantLib 1.44(2026년 10월)의 `CoxIngersollRossProcess`는 원문의 제곱근 확산에 해당하는 CIR 경로를 모의할 때 이차–지수(Quadratic Exponential) 이산화를 사용한다. 이 구현은 한 시간 단계가 지난 뒤의 조건부 평균과 분산으로 다음 금리의 분포를 근사한다. 조건부 분산을 평균의 제곱으로 나눈 값에 따라 제곱형 또는 0의 확률질량을 포함하는 지수형 분포를 써서, 다음 단계의 금리가 음수가 되지 않도록 한다. [QuantLib 1.44 릴리스](https://github.com/lballabio/QuantLib/releases/tag/v1.44) · [CIR 과정 구현](https://github.com/lballabio/QuantLib/blob/v1.44/ql/processes/coxingersollrossprocess.hpp)
