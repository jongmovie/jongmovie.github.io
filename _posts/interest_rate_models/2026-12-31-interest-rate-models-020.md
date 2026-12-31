---
title: "이자율 모형 I · 20 | 6.4. 일드"
date: 2026-12-31 10:27:18 +0900
categories: ["이자율 모형"]
course_title: "이자율 모형 I"
course_path:
- 제6절 Merton이자율모형
- 6.4. 일드
tags: [Merton이자율모형, 일드, 할인채가치, 위험프리미엄, MATLAB]
math: true
series_id: interest-rate-models
series_index: 20
source_volume: 1
source_chapter: "제6절 Merton이자율모형"
source_section: "6.4. 일드"
source_print_start: 31
source_print_end: 34
source_pdf_start: 38
source_pdf_end: 41
---

## 6.4. 일드

만기시점 $T$인 할인채의 시점 $t$에서 일드 $R(t,T)$는 다음 식들을 만족한다.

$$
\begin{aligned}
R(t,T) &= \frac{1}{T-t}\ln\frac{1}{B(t,T)} \\
       &= R(t)+\frac{1}{T-t} A(T-t) \\
       &= R(t)+\frac{1}{2}a[T-t]-\frac{\beta^2}{6}[T-t]^2
\end{aligned}
\tag{6.25}
$$

여기서 두 번째 등호는 식 (6.18)에 의해서, 그리고 세 번째 등호는 식 (6.19)에 의해서 성립한다. 식 (6.25)에서 알 수 있듯이, 시점 $t$에서 일드 $R(t,T)$도 현물이자율 $R(t)$의 1차함수이다. 따라서, Merton이자율모형은 아핀일드모형(affine-yield model)이다. 식 (6.3)와 식 (6.25)에서 알 수 있듯이, 일드 $R(t,T)$는 정규분포를 따른다.

시간구간 $[t,T]$에서 현물이자율의 평균 $\overline{R}$는 다음과 같다.

$$
\overline{R}=\frac{1}{T-t}\int_t^T R(u)\,du=\frac{1}{T-t} I(t,T)
\tag{6.26}
$$

식 (6.11), 식 (6.12) 그리고 식 (6.26)에서 알 수 있듯이, 시점 $t$에서 정보집합 $F_t$가 주어진 조건 하에서 현물이자율의 평균 $\overline{R}$의 조건부평균과 조건부분산은 각각 다음과 같다.

$$
E_t^Q(\overline{R})=\frac{1}{T-t}E_t^Q(I(t,T))=R(t)+\frac{1}{2}a[T-t]
\tag{6.27}
$$

$$
\operatorname{Var}_t^Q(\overline{R})=\frac{1}{[T-t]^2}\operatorname{Var}_t^Q(I(t,T))=\frac{\beta^2}{3}[T-t]
\tag{6.28}
$$

식 (6.25)와 식 (6.27)에서 알 수 있듯이, 다음 식이 성립한다.

$$
E_t^Q(\overline{R})=R(t,T)+\frac{\beta^2}{6}[T-t]^2
\tag{6.29}
$$

따라서, 일드 $R(t,T)$의 현물이자율의 평균 $\overline{R}$에 대한 위험프리미엄은 $\beta^2[T-t]^2/6$이다. 확산모수 $\beta$가 커지면, 일드 $R(t,T)$의 현물이자율의 평균 $\overline{R}$에 대한 위험프리미엄은 커진다. 또한, 이 위험프리미엄은 할인채의 잔존기간 $\tau=T-t$의 증가함수이다. 다음 식들이 성립한다.

$$
\lim_{t\to T}[E_t^Q(\overline{R})-R(t,T)]=\lim_{t\to T}\frac{\beta^2}{6}[T-t]^2=0
\tag{6.30}
$$

즉, 만일 $\tau\to 0$이면, 일드 $R(t,T)$의 현물이자율의 평균 $\overline{R}$에 대한 위험프리미엄은 0으로 수렴한다. 다음 식들이 성립한다.

$$
\lim_{T\to\infty}[E_t^Q(\overline{R})-R(t,T)]=\lim_{T\to\infty}\frac{\beta^2}{6}[T-t]^2=\infty
\tag{6.31}
$$

즉, 만일 $\tau\to\infty$이면, 일드 $R(t,T)$의 현물이자율의 평균 $\overline{R}$에 대한 위험프리미엄은 $\infty$로 발산한다. 할인채의 잔존기간 $\tau$이 길수록, 일드 $R(t,T)$의 현물이자율의 평균 $\overline{R}$에 대한 위험프리미엄은 커진다.

식 (6.22)에서 알 수 있듯이, 다음 식이 성립한다.

$$
E_t^Q(R(T))=F(t,T)+\frac{1}{2}\beta^2[T-t]^2
\tag{6.32}
$$

즉, 만기시점 $T$에서 현물이자율 $R(T)$의 위험중립적 기대값은 선도이자율 $F(t,T)$에 일드 $R(t,T)$의 현물이자율의 평균 $\overline{R}$에 대한 위험프리미엄의 3배인 $\beta^2[T-t]^2/2$을 더한 것이다. 일드의 현물이자율의 평균 $\overline{R}$에 대한 위험프리미엄 $\beta^2[T-t]^2/6$은 할인채의 잔존기간 $[t,T]$에서 선도이자율의 위험프리미엄 $\beta^2[T-u]^2/2$의 평균과 같다. 즉, 다음 식이 성립한다.

