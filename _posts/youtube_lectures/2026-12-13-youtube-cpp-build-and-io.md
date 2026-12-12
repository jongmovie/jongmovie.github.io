---
title: "C++ 초급 | 표준 입출력과 Makefile로 빌드하기"
date: 2026-12-13 01:39:00 +0900
categories: ["C++"]
course_title: "You Can C++ (Basic)"
tags: ["유튜브 강의","C++","Makefile","표준 입출력"]
math: false
series_id: youtube-lecture-notes
series_index: 2
source_channel: "김진휘"
source_playlist_id: "PLXTCrLP134b71o73YJVaYSrL2OQSYJlX-"
source_video_id: "nGfmwtkksm8"
source_video_url: "https://www.youtube.com/watch?v=nGfmwtkksm8"
---

C++ 첫 프로그램을 작성할 때는 소스 코드를 저장하는 단계, 컴파일하는 단계, 생성된 실행 파일을 실행하는 단계를 구분해야 한다. 이 강의는 리눅스 터미널에서 `std::cout`으로 출력을 확인한 뒤, 반복했던 빌드 명령을 Makefile과 셸 스크립트로 옮긴다. 마지막에는 `std::cin`으로 입력을 받는다. [원본 영상](https://www.youtube.com/watch?v=nGfmwtkksm8) · [You Can C++ (Basic)](https://www.youtube.com/playlist?list=PLXTCrLP134b71o73YJVaYSrL2OQSYJlX-)

## 소스와 실행 파일

`g++ -std=c++17 main.cpp -o demo`를 실행하면 `main.cpp`가 빌드되어 `demo`라는 실행 파일이 만들어진다. `./demo`로 현재 디렉터리에 있는 실행 파일을 실행한다. 소스만 수정한 상태에서 이전 실행 파일을 다시 실행하면 바뀌기 전 동작을 보게 된다.

## Makefile에 적는 정보

규칙의 첫 줄은 `대상: 의존 파일` 형태이다. `demo: main.cpp`는 `main.cpp`가 바뀌거나 `demo`가 없을 때 아래 명령을 다시 실행한다는 뜻이다. 명령 줄의 첫 글자는 탭이다. 빌드가 성공한 경우에 이어 실행하도록 셸에서는 `make && ./demo`를 쓸 수 있다.

## 실행 예제

아래 예제는 강의의 빌드·실행 흐름과 표준 입출력을 짧게 재현한다. `main.cpp`와 `Makefile`을 같은 폴더에 둔다.

```cpp
#include <iostream>

int main() {
    int number = 0;
    if (!(std::cin >> number)) {
        std::cerr << "정수를 입력하세요.\n";
        return 1;
    }
    std::cout << "입력한 수: " << number << '\n';
}
```

```makefile
demo: main.cpp
	$(CXX) -std=c++17 -Wall -Wextra main.cpp -o demo
```

```bash
make && ./demo
```

정수 `7`을 입력하면 `입력한 수: 7`이 출력된다. 강의 설명에 있는 정정처럼 `std::cin.clear()`는 스트림의 상태 플래그를 초기화한다. 잘못 읽힌 문자를 버리고 재입력까지 받으려면 `ignore()` 등으로 남은 입력을 따로 처리해야 한다. 위 예제는 입력 실패를 감지해 종료하는 방식으로 처리한다.

- 표준 출력과 첫 프로그램 [5:14](https://www.youtube.com/watch?v=nGfmwtkksm8&t=314s)
- 컴파일과 실행 [8:32](https://www.youtube.com/watch?v=nGfmwtkksm8&t=512s)
- Makefile과 셸 스크립트 [15:08](https://www.youtube.com/watch?v=nGfmwtkksm8&t=908s), [23:46](https://www.youtube.com/watch?v=nGfmwtkksm8&t=1426s)
- 표준 입력 [32:28](https://www.youtube.com/watch?v=nGfmwtkksm8&t=1948s)
