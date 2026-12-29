---
title: "이자율 모형 I · 18 | 6.2. 할인채가치"
date: 2026-12-29 10:27:49 +0900
categories: ["이자율 모형"]
course_title: "이자율 모형 I"
course_path:
- 제6절 Merton이자율모형
- 6.2. 할인채가치
tags: [Merton이자율모형, 할인채가치, 할인곡선, 위험중립가치평가, 편미분방정식, MATLAB]
math: true
series_id: interest-rate-models
series_index: 18
source_volume: 1
source_chapter: "제6절 Merton이자율모형"
source_section: "6.2. 할인채가치"
source_print_start: 23
source_print_end: 28
source_pdf_start: 30
source_pdf_end: 35
---

## 6.2. 할인채가치

각 $s<t$에 대해서, 다음 변수를 정의하자.

$$
I(s,t)\doteq\int_s^t R(u)\,du
\tag{6.4}
$$

시점 $u$에서 정보집합 $F_u$에 관해 가측인 금융상품가치 $V(u)$는 다음 위험중립가치평가식을 만족한다.

$$
V(s)=E_s^Q\left(e^{-I(s,t)}V(t)\right),\qquad(s<t)
\tag{6.5}
$$

따라서, 만기시점이 $T$인 할인채의 시점 $t$에서 무재정가치 $B(t,T)$의 가치평가식은 다음과 같다.

$$
B(t,T)=E^Q\left(e^{-I(t,T)}\right)
\tag{6.6}
$$

식 (6.6)을 이용해서 할인채가치 $B(t,T)$를 계산하기 위해서, 우선 $I(t,T)$의 확률분포를 구해보자. 식 (6.2)와 식 (6.4)에서 알 수 있듯이, 다음 식들이 성립한다.

$$
\begin{aligned}
I(t,T)
&=\int_t^T\{R(t)+a[u-t]+\beta[W^Q(u)-W^Q(t)]\}\,du\\
&=R(t)[T-t]+\frac{1}{2}a[T-t]^2+\beta\int_t^T[W^Q(u)-W^Q(t)]\,du
\end{aligned}
\tag{6.7}
$$

다음 식들이 성립한다.

$$
\begin{aligned}
&E_t^Q\left(\int_t^T[W^Q(u)-W^Q(t)]\,du\right)\\
&=\int_t^T E_t^Q\left(W^Q(u)-W^Q(t)\right)\,du\\
&=\int_t^T[E_t^Q(W^Q(u))-W^Q(t)]\,du\\
&=\int_t^T[W^Q(t)-W^Q(t)]\,du\\
&=0
\end{aligned}
\tag{6.8}
$$

여기서 첫 번째 등호는 Fubini정리에 의해서 성립한다. 다음 식들이 성립한다.

$$
\begin{aligned}
&\int_t^T[T-u]\,dW^Q(u)\\
&=[T-u]W^Q(u)\big|_{u=t}^T-\int_t^T W^Q(u)(-du)\\
&=-[T-t]W^Q(t)+\int_t^T W^Q(u)\,du\\
&=-\int_t^T du\,W^Q(t)+\int_t^T W^Q(u)\,du\\
&=\int_t^T[W^Q(u)-W^Q(t)]\,du
\end{aligned}
\tag{6.9}
$$

여기서 첫 번째 등호는 Wiener적분의 부분적분공식에 의해서 성립한다. 또한, 다음 식들이 성립한다.

$$
\begin{aligned}
&E_t^Q\left(\int_t^T[W^Q(u)-W^Q(t)]\,du\right)^2
=E_t^Q\left(\int_t^T[T-u]\,dW^Q(u)\right)^2\\
&=\int_t^T[T-u]^2\,du=\frac{1}{3}[T-t]^3
\end{aligned}
\tag{6.10}
$$

