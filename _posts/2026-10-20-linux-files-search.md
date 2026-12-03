---
title: "03. 파일 관리, inode, 링크와 검색"
date: 2026-10-20 00:00:00 +0900
categories: [Linux]
tags: [filesystem, grep, find]
study_order: 30
---

## 파일과 경로

| 명령 | 사용 목적 |
|---|---|
| file | 파일 유형 확인 |
| ls -li | inode 및 속성 |
| stat | 메타데이터 확인 |
| cp -a | 속성을 보존하며 복사 |
| mv | 이동 또는 이름 변경 |
| head / tail | 앞/뒤 일부 출력 |
| grep | 파일 내용 필터링 |
| find | 조건에 맞는 경로 검색 |

텍스트 파일은 문자로 해석할 수 있고 바이너리는 해당 형식을 아는 프로그램으로 읽어야 한다. /dev의 블록 장치와 문자 장치는 일반 파일과 다르다.

## 하드 링크와 심볼릭 링크

~~~bash
printf 'sample\n' > original.txt
ln original.txt hard.txt
ln -s original.txt soft.txt
ls -li original.txt hard.txt soft.txt
~~~

하드 링크는 같은 inode를 참조한다. 이름 하나를 지워도 링크가 남아 있으면 데이터는 유지된다. 심볼릭 링크는 경로를 저장하는 별도의 파일로, 원본 경로가 사라지면 끊어질 수 있다. 하드 링크는 보통 파일시스템을 넘을 수 없다.

## grep와 find

~~~bash
grep -n 'error' app.log
grep -Ei 'error|failed' app.log
grep -F '[INFO]' app.log
grep -v 'healthcheck' app.log
find /var/log -type f -name '*.log'
find /var/log -type f -size +100M -print
~~~

find에서 -exec를 적용하기 전에 출력 결과를 확인한다. 삭제 명령을 바로 연결하지 않는다.

## 디스크 부족 확인

~~~bash
df -hT
df -i
du -xhd1 /var 2>/dev/null | sort -h
sudo lsof +L1
~~~

df와 du의 차이는 열린 상태로 삭제된 파일 때문일 수 있다. 운영 로그를 무조건 truncate하기보다 logrotate와 보관 정책을 확인한다.

기록 출처: 리눅스 서버 운용에 필요한 명령어 10/20.
