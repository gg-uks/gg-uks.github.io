---
layout: page
title: "VI 편집기와 셸 실습"
permalink: /library/notes/3faa3609799980ff8d6cf48c899899e1/
render_with_liquid: false
toc: true
library_group: linux
library_order: 4
library_archive: false
library_empty: false
library_summary: "편집, 검색·치환, 원격 파일 작업"
---

[← 기술 서재](/library/) · [과목 목차](/library/linux/)

편집, 검색·치환, 원격 파일 작업.

## 핵심 정리

- i로 입력, Esc로 명령 모드, :wq로 저장 후 종료한다.
- dd·yy·p는 줄 단위 편집이다. :%s/기존/변경/gc는 확인하면서 치환한다.
- 셸 변경과 원격 파일 전송 실습도 함께 복습한다.

## 세부 필기와 실습

vi = Linux 에서 일반적으로 사용할 수 있는 화면 편집기 
i = 인설트 해제 =  esc


:q  → 수정안됐으면 꺼지는데  되면 수정할거냐고 나옴
:q! → 강제나가기
:wa → 저장 나가기 


:w 파일명→  다른이름으로 저장하기
10,20 w 10to20.txt  → 10부터 20까지 다른이름으로 저장


/  → 찾기 위에서 아래로 
?  → 아래에서 위로 찾기 


vi :set nu → 넘버링 하기 
   :100 100번대로 이동 
    :set nonu → 넘버링 취소
\[\[ → 맨위로 이동
\]\] → 맨아래로 이동

dd → 라인 잘라내기
p → 붙여넣기 
u →  언도우
U → 통째 언도우
dw - 단어 삭제 



yy → 복사 
3yy → 3줄 복사 


:%s/tcp/korea → 전체 문자 TCP를 치환할거다 korea로 행의 첫번째로 발견되는 것만 치환 
:%s/tcp/korea/g → 전체 문자 tcp를 전체다 치환할거다 korea로  -대소문자 가림-

:set ignorecase
:%s/tcp/korea/g  이거는 전체싹다 치환하는것이다 대소문자 안가리고

:sh → 안끄고 잠깐 나갔다가 다시 들어온다 그 후에 exit 치면 다시 돌아 갈수 있다

---

ssh root@192.0.2.102  → ssh에서 다른 서버에 들어갈수 있음 exit 로 빠져 나올수 있음
ssh root@server1   or  ssh [user@example.invalid](mailto:user@example.invalid) 으로 원격 접속이 가능함


## 모든 연결 방식 가능해짐!

\[root@server1 LABs\]# ssh root@server2
\[root@server1 LABs\]# ssh [user@example.invalid](mailto:user@example.invalid)


shell prompt = 입력하는 창

\[root@server1 LABs\]# ls
10to20.txt  10to500.txt  services  test-service1.txt
[공개 제외: 인증·접속 관련 내용]
\[root@server1 LABs\]# useradd jeff
[공개 제외: 인증·접속 관련 내용]
jeff\:x\:1001:1001::/home/jeff:/bin/bash
\[root@server1 LABs\]#
\[root@server1 LABs\]# chsh jeff
Changing shell for jeff.
New shell \[/bin/bash\]: /bin/sh
Shell changed.
[공개 제외: 인증·접속 관련 내용]
jeff\:x\:1001:1001::/home/jeff:/bin/sh
\[root@server1 LABs\]# chsh jeff
Changing shell for jeff.
New shell \[/bin/sh\]: /bin/bash
Shell changed.
[공개 제외: 인증·접속 관련 내용]
jeff\:x\:1001:1001::/home/jeff:/bin/bash
\[root@server1 LABs\]#


## 리눅스 사용자 계정 생성 및 셸(Shell) 변경

## 1. 명령어 정리

| 명령어 | 설명 |
| --- | --- |
| `ls` | 현재 디렉터리에 있는 파일 및 폴더 목록 확인 |
[공개 제외: 인증·접속 관련 내용]
| `useradd jeff` | `jeff`라는 새로운 사용자 계정 생성 |
[공개 제외: 인증·접속 관련 내용]
| `chsh jeff` | `jeff` 사용자의 기본 로그인 셸 변경 |
| `/bin/bash` | Bash 셸로 설정 (다양한 편의 기능 지원) |
| `/bin/sh` | sh 셸로 설정 (기본적인 셸 기능 및 호환성 중심) |
| `su - jeff` | `jeff` 사용자로 로그인 환경 전환 |
| `echo $SHELL` | 현재 로그인 환경에 설정된 기본 셸 확인 |
| `exit` | 현재 셸 종료 및 이전 사용자 환경으로 복귀 |

