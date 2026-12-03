---
title: "04. Bash 셸 스크립트와 운영 자동화"
date: 2026-10-19 00:00:00 +0900
categories: [Linux]
tags: [bash, automation]
study_order: 40
---

## 설정 적용 범위
수업에서는 세션 단위와 사용자 단위, 시스템 단위 설정을 나눴다.

~~~bash
set -o noclobber
set +o noclobber
lsattr test.txt
# 실습 파일에만 적용
sudo chattr +i test.txt
sudo chattr -i test.txt
~~~

noclobber는 현재 셸의 리다이렉션 덮어쓰기를 방지한다. immutable 속성은 파일 자체의 변경을 제한한다. 서로 적용 범위가 다르다.

| 파일 | 역할 |
|---|---|
| ~/.bash_profile | Bash 로그인 셸 초기화 |
| ~/.bashrc | 주로 대화형 비로그인 셸 초기화 |
| /etc/profile | 시스템 로그인 셸 설정 |
| /etc/bashrc | Rocky 계열 공통 Bash 설정 |

~~~bash
alias messlog='tail -f /var/log/messages'
type messlog
echo "$PATH"
~~~

## 서비스 상태 확인 스크립트
원본 start-proc.sh 실습을 공개용으로 정리했다.

~~~bash
#!/usr/bin/env bash
read -rp 'Service name: ' service
if systemctl is-active --quiet "$service"; then
    echo "$service is active"
else
    systemctl status "$service" --no-pager
fi
~~~

## 성능 리포트
sar, vmstat, iostat 출력을 하나의 파일에 모아 운영 점검에 활용했다.

~~~bash
#!/usr/bin/env bash
report="performance-$(date +%F).txt"
{
    date
    echo '=== CPU ==='
    sar -u 1 3
    echo '=== MEMORY ==='
    vmstat 1 3
    echo '=== DISK ==='
    iostat -xz 1 3
} > "$report"
~~~

sysstat 패키지와 명령 설치 여부를 확인한다. chmod u+x로 실행 권한을 주고 bash -n으로 문법을 먼저 검사한다.

## 조건문과 반복
read로 입력을 받고 if로 입력값과 종료 상태를 검사한다. $?는 직전 명령의 종료 코드다. 반복 작업에서는 for/while을 사용하고 경로와 변수를 큰따옴표로 감싸는 습관이 중요하다.

기록 출처: 리눅스 서버 운용(운영), VI 편집기 성능 리포트.
