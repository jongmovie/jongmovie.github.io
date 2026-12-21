---
title: "7.3 행렬 C의 크기(Row by Column)가 블록 최대 크기인 1024보다 작은 경우"
date: 2026-12-21 11:18:04 +0900
categories: ["병렬 컴퓨팅 (CUDA)"]
course_title: "CUDA 병렬 컴퓨팅"
course_path: ["7.3 행렬 C의 크기(Row by Column)가 블록 최대 크기인 1024보다 작은 경우"]
tags: [CUDA, 행렬 곱셈, 스레드 블록, 부동소수점, 반올림, "C++"]
series_id: cuda-parallel-computing
series_index: 18
source_chapter: "7장. 행렬 곱셈"
source_section: "7.3 행렬 C의 크기(Row by Column)가 블록 최대 크기인 1024보다 작은 경우"
source_pdf_start: 39
source_pdf_end: 42
---

이 경우는 하나의 블록을 사용하여 인덱싱을 한다. 행렬 C와 크기가 동일한 2차원 스레드 레이아웃을 사용하기 때문에 각 스레드가 담당하는 C의 원소에 대한 인덱스는 스레드 번호를 사용하여 간단히 지정할 수 있다.

- `row = threadIdx.y`
- `col = threadIdx.x`

그리고 계산 결과를 메모리상의 C(row, col)에 저장하기 위해 인덱스를 구해보면 다음과 같다.

- `Index = row * (C의 COL_SIZE) + col`

행렬 A에 있는 row번째 행의 원소들과 행렬 B에 있는 col 번째 열의 원소들을 차례대로 방문해야 한다. 각 행렬의 원소에 접근하기 위한 인덱싱은 다음과 같다.

- `A(row, offset) = row * (A의 COL_SIZE) + offset`
- `B(offset, col) = col + offset * (B의 COL_SIZE)`

여기서 주의해야 할 것은 Block을 행렬과 같은 2차원으로 만들 때 SIZE_N이 열의 크기이므로 x차원으로 SIZE_M이 행의 크기이므로 y차원으로 입력해야 한다.

```cpp
#define SIZE_M (64)
#define SIZE_N (16)
#define SIZE_K (32)

bool compareMatrix(float* _Ccpu, float* _Cgpu, int _size)
{
    bool isMatched = true;
    for (int i = 0; i < _size; i++)
    {
        if (_Ccpu[i] != _Cgpu[i]) {
            cout << "[" << i << "] not matched! (" << _Ccpu[i] << ", " << _Cgpu[i] << ")" << endl;
            isMatched = false;
        }
    }
    if (isMatched)
        printf("Results are matched!\n");
    else
        printf("Results are not matched!\n");
    return isMatched;
}

__global__ void Matrix_multiplication_kernel(float* A, float* B, float* C, int m, int n, int k)
{
    int row = threadIdx.y;
    int col = threadIdx.x;
    int index = row * n + col;

    C[index] = 0;
    for (int offset = 0; offset < k; offset++) {C[index] += A[row * k + offset] * B[col + offset * n];}
}

int main()
{
    int m, n, k;
    m = SIZE_M; n = SIZE_N; k = SIZE_K;

    int sizeA = m * k; int sizeB = k * n; int sizeC = m * n;

    float* A = NULL; float* B = NULL; float* Ccpu = NULL; float* Cgpu = NULL;
    A = new float[sizeA]; B = new float[sizeB]; Ccpu = new float[sizeC]; Cgpu = new float[sizeC];

    for (int i = 0; i < sizeA; i++) A[i] = ((rand() % 10) + ((rand() % 100) / 100.0));
    for (int i = 0; i < sizeB; i++) B[i] = ((rand() % 10) + ((rand() % 100) / 100.0));

    /* CPU에서 행렬 곱하는 방법 */
    for (int row = 0; row < m; row++)
    {
        for (int col = 0; col < n; col++)
        {
            int cIndex = row * n + col;
            Ccpu[cIndex] = 0;
            for (int i = 0; i < k; i++) Ccpu[cIndex] += (A[row * k + i] * B[i * n + col]);
        }
    }

    float* d_A; float* d_B; float* d_C;
    cudaMalloc(&d_A, sizeof(float) * sizeA);
    cudaMalloc(&d_B, sizeof(float) * sizeB);
    cudaMalloc(&d_C, sizeof(float) * sizeC);

    cudaMemcpy(d_A, A, sizeof(float) * sizeA, cudaMemcpyHostToDevice);
    cudaMemcpy(d_B, B, sizeof(float) * sizeB, cudaMemcpyHostToDevice);

    dim3 dimGrid(1, 1, 1);
    dim3 dimBlock(SIZE_N, SIZE_M, 1);

    Matrix_multiplication_kernel<<<dimGrid, dimBlock>>>(d_A, d_B, d_C, m, n, k);

    cudaMemcpy(Cgpu, d_C, sizeof(float) * sizeC, cudaMemcpyDeviceToHost);

    compareMatrix(Ccpu, Cgpu,sizeC);

    // GPU free
    cudaFree(d_A); cudaFree(d_B); cudaFree(d_C);

    // CPU free
    delete[] A; delete[] B; delete[] Ccpu; delete[] Cgpu;

    return 0;
}
```