여기서 첫 번째 등호는 식 (6.9)에 의해서, 그리고 두 번째 등호는 Ito적분의 등거리성에 의해서 성립한다. 식 (6.7), 식 (6.8) 그리고 식 (6.10)에서 알 수 있듯이, $I(t,T)$의 조건부평균과 조건부분산은 각각 다음과 같다.

$$
m(t,T)\doteq E_t^Q(I(t,T))=R(t)[T-t]+\frac{1}{2}a[T-t]^2
\tag{6.11}
$$

$$
v(t,T)\doteq\operatorname{Var}_t^Q(I(t,T))=\frac{1}{3}\beta^2[T-t]^3
\tag{6.12}
$$

다음 식들이 성립한다.

$$
\begin{aligned}
&\int_t^T[W^Q(u)-W^Q(t)]\,du\\
&=\int_0^T W^Q(u)\,du-\int_0^t W^Q(u)\,du-[T-t]W^Q(t)\\
&=\int_0^T[T-u]\,dW^Q(u)-\int_0^t[t-u]\,dW^Q(u)-[T-t]W^Q(t)
\end{aligned}
\tag{6.13}
$$

여기서 첫 번째 등호는 식 (6.9)에 의해서, 그리고 두 번째 등호는 Wiener적분의 부분적분공식에 의해서 성립한다. 식 (6.7)과 식 (6.13)에서 알 수 있듯이, 시점 $t$의 정보집합 $F_t$가 주어진 조건 하에서 $I(t,T)$는 정규분포 $\mathcal{N}(m(t,T),v(t,T))$를 따른다.

정규분포의 적률모함수를 사용해서, 다음 명제가 성립함을 쉽게 알 수 있다.

**[명제 6.1]** 만일 확률변수 $x$가 정규분포 $\mathcal{N}(\mu,\sigma^2)$를 따르면, 확률변수 $e^x$는 대수정규분포를 따르며 또한 다음 식이 성립한다.

$$
E(e^x)=\exp\left(\mu+\frac{1}{2}\sigma^2\right)
$$

□

정보집합 $F_t$가 주어진 조건 하에서 $I(t,T)$가 정규분포 $\mathcal{N}(m(t,T),v(t,T))$를 따르므로, 다음 식들이 성립한다.

$$
\begin{aligned}
E^Q\left(e^{-I(t,T)}\right)
&=\exp\left(-m(t,T)+\frac{1}{2}v(t,T)\right)\\
&=\exp\left(-R(t)[T-t]-\frac{1}{2}a[T-t]^2+\frac{\beta^2}{6}[T-t]^3\right)
\end{aligned}
\tag{6.14}
$$

여기서 첫 번째 등호는 명제 6.1에 의해서, 그리고 두 번째 등호는 식 (6.11)과 식 (6.12)에 의해서 성립한다. 식 (6.6)과 식 (6.14)에서 알 수 있듯이, Merton이자율모형에 의한 할인채의 가치평가식은 다음과 같다.

$$
B(t,T)=\exp\left(-R(t)[T-t]-\frac{1}{2}a[T-t]^2+\frac{\beta^2}{6}[T-t]^3\right)
\tag{6.15}
$$

여기서 $a$와 $\beta$는 상수들이므로, 시점 $t$에서 모든 만기시점들에 대한 할인채가치들은 완전상관한다.

식 (6.15)에서 알 수 있듯이, 다음 식들이 성립한다.

$$
B_R(t,T)=-\tau\exp\left(-R(t)\tau-\frac{1}{2}a\tau^2+\frac{\beta^2}{6}\tau^3\right)<0
\tag{6.16}
$$

식 (4.16)을 식 (4.31)에 대입하면, 다음 식을 얻는다.

$$
\begin{aligned}
dB(t,T)&=R(t)B(t,T)\,dt\\
&\quad-\beta\tau\exp\left(-R(t)\tau-\frac{1}{2}a\tau^2+\frac{\beta^2}{6}\tau^3\right)dW^Q(t)
\end{aligned}
\tag{6.17}
$$

