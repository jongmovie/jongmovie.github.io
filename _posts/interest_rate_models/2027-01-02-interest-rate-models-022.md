---
title: "이자율 모형 I · 22 | 7.2. 할인채가치"
date: 2027-01-02 10:58:09 +0900
categories: ["이자율 모형"]
course_title: "이자율 모형 I"
course_path:
- 제7절 Vasicek이자율모형
- 7.2. 할인채가치
tags: [Vasicek이자율모형, 할인채가치, 할인곡선, 기간프리미엄, MATLAB]
math: true
series_id: interest-rate-models
series_index: 22
source_volume: 1
source_chapter: "제7절 Vasicek이자율모형"
source_section: "7.2. 할인채가치"
source_print_start: 38
source_print_end: 46
source_pdf_start: 45
source_pdf_end: 53
---

## 7.2. 할인채가치

만기시점이 $T$인 할인채의 시점 $t$에서 무재정가치 $B(t,T)$는 다음 위험중립가치평가식을 만족한다.

$$
B(t,T)=E_t^Q(e^{-I(t,T)})
\tag{7.12}
$$

여기서 $I(s,t)=\int_s^t R(u)\,du$이다. 식 (7.12)를 이용해서 할인채가치 $B(t,T)$를 계산하기 위해서, 먼저 $I(t,T)$를 계산하기로 하자.

**[명제 7.1]** 식 (7.1)의 Vasicek이자율모형에 대해서, 각 $t\ (\in[0,T])$에 대해 다음 식이 성립한다.

$$
\begin{aligned}
I(t,T)&=[T-t]\widetilde{R}+\frac{1}{b}\{1-e^{-b[T-t]}\}[R(t)-\widetilde{R}]\\
&\quad+\frac{\beta}{b}\int_t^T\{1-e^{-b[T-v]}\}\,dW^Q(v)
\end{aligned}
$$

□

(증명) Ito-Doeblin보조정리를 사용해서, 확률미분방정식 (7.10)의 해가 다음과 같음을 알 수 있다.

$$
R(u)=\widetilde{R}+e^{-b[u-t]}[R(t)-\widetilde{R}]+\beta\int_t^u e^{-b[u-v]}\,dW^Q(v)
\tag{1}
$$

식 (1)에 의해서, 다음 식들이 성립한다.

$$
I(t,T)=\int_t^T R(u)\,du=I_1+I_2+I_3
\tag{2}
$$

여기서 $I_1$, $I_2$ 그리고 $I_3$는 각각 다음과 같다.

$$
I_1\doteq\int_t^T \widetilde{R}\,du
\tag{3}
$$

$$
I_2\doteq\int_t^T e^{-b[u-t]}[R(t)-\widetilde{R}]\,du
\tag{4}
$$

$$
I_3\doteq\int_t^T\beta\int_t^u e^{-b[u-v]}\,dW^Q(v)\,du
\tag{5}
$$

다음 식들이 성립함을 쉽게 알 수 있다.

$$
I_1=[T-t]\widetilde{R}
\tag{6}
$$

$$
I_2=\frac{1}{b}\{1-e^{-b[T-t]}\}[R(t)-\widetilde{R}]
\tag{7}
$$

또한, 다음 식들이 성립한다.

$$
\begin{aligned}
I_3&=\beta\int_t^T\int_t^u e^{-bu}e^{bv}\,dW^Q(v)\,du\\
&=\beta\int_t^T\int_v^T e^{-bu}e^{bv}\,du\,dW^Q(v)\\
&=\frac{\beta}{b}\int_t^T[1-e^{-b[T-v]}]\,dW^Q(v)
\end{aligned}
\tag{8}
$$

여기서 두 번째 등호는 Fubini정리에 의해서 성립한다.

식들 (6)-(8)을 식 (2)에 대입하면, 원하는 결과를 얻는다. Q.E.D.

명제 7.1에서 알 수 있듯이, 시점 $t$에서 정보집합 $F_t$가 주어지면 $I(t,T)$는 위험중립확률측도 $Q$ 하에서 정규분포를 따른다. 또한, 다음 식들이 성립한다.

$$
\begin{aligned}
m(t,T)&\doteq E_t^Q(I(t,T))\\
&=[T-t]\widetilde{R}+\frac{1}{b}\{1-e^{-b[T-t]}\}[R(t)-\widetilde{R}]
\end{aligned}
\tag{7.13}
$$