[공개 제외: 인증·접속 관련 내용]

`jeff:x:1001:1001::/home/jeff:/bin/bash`

| 항목 | 설명 |
| --- | --- |
| `jeff` | 사용자 계정 이름 |
[공개 제외: 인증·접속 관련 내용]
| `1001` (UID) | 사용자 고유 식별 번호 |
| `1001` (GID) | 사용자의 기본 그룹 식별 번호 |
| 빈칸 | 사용자 설명 정보 (GECOS) |
| `/home/jeff` | 사용자의 홈 디렉터리 경로 |
| `/bin/bash` | 사용자가 로그인할 때 실행할 기본 셸 |

## 3. 실습 과정

```txt
ls
# 현재 디렉터리의 파일 목록 확인

[공개 제외: 인증·접속 관련 내용]
# 사용자 계정 정보 파일 열기

useradd jeff
# jeff 사용자 계정 생성

[공개 제외: 인증·접속 관련 내용]
# jeff 계정 정보 검색
# 결과: jeff:x:1001:1001::/home/jeff:/bin/bash

chsh jeff
# jeff 사용자의 기본 로그인 셸 변경
# /bin/sh 입력 → bash에서 sh로 변경

[공개 제외: 인증·접속 관련 내용]
# 변경된 셸 확인
# 결과: jeff:x:1001:1001::/home/jeff:/bin/sh

chsh jeff
# 다시 /bin/bash 입력 → sh에서 bash로 변경

[공개 제외: 인증·접속 관련 내용]
# 최종 변경 결과 확인
# 결과: jeff:x:1001:1001::/home/jeff:/bin/bash
```

## 4. 핵심 개념

- **Shell(셸)** : 사용자가 입력한 명령어를 해석하고 실행을 요청하는 프로그램
- **Bash** : 리눅스에서 많이 사용하는 셸
- **sh** : 기본적인 셸 명령어와 스크립트 호환성을 제공하는 셸 인터페이스
- **UID** : 사용자를 구분하기 위한 고유 번호
- **GID** : 그룹을 구분하기 위한 고유 번호
- **Home Directory** : 사용자별 작업 공간
- **root** : 시스템 관리 권한을 가진 최고 관리자 계정

[공개 제외: 인증·접속 관련 내용]

\> — 덮어쓰기


\>> — 추가하기 


date > today 
date >> today

```shell
[root@server1 LABs]# echo 'have a nice day~'
have a nice day~
[root@server1 LABs]# echo 'have a nice day~' > niceday
[root@server1 LABs]# ls
10to20.txt  10to500.txt  niceday  services  test-service1.txt
[root@server1 LABs]# cat niceday
have a nice day~
[root@server1 LABs]#

[root@server1 LABs]# echo 'have a nice day~' >>  niceday
[root@server1 LABs]# ls
10to20.txt  10to500.txt  niceday  services  test-service1.txt

[root@server1 LABs]# cat niceday
have a nice day~
have a nice day~

서버1
[root@server1 ~]# sar 2 10 > s1-sar-$(date '+%Y-%m-%d').txt
[root@server1 ~]# ls
anaconda-ks.cfg  Downloads  Pictures               s1-sar-.txt  Videos
Desktop          LABs       Public                 Templates
Documents        Music      s1-sar-2026-10-15.txt  test
[root@server1 ~]# scp s1-sar-2026-10-15.txt server3.cloud.com:/BACKUP/sar-complete
The authenticity of host 'server3.cloud.com (192.0.2.103)' can't be established.
ED25519 key fingerprint is SHA256:cC3k5yPcWq/PvRSbpMGS7irRXdnOpjynT9aLdn8uBt0.
This host key is known by the following other names/addresses:
    ~/.ssh/known_hosts:1: 192.0.2.102
    ~/.ssh/known_hosts:4: 192.0.2.103
    ~/.ssh/known_hosts:8: server2
    ~/.ssh/known_hosts:9: server2.cloud.com
Are you sure you want to continue connecting (yes/no/[fingerprint])? yes
Warning: Permanently added 'server3.cloud.com' (ED25519) to the list of known hosts.
[공개 제외: 인증·접속 관련 내용]
s1-sar-2026-10-15.txt                         100% 1047     1.1MB/s   00:00
[root@server1 ~]#

서버2
[root@server2 ~]#  sar 2 10 > s2-sar-$(date '+%Y-%m-%d').txt
[root@server2 ~]#  scp s2-sar-2026-10-15.txt server3:/BACKUP/sar-complete       The authenticity of host 'server3 (192.0.2.103)' can't be established.
ED25519 key fingerprint is SHA256:cC3k5yPcWq/PvRSbpMGS7irRXdnOpjynT9aLdn8uBt0.
This key is not known by any other names.
Are you sure you want to continue connecting (yes/no/[fingerprint])? yes
Warning: Permanently added 'server3' (ED25519) to the list of known hosts.
[공개 제외: 인증·접속 관련 내용]
s2-sar-2026-10-15.txt                         100% 1047     2.4MB/s   00:00
[root@server2 ~]#


서버3
[root@server3 ~]#  sar 2 10 > s3-sar-$(date '+%Y-%m-%d').txt
[root@server3 ~]# ls
anaconda-ks.cfg  Documents  Music     Public                 Templates
Desktop          Downloads  Pictures  s3-sar-2026-10-15.txt  Videos
[root@server3 ~]# cd /BACKUP/
[root@server3 BACKUP]# mkdir sar-complete
[root@server3 BACKUP]# cd sar-complete/
[root@server3 sar-complete]# ls
[root@server3 sar-complete]# cp s3-sar-2026-10-15.txt /BACKUP/sar-complete/
cp: cannot stat 's3-sar-2026-10-15.txt': No such file or directory
[root@server3 sar-complete]# cd
[root@server3 ~]# cp s3-sar-2026-10-15.txt /BACKUP/sar-complete/
[root@server3 ~]# cd /BACKUP/sar-complete/
[root@server3 sar-complete]# ls
s1-sar-2026-10-15.txt  s2-sar-2026-10-15.txt  s3-sar-2026-10-15.txt
[root@server3 sar-complete]#

```


