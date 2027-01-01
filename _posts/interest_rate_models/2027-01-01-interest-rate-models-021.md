---
title: "이자율 모형 I · 21 | 7.1. 모형"
date: 2027-01-01 10:40:55 +0900
categories: ["이자율 모형"]
course_title: "이자율 모형 I"
course_path:
- 제7절 Vasicek이자율모형
- 7.1. 모형
tags: [Vasicek이자율모형, Ornstein–Uhlenbeck과정, 평균회귀, 위험중립확률측도, MATLAB]
math: true
series_id: interest-rate-models
series_index: 21
source_volume: 1
source_chapter: "제7절 Vasicek이자율모형"
source_section: "7.1. 모형"
source_print_start: 35
source_print_end: 38
source_pdf_start: 42
source_pdf_end: 45
---

## 제7절 Vasicek이자율모형

### 7.1. 모형

어떤 용액 안의 입자는 주위 분자들과의 충돌에 의해서 무작위적인 방향으로 이동한다. 그러나, 용액의 점성저항 때문에 그 속도가 제어된다. 이러한 상황을 설명하기 위해서, Uhlenbeck & Ornstein (1930)이 도입한 확률과정이 Ornstein-Uhlenbeck과정이다. Vasicek (1977)은 현물이자율과정 $\{R(u)\}$가 다음 확률미분방정식을 만족하는 Ornstein-Uhlenbeck과정이라고 가정하는 현물이자율모형을 제안하였다.

$$
dR(u)=[a-bR(u)]\,du+\beta\,dW(u)
\tag{7.1}
$$

여기서 $\{W(u)\}$는 Brown운동이고, $a\ (>0)$, $b\ (>0)$와 $\beta\ (>0)$는 상수들이다. Vasicek이자율모형 (7.1)에서는 상대적 변동성이 아닌 절대적 변동성이 $\beta$임을 유의하라.

Ito-Doeblin보조정리를 이용해서 확률미분방정식 (7.1)을 풀면, 다음과 같다.

$$
R(t)=e^{-bt}\left\{R(0)+\frac{a}{b}[e^{bt}-1]+\beta\int_0^t e^{bu}\,dW(u)\right\}
\tag{7.2}
$$

다음 식이 성립한다.

$$
E\left(\int_0^t e^{bu}\,dW(u)\right)=0
\tag{7.3}
$$

또한, Ito적분의 등거리성에 의해서, 다음 식들이 성립한다.

$$
E\left(\int_0^t e^{bu}\,dW(u)\right)^2=\int_0^t E(e^{2bu})\,du=\frac{1}{2b}[e^{2bt}-1]
\tag{7.4}
$$

식 (7.2)-식 (7.4)에 의해서, 다음 식들이 성립한다.

$$
E(R(t))=e^{-bt}\left\{R(0)+\frac{a}{b}[e^{bt}-1]\right\}
\tag{7.5}
$$

$$
\operatorname{Var}(R(t))=\frac{\beta^2}{2b}[1-e^{-2bt}]
\tag{7.6}
$$

식 (7.2)에서 알 수 있듯이, 현물이자율 $R(t)$는 정규분포를 따른다.

이 정규분포성에서 알 수 있듯이, 현물이자율 $R(t)$가 음수가 될 확률이 양(+)이다. 따라서, Vasicek이자율모형이 현물이자율의 동적특성을 나타낸다고 가정하는 것은 비현실적이다. 또한, Chan & Karolyi & Longstaff & Sanders (1992)는 실증분석을 통해서 현물이자율 $R(t)$의 (절대적) 변동성이 Vasicek이자율모형에서 가정하는 것처럼 상수가 아닌 $R(t)$의 증가함수임을 보였다. 그러나, 이러한 단점들이 있음에도 불구하고, Vasicek이자율모형은 아주 간단하기 때문에 현물이자율과정을 나타내는 모형으로 자주 이용된다.

이자율위험의 시장가치 $\lambda$가 상수라고 가정하고, 다음 확률변수를 정의하자.

$$
W^Q(u)\doteq W(u)+\lambda u,\quad (u\ge 0)
\tag{7.7}
$$

여기서 $\{W^Q(t)\}$는 위험중립확률측도 $Q$ 하에서 Brown운동이다. 식 (7.7)을 식 (7.1)에 대입하면, Vasicek이자율모형이 다음 확률미분방정식을 얻는다.

$$
dR(u)=[a-bR(u)]\,du+\beta[dW^Q(u)-\lambda\,du]
\tag{7.8}
$$

다음 상수를 정의하자.

$$
\widetilde{R}\doteq\frac{1}{b}[a-\beta\lambda]
\tag{7.9}
$$

식 (7.8)과 식 (7.9)에서 알 수 있듯이, Vasicek이자율모형은 다음 확률미분방정식을 만족한다.

$$
dR(u)=b[\widetilde{R}-R(u)]\,du+\beta\,dW^Q(u)
\tag{7.10}
$$

즉, 현물이자율 $R(u)$는 위험중립확률측도 $Q$ 하에서도 Ornstein-Uhlenbeck과정을 따른다.