$$
\begin{aligned}
v(t,T)&\doteq\operatorname{Var}_t^Q(I(t,T))\\
&=\frac{\beta^2}{b^2}\int_t^T\{1-e^{-b[T-z]}\}^2\,dz\\
&=\frac{\beta^2}{b^2}\int_t^T[1-2e^{-b[T-z]}+e^{-2b[T-z]}]\,dz\\
&=\frac{\beta^2}{2b^3}\{2b[T-t]+4e^{-b[T-t]}-e^{-2b[T-t]}-3\}
\end{aligned}
\tag{7.14}
$$

식 (7.14)의 조건부분산 $v(t,T)$는 만기시점 $T$와 시점 $t$ 각각이 아닌 잔존기간 $\tau=T-t$에 의존한다. 따라서, $v(\tau)\doteq v(t,T)$라고 표기하자. 다음 식이 성립한다.

$$
v(\tau)=\frac{\beta^2}{2b^3}[4e^{-b\tau}-e^{-2b\tau}+2b\tau-3]
\tag{7.15}
$$

식 (7.12)-식 (7.14) 그리고 명제 4.5.1에서 알 수 있듯이, 만기시점이 $T$인 할인채의 시점 $t$에서 가치 $B(t,T)$는 다음과 같다.

$$
B(t,T)=\exp\left(-m(t,T)+\frac{1}{2}v(\tau)\right)
\tag{7.16}
$$

다음 식들을 정의하자.

$$
C(\tau)\doteq\frac{1}{b}[1-e^{-b\tau}]
\tag{7.17}
$$

$$
A(\tau)\doteq[\tau-C(\tau)]\widetilde{R}-\frac{1}{2}v(\tau)
\tag{7.18}
$$

식 (7.13), 식 (7.14), 식 (7.17)과 식 (7.18)에 의해서, 다음 식이 성립한다.

$$
-m(t,T)+\frac{1}{2}v(\tau)=-A(\tau)-C(\tau)R(t)
\tag{7.19}
$$

식 (7.16)과 식 (7.19)에 의해서, 만기시점 $T$인 할인채의 시점 $t$에서 가치 $B(t,T)$가 다음 식을 만족함을 알 수 있다.

$$
B(t,T)=\exp(-A(\tau)-C(\tau)R(t))
\tag{7.20}
$$

여기서 $b$와 $\widetilde{R}$은 상수들이고 함수 $v(t)$는 시간 $t$의 결정적 함수이므로, $C(\tau)$와 $A(\tau)$도 시간 $t$의 결정적 함수들이다. 따라서, 시점 $t$에서 모든 만기시점들에 대한 할인채가치들이 완전상관한다.

다음 식들이 성립함은 자명하다.

$$
\lim_{\tau\to 0}v(\tau)=0,\quad\lim_{\tau\to\infty}v(\tau)=\infty
\tag{7.21}
$$

$$
\lim_{\tau\to 0}C(\tau)=0,\quad\lim_{\tau\to\infty}C(\tau)=\frac{1}{b}
\tag{7.22}
$$

$$
\lim_{\tau\to 0}A(\tau)=0
\tag{7.23}
$$

식 (7.20)-식 (7.23)에서 알 수 있듯이, 다음 식이 성립한다.

$$
\lim_{\tau\to 0}B(t,T)=1
\tag{7.24}
$$

식 (7.20)에서 알 수 있듯이, 다음 식들이 성립한다.

$$
B_R(t,T)=-C(\tau)B(t,T)<0
\tag{7.25}
$$

식 (7.25)을 식 (4.31)에 대입하면, 다음 식을 얻는다.

$$
dB(t,T)=R(t)B(t,T)\,dt-\beta C(\tau)B(t,T)\,dW^Q(t)
\tag{7.26}
$$

즉, Vasicek이자율모형에 의한 할인채가치의 변동성은 음수이다.

(예제 7.2) 예제 7.1의 Vasicek이자율모형에서 모수들은 다음과 같다.

$$
\widetilde{R}=0.07,\quad b=0.21,\quad\beta=0.06
\tag{1}
$$

즉, 다음 확률미분방정식이 성립한다.

$$
dR(u)=0.21[0.07-R(u)]\,du+0.06\,dW^Q(u)
\tag{2}
$$

시점 $t=1$에서 현물이자율이 각각 $R(1)=0.003$, $R(1)=0.03$과 $R(1)=0.12$에 해당하는 할인곡선 $\{B(t,t+\tau)\mid 0\le\tau\le 24\}$을 그린 것이 그림 7.2다. 그림 7.2를 그리기 위해서 다음 MATLAB프로그램 `VasicekDC101.m`을 실행하라.

