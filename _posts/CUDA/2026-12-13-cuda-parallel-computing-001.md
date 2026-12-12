---
title: "CUDA 병렬 컴퓨팅 01 | 호스트와 디바이스 사이의 데이터 흐름"
date: 2026-12-13 00:54:00 +0900
categories: ["CUDA 병렬 컴퓨팅"]
tags: [CUDA, 호스트와 디바이스, 커널, Python]
math: true
series_id: cuda-parallel-computing
series_index: 1
source_chapter: "3장 CUDA 프로그램의 기본 흐름"
source_section: "3.1 CUDA 프로그램의 구조 및 흐름"
source_pdf_start: 1
source_pdf_end: 1
---

벡터의 합을 GPU에서 계산하려면 먼저 두 입력 벡터를 GPU가 읽을 수 있는 위치에 준비해야 한다. 결과를 CPU에서 사용하려면 계산이 끝난 뒤 다시 읽어 와야 한다. 이 글에서는 메모리 복사와 커널 실행이 어떤 순서로 이어지는지 길이가 1,000인 두 벡터를 더하면서 살펴본다.

## 호스트 코드와 디바이스 코드

CPU에서 실행되는 호스트 코드는 입력을 만들고 메모리를 준비하고 커널을 호출한다. 커널은 GPU의 여러 스레드에서 실행되는 함수이다. 여기서는 호스트 메모리와 디바이스 메모리 사이에 데이터를 명시적으로 복사하는 방식을 사용한다.

1. **입력을 보낸다.** 호스트 배열 $a,b$를 각각 디바이스 배열로 복사하고 결과를 쓸 디바이스 배열을 준비한다.
2. **커널을 실행한다.** 각 스레드는 자신이 맡은 인덱스 $i$에 대해 $c_i=a_i+b_i$를 계산해 디바이스에 기록한다.
3. **결과를 가져온다.** 디바이스의 결과 배열을 호스트로 복사한 뒤 CPU에서 계산한 값과 비교한다.

원소가 서로 독립적이므로 스레드끼리 중간 결과를 기다릴 필요가 없다. 한 원소에 하나의 스레드를 배정하는 이유이다.

## 배열 인덱스 계산

블록당 스레드 수를 $L$, 블록 번호를 $b$, 블록 안의 스레드 번호를 $\ell$이라 하자. 블록 $b$ 앞에는 각각 $L$개씩, 총 $bL$개의 스레드가 있다. 따라서 전체 배열에서 담당하는 인덱스는

$$
i=bL+\ell,\qquad 0\le \ell<L
$$

로 계산한다. 반대로 임의의 인덱스 $i$를 $L$로 나누면 몫 $b$와 나머지 $\ell$이 유일하게 정해지므로, 유효한 원소마다 담당 스레드가 하나씩 있다.

길이 $N$인 배열을 모두 처리하려면 $G=\lceil N/L\rceil$개의 블록이 필요하다. $N=1000$, $L=128$이면 $G=8$이고 전체 스레드는 1,024개이다. 배열 인덱스는 0부터 999까지이므로, 인덱스가 1,000 이상인 24개 스레드는 메모리를 읽거나 쓰지 않고 종료해야 한다.

## Python으로 실행하기

Python에서는 Numba의 CUDA API로 동일한 데이터 흐름을 작성할 수 있다. NVIDIA GPU와 호환 CUDA 드라이버·툴킷이 있는 환경에서 일반 실행을 사용한다. GPU가 없는 환경에서는 `NUMBA_ENABLE_CUDASIM=1`로 인덱스와 결과를 검산할 수 있다. 시뮬레이터 실행 시간은 GPU 성능을 측정하는 데 사용하지 않는다.

```bash
python -m pip install "numba==0.68.1" numpy
NUMBA_ENABLE_CUDASIM=1 python vector_add.py
```

```python
import numpy as np
from numba import cuda


@cuda.jit
def add_vectors(device_a, device_b, device_result):
    i = cuda.grid(1)
    if i < device_result.size:
        device_result[i] = device_a[i] + device_b[i]


def main():
    n = 1_000
    threads_per_block = 128
    blocks = (n + threads_per_block - 1) // threads_per_block

    a = np.arange(n, dtype=np.float32)
    b = 2 * a + 1

    device_a = cuda.to_device(a)
    device_b = cuda.to_device(b)
    device_result = cuda.device_array_like(a)

    add_vectors[blocks, threads_per_block](device_a, device_b, device_result)
    result = device_result.copy_to_host()
    np.testing.assert_array_equal(result, a + b)

    print(f"블록 수 = {blocks}, 실행 스레드 수 = {blocks * threads_per_block}")
    print(f"첫 원소 = {result[0]:.0f}, 마지막 원소 = {result[-1]:.0f}")


if __name__ == "__main__":
    main()
```

```text
블록 수 = 8, 실행 스레드 수 = 1024
첫 원소 = 1, 마지막 원소 = 2998
```

`cuda.grid(1)`은 1차원 실행에서 위의 $bL+\ell$을 계산한다. 기본 스트림에서 결과를 호스트로 복사하는 호출은 복사가 완료된 배열을 반환한다. 이 예제에서는 CPU 측 검산을 위해 마지막에 한 번만 복사한다. 후속 커널도 이 배열을 사용한다면 결과를 디바이스에 둔 채 다음 커널에 넘길 수 있다.

**자료 범위** · 《3장(수정본)》 PDF 1쪽, 3.1 「CUDA 프로그램의 구조 및 흐름」. 벡터 합과 Python 코드는 데이터 흐름을 확인하기 위한 예제이다.