$$
\frac{\beta^2}{6}[T-t]^2=\frac{1}{T-t}\int_t^T\frac{1}{2}\beta^2[u-t]^2\,du
\tag{6.33}
$$

다음 식들이 성립한다.

$$
\lim_{\tau\to0}R(t,T)=R(t),\qquad \lim_{\tau\to\infty}R(t,T)=-\infty
\tag{6.34}
$$

식 (6.25)에서 알 수 있듯이, 일드 $R(t,T)$는 다음 식을 만족한다.

$$
dR(t,T)=\left\{-\frac{1}{2}a+\frac{\beta^2}{3}[T-t]\right\}dt+dR(t)
\tag{6.35}
$$

식 (6.1)과 식 (6.35)에 의해서, 일드 $R(t,T)$는 다음 확률미분방정식을 만족한다.

$$
dR(t,T)=\left\{\frac{1}{2}a+\frac{\beta^2}{3}[T-t]\right\}dt+\beta\,dW^Q(t)
\tag{6.36}
$$

(예제 6.5) 예제 6.1에서 다룬 다음과 같은 Merton이자율모형을 살펴보자.

$$
dR(u)=0.02\,du+0.06\,dW^Q(u),\quad (u\ge 0)
\tag{1}
$$

여기서 $\{W^Q(u)\}$는 위험중립확률측도 $Q$ 하에서 Brown운동이다. 시점 $t=1$에서 현물이자율은 각각 $R(1)=0.003$, $R(1)=0.03$ 그리고 $R(1)=0.12$이라 하자. Merton이자율모형 (1)에 의한 일드곡선들이 그림 6.4에 그려져 있다. 그림 6.4를 그리기 위해서 다음 MATLAB프로그램 `MertonYield101.m`을 실행하라.

```matlab
% -------------------------------------------------------------------------
%       Filename: MertonYield101.m
%       Programmed by CBS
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
Yield003 = Rt003 + 1/2*aa*tau - 1/6*beta^2*tau.^2;
Rt03 = 0.03;
Yield03 = Rt03 + 1/2*aa*tau - 1/6*beta^2*tau.^2;
Rt12 = 0.12;
Yield12= Rt12 + 1/2*aa*tau - 1/6*beta^2*tau.^2;
yref = -0.15:1/200:0.2;
xref = 1.0*ones(size(yref));
% 2-D Plot
plot(TT,Yield003,'k-.', TT,Yield03,'k',TT,Yield12,'k--',xref,yref,'k:')
legend('R(t) = 0.003','R(t) = 0.03','R(t) = 0.12','location','NE')
axis( [ 0, 26, -0.15, 0.2] )
ylabel('\bf{Yield}','fontsize',12), xlabel('\bf{Maturity T}','fontsize',12)
title('\bf Yield Curve of Merton Model','fontsize',12)
text(1,-0.154,'t')
saveas(gcf,'CIRyield101.png')
% End of Program
%--------------------------------------------------------------------------
```

그림 6.4에서 알 수 있듯이, Merton이자율모형에 의한 일드곡선은 잔여기간의 단조함수가 아니며 또한 음수가 되기도 한다. 이는 이 Merton이자율모형이 현실성을 결여했음을 보여준다. ■

![세 현물이자율에 대한 Merton 모형의 일드곡선](/assets/img/interest-rate-models/6-4/page41-merton-yield-curve.jpg)

[그림 6.4] Merton이자율모형에 의한 일드곡선

**출처** · 최병선, 《이자율 모형 I》, SIRFE Technical Report Series No. 1, 제6절 「Merton이자율모형」 중 6.4 「일드」, 인쇄본 31–34쪽(PDF 38–41쪽). [서울대학교 S-Space 공식 서지](https://s-space.snu.ac.kr/handle/10371/174877)

## 최신 이론·기술 보충

QuantLib 1.44(2026년 10월)의 `YieldTermStructure::zeroRate`는 할인계수의 역수를 구한 뒤, 요청한 복리 방식에 따라 영금리로 환산한다. 연속복리를 선택하면 $\ln(1/B(t,T))/(T-t)$을 계산하므로 식 (6.25)의 첫 등식과 같다. 잔존기간으로 0을 주면 구현은 0.0001년 시점의 할인계수를 사용해 단기 한계를 근사한다. 식 (6.34)의 첫 극한이 모형에서 현물이자율에 해당하고, 할인곡선을 입력받는 구현에서는 기준일 직후의 짧은 구간으로 이 값을 근사하는 셈이다. [QuantLib 1.44 릴리스](https://github.com/lballabio/QuantLib/releases/tag/v1.44) · [영금리 계산](https://github.com/lballabio/QuantLib/blob/v1.44/ql/termstructures/yieldtermstructure.cpp#L118-L126) · [복리 방식별 환산](https://github.com/lballabio/QuantLib/blob/v1.44/ql/interestrate.cpp#L103-L132)