```matlab
% -------------------------------------------------------------------------
%    Filename: VasicekDC.m
%    Programmed by CBS
%--------------------------------------------------------------------------
clear all, close all
% Define functions
vv = inline('beta^2 / 2 / b^3 * ( 4*exp(-b*tau) - exp(-2*b*tau) + 2*b*tau – 3)','beta','b','tau')
% Caution: vv should write in one line
CC = inline('(1 - exp(-b*tau))/b','b','tau')
AA = inline('(tau - C)*tilR - 1/2*v','tau','C','tilR','v')
%
tt = 1; barTT = 25;
delta = 0.0001;
TT = linspace(tt+delta,barTT,100);
tau = TT - tt;
%
b = 0.21;
beta = 0.06;
tilR = 0.07;
%
v = vv(beta, b,tau);
C = CC(b,tau);
A = AA(tau,C,tilR,v);
Rt= 0.003;
%
BtT003 = exp( -A - Rt*C);
%
Rt = 0.03;
BtT03 = exp( -A - Rt*C);
%%
Rt = 0.12;
BtT12 = exp( -A - Rt*C);
%
yref = 0:1/100:1;
xref = 1.0*ones(size(yref));
% 2-D Plot
plot(TT,BtT003,'k-.', TT,BtT03,'k',TT,BtT12,'k--',xref,yref,'k:')
legend('R(t) = 0.003','R(t) = 0.03','R(t) = 0.12','location','SW')
axis( [ 0, 26, 0, 1 ] )
ylabel('\bf{Bond Price}','fontsize',12), xlabel('\bf{Maturity T}','fontsize',12)
title('\bf Discount Curve of Vasicek Model','fontsize',12)
text(1,-0.03,'t')
saveas(gcf,'VasicekDC101.png')
% End of Program
%--------------------------------------------------------------------------
```

그림 7.2에서 알 수 있듯이, 현물이자율 $R(t)$를 고정시키면, 잔존기간 $\tau$가 0으로 수렴할 때 $B(t,t+\tau)$는 액면금액 1에 수렴한다. 현물이자율 $R(t)$가 고정되어있지 않다 하더라도, 잔존기간 $\tau$가 0으로 수렴하면 $B(t,t+\tau)$는 확률 1로 액면금액 1에 수렴한다. ■

![세 현물이자율에서의 Vasicek 모형 할인곡선 I](/assets/img/interest-rate-models/7-2/page49-vasicek-discount-curve-i.jpg)

[그림 7.2] Vasicek이자율모형에 의한 할인곡선 I

(예제 7.3) 현물이자율 $R(u)$가 식 (7.1)의 Vasicek이자율모형을 따른다고 가정하자. 즉, 현물이자율 $R(u)$의 동적특성이 다음과 같다고 하자.

$$
dR(u)=[a-bR(u)]\,du+\beta\,dW(u)
\tag{1}
$$

여기서 $\{W(u)\}$는 진짜확률측도 $P$에 대한 Brown운동이다. 앞에서 가정했듯이, 이자율위험의 시장가치 $\lambda_t$가 상수 $\lambda$라고 하자.

식 (4.23)에서 알 수 있듯이, 이 Vasicek이자율모형을 따르는 할인채의 시점 $t$에서 가치 $B(t,T)=f(t,R(t))$는 다음 편미분방정식을 만족한다.

$$
\begin{aligned}
&\{[a-bR(t)]-\beta\lambda\} f_R(t,R(t))+f_t(t,R(t))\\
&\qquad +\frac{1}{2}\beta^2 f_{RR}(t,R(t))-R(t)f(t,R(t))=0
\end{aligned}
\tag{2}
$$

또한, 말기조건은 다음과 같다.

$$
B(T,T)=1
\tag{3}
$$

예제 2.2.7에서 다룬 Hull-White이자율모형에서, $a(u)$가 상수 $a$이고 $b(u)$가 상수 $b$이면, Vasicek이자율모형 (1)이 된다. 따라서, 예제 2.2.7의 결과를 식 (2)와 식 (3)에 적용하면, Vasicek이자율모형 (1)에 의한 할인채가치가 다음과 같음을 알 수 있다.