```shell
메모리 -> vmstat 2 3   vmstat 2 5
디스크 -> iostat 2 3   iostat 2 5
 (sar 2 5 && vmstat 2 5 && iostat 2 5) > s1-resource-$(date '+%Y-%m-%d').txt


```


```javascript
# 업무에 적용 가능한 shellscript report 만들기

[root@server1 ~]# cd LABs/
[root@server1 LABs]# vi perf_report.sh
#!/bin/bash

REPORT_FILE="system_performance_report.txt"
INTERVAL=2
COUNT=5

{
echo ""
echo "        LINUX SYSTEM PERFORMANCE REPORT           "
echo "        Generated at: $(date)                     "
echo ""
echo ""

# 1. CPU 및 시스템 활동 통계 (sar)
[공개 제외: 인증·접속 관련 내용]
echo "[1] SAR - CPU & System Activity (Interval: ${INTERVAL}s, Count:${COUNT})"
[공개 제외: 인증·접속 관련 내용]
if command -v sar &> /dev/null; then
    sar "$INTERVAL" "$COUNT"
else
    echo "Error: 'sar' command is not installed or sysstat is disabled."
fi
echo ""
echo ""

# 2. 가상 메모리 및 프로세스 통계 (vmstat)
[공개 제외: 인증·접속 관련 내용]
echo "[2] VMSTAT - Virtual Memory & Process Stats"
[공개 제외: 인증·접속 관련 내용]
if command -v vmstat &> /dev/null; then
    vmstat "$INTERVAL" "$COUNT"
else
    echo "Error: 'vmstat' command is not found."
fi
echo ""
echo ""

# 3. 디스크 I/O 통계 (iostat)
[공개 제외: 인증·접속 관련 내용]
echo "[3] IOSTAT - Disk I/O & CPU Utilization"
[공개 제외: 인증·접속 관련 내용]
if command -v iostat &> /dev/null; then
    iostat -xz "$INTERVAL" "$COUNT"
else
    echo "Error: 'iostat' command is not found (sysstat package needed)."
fi

echo ""
[공개 제외: 인증·접속 관련 내용]
echo "              REPORT GENERATION COMPLETED         "
[공개 제외: 인증·접속 관련 내용]


} > "$REPORT_FILE"

echo "리포트 생성이 완료되었습니다. 결과 파일: $REPORT_FILE"

# 권한 변경(실행권한)
[root@server1 LABs]# chmod 700 perf_report.sh
[root@server1 LABs]# ls
10to20.txt        perf_report.sh 

# shellscript 실행
[root@server1 LABs]# ./perf_report.sh

# 결과 리포트 확인
[root@server1 LABs]# vi system_performance_report.txt

프로메테우스로 차트화 시켜 시각화가 가능하다 -> 오픈소스고 호환성이 좋다 
```

---

[과목 목차로 돌아가기](/library/linux/)