![원문의 CPU·GPU 행렬 곱 결과가 일치하지 않은 실행 화면](/assets/img/cuda-parallel-computing/7-3/page41-matrix-mismatch.png)

실행해보면 CPU 알고리즘과 GPU 알고리즘의 결과가 다른 것을 알 수 있다. 우리가 작성하는 CUDA 프로그램에 버그가 있는 것이 아니라, 부동소수점 표현법이 가지는 정밀도의 한계에서 발생하는 오류다. 계산 과정 중 소수점 아주 작은 수처럼 유효숫자의 범위를 벗어나는 경우 유효숫자 범위로 수를 맞추는 과정을 거치게 된다. 라운딩 방법으로는 올림, 내림, 반올림, 버림 등의 전략이 있으며 이는 하드웨어마다 다를 수 있다. 이러한 오차가 누적됨에 따라 앞서 살펴본 CUDA 기반 행렬 곱셈 프로그램의 실행 결과와 같이 CPU가 계산한 값과 GPU가 계산한 값 사이에 차이가 발생할 수 있다. 이러한 부동소수점 연산 정밀도 문제를 해소할 수 있는 방법은 다음과 같다.

① 허용 가능한 오차 범위를 설정하는 것이다. 예를 들어 float의 유효 숫자는 일반적으로 소수점 여섯째 자리라는 점을 이용하여 compareMatrix() 함수에서 두 수의 차이가 1e-5보다 작은 경우 같은 숫자로 인정하는 방법이다. 하지만 연산 과정이 복잡하면 오차가 계속 누적될 수 있으며 우리가 설정한 오차 범위보다 크게 벌어지는 경우가 발생할 수 있기 때문에 근본적인 해결 방법은 아니다.

② 정밀도가 더 높은 자료형을 사용하는 것이다. 예를 들어 float 대신 double을 사용하면 더 높은 계산 정밀도를 확보할 수 있다. 하지만 이 경우도 유효 숫자를 벗어난다면 서로 다른 두 연산 장치가 계산한 값에 차이가 발생할 수 있다. 따라서 앞서 설명한 오차 범위를 줄이는 첫 번째 방법과 함께 사용하는 것이 좋다.

③ 숫자 라운딩 전략을 직접 지정하는 것이다. CUDA는 사용자가 라운딩 전략을 직접 지정할 수 있는 API를 제공한다. 라운딩과 관련된 API는 다음과 같다.

![float와 double의 덧셈, 곱셈, FMA, 역수, 나눗셈, 제곱근 및 반올림 모드 API 표](/assets/img/cuda-parallel-computing/7-3/page41-rounding-apis.jpg)

‘__’ 다음에 오는 ‘f’와 ‘d’는 각각 float과 double을 의미하며, ‘_’ 앞의 문자열은 연산자를 의미한다. 그리고 뒤에 붙는 rn(반올림), rz(0에 가까운 방향으로 올림/내림), ru(올림), rd(내림)는 각각 라운딩 방법을 의미한다.

이번에는 ③번 방법을 이용해 kernel 함수를 수정한 결과이다.

```cpp
__global__ void Matrix_multiplication_kernel(float* A, float* B, float* C, int m, int n, int k)
{
    int row = threadIdx.y;
    int col = threadIdx.x;
    int index = row * n + col;

    C[index] = 0;
    for (int offset = 0; offset < k; offset++) {C[index] += __fmul_rn(A[row * k + offset], B[col + offset * n]);}
}
```

![원문의 수정 커널에서 CPU·GPU 계산 결과가 일치한 실행 화면](/assets/img/cuda-parallel-computing/7-3/page42-matrix-match.png)

**출처** · 《3장(수정본).pdf》, 「7장. 행렬 곱셈」 중 「7.3 행렬 C의 크기(Row by Column)가 블록 최대 크기인 1024보다 작은 경우」, PDF 39–42쪽의 7.4절 직전까지.

## 최신 이론·기술 보충

CUDA Programming Guide 13.5에 따르면 FMA는 곱셈과 덧셈을 한 번에 반올림한다. 곱셈과 덧셈을 따로 수행하면 두 단계에서 각각 반올림하므로 내적의 결과가 달라질 수 있다. 본문의 `__fmul_rn`은 곱셈을 가장 가까운 값으로 반올림하고, CUDA Math API는 이 곱셈을 덧셈과 하나의 FMA 명령으로 합치지 않는다고 명시한다. 수정 예제에서 CPU와 GPU가 같은 값을 낸 화면은 이 연산 순서의 차이가 결과에 영향을 줄 수 있음을 보여 준다. [NVIDIA CUDA Programming Guide 13.5, Fused Multiply-Add](https://docs.nvidia.com/cuda/cuda-programming-guide/05-appendices/mathematical-functions.html#fused-multiply-add-fma) · [NVIDIA CUDA Math API 13.5, __fmul_rn](https://docs.nvidia.com/cuda/cuda-math-api/cuda_math_api/group__CUDA__MATH__INTRINSIC__SINGLE.html#group__cuda__math__intrinsic__single_1ga4b9d2d5cb295c1442b00e6eff5248b97)
