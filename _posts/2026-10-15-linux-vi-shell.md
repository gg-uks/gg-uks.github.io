---
title: "02. VI 편집기와 셸 사용법"
date: 2026-10-15 00:00:00 +0900
categories: [Linux]
tags: [vim, bash]
study_order: 20
---

## VI 편집기
명령 모드와 입력 모드를 구분하는 것부터 익혔다.

| 명령 | 의미 |
|---|---|
| i / Esc | 입력 모드 진입 / 명령 모드 복귀 |
| :w / :wq / :q! | 저장 / 저장 후 종료 / 변경 무시 종료 |
| :set nu / :set nonu | 줄 번호 표시 / 해제 |
| :100 | 100번째 줄 이동 |
| gg / G | 첫 줄 / 마지막 줄 |
| dd / yy / p | 줄 삭제 / 복사 / 붙여넣기 |
| 3yy | 3줄 복사 |
| u | 실행 취소 |
| /word / ?word | 아래 / 위로 검색 |
| :10,20w copy.txt | 10~20줄을 별도 파일로 저장 |

~~~vim
:%s/tcp/korea/g
:%s/tcp/korea/gc
:set ignorecase
~~~

g는 한 줄의 모든 일치 항목, c는 변경 전 확인이다. :%s는 전체 줄을 대상으로 한다. :sh로 잠시 셸에 나갔다 exit로 돌아올 수도 있다.

## 경로와 셸
/는 루트, .은 현재 디렉터리, ..은 상위, ~는 홈을 뜻한다.

~~~bash
pwd
ls -al
echo "$SHELL"
getent passwd "$(whoami)"
chsh -s /bin/sh
~~~

원본 실습에서는 계정 생성 후 기본 로그인 셸을 bash에서 sh로 바꾸고 다시 bash로 복구하며 /etc/passwd의 마지막 필드를 확인했다. 셸 변경은 허용된 셸 및 권한을 확인한 후 수행한다.

기록 출처: VI 편집기 필기.
