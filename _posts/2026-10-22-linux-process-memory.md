---
title: "05. 프로세스, 스레드와 메모리 관리"
date: 2026-10-22 00:00:00 +0900
categories: [Linux]
tags: [process, memory, sysstat]
study_order: 50
---

## 실행 단위
프로그램은 저장된 코드, 프로세스는 실행 중인 프로그램이다. 스레드는 같은 프로세스의 주소 공간을 공유하는 실행 흐름이다.

| 값 | 의미 |
|---|---|
| PID | 프로세스 식별 번호 |
| PPID | 부모 프로세스 ID |
| RSS | 물리 메모리에 올라온 부분 |
| VSZ | 가상 주소 공간 크기 |
| nice | 일반 스케줄링 우선순위에 영향을 주는 값 |

Apache 실습에서는 root로 실행되는 부모 프로세스와 apache 사용자로 실행되는 작업 프로세스를 확인했다.

~~~bash
ps -ef | grep '[h]ttpd'
pstree -p
ps aux --sort=-%mem | head
top
ls /proc/1
~~~

/proc는 커널이 실행 중인 시스템 정보를 노출하는 가상 파일시스템이다. cmdline, status, fd 등의 정보로 프로세스를 살펴볼 수 있다.

## 메모리와 swap

~~~bash
free -h
vmstat 1 5
swapon --show
ps -eo pid,comm,rss --sort=-rss | head
~~~

free의 available은 새 작업에 사용할 수 있는 메모리의 추정치다. cache가 있다고 해서 모두 메모리가 부족한 것은 아니다. swap 사용량과 vmstat의 si/so를 함께 본다.

## 종료와 백그라운드

~~~bash
sleep 300 &
jobs -l
# 해당 실습 작업에 종료 요청
kill -TERM %1
~~~

SIGTERM으로 정상 종료를 요청하고, SIGKILL은 정상 종료가 불가능한 경우에 제한적으로 사용한다. nohup은 터미널 종료 시 SIGHUP 영향을 피하는 방법이지 서비스 관리자 자체는 아니다.

## 운영 지표

~~~bash
sar -u 1 5
iostat -xz 1 5
ss -s
~~~

CPU, 메모리, 디스크, 네트워크 중 병목 위치를 좁히고 특정 프로세스와 연관 짓는 것이 목적이었다.

기록 출처: 10/16 메모리, Process, 프로세스 모니터링 도구.