$$
B(t,T)=\exp\left(\frac{1-e^{-b\tau}}{b}[\widehat{R}-R(t)]-\tau\widehat{R}-\frac{\beta^2}{4b}\left[\frac{1-e^{-b\tau}}{b}\right]^2\right)
\tag{4}
$$

여기서 $\widehat{R}$은 다음과 같다.

$$
\widehat{R}\doteq\frac{a}{b}-\frac{\beta}{b}\lambda-\frac{\beta^2}{b^2}
\tag{5}
$$

예를 들어, 현물이자율이 회귀속도 $b=0.21$로 평균 $\frac{a}{b}=0.07$로 회귀하는 경우를 생각해보자. 또한, 이자율의 절대적 변동성을 $\beta=0.06$이라 하자. 식 (4)를 적용하기 위해서는, 이자율위험의 시장가치가 필요하다. 다음 식이 성립한다고 가정하자.

$$
\mu_B-R(t)=-0.1\,\sigma_B
\tag{6}
$$

여기서 $\mu_B$와 $\sigma_B$는 할인채가치의 추세계수와 확산계수이다. 식 (6)에 의해서, 이자율위험의 시장가치는 다음과 같다.

$$
\lambda_t=-0.10
\tag{7}
$$

이 모수들을 사용해서, 식 (4)의 할인채가치 $B(t,T)$를 계산할 수 있다. 그림 4.4.1에 이 할인곡선 $\{B(t,T)\}$가 그려져 있다. 그림 7.3을 그리기 위해서 다음 MATLAB프로그램 `VasicekDC102.m`을 실행하라.

```matlab
% -------------------------------------------------------------------------
%    Filename: VasicekDC102.m
%    Programmed by CBS
%--------------------------------------------------------------------------
clear all, close all
% Define functions
CC = inline('(1 - exp(-b*tau))/b','b','tau')
%
tt = 1; barTT = 25;
delta = 0.0001;
TT = linspace(tt+delta,barTT,100);
tau = TT - tt;
%
tildeR = 0.07;
b = 0.21;
beta = 0.06;
a = b*tildeR
lambda = - 0.1;
hatR = a/b - beta/b*lambda - (beta/b)^2
%
C = CC(b,tau);
dum1 = -hatR*tau - beta^2/4/b.*C.*C;
%
Rt= 0.003;
BtT003 = exp( (hatR - Rt )*C + dum1 );
%
Rt = 0.03;
BtT03 = exp( (hatR - Rt )*C + dum1 );
%%
Rt = 0.12;
BtT12 = exp( (hatR - Rt )*C + dum1 );
%
yref = 0:1/100:1;
xref = 1.0*ones(size(yref));
% 2-D Plot
plot(TT,BtT003,'k-.', TT,BtT03,'k',TT,BtT12,'k--',xref,yref,'k:')
legend('R(t) = 0.003','R(t) = 0.03','R(t) = 0.12','location','SW')
axis( [ 0, 26, 0, 1 ] )
ylabel('\bf{Bond Price}','fontsize',12)
xlabel('\bf{Maturity T}','fontsize',12)
title('\bf Discount Curve 2 of Vasicek Model','fontsize',12)
text(1,-0.03,'t')
saveas(gcf,'VasicekDC102.png')
% End of Program
%--------------------------------------------------------------------------
```

그림 7.3에는 시점 $t$에서 현물이자율이 각각 $R(t)=0.003$, $R(t)=0.03$ 그리고 $R(t)=0.12$인 3가지 할인곡선들이 그려져 있다. 그림 7.3에서 알 수 있듯이, 단기채권의 가치가 1에 가까운 반면에, 잔여기간이 길수록 채권가치는 점차적으로 감소한다. ■

![세 현물이자율에서의 Vasicek 모형 할인곡선 II](/assets/img/interest-rate-models/7-2/page52-vasicek-discount-curve-ii.jpg)

[그림 7.3] Vasicek이자율모형에 의한 할인곡선 II

(예제 7.4) 예제 7.3의 식 (4)에서 알 수 있듯이, Vasicek이자율모형에 의한 할인채가치 $B(t,T)$의 시점 $t$에서 변동성 $\sigma_B(t,T)$는 다음과 같다.

$$
\sigma_B(t,T)=-\frac{\beta}{b}\{1-e^{-b[T-t]}\}<0
\tag{1}
$$

또한, 이자율위험의 시장가치는 상수 $\lambda$이다. 따라서, 식 (3.4.42)에서 알 수 있듯이, 산술적 기간프리미엄은 다음과 같다.

