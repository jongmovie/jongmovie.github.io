---
title: "7.4 행렬 C의 크기(Row by Column)가 블록 최대 크기인 1024보다 큰 경우"
date: 2026-12-22 11:14:37 +0900
categories: ["병렬 컴퓨팅 (CUDA)"]
course_title: "CUDA 병렬 컴퓨팅"
course_path: ["7.4 행렬 C의 크기(Row by Column)가 블록 최대 크기인 1024보다 큰 경우"]
tags: [CUDA, 행렬 곱셈, 스레드 블록, 그리드, CUDA 이벤트, "C++"]
series_id: cuda-parallel-computing
series_index: 19
source_chapter: "7장. 행렬 곱셈"
source_section: "7.4 행렬 C의 크기(Row by Column)가 블록 최대 크기인 1024보다 큰 경우"
source_pdf_start: 42
source_pdf_end: 44
---

행렬 C가 커지기는 했지만 스레드 레이아웃과 행렬 C가 같은 크기를 가진다는 점은 동일하다. 따라서 스레드의 x-차원과 y-차원 번호를 이용해서 행렬 C의 각원소를 지정할 수 있다. 하지만 블록을 하나만 사용할 때는 블록 내 스레드 번호를 사용하면 되는 것과 달리, 여러 개의 블록을 사용하는 경우 스레드의 전역 번호를 사용해야 한다는 차이점이 있다.

- `row = (blockDim.y * blockIdx.y) + threadIdx.y`
- `col = (blockDim.x * blockIdx.x) + threadIdx.x`

커널 수행 시 사용할 블록의 크기를 결정하는 것이 스레드 레이아웃 설정을 위해 첫 번째로 해야 할 일이다. 현재 구현에서는 2차원 스레드 레이아웃을 사용하므로 스레드 블록 또한 2차원 형태로 설정해야 하며, 그 크기는 블록의 최대 크기인 1024 내에서 자유롭게 설정할 수 있다. 본 구현에서는 각 축의 길이가 32인 블록을 사용해본다. 한 축의 길이가 32이고 2차원 블록이므로 한 블록의 크기는 1024이다.

스레드 블록의 크기를 결정했다면 그리드의 크기를 계산해야 한다. 2차원 레이아웃을 사용하고 있으므로 각 축에 따라 스레드 블록이 몇 개 들어갈지를 계산하여 그리드의 크기를 결정할 수 있다. 현재 스레드 레이아웃에서 x-차원이 열과 매칭되며 행렬 C의 열의 개수가 n이므로, x-차원으로는 (n/BLOCK_SIZE)개의 스레드 블록이 필요하다. 같은 방법으로 y-차원이 행과 매칭되며 행렬 C의 행의 개수가 m이므로, y-차원으로는 (m/BLOCK_SIZE)개의 스레드 블록이 필요하다.

그리드의 크기를 결정할 때 한 가지 더 고려해야 할 점은 행렬 C의 행 또는 열의 개수가 BLOCK_SIZE로 나누어 떨어지지 않는 경우다. 나누어 떨어지지 않는 경우 소수 부분을 내림처리 하면 그 부분은 원소들을 담당할 스레드가 생성되지 않기에 해당 부분은 값이 계산되지 않는 문제가 발생한다. 그러므로 실수 값을 올림 처리해야 한다. 이경우 연산에서 누락되는 부분이 없지만 행렬을 벗어나는 영역까지 연산을 위해 접근하려 하는 문제가 발생한다. 따라서 커널이 행렬을 벗어난 영역에 대한 연산을 수행하지 않도록 예외 처리를 추가해야 한다. 위 내용을 반영하여 최종적으로 A = (1024 by 1024), B= (1024 by 2048), C =(1024 by 2048)인 대규모 사이즈 행렬 곱하기 코드를 구현하면 다음과 같다.