즉, Merton이자율모형에 의한 할인채가치의 변동성은 음수이다.

**(예제 6.2)** 예제 6.1에서 다룬 다음과 같은 Merton이자율모형을 다시 살펴보자.

$$
dR(u)=0.02\,du+0.06\,dW^Q(u),\qquad(u\ge 0)
\tag{1}
$$

여기서 $\{W^Q(u)\}$는 위험중립확률측도 $Q$ 하에서 Brown운동이다. 시점 $t=1$에서 현물이자율은 각각 $R(1)=0.003$, $R(1)=0.03$ 그리고 $R(1)=0.12$이라 하자. Merton이자율모형 (1)에 의한 할인곡선들이 그림 6.2에 그려져 있다. 그림 6.2를 그리기 위해서 다음 MATLAB프로그램 MertonDC101.m을 실행하라.

```matlab
% -------------------------------------------------------------------------
%   Filename: MertonDC101.m
%   Programmed by CBS
%--------------------------------------------------------------------------
clear all, close all
tt = 1; barTT = 26;
delta = 0.001;
TT = linspace(tt+delta,barTT,2000);
tau = TT - tt+delta;
%
aa = 0.02;
beta = 0.06;
Rt003 = 0.003;
BtT003 = exp(-Rt003*tau - 1/2*aa*tau.^2 + beta^2/6*tau.^3 );
Rt03 = 0.03;
BtT03= exp(-Rt03*tau - 1/2*aa*tau.^2 + beta^2/6*tau.^3 );
Rt12 = 0.12;
BtT12 = exp(-Rt12*tau - 1/2*aa*tau.^2 + beta^2/6*tau.^3 );
yref = 0:1/100:1;
xref = 1.0*ones(size(yref));
% 2-D Plot
plot(TT,BtT003,'k-.', TT,BtT03,'k',TT,BtT12,'k--',xref,yref,'k:')

legend('R(t) = 0.003','R(t) = 0.03','R(t) = 0.12','location','SW')
axis( [ 0, 26, 0, 1 ] )
ylabel('\bf{Bond Price}','fontsize',12)
xlabel('\bf{Maturity T}','fontsize',12)
title('\bf Discount Curve of Merton Model','fontsize',12)
text(1,-0.03,'t')
saveas(gcf,'Mertondc101.png')
% End of Program
%--------------------------------------------------------------------------
```

그림 6.2에서 알 수 있듯이, Merton이자율모형에 의한 할인채가치는 만기시점 $T$가 증가함에 따라 감소하다가 다시 증가하는 형태를 보인다. 잔여기간이 긴 할인채는 짧은 할인채보다 위험을 더 포함한다. 따라서, 일반적으로 잔여기간이 긴 할인채의 가치는 짧은 할인채의 가치보다 낮아야 한다. 즉, 할인곡선은 잔여기간의 단조감소함수이다. 그러나, 그림 6.2에서 볼 수 있듯이, Merton이자율모형의 할인곡선은 잔여기간의 단조함수가 아니다. 따라서, 이 Merton이자율모형은 현실성이 결여되었다. ■

![세 현물이자율에 대한 Merton 모형의 만기별 할인채 가격](/assets/img/interest-rate-models/6-2/page34-merton-discount-curve.jpg)

[그림 6.2] Merton이자율모형에 의한 할인곡선

**(예제 6.3)** 다음 Merton이자율모형을 살펴보자.

$$
dR(u)=a\,du+\beta\,dW^Q(u),\qquad(u\ge 0)
\tag{1}
$$

만기시점이 $T$인 할인채의 시점 $t$에서 무재정가치를 $B(t,T)=f(t,R(t))$라 하자. 식 (4.23)에서 알 수 있듯이, 이 Merton이자율모형에 의한 할인채의 시점 $t$에서 가치 $f(t,R(t))$는 다음 편미분방정식을 만족한다.