$$
\varepsilon_A(t,T)=-\frac{\lambda\beta}{b}\{1-e^{-b[T-t]}\}
\tag{2}
$$

따라서, Vasicek이자율모형에 의한 산술적 기간프리미엄은 모든 만기시점 $T$에 대해서 동일한 부호를 갖는다. 또한, 이 산술적 기간프리미엄은 현물이자율 $R(t)$와는 무관하다. 일반적으로 할인채의 평균수익률 $\mu_B(t,T)$는 현물이자율 $R(t)$보다 크다. 따라서, 식 (1)에서 알 수 있듯이, Vasicek이자율모형에 의한 이자율위험의 시장가치 $\lambda$는 음수이다. 따라서, 이 산술적 기간프리미엄은 임의의 만기시점과 임의의 현물이자율에 대해서 양수이다. 기하적 기간프리미엄도 같은 성질을 갖음을 쉽게 보일 수 있다. ■

(예제 7.5) 잔여기간이 $\bar{\tau}\ (>0)$인 할인채에 대해서 시점 $t$에서 장기이자율(long interest rate) $L(t)$를 다음과 같이 정의하자.

$$
L(t)\doteq-\frac{1}{\bar{\tau}}\ln B(t,t+\bar{\tau})
\tag{1}
$$

각 $s<t$에 대해서, 다음 식들이 성립한다.

$$
\begin{aligned}
L(t)-L(s)&=\frac{1}{\bar{\tau}}\ln B(s,s+\bar{\tau})-\frac{1}{\bar{\tau}}\ln B(t,t+\bar{\tau})\\
&=\frac{1}{\bar{\tau}}\{[-A(\bar{\tau})-C(\bar{\tau})R(s)]-[-A(\bar{\tau})-C(\bar{\tau})R(t)]\}\\
&=\frac{C(\bar{\tau})}{\bar{\tau}}[R(t)-R(s)]
\end{aligned}
\tag{2}
$$

여기서 첫 번째 등호는 식 (1)에 의해서, 그리고 두 번째 등호는 식 (7.20)에 의해서 성립한다. 따라서, Vasicek이자율모형에서는 장기이자율의 시간스프레드 $[L(t)-L(s)]$와 단기이자율의 스프레드 $[R(t)-R(s)]$는 완전상관하고 있다. 특히, $[L(t)-L(0)]$와 단기이자율의 스프레드 $[R(t)-R(0)]$는 완전상관하고 있다. 이러한 결과는 Vasicek이자율모형 좀 더 일반적으로 1요인모형이 장기이자율의 위험이 단기이자율의 위험보다 크다는 사실을 반영하지 못하고 있음을 의미한다. 이러한 약점을 극복하기 위해서, 현물이자율의 다요인모형들이 제시되었다. ■

**출처** · 최병선, 《이자율 모형 I》, SIRFE Technical Report Series No. 1, 제7절 「Vasicek이자율모형」 중 7.2 「할인채가치」, 인쇄본 38–46쪽(PDF 45–53쪽). [서울대학교 S-Space 공식 서지](https://s-space.snu.ac.kr/handle/10371/174877)

## 최신 이론·기술 보충

QuantLib 1.44(2026년 10월)의 `Vasicek`은 할인채 가격을 $A_{\mathrm{QL}}(t,T)e^{-B_{\mathrm{QL}}(t,T)R(t)}$로 계산한다. 가격결정에 쓸 위험중립 평균회귀수준 $\widetilde{R}$을 라이브러리의 장기수준 `b`에 직접 넣고 `lambda`를 0으로 두면, 라이브러리의 `B(t,T)`는 식 (7.17)의 $C(\tau)$에, `A(t,T)`는 식 (7.20)의 $e^{-A(\tau)}$에 대응한다. 라이브러리에서 평균회귀속도를 뜻하는 `a`가 매우 작으면 `B(t,T)`는 $C(\tau)$의 극한인 $\tau$를 사용한다. [QuantLib 1.44 릴리스](https://github.com/lballabio/QuantLib/releases/tag/v1.44) · [Vasicek 계수 구현](https://github.com/lballabio/QuantLib/blob/v1.44/ql/models/shortrate/onefactormodels/vasicek.cpp#L36-L58) · [아핀 할인채 평가 구현](https://github.com/lballabio/QuantLib/blob/v1.44/ql/models/shortrate/onefactormodel.hpp#L132-L138)