식 (7.10)에서 알 수 있듯이, 현물이자율과정 $\{R(u)\}$의 동적특성을 위험중립확률측도 $Q$ 하에서 Brown운동 $\{W^Q(u)\}$를 이용한 확률미분방정식으로 나타내면, 이 확률미분방정식의 추세계수는 0이 아니다. 또한, 식 (7.1)과 식 (7.10)에서 알 수 있듯이, $a/b$와 $\widetilde{R}$는 각각 진짜확률측도 $P$와 위험중립확률측도 $Q$ 하에서 현물이자율과정 $\{R(u)\}$의 평균회귀수준(mean-reverting level)이다. 모수 $\beta$는 양수이다. 따라서, 식 (7.9)에서 알 수 있듯이, 진짜확률측도 $P$ 하에서 평균회귀수준은 위험중립확률측도 $Q$ 하에서 평균회귀수준보다 작다. 즉, 다음 식이 성립한다.

$$
\widetilde{R}<\frac{a}{b}
\tag{7.11}
$$

(예제 7.1) 식 (7.10)의 Vasicek이자율모형에서 모수들이 다음과 같다고 하자.

$$
\widetilde{R}=0.07,\quad b=0.21,\quad\beta=0.06
\tag{1}
$$

즉, 다음 확률미분방정식을 살펴보자.

$$
dR(u)=0.21[0.07-R(u)]\,du+0.06\,dW^Q(u)
\tag{2}
$$

그림 7.1에 위험중립확률측도 $Q$ 하에서 현물이자율과정 $\{R(u)\}$의 표본경로들이 그려져 있다. 그림 7.1을 그리기 위해서 다음 MATLAB프로그램 `VasicekSpot101.m`을 실행하라.

```matlab
% -------------------------------------------------------------------------
%       Filename: VasicekSpot101.m
%       Programmed by CBS
%--------------------------------------------------------------------------
clear all, close all
rng('default')
% Mt = NO of subintrvals of [t,T];
clear, clf
tau = 30; Mt = 500;
sqtau = sqrt(tau);
Deltat = tau/Mt;
sqDeltat = sqrt(Deltat);
ttTT = Deltat:Deltat:tau;
% make sample pathes
b = 0.21;
beta = 0.06;
tildeR = 0.07;
tildeRR = tildeR*ones(size(ttTT));
Rvec003 = 0.003*ones(1,Mt);
for tj=1:Mt-1
             zz = randn(1,1);
             Rvec003(tj+1) = Rvec003(tj) ...
                        + b*( tildeR - Rvec003(tj) )*Deltat + beta*sqDeltat*zz;
end
Rvec03 = 0.03*ones(1,Mt);
for tj=1:Mt-1
             zz = randn(1,1);
             Rvec03(tj+1) = Rvec03(tj) ...
                        + b*( tildeR - Rvec03(tj) )*Deltat + beta*sqDeltat*zz;
end
Rvec12 = 0.12*ones(1,Mt);
for tj=1:Mt-1
             zz = randn(1,1);
             Rvec12(tj+1) = Rvec12(tj) ...
                                + b*( tildeR - Rvec12(tj) )*Deltat + beta*sqDeltat*zz;
end
plot( ttTT, Rvec003,'r',ttTT, Rvec03,'k-.',ttTT, Rvec12,'b--', ...
        ttTT,tildeRR,'k:')
legend('R(0) = 0.003','R(0) = 0.03','R(0) = 0.12','location','NW')
text(-2, 0.073, '0.07')
title('\bf Vasicek Spot Rate','fontsize', 12)
ylabel('R(t)'), xlabel('t')
saveas(gcf,'VasicelSpot101.png')
% end of program
```

이 표본경로들의 초기시점 $t=1$에서 현물이자율들은 각각 $R(1)=0.003$, $R(1)=0.03$ 그리고 $R(1)=0.12$이다. ■

![세 초기 현물이자율에서 출발하는 Vasicek 과정의 표본경로](/assets/img/interest-rate-models/7-1/page45-vasicek-spot-paths.jpg)

[그림 7.1] Vasicek이자율과정의 표본경로

**출처** · 최병선, 《이자율 모형 I》, SIRFE Technical Report Series No. 1, 제7절 「Vasicek이자율모형」 중 7.1 「모형」, 인쇄본 35–38쪽(PDF 42–45쪽). [서울대학교 S-Space 공식 서지](https://s-space.snu.ac.kr/handle/10371/174877)

## 최신 이론·기술 보충

QuantLib 1.44(2026년 10월)의 `OrnsteinUhlenbeckProcess`는 식 (7.10)의 평균회귀속도 $b$, 평균회귀수준 $\widetilde{R}$, 변동성 $\beta$에 각각 대응하는 `speed`, `level`, `vol`을 받는다. 현재 금리가 $r$일 때 시간 간격 $\Delta$ 뒤의 조건부 평균은 $\widetilde{R}+(r-\widetilde{R})e^{-b\Delta}$이고, 조건부분산은 식 (7.6)과 같은 $\beta^2(1-e^{-2b\Delta})/(2b)$이다. 원문의 MATLAB 예제는 오일러–마루야마 갱신으로 경로를 근사한다. 이 조건부 평균과 분산으로 정규분포에서 다음 값을 뽑으면 같은 시간 간격에서 모형의 정확한 전이분포를 사용해 경로를 생성할 수 있다. [QuantLib 1.44 릴리스](https://github.com/lballabio/QuantLib/releases/tag/v1.44) · [조건부 평균 구현](https://github.com/lballabio/QuantLib/blob/v1.44/ql/processes/ornsteinuhlenbeckprocess.hpp#L83-L99) · [조건부분산 구현](https://github.com/lballabio/QuantLib/blob/v1.44/ql/processes/ornsteinuhlenbeckprocess.cpp#L34-L41)
