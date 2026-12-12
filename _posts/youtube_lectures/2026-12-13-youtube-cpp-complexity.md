---
title: "C++ 고급 알고리즘 | 시간복잡도와 공간복잡도"
date: 2026-12-13 01:39:00 +0900
categories: ["C++"]
course_title: "C++ 고급 알고리즘/자료구조"
tags: ["유튜브 강의","C++","시간복잡도","공간복잡도"]
math: true
series_id: youtube-lecture-notes
series_index: 3
source_channel: "얌얌코딩 (게임 개발)"
source_playlist_id: "PLWKwcHKTXy5SDbr6YuHIXpXeoybLCwX1e"
source_video_id: "X-pZhNDLayg"
source_video_url: "https://www.youtube.com/watch?v=X-pZhNDLayg"
---

이 강의는 알고리즘이 수행하는 연산량과 사용하는 메모리를 비교하는 방법을 다룬다. 배열 탐색을 예로 들고, 후반에는 자료형 크기와 구조체 정렬이 실제 메모리 사용량에 주는 영향을 살펴본다. [원본 영상](https://www.youtube.com/watch?v=X-pZhNDLayg) · [C++ 고급 알고리즘/자료구조](https://www.youtube.com/playlist?list=PLWKwcHKTXy5SDbr6YuHIXpXeoybLCwX1e)

## 입력 크기가 커질 때 비교 횟수

원소 $n$개를 앞에서부터 하나씩 확인하면, 값이 맨 뒤에 있거나 배열에 없을 때 최대 $n$개를 검사한다. 최악의 경우 시간복잡도는 $O(n)$이다. 정렬된 배열에서는 중간값과 비교해 찾을 범위를 절반으로 줄일 수 있다. $k$번 줄인 뒤 후보 수는 대략 $n/2^k$이므로, 하나까지 줄이는 데 필요한 횟수는 $\log_2 n$에 비례한다. 따라서 이진 탐색의 최악 시간복잡도는 $O(\log n)$이다.

정렬이 되어 있지 않으면 이진 탐색의 전제가 성립하지 않는다. 탐색 한 번을 위해 새로 정렬한다면 탐색 시간에 정렬 비용을 함께 고려해야 한다. Big-O는 입력 크기에 따른 증가율을 나타내므로, 작은 배열에서 실제로 걸리는 시간은 호출 비용이나 데이터 접근 방식에도 영향을 받는다.

## 보조 공간과 객체 크기

아래 두 탐색은 배열을 참조로 받아 복사하지 않는다. 반복형 이진 탐색은 탐색 범위를 가리키는 두 인덱스만 유지하므로 보조 공간은 $O(1)$이다. 이 값은 입력 배열이 차지하는 공간과 구분한다.

실제 메모리 크기를 볼 때는 `sizeof`로 객체 크기를 확인한다. 구조체의 크기는 멤버 크기의 합보다 클 수 있다. 멤버와 구조체 전체가 요구하는 정렬을 위해 패딩이 생기기 때문이다.

## 검사 횟수 비교

다음 C++ 코드는 강의의 탐색 비교를 재현하기 위한 예제이다. 루프 한 번에서 중간 원소를 한 번 검사한 것으로 센다.

```cpp
#include <cstddef>
#include <iostream>
#include <vector>

int main() {
    const std::vector<int> values{1, 2, 3, 4, 5, 6, 7, 8};
    const int target = 8;

    int linear_checks = 0;
    for (int value : values) {
        ++linear_checks;
        if (value == target) break;
    }

    std::size_t left = 0, right = values.size();
    int binary_checks = 0;
    while (left < right) {
        const auto mid = left + (right - left) / 2;
        ++binary_checks;
        if (values[mid] == target) break;
        if (values[mid] < target) left = mid + 1;
        else right = mid;
    }

    std::cout << "선형 탐색: " << linear_checks << '\n'
              << "이진 탐색: " << binary_checks << '\n';
}
```

이 입력에서 선형 탐색은 8개, 이진 탐색은 3개의 원소를 검사한다. 이진 탐색이 확인하는 값은 5, 7, 8이다.

- 복잡도와 Big-O [4:06](https://www.youtube.com/watch?v=X-pZhNDLayg&t=246s)
- 로그 시간과 구간 축소 [28:26](https://www.youtube.com/watch?v=X-pZhNDLayg&t=1706s)
- 공간 사용과 정렬·패딩 [36:32](https://www.youtube.com/watch?v=X-pZhNDLayg&t=2192s), [1:04:58](https://www.youtube.com/watch?v=X-pZhNDLayg&t=3898s)