```cpp
using namespace std;
using namespace chrono;

#define SIZE_M (1024)
#define SIZE_N (2048)
#define SIZE_K (1024)
#define BLOCK_SIZE (32)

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
    int row = (blockDim.y * blockIdx.y) + threadIdx.y;
    int col = (blockDim.x * blockIdx.x) + threadIdx.x;
    int index = row * n + col;
    if (row >= m || col >= n) return;

    float sum = 0.0;
    for (int offset = 0; offset < k; offset++) { sum += __fmul_rn(A[row * k + offset], B[col + offset * n]); }
    C[index] = sum;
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
    auto start1 = high_resolution_clock::now();
    for (int row = 0; row < m; row++)
    {
        for (int col = 0; col < n; col++)
        {
            int cIndex = row * n + col;
            Ccpu[cIndex] = 0;
            for (int i = 0; i < k; i++) Ccpu[cIndex] += (A[row * k + i] * B[i * n + col]);
        }
    }
    auto end1 = high_resolution_clock::now();
    auto duration1 = duration_cast<microseconds>(end1 - start1);
    cout << "CPU algorithm: " << duration1.count() / (float)1000 << " ms" << endl;

    float* d_A; float* d_B; float* d_C;

    /* CUDA Event 생성 */

    cudaEvent_t e0, e1;
    cudaEventCreate(&e0);
    cudaEventCreate(&e1);

    /* CUDA 메모리 할당 */

    cudaMalloc(&d_A, sizeof(float) * sizeA);
    cudaMalloc(&d_B, sizeof(float) * sizeB);
    cudaMalloc(&d_C, sizeof(float) * sizeC);

    /* Host -> Device 복사 */

    cudaEventRecord(e0);

    cudaMemcpy(d_A, A, sizeof(float) * sizeA, cudaMemcpyHostToDevice);
    cudaMemcpy(d_B, B, sizeof(float) * sizeB, cudaMemcpyHostToDevice);

    cudaEventRecord(e1);
    cudaEventSynchronize(e1);
    float h2d_ms;
    cudaEventElapsedTime(&h2d_ms, e0, e1);
    std::cout << "Host -> Device 복사 = " << h2d_ms << " ms\n";

    /* Kernel 함수 계산 */

    cudaEventRecord(e0);

    dim3 dimGrid(ceil((float)SIZE_N / BLOCK_SIZE), ceil((float)SIZE_M / BLOCK_SIZE), 1);
    dim3 dimBlock(BLOCK_SIZE, BLOCK_SIZE, 1);
    Matrix_multiplication_kernel<<<dimGrid, dimBlock>>>(d_A, d_B, d_C, m, n, k);

    cudaEventRecord(e1);
    cudaEventSynchronize(e1);
    float kernel_ms;
    cudaEventElapsedTime(&kernel_ms, e0, e1);
    std::cout << "Kernel time = " << kernel_ms << " ms\n";

    /* 에러 체크 */

    cudaError_t err = cudaGetLastError();
    if (err != cudaSuccess) printf("Kernel launch error: %s\n", cudaGetErrorString(err));
    cudaDeviceSynchronize();

    /* Device -> Host 복사 */

    cudaEventRecord(e0);

    cudaMemcpy(Cgpu, d_C, sizeof(float) * sizeC, cudaMemcpyDeviceToHost);

    cudaEventRecord(e1);
    cudaEventSynchronize(e1);
    float d2h_ms;
    cudaEventElapsedTime(&d2h_ms, e0, e1);
    std::cout << "Device -> Host 복사 = " << d2h_ms << " ms\n";

    /* 결과 비교 */
    compareMatrix(Ccpu, Cgpu, sizeC);

    /* CUDA 메모리 해제 */
    cudaFree(d_A);  cudaFree(d_B); cudaFree(d_C);
    cudaEventDestroy(e0); cudaEventDestroy(e1);

    // CPU free
    delete[] A; delete[] B; delete[] Ccpu; delete[] Cgpu;

    return 0;
}
```

![CPU 연산, 호스트와 디바이스 간 복사, 커널 실행 시간 및 결과 비교를 보여 주는 원문 실행 화면](/assets/img/cuda-parallel-computing/7-4/page44-matrix-output.png)

앞서 실습해보았던 벡터 합이나 행렬합 프로그램의 경우 커널 수행시간 자체는 CPU 알고리즘보다 빨랐으나 Host 와 Device 사이의 데이터 전송 시간의 비중이 커서 총 수행 시간은 CUDA 알고리즘이 CPU 알고리즘보다 오히려 느렸다. 이는 벡터 및 행렬 덧셈의 경우, 각 원소마다 한번의 덧셈 연산만 하는 등 연산 양이 매우 적고 단순하기 때문이었다. 반면 행렬 곱셈의 경우, 각 원소가 연산 과정에서 여러 번 사용되며 많은 수의 곱셈과 덧셈을 수행하는 등 연산 복잡도가 높다. 따라서 데이터 전송에 소요된 시간과 그 비중 또한 매우 작다. 그리고 커널 연산 속도 또한 앞선 예제들보다 CPU 대비 높은 성능 향상 폭을 보여주는 것을 알 수 있다.

**출처** · 《3장(수정본).pdf》, 「7장. 행렬 곱셈」 중 「7.4 행렬 C의 크기(Row by Column)가 블록 최대 크기인 1024보다 큰 경우」, PDF 42–44쪽.

## 최신 이론·기술 보충

NVIDIA의 CUDA C++ Best Practices Guide 13.5에 따르면, CUDA 이벤트의 타임스탬프는 디바이스가 스트림에서 해당 이벤트에 도달했을 때 기록된다. 원문의 코드처럼 종료 이벤트를 기다린 뒤 `cudaEventElapsedTime`을 호출하면 시작 이벤트와 종료 이벤트 사이의 시간을 밀리초로 얻을 수 있다. 원문은 이 방법으로 입력 복사, 커널 실행, 결과 복사를 각각 측정한다. 응용 프로그램에서 행렬 곱셈을 호출해 결과를 받기까지의 지연이 중요하다면, 세 구간의 시간과 함께 필요한 초기화 및 메모리 할당을 포함한 경과 시간도 호스트에서 측정하면 각 단계가 전체 지연에 얼마나 기여하는지 확인할 수 있다. [NVIDIA CUDA C++ Best Practices Guide 13.5, Timing](https://docs.nvidia.com/cuda/cuda-c-best-practices-guide/index.html#timing)
