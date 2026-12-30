---
title: "이자율 모형 I · 19 | 6.3. 선도이자율"
date: 2026-12-30 10:23:39 +0900
categories: ["이자율 모형"]
course_title: "이자율 모형 I"
course_path:
- 제6절 Merton이자율모형
- 6.3. 선도이자율
tags: [Merton이자율모형, 선도이자율, 할인채가치, 위험프리미엄, MATLAB]
math: true
series_id: interest-rate-models
series_index: 19
source_volume: 1
source_chapter: "제6절 Merton이자율모형"
source_section: "6.3. 선도이자율"
source_print_start: 28
source_print_end: 30
source_pdf_start: 35
source_pdf_end: 37
---

## 6.3. 선도이자율

식 (6.15)에서 알 수 있듯이, 다음 식이 성립한다.

$$
\ln B(t,T)=-A(T-t)-[T-t]R(t)
\tag{6.18}
$$

여기서 $A(\tau)$는 잔존기간 $\tau=T-t$의 함수로서 다음과 같다.

$$
A(\tau)\doteq\frac{1}{2}a\tau^2-\frac{1}{6}\beta^2\tau^3
\tag{6.19}
$$

선도이자율 $F(t,T)$는 다음 식들을 만족한다.

$$
F(t,T)=-\frac{\partial\ln B(t,T)}{\partial T}=R(t)+a[T-t]-\frac{1}{2}\beta^2[T-t]^2
\tag{6.20}
$$

여기서 첫 번째 등호는 식 (3.3.37)에 의해서, 두 번째 등호는 식 (6.18)에 의해서 성립한다. 식 (6.20)에서 알 수 있듯이, Merton이자율모형에서 선도이자율 $F(t,T)$는 현물이자율 $R(t)$의 1차함수이다. 따라서, 정규분포를 따른다. 또한, 이 1차함수에서 현물이자율 $R(t)$의 계수는 1이다.

식 (6.3)에서 알 수 있듯이, 다음 식이 성립한다.

$$
E_t^Q(R(T))=R(t)+a[T-t]
\tag{6.21}
$$

식 (6.20)과 식 (6.21)에서, 다음 식이 성립함을 알 수 있다.

$$
E_t^Q(R(T))=F(t,T)+\frac{1}{2}\beta^2[T-t]^2
\tag{6.22}
$$

식 (6.22)에서 알 수 있듯이, 선도이자율 $F(t,T)$의 현물이자율에 대한 위험프리미엄은 $\beta^2[T-t]^2/2$이다.

식 (6.20)에서 알 수 있듯이, 다음 식들이 성립한다.

$$
\lim_{\tau\to 0} F(t,T)=R(t)
\tag{6.23}
$$

$$
\lim_{\tau\to\infty} F(t,T)=-\infty
\tag{6.24}
$$

따라서, 할인채의 잔존기간 $\tau=T-t$가 충분히 길면, 선도이자율 $F(t,T)$는 음수이다. 이 성질은 Merton이자율모형이 현실성이 결여됐음을 의미한다.

**(예제 6.4)** 예제 6.1에서 다룬 다음과 같은 Merton이자율모형을 다시 살펴보자.

$$
dR(u)=0.02\,du+0.06\,dW^Q(u),\qquad(u\ge 0)
\tag{1}
$$

여기서 $\{W^Q(u)\}$는 위험중립확률측도 $Q$ 하에서 Brown운동이다. 시점 $t=1$에서 현물이자율은 각각 $R(1)=0.003$, $R(1)=0.03$ 그리고 $R(1)=0.12$이라 하자. Merton이자율모형 (1)에 의한 선도이자율곡선이 그림 6.3에 그려져 있다. 그림 6.3을 그리기 위해서 다음 MATLAB프로그램 MertonForward101.m을 실행하라.

```matlab
% -------------------------------------------------------------------------
%   Filename: MertonForward101.m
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
Forward003 = Rt003 + aa*tau - 1/2*beta^2*tau.^2;
xref = 1.0;
Rt03 = 0.03;
Forward03 = Rt03 + aa*tau - 1/2*beta^2*tau.^2;
Rt12 = 0.12;
Forward12 = Rt12 + aa*tau - 1/2*beta^2*tau.^2;
yref = -0.7:1/100:0.3;
xref = 1.0*ones(size(yref));
% 2-D Plot
plot(TT,Forward003,'k-.',TT,Forward03,'k',TT,Forward12,'k--',xref,yref,'k:')
legend('R(t) = 0.003','R(t) = 0.03','R(t) = 0.12','location','NE')
axis( [ 0, 26, -0.7, 0.3 ] )
ylabel('\bf{Forward Rate}','fontsize',12)
xlabel('\bf{Maturity T}','fontsize',12)
title('\bf Forward Rate of Merton Model','fontsize',12)
text(1,-0.73,'t')
saveas(gcf,'MertonForward101.png')
% End of Program
%--------------------------------------------------------------------------
```

그림 6.3에서 알 수 있듯이, Merton이자율모형에 의한 선도이자율이 잔여기간의 단조함수가 아니며 또한 음수가 되기도 한다. 이는 이 Merton이자율모형이 현실성을 결여했음을 보여준다. ■

![세 현물이자율에 대한 Merton 모형의 선도이자율곡선](/assets/img/interest-rate-models/6-3/page37-merton-forward-curve.jpg)

[그림 6.3] Merton이자율모형에 의한 선도이자율곡선

**출처** · 최병선, 《이자율 모형 I》, SIRFE Technical Report Series No. 1, 제6절 「Merton이자율모형」 중 6.3 「선도이자율」, 인쇄본 28–30쪽(PDF 35–37쪽). [서울대학교 S-Space 공식 서지](https://s-space.snu.ac.kr/handle/10371/174877)

## 최신 이론·기술 보충

원문의 식 (6.20)은 만기에 따른 로그 할인채가치의 기울기로 순간 선도이자율을 구한다. QuantLib 1.44(2026년 10월)의 `YieldTermStructure::forwardRate`는 두 만기 $T_1<T_2$의 할인계수 비율로 구간 선도금리를 계산한다. 연속복리 기준으로 이 값은 $[\ln B(t,T_1)-\ln B(t,T_2)]/(T_2-T_1)$이다. 시작과 끝에 같은 만기를 주면 구현은 폭이 0.0001인 짧은 시간 구간에서 이 비율을 계산해 순간 선도이자율을 근사한다. 이를 통해 함수식이 있는 경우의 미분과 시장 입력으로 구축한 할인곡선에서의 수치 계산을 연결할 수 있다. [QuantLib 1.44 릴리스](https://github.com/lballabio/QuantLib/releases/tag/v1.44) · [선도이자율 구현](https://github.com/lballabio/QuantLib/blob/v1.44/ql/termstructures/yieldtermstructure.cpp)