$$
-R(t)f(t,R(t))+f_t(t,R(t))+af_R(t,R(t))+\frac{1}{2}\beta^2 f_{RR}(t,R(t))=0
\tag{2}
$$

우선, 편미분방정식 (2)가 다음과 같은 형태의 해를 갖는다고 하자.

$$
f(t,R(t))=\exp(-R(t)C(t,T)-A(t,T)),\qquad(t\in[0,T])
\tag{3}
$$

다음 식들이 성립한다.

$$
f_t(t,R(t))=[-R(t)C_t(t,T)-A_t(t,T)]f(t,R(t))
\tag{4}
$$

$$
f_R(t,R(t))=-C(t,T)f(t,R(t))
\tag{5}
$$

$$
f_{RR}(t,R(t))=C^2(t,T)f(t,R(t))
\tag{6}
$$

식 (4)-식 (6)을 편미분방정식 (2)에 대입하면, 다음 식이 성립한다.

$$
\begin{aligned}
&[-C_t(t,T)-1]R(t)\\
&\quad-A_t(t,T)-aC(t,T)+\frac{1}{2}\beta^2C^2(t,T)=0
\end{aligned}
\tag{7}
$$

식 (7)은 $R(t)$에 대해서 항등식이다. 따라서, 다음 식들이 성립한다.

$$
-C_t(t,T)-1=0
\tag{8}
$$

$$
-A_t(t,T)-aC(t,T)+\frac{1}{2}\beta^2C^2(t,T)=0
\tag{9}
$$

다음 만기조건이 성립한다.

$$
f(T,R(T))=1,\qquad(R(T)\in(0,1))
\tag{10}
$$

따라서, 다음 식들이 성립한다.

$$
C(T,T)=0
\tag{11}
$$

$$
A(T,T)=0
\tag{12}
$$

상미분방정식 (8)과 만기조건 (11)을 만족하는 해 $C(t,T)$는 다음과 같다.

$$
C(t,T)=T-t
\tag{13}
$$

식 (9), 식 (12)와 식 (13)에서 알 수 있듯이, 다음 식이 성립한다.

$$
A(t,T)=\frac{1}{2}a[T-t]^2-\frac{\beta^2}{6}[T-t]^3
\tag{14}
$$

식 (3), 식 (13)과 식 (14)에서 알 수 있듯이, Merton이자율모형에 의한 할인채가치는 다음과 같다.

$$
B(t,T)=\exp\left(-R(t)[T-t]-\frac{1}{2}a[T-t]^2+\frac{\beta^2}{6}[T-t]^3\right)
\tag{15}
$$

식 (15)는 식 (6.15)와 동일하다. ■

**출처** · 최병선, 《이자율 모형 I》, SIRFE Technical Report Series No. 1, 제6절 「Merton이자율모형」 중 6.2 「할인채가치」, 인쇄본 23–28쪽(PDF 30–35쪽). [서울대학교 S-Space 공식 서지](https://s-space.snu.ac.kr/handle/10371/174877)

## 최신 이론·기술 보충

QuantLib 1.44(2026년 10월)의 `DiscountCurve`는 기준일 할인계수를 1로 두고, 이후 만기의 할인계수가 양수인지 검사한다. 만기 사이에서는 할인계수의 로그를 선형 보간해서 각 구간의 연속복리 선도금리를 일정하게 만든다. 나중 만기의 할인계수를 앞선 만기의 값으로 나눈 비율이 1보다 크면 해당 구간의 선도금리는 음수다. 그림 6.2처럼 할인곡선이 올라가는 구간을 해석할 때는 해당 구간의 금리 부호와 상승이 나타나는 만기 범위를 함께 봐야 한다. [QuantLib 1.44 릴리스](https://github.com/lballabio/QuantLib/releases/tag/v1.44) · [할인곡선 구현](https://github.com/lballabio/QuantLib/blob/v1.44/ql/termstructures/yield/discountcurve.hpp)
