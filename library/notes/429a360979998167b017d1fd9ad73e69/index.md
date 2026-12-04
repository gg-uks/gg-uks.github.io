---
layout: page
title: "Linux & Network 통합 필기"
permalink: /library/notes/429a360979998167b017d1fd9ad73e69/
render_with_liquid: false
toc: true
library_group: linux
library_order: 90
library_archive: true
library_empty: false
---

[← 기술 서재](/library/) · [과목 목차](/library/linux/)

> Notion 원본 학습 필기. 공개용으로 접속 정보·개인정보를 가렸으며 첨부 이미지와 파일은 이전하지 않았습니다. 실습 당시 기록이므로 운영 환경에 적용하기 전에 검토가 필요합니다.

# 01. Linux & Network


PART A. Linux — 서버 구축, 운영체제, 시스템 관리

PART B. Network — OSI, NAT, HAProxy, 방화벽, IAM

아래 목차에서 필요한 학습 내용을 선택한다.


# PART A. Linux & System Administration

Linux 서버의 자원, 사용자 권한, 프로세스, 서비스와 저장소를 이해하고 운영한다.

## 핵심 용어

| 용어 | 개념 | 역할 |
| --- | --- | --- |
| CPU | 명령어를 실행하는 연산 자원 | 프로세스에 실행 시간 할당 |
| Memory | 실행 중인 코드와 데이터를 보관하는 자원 | 작업 공간 제공 |
| Disk | 영구 데이터 저장 장치 | 파일시스템과 데이터 저장 |
| Process | 실행 중인 프로그램 | 독립적인 실행 환경 관리 |
| Shell | 사용자 명령을 해석하는 인터페이스 | 명령 실행과 자동화 |
| systemd | Linux 시스템·서비스 관리자 | 부팅과 서비스 수명 주기 관리 |
| cron | 예약된 시각에 작업을 실행하는 스케줄러 | 반복 작업 자동화 |
| Permission | 파일·디렉터리 접근 권한 | 사용자별 접근 제어 |
| Swap | 메모리 보조용 저장 공간 | 메모리 압박 대응 |

## 주요 실습

| 실습 | 학습 내용 |
| --- | --- |
| VM 및 Linux 설치 | OS, 가상화, 원격 접속 |
| VI 및 Shell | 파일 편집, 사용자 계정, 스크립트 |
| 서버 운영 | 리소스 확인, 프로세스·서비스 관리 |
| 스케줄러 | 예약 실행과 자동화 |
| 패키지·저장소 | 설치 및 업데이트 |

```bash
free -h
df -h
ps aux
systemctl list-units --type=service
```

서버 상태 확인용 명령 예시다. 아래 각 실습을 펼치면 기존에 작성한 상세 필기와 명령어를 확인할 수 있다.

---

# Linux 상세 학습 자료



<details markdown="1">
<summary>리눅스</summary>


리눅스 (원본 하위 자료)

DevOps      개발과 운여의 협업
DevSecOps  +보안
FinOps  비용관리
AIOps    AI 활용

<p>
자주 사용하는 데이터를 클라우드에 
자주 안쓰는 데이터를 온프레스미스 
TEST 는 컴퓨터로 
</p>


# Linux ADmin



<details markdown="1">
<summary>CS </summary>


<table>

<tr>
<td>
4대 리소스
</td>
<td></td>
</tr>
<tr>
<td>
CPU
</td>
<td>
연산기
</td>
</tr>
<tr>
<td>
Memory
</td>
<td>
작업장→ 프로세스
</td>
</tr>
<tr>
<td>
Disk
</td>
<td>
저장소
</td>
</tr>
<tr>
<td>
Network
</td>
<td>
트래픽(외부?내부)
</td>
</tr>
</table>


</details>


<details markdown="1">
<summary>빅데이터</summary>


3v (용량+다양성+속도)로 4번째 V인 가치를 얻음

KaFka → 데이터 파이프라인 구축



</details>


<details markdown="1">
<summary>운영체제</summary>


운영체제(Operating System)
1) Windows 계열
2) Linux 계열 
             → RedHat(IBM) , (파생), Rocky, Centos 계열
             → Debian 계열 → debian, ubuntu(\*\*\*), …
             → fedora , …
             → alpine Linux
3) Uxix OS 계열
    → IBM AIX
    → HP hp-ux
    → Oracle Solaris

\[원본 이미지: 원본 페이지에서 확인\]

1\) Oracle Virtualbox  - 설치 도구
 — [Downloads – Oracle VirtualBox](https://www.virtualbox.org/wiki/Downloads)
→ Virtual Machine (가상서버)

2) moba (터미널 도구) - portable -압축만 풀면 사용할수 있는도구
 — [MobaXterm Xserver with SSH, telnet, RDP, VNC and X11 - Home Edition](https://mobaxterm.mobatek.net/download-home-edition.html)

3) putty (터미널 도구) - putty.msi 설치도구
— [Download PuTTY: latest release (0.85)](https://www.chiark.greenend.org.uk/~sgtatham/putty/latest.html)

4) WinSCP 
— [WinSCP :: Official Site :: Download](https://winscp.net/eng/download.php#google_vignette)


Hypervisor : 물리적 H/W 와 가상머신 사이에서 자원을 쪼개서 할당하는 제어 계층

리눅스 다운하는방법 (원본 하위 자료)

OSI (원본 하위 자료)


</details>



VI 편집기 (원본 하위 자료)

10/16 메모리 (원본 하위 자료)

NAT+HAproxy정리 (원본 하위 자료)

리눅스 서버 운용(운영) (원본 하위 자료)

리눅스 서버 운용에 필요한 명령어 10/20 (원본 하위 자료)

보안 (원본 하위 자료)

Process (원본 하위 자료)

Linux_Cacti 설치하는방법 (원본 하위 자료)

프로세스 모니터링 도구 (원본 하위 자료)

스케줄러 (원본 하위 자료)

시스템 Booting & shutdown (원본 하위 자료)

6 장 Security [IAM] (원본 하위 자료)

10/26 수업 내용 (1) (원본 하위 자료)

10/27 사용자 명령 (원본 하위 자료)

패키지 (원본 하위 자료)

10/28 (원본 하위 자료)

Backup (원본 하위 자료)

시스템 로그 관리 (원본 하위 자료)


</details>


<details markdown="1">
<summary>리눅스 다운하는방법</summary>


리눅스 다운하는방법 (원본 하위 자료)

1\.

\[원본 이미지: 원본 페이지에서 확인\]

2\.

\[원본 이미지: 원본 페이지에서 확인\]


\[원본 이미지: 원본 페이지에서 확인\]


\[원본 이미지: 원본 페이지에서 확인\]


\[원본 이미지: 원본 페이지에서 확인\]


\[원본 이미지: 원본 페이지에서 확인\]


\[원본 이미지: 원본 페이지에서 확인\]


\[원본 이미지: 원본 페이지에서 확인\]

영어로 설정후 next  
서버시간대  → NTP server  → 시간동기화 서버
 Asia / Seoul → GMT +09:00


\[원본 이미지: 원본 페이지에서 확인\]

\[원본 이미지: 원본 페이지에서 확인\]


Disk 구조 → 100GB \* Disk \* 1 →  /dev/sda1
/dev Device 영역
sd SCSI Device
a Disk# → a=1, b=2, c=3

1  Patition# 

/    rootFS (Linux OS)   - 60GB       파일시스템ext4
swap  가상메모리 (물리메모리\*2 설정한 메모리가 4기가니까 그 두배에 8기가)  - 8Gi  파일시스템 —swap
/DATA 데이터 영역       — 20Gi   파일시스템—xfs
/BACKUP 백업영역    — 10Gi ext4
biosboot — 1mb

\[원본 이미지: 원본 페이지에서 확인\]

시스템에 installation Destination 클릭후 커스텀 100기가 누른후 Done 누르면 아래처럼 나온다

\[원본 이미지: 원본 페이지에서 확인\]

<p>
스탠다드 파티션 으로 한다음 추가를 눌러 아까 정리한 파일 시스템 명이랑 순서대로 하면된다 
</p>

\[원본 이미지: 원본 페이지에서 확인\]

\[원본 이미지: 원본 페이지에서 확인\]

네트워크 설정클릭후

\[원본 이미지: 원본 페이지에서 확인\]

IPV4클릭후 메뉴얼 로 바꾼뒤
Adress 192.0.2.101  ip주소할당
netmask : 255.255.255.0   c클래스
GATEWAY : 192.0.2.2  외부로 통신하기위한 게이트웨이
도메인 서버는  8.8.8.8


\[원본 이미지: 원본 페이지에서 확인\]

\[원본 이미지: 원본 페이지에서 확인\]


</details>


<details markdown="1">
<summary>VI 편집기</summary>


VI 편집기 (원본 하위 자료)

vi = Linux 에서 일반적으로 사용할 수 있는 화면 편집기 
i = 인설트 해제 =  esc

<p>
:q  → 수정안됐으면 꺼지는데  되면 수정할거냐고 나옴
:q! → 강제나가기
:wa → 저장 나가기 
</p>

:w 파일명→  다른이름으로 저장하기
10,20 w 10to20.txt  → 10부터 20까지 다른이름으로 저장

<p>
/  → 찾기 위에서 아래로 
?  → 아래에서 위로 찾기 
</p>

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


<p>
yy → 복사 
3yy → 3줄 복사 
</p>

:%s/tcp/korea → 전체 문자 TCP를 치환할거다 korea로 행의 첫번째로 발견되는 것만 치환 
:%s/tcp/korea/g → 전체 문자 tcp를 전체다 치환할거다 korea로  -대소문자 가림-

:set ignorecase
:%s/tcp/korea/g  이거는 전체싹다 치환하는것이다 대소문자 안가리고

:sh → 안끄고 잠깐 나갔다가 다시 들어온다 그 후에 exit 치면 다시 돌아 갈수 있다

---

ssh root@192.0.2.102  → ssh에서 다른 서버에 들어갈수 있음 exit 로 빠져 나올수 있음
ssh root@server1   or  ssh [user@example.invalid](mailto:user@example.invalid) 으로 원격 접속이 가능함

\[원본 이미지: 원본 페이지에서 확인\]

# 모든 연결 방식 가능해짐!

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


# 리눅스 사용자 계정 생성 및 셸(Shell) 변경

## 1. 명령어 정리

| 명령어 | 설명 |
| --- | --- |
| <code>ls</code> | 현재 디렉터리에 있는 파일 및 폴더 목록 확인 |
[공개 제외: 인증·접속 관련 내용]
| <code>useradd jeff</code> | <code>jeff</code>라는 새로운 사용자 계정 생성 |
[공개 제외: 인증·접속 관련 내용]
| <code>chsh jeff</code> | <code>jeff</code> 사용자의 기본 로그인 셸 변경 |
| <code>/bin/bash</code> | Bash 셸로 설정 (다양한 편의 기능 지원) |
| <code>/bin/sh</code> | sh 셸로 설정 (기본적인 셸 기능 및 호환성 중심) |
| <code>su - jeff</code> | <code>jeff</code> 사용자로 로그인 환경 전환 |
| <code>echo $SHELL</code> | 현재 로그인 환경에 설정된 기본 셸 확인 |
| <code>exit</code> | 현재 셸 종료 및 이전 사용자 환경으로 복귀 |

[공개 제외: 인증·접속 관련 내용]

<code>jeff:x:1001:1001::/home/jeff:/bin/bash</code>

| 항목 | 설명 |
| --- | --- |
| <code>jeff</code> | 사용자 계정 이름 |
[공개 제외: 인증·접속 관련 내용]
| <code>1001</code> (UID) | 사용자 고유 식별 번호 |
| <code>1001</code> (GID) | 사용자의 기본 그룹 식별 번호 |
| 빈칸 | 사용자 설명 정보 (GECOS) |
| <code>/home/jeff</code> | 사용자의 홈 디렉터리 경로 |
| <code>/bin/bash</code> | 사용자가 로그인할 때 실행할 기본 셸 |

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

- <b>Shell(셸)</b> : 사용자가 입력한 명령어를 해석하고 실행을 요청하는 프로그램
- <b>Bash</b> : 리눅스에서 많이 사용하는 셸
- <b>sh</b> : 기본적인 셸 명령어와 스크립트 호환성을 제공하는 셸 인터페이스
- <b>UID</b> : 사용자를 구분하기 위한 고유 번호
- <b>GID</b> : 그룹을 구분하기 위한 고유 번호
- <b>Home Directory</b> : 사용자별 작업 공간
- <b>root</b> : 시스템 관리 권한을 가진 최고 관리자 계정

[공개 제외: 인증·접속 관련 내용]

\> — 덮어쓰기

<p>
\>> — 추가하기 
</p>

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


</details>


<details markdown="1">
<summary>10/16 메모리</summary>


10/16 메모리 (원본 하위 자료)

주기억 장치 → 메모리
보조기억장치 → 디스크
프로세스 일꾼

오픈소스 사이트 → [CNCF Landscape](https://landscape.cncf.io/)

| 구분 | 주기억장치 | 보조기억장치 |
| --- | --- | --- |
| 대표 장치 | RAM | SSD, HDD |
| 역할 | 실행 중인 데이터 보관 | 데이터 장기 저장 |
| 속도 | 빠름 | 상대적으로 느림 |
| 전원 차단 | 데이터 사라짐 | 데이터 유지 |
| 용량 | 상대적으로 작음 | 상대적으로 큼 |
| CPU 접근 | 직접 접근 가능 | 일반적으로 RAM을 거쳐 처리 |


</details>


<details markdown="1">
<summary>리눅스 서버 운용(운영)</summary>


리눅스 서버 운용(운영) (원본 하위 자료)

운용 →  명령어를 사용해서 구축 한다 
운영 → 모니터링 시스템을 사용한다 


리눅스 서버 운용(운영) , 관리를 위한 명령어 습득


```javascript
Last login: Fri Oct 16 09:27:38 2026 from 192.0.2.1
[root@server1 ~]# cd LABs/
[root@server1 LABs]# echo 'welcome to lunux' > echo-test
[root@server1 LABs]# cat echo-test
welcome to lunux
[root@server1 LABs]# echo 'welcome to lunux2' > echo-test
[root@server1 LABs]# cat echo-test
welcome to lunux2
[root@server1 LABs]# set -o noclobber
[root@server1 LABs]# echo 'welcome to lunux3' > echo-test
-bash: echo-test: cannot overwrite existing file
[root@server1 LABs]# set +o noclobber
[root@server1 LABs]# echo 'welcome to lunux3' > echo-test
[root@server1 LABs]#

--해당 세션에서 모든 파일의 덮어쓰기 금지 하지만 다른세션에는 영향을 주지 않는다.--
set -o noclobber
set +o noclobber  

-- 단점 문제점 --
1. 어떤 파일은 바꿔야하고 어떤파일은 안바꿔야 하는데 그렇게 못한다 
2. 세션마다 설정을 해줘야 한다 -> 리눅스 ssh 설정을 해줘야 한다 세션하나 열떄마다


-- 설정에 대한 범위 (scope)
system level  --> 서버 전체에 대한 영구적 설정 - 
                user level  -->  해당 사용자에 대한 영구적 설정  - 파일에서 설정가능
                               session level(임시설정 - 영구적이지가 않음) - 프롬프트에 설정하는 단
                               
                               
 
 파일	역할
/var/log/messages	시스템 작동 기록
/var/log/secure	로그인 및 인증 기록
/var/log/cron	예약 작업 실행 기록
/var/log/dmesg	커널 부팅 관련 메시지

[root@server1 LABs]# lsattr
--------------e------- ./service4
--------------e------- ./service3
--------------e------- ./test-service1.txt
--------------e------- ./10to500.txt
--------------e------- ./echo-test
--------------e------- ./system_performance_report.txt
--------------e------- ./s1-sar-.txt
--------------e------- ./niceday
--------------e------- ./10to20.txt
--------------e------- ./20261015-sar.txt
--------------e------- ./perf_report.sh
--------------e------- ./services
[root@server1 LABs]# echo 'welcome to lunux1' > attr-test
[root@server1 LABs]# lsattr attr-test
--------------e------- attr-test
[root@server1 LABs]# echo 'welcome to lunux2' > attr-test
[root@server1 LABs]# cat attr-test
welcome to lunux2
[root@server1 LABs]# chattr +i attr-test
[root@server1 LABs]# lsattr attr-test
----i---------e------- attr-test
[root@server1 LABs]# echo 'welcome to lunux2' > attr-test
-bash: attr-test: Operation not permitted
[root@server1 LABs]# chattr -i attr-test
[root@server1 LABs]# echo 'welcome to lunux3' > attr-test
[root@server1 LABs]#


alias -> 긴 명령어 대신 짧은 명령을 만들어 사용가능
      -> 자주 사용하는 옵션을 포함하여 새로운 이름을 붙여서 사용 가능
      
      비상서버 -> Rescue Mode 

[root@server1 LABs]# cd
[root@server1 ~]# alias mee-log='tail -f /var/log/messages'
[root@server1 ~]# mess-log
bash: mess-log: command not found...
[root@server1 ~]# mee-log
Oct 19 10:35:46 server1 systemd[1]: fwupd.service: Deactivated successfully.
Oct 19 10:38:25 server1 cupsd[1297]: REQUEST localhost - - "POST / HTTP/1.1" 200 182 Renew-Subscription successful-ok
Oct 19 10:40:00 server1 systemd[1]: Starting sysstat-collect.service - system activity accounting tool...
Oct 19 10:40:00 server1 systemd[1]: sysstat-collect.service: Deactivated successfully.
Oct 19 10:40:00 server1 systemd[1]: Finished sysstat-collect.service - system activity accounting tool.
Oct 19 10:42:39 server1 systemd[1]: Starting fstrim.service - Discard unused blocks on filesystems from /etc/fstab...
Oct 19 10:42:39 server1 systemd[1]: fstrim.service: Deactivated successfully.
Oct 19 10:42:39 server1 systemd[1]: Finished fstrim.service - Discard unused blocks on filesystems from /etc/fstab.
Oct 19 10:47:46 server1 systemd[1]: Starting packagekit.service - PackageKit Daemon...
Oct 19 10:47:46 server1 systemd[1]: Started packagekit.service - PackageKit Daemon.
^C
^C
[root@server1 ~]# alias
alias cp='cp -i'
alias egrep='grep -E --color=auto'
alias fgrep='grep -F --color=auto'
alias grep='grep --color=auto'
alias l.='ls -d .* --color=auto'
alias ll='ls -l --color=auto'
alias ls='ls --color=auto'
alias mee-log='tail -f /var/log/messages'
alias mv='mv -i'
alias rm='rm -i'
alias which='(alias; declare -f) | /usr/bin/which --tty-only --read-alias --read-functions --show-tilde --show-dot'
alias xzegrep='xzegrep --color=auto'
alias xzfgrep='xzfgrep --color=auto'
alias xzgrep='xzgrep --color=auto'
alias zegrep='zegrep --color=auto'
alias zfgrep='zfgrep --color=auto'
alias zgrep='zgrep --color=auto'
[root@server1 ~]#



[root@server1 ~]# ps -ef | grep sshd
root        1303       1  0 09:40 ?        00:00:00 sshd: /usr/sbin/sshd -D [listener] 0 of 10-100 startups
root        1339    1303  0 09:40 ?        00:00:00 sshd-session: root [priv]
root        3032    1303  0 09:40 ?        00:00:00 sshd-session: root [priv]
root        3055    1339  0 09:40 ?        00:00:06 sshd-session: root@pts/0
root        3062    3032  0 09:40 ?        00:00:00 sshd-session: root@notty
root       18620    1303  0 10:05 ?        00:00:00 sshd-session: root [priv]
root       18634    1303  0 10:05 ?        00:00:00 sshd-session: root [priv]
root       18636   18620  0 10:05 ?        00:00:00 sshd-session: root@pts/1
root       18665   18634  0 10:05 ?        00:00:00 sshd-session: root@notty
root       42176    3058  0 11:01 pts/0    00:00:00 grep --color=auto sshd
[root@server1 ~]# alias pschk='ps -ef | grep sshd'
[root@server1 ~]# alias pschk
alias pschk='ps -ef | grep sshd'
[root@server1 ~]# pschk
root        1303       1  0 09:40 ?        00:00:00 sshd: /usr/sbin/sshd -D [listener] 0 of 10-100 startups
root        1339    1303  0 09:40 ?        00:00:00 sshd-session: root [priv]
root        3032    1303  0 09:40 ?        00:00:00 sshd-session: root [priv]
root        3055    1339  0 09:40 ?        00:00:06 sshd-session: root@pts/0
root        3062    3032  0 09:40 ?        00:00:00 sshd-session: root@notty
root       18620    1303  0 10:05 ?        00:00:00 sshd-session: root [priv]
root       18634    1303  0 10:05 ?        00:00:00 sshd-session: root [priv]
root       18636   18620  0 10:05 ?        00:00:00 sshd-session: root@pts/1
root       18665   18634  0 10:05 ?        00:00:00 sshd-session: root@notty
root       43064    3058  0 11:04 pts/0    00:00:00 grep --color=auto sshd
[root@server1 ~]#


# 변수(variable? 값을 임시로 저장하는 메모리)
-> 변수 처리과정 
[root@server1 ~]# alias pschk='ps -ef | grep $procname'
[root@server1 ~]# alias pschk
alias pschk='ps -ef | grep $procname'
[root@server1 ~]# pschk sshd
root        1303       1  0 09:40 ?        00:00:00 sshd: /usr/sbin/sshd -D [listener] 0 of 10-100 startups
root        1339    1303  0 09:40 ?        00:00:00 sshd-session: root [priv]
root        3032    1303  0 09:40 ?        00:00:00 sshd-session: root [priv]
root        3055    1339  0 09:40 ?        00:00:07 sshd-session: root@pts/0
root        3062    3032  0 09:40 ?        00:00:00 sshd-session: root@notty
root       18620    1303  0 10:05 ?        00:00:00 sshd-session: root [priv]
root       18634    1303  0 10:05 ?        00:00:00 sshd-session: root [priv]
root       18636   18620  0 10:05 ?        00:00:00 sshd-session: root@pts/1
root       18665   18634  0 10:05 ?        00:00:00 sshd-session: root@notty
root       44724    3058  0 11:08 pts/0    00:00:00 grep --color=auto sshd
[root@server1 ~]# pschk rsylog
root       44806    3058  0 11:08 pts/0    00:00:00 grep --color=auto rsylog
[root@server1 ~]#


pwd -> present working directory 

[root@server1 LABs]# alias logtime='echo [$(date +%T)] 현재 작업 디렏토리: $PWD'
[root@server1 LABs]# logtime
[11:14:30] 현재 작업 디렏토리: /root/LABs
[root@server1 LABs]#


-> 웹서버(80 port) -> Apache(httpd), Nginx

     Rules base 방화벽 -> net-filter -> iptables -> firewall-cmd -> AWS WAF
      firewall-cmd * 3 -> 명령어 3개 입력해야함
      
      alias -> 쉘스크립트 -> 파이썬
      
      --httpd 설치 --
      [root@server1 LABs]# yum -y install httpd
      
      --httpd 실행--
      [root@server1 LABs]# systemctl status httpd
○ httpd.service - The Apache HTTP Server
     Loaded: loaded (/usr/lib/systemd/system/httpd.service; disabled; preset: disabled)
     Active: inactive (dead)
       Docs: man:httpd.service(8)
[root@server1 LABs]# systemctl start httpd
[root@server1 LABs]# systemctl status httpd
● httpd.service - The Apache HTTP Server
     Loaded: loaded (/usr/lib/systemd/system/httpd.service; disabled; preset: disabled)
     Active: active (running) since Mon 2026-10-19 11:50:37 KST; 4s ago
 Invocation: a9adcb839f2f4dcb82282379e182603e
       Docs: man:httpd.service(8)
   Main PID: 62530 (httpd)
     Status: "Started, listening on: port 80"
      Tasks: 177 (limit: 22992)
     Memory: 14M (peak: 14.7M)
        CPU: 160ms
     CGroup: /system.slice/httpd.service
             ├─62530 /usr/sbin/httpd -DFOREGROUND
             ├─62567 /usr/sbin/httpd -DFOREGROUND
             ├─62568 /usr/sbin/httpd -DFOREGROUND
             ├─62569 /usr/sbin/httpd -DFOREGROUND
             └─62570 /usr/sbin/httpd -DFOREGROUND

Oct 19 11:50:31 server1.cloude.com systemd[1]: Starting httpd.service - The Apache HTTP Server...
Oct 19 11:50:31 server1.cloude.com (httpd)[62530]: httpd.service: Referenced but unset environment variable evaluates to an empty string: OPTIONS
Oct 19 11:50:37 server1.cloude.com httpd[62530]: Server configured, listening on: port 80
Oct 19 11:50:37 server1.cloude.com systemd[1]: Started httpd.service - The Apache HTTP Server.
[root@server1 LABs]#

--------------------------------------------
--실행확인--
[root@server1 LABs]# curl localhost:80
<!doctype html>
<html>
  </body>
        ...
  </body>
</html>
[root@server1 LABs]#
 
 
 
 [root@server1 LABs]# netstat -ntlp | grep 80
tcp6       0      0 :::80                   :::*                    LISTEN      62530/httpd

 [root@server1 LABs]# firewall-cmd  --add-port=80/tcp --permanent
success
[root@server1 LABs]# firewall-cmd  --reload
success
[root@server1 LABs]# firewall-cmd  --list-all
public (default, active)
  target: default
  ingress-priority: 0
  egress-priority: 0
  icmp-block-inversion: no
  interfaces: enp0s3 enp0s8
  sources:
  services: cockpit dhcpv6-client ssh
  ports: 80/tcp
  protocols:
  forward: yes
  masquerade: no
  forward-ports:
  source-ports:
  icmp-blocks:
  rich rules:
[root@server1 LABs]#
```



     


```bash
[root@server1 LABs]# ls
 10to20.txt    20261015-sar.txt   echo-test    niceday          s1-sar-.txt   service4   system_performance_report.txt  'What is your motto'
 10to500.txt   attr-test          index.html   perf_report.sh   service3      services   test-service1.txt
[root@server1 LABs]# cd 'what is your motto'
-bash: cd: what is your motto: No such file or directory
[root@server1 LABs]# cd 'What is your motto'
[root@server1 What is your motto]# ls
assets  css  index.html  js
[root@server1 What is your motto]# vi index.html
[root@server1 What is your motto]# cp -r * /var/www/html
cp: overwrite '/var/www/html/index.html'? y

```

```bash
[root@server1 LABs]# cd /var/www/html
[root@server1 html]# ls
assets  css  index.html  js
[root@server1 html]# ps
ps             ps2epsi        ps2pdf12       ps2pdf14       ps2ps          pschk          psfgettable    psfxtable      pslog          pstree
ps2ascii       ps2pdf         ps2pdf13       ps2pdfwr       ps2ps2         psfaddtable    psfstriptable  psktool        pstack         pstree.x11
[root@server1 html]# pschk httpd
root       62530       1  0 11:50 ?        00:00:00 /usr/sbin/httpd -DFOREGROUND
apache     62567   62530  0 11:50 ?        00:00:00 /usr/sbin/httpd -DFOREGROUND
apache     62568   62530  0 11:50 ?        00:00:01 /usr/sbin/httpd -DFOREGROUND
apache     62569   62530  0 11:50 ?        00:00:01 /usr/sbin/httpd -DFOREGROUND
apache     62570   62530  0 11:50 ?        00:00:01 /usr/sbin/httpd -DFOREGROUND
apache     68819   62530  0 12:05 ?        00:00:01 /usr/sbin/httpd -DFOREGROUND
root      103017    3058  0 13:35 pts/0    00:00:00 grep --color=auto httpd
[root@server1 html]# alias pschk='ps -ef |grep -v grep | grep $procname'
[root@server1 html]# pschk httpd
root       62530       1  0 11:50 ?        00:00:00 /usr/sbin/httpd -DFOREGROUND
apache     62567   62530  0 11:50 ?        00:00:00 /usr/sbin/httpd -DFOREGROUND
apache     62568   62530  0 11:50 ?        00:00:01 /usr/sbin/httpd -DFOREGROUND
apache     62569   62530  0 11:50 ?        00:00:01 /usr/sbin/httpd -DFOREGROUND
apache     62570   62530  0 11:50 ?        00:00:01 /usr/sbin/httpd -DFOREGROUND
apache     68819   62530  0 12:05 ?        00:00:01 /usr/sbin/httpd -DFOREGROUND
[root@server1 html]# systemctl status httpd
● httpd.service - The Apache HTTP Server
     Loaded: loaded (/usr/lib/systemd/system/httpd.service; disabled; preset: disabled)
     Active: active (running) since Mon 2026-10-19 11:50:37 KST; 1h 48min ago
 Invocation: a9adcb839f2f4dcb82282379e182603e
       Docs: man:httpd.service(8)
   Main PID: 62530 (httpd)
     Status: "Total requests: 28; Idle/Busy workers 100/0;Requests/sec: 0.00431; Bytes served/sec: 201 B/sec"
      Tasks: 230 (limit: 22992)
     Memory: 17.6M (peak: 18.2M)
        CPU: 8.023s
     CGroup: /system.slice/httpd.service
             ├─62530 /usr/sbin/httpd -DFOREGROUND
             ├─62567 /usr/sbin/httpd -DFOREGROUND
             ├─62568 /usr/sbin/httpd -DFOREGROUND
             ├─62569 /usr/sbin/httpd -DFOREGROUND
             ├─62570 /usr/sbin/httpd -DFOREGROUND
             └─68819 /usr/sbin/httpd -DFOREGROUND

Oct 19 11:50:31 server1.cloude.com systemd[1]: Starting httpd.service - The Apache HTTP Server...
Oct 19 11:50:31 server1.cloude.com (httpd)[62530]: httpd.service: Referenced but unset environment variable evaluates to an empty string: OPTIONS
Oct 19 11:50:37 server1.cloude.com httpd[62530]: Server configured, listening on: port 80
Oct 19 11:50:37 server1.cloude.com systemd[1]: Started httpd.service - The Apache HTTP Server.

```

````bash
yum -y install ?
systemctl daemon-reload
systemctl start ?
systemctl status ?
systemctl enable ?

--->>설명
vi start-proc.sh

#!/bin/bash
echo 'input service(deamon): '
read service_name

systemctl daemon-reload
system start $service_name



# 리눅스 셸 스크립트(Shell Script) 실습
--> vi 편집기 설명

## 1. 실습 목적

- Bash 셸 스크립트 생성 및 실행
- `echo`, `read`를 활용한 사용자 입력 처리
- 변수를 활용한 명령어 실행
- `systemctl`을 이용한 서비스 상태 확인
- `firewall-cmd`를 이용한 방화벽 허용 및 해제 자동화

## 2. 셸 스크립트 기본 개념

셸 스크립트는 여러 리눅스 명령어를 하나의 파일에 작성하여 순차적으로 실행하는 프로그램이다.

| 명령어 | 설명 |
|---|---|
| `#!/bin/bash` | Bash 셸로 스크립트 실행 |
| `echo` | 문자열 출력 |
| `read` | 사용자 입력을 변수에 저장 |
| `$변수명` | 변수에 저장된 값 참조 |
| `chmod` | 파일 실행 권한 부여 |
| `./파일명.sh` | 스크립트 실행 |

---

## 3. 서비스 상태 확인 스크립트 — start-proc.sh

### ① 스크립트 작성

```bash
vi start-proc.sh
```

```bash
#!/bin/bash

# 서비스 이름 입력
echo 'input service(daemon): '
read service_name

# 입력한 서비스 상태 확인
systemctl status "$service_name"
```

### ② 코드 설명

- `read service_name` : 입력한 서비스 이름을 변수에 저장
- `$service_name` : 입력된 서비스 이름을 가져옴
- `systemctl status` : 해당 서비스의 실행 상태 확인

### ③ 실행

```bash
chmod 744 start-proc.sh
./start-proc.sh
```

실행 예시:

```text
input service(daemon):
httpd

● httpd.service - The Apache HTTP Server
     Active: active (running)
```

---

## 4. 방화벽 허용 스크립트 — fw_enavle.sh

### ① 스크립트 작성

```bash
vi fw_enavle.sh
```

```bash
#!/bin/bash

# 서비스 이름 입력
echo 'input service: '
read serv

# 포트 번호 입력
echo 'input port: '
read port

# 프로토콜 입력
echo 'input protocol[tcp|udp]: '
read protocol

# 서비스 허용
firewall-cmd --permanent --zone=public --add-service="$serv"

# 포트 허용
firewall-cmd --permanent --zone=public --add-port="$port/$protocol"

# 방화벽 설정 적용
firewall-cmd --reload

# 현재 방화벽 상태 확인
firewall-cmd --zone=public --list-all
```

### ② 주요 명령어 설명

| 명령어 | 설명 |
|---|---|
| `read serv` | 서비스 이름 저장 |
| `read port` | 포트 번호 저장 |
| `read protocol` | 프로토콜 저장 |
| `--add-service` | 서비스 허용 |
| `--add-port` | 포트 허용 |
| `--permanent` | 설정 영구 저장 |
| `--reload` | 변경된 설정 적용 |
| `--list-all` | 방화벽 설정 확인 |

### ③ 스크립트 실행

```bash
chmod 744 fw_enavle.sh
./fw_enavle.sh
```

실행 예시:

```text
input service:
http
input port:
80
input protocol[tcp|udp]:
tcp
```

결과:

```text
services: cockpit dhcpv6-client http ssh
ports: 80/tcp
```

HTTP 서비스와 TCP 80번 포트의 허용 규칙이 추가된다.

---

## 5. 방화벽 해제 스크립트 — fw_disable.sh

### ① 기존 스크립트 복사

```bash
cp fw_enavle.sh fw_disable.sh
```

- `cp` : 파일 복사
- `fw_enavle.sh` : 원본 파일
- `fw_disable.sh` : 복사할 파일

### ② 스크립트 작성

```bash
vi fw_disable.sh
```

```bash
#!/bin/bash

# 서비스 이름 입력
echo 'input service: '
read serv

# 포트 번호 입력
echo 'input port: '
read port

# 프로토콜 입력
echo 'input protocol[tcp|udp]: '
read protocol

# 서비스 허용 규칙 제거
firewall-cmd --permanent --zone=public --remove-service="$serv"

# 포트 허용 규칙 제거
firewall-cmd --permanent --zone=public --remove-port="$port/$protocol"

# 방화벽 설정 적용
firewall-cmd --reload

# 현재 방화벽 상태 확인
firewall-cmd --zone=public --list-all
```

### ③ 실행

```bash
chmod 744 fw_disable.sh
./fw_disable.sh
```

실행 예시:

```text
input service:
http
input port:
80
input protocol[tcp|udp]:
tcp
```

결과:

```text
services: cockpit dhcpv6-client ssh
ports:
```

HTTP 서비스 및 TCP 80번 포트의 허용 규칙이 제거된다.

---

## 6. 셸 스크립트 핵심 명령어 정리

| 명령어 | 기능 |
|---|---|
| `vi 파일명.sh` | 스크립트 생성 및 수정 |
| `chmod 744 파일명.sh` | 실행 권한 부여 |
| `./파일명.sh` | 스크립트 실행 |
| `cp 원본 대상` | 스크립트 복사 |
| `cat 파일명.sh` | 스크립트 내용 확인 |
| `read 변수명` | 사용자 입력 저장 |
| `echo "$변수명"` | 저장된 값 출력 |
| `systemctl status` | 서비스 상태 확인 |
| `firewall-cmd` | 방화벽 설정 관리 |

## 7. 실습 핵심 요약

**셸 스크립트 실행 흐름**

1. `#!/bin/bash` — Bash 인터프리터 지정
2. `echo` — 사용자에게 입력 안내
3. `read` — 입력값을 변수에 저장
4. `$변수명` — 저장된 값 참조
5. 명령어 실행 — 서비스 확인 또는 방화벽 설정
6. 결과 출력 — 실행 결과 확인

이번 실습에서는 사용자에게 서비스 이름, 포트 번호, 프로토콜을 입력받아 **셸 스크립트로 서비스 상태 조회 및 방화벽 설정을 자동화하는 방법**을 학습했다.



````


````bash
# 리눅스 셸 스크립트 실습 — iptables와 if문

## 1. 실습 목적

- `iptables`를 이용한 방화벽 규칙 설정
- `if`, `else`, `fi` 조건문 사용
- `read`를 이용한 사용자 입력 처리
- 변수를 활용한 프로토콜 및 포트 지정
- 기존 방화벽 규칙 확인 및 중복 추가 방지

---

## 2. iptables 개념

`iptables`는 리눅스에서 네트워크 패킷을 허용하거나 차단하는 방화벽 규칙을 관리하는 명령어이다.

| 명령어 | 의미 |
|---|---|
| `iptables` | 방화벽 규칙 관리 |
| `-A` | 새로운 규칙 추가(Append) |
| `-D` | 기존 규칙 삭제(Delete) |
| `-C` | 해당 규칙 존재 여부 확인(Check) |
| `INPUT` | 서버로 들어오는 패킷을 처리하는 체인 |
| `-p` | 프로토콜 지정 |
| `--dport` | 목적지 포트 지정 |
| `-j ACCEPT` | 조건에 맞는 패킷 허용 |
| `-L` | 방화벽 규칙 목록 확인 |

## 3. if문 기본 개념

`if문`은 특정 조건이 참인지 거짓인지 판단하여 실행할 명령어를 결정하는 조건문이다.

### 기본 문법

```bash
if [ 조건 ]; then
    # 조건이 참일 때 실행
else
    # 조건이 거짓일 때 실행
fi
```

- `if` : 조건문 시작
- `[ 조건 ]` : 조건 검사
- `then` : 조건이 참일 때 실행
- `else` : 조건이 거짓일 때 실행
- `fi` : if문 종료

---

## 4. iptables 방화벽 허용 스크립트 — fw_iptables_enable.sh

### ① 스크립트 생성

```bash
vi fw_iptables_enable.sh
```

### ② 전체 코드

```bash
#!/bin/bash

# 서비스 이름 입력
echo 'input service: '
read -r serv

# 포트 번호 입력
echo 'input port: '
read -r port

# 프로토콜 입력
echo 'input protocol[tcp|udp]: '
read -r protocol

# tcp 또는 udp인지 확인
if [ "$protocol" = "tcp" ] || [ "$protocol" = "udp" ]; then

    # 포트 번호가 1~65535인지 확인
    if [[ "$port" =~ ^[0-9]+$ ]] &&
       (( 10#$port >= 1 && 10#$port <= 65535 )); then

        # 기존 ACCEPT 규칙 확인
        if iptables -C INPUT -p "$protocol" --dport "$port" -j ACCEPT 2>/dev/null; then

            echo "이미 등록된 규칙입니다."

        else

            # 새로운 방화벽 허용 규칙 추가
            if iptables -A INPUT -p "$protocol" --dport "$port" -j ACCEPT; then
                echo "$serv 서비스의 $port/$protocol 규칙 추가 완료"
            else
                echo "방화벽 규칙 추가 실패"
            fi

        fi

    else
        echo "잘못된 포트 번호입니다."
    fi

else
    echo "tcp 또는 udp만 입력 가능합니다."
fi

# 현재 INPUT 체인 규칙 확인
iptables -L INPUT -n -v --line-numbers
```

### ③ 실행 방법

```bash
chmod 744 fw_iptables_enable.sh
# 스크립트에 실행 권한 부여

./fw_iptables_enable.sh
# 스크립트 실행
```

입력 예시:

```text
input service:
http
input port:
80
input protocol[tcp|udp]:
tcp
```

해당 ACCEPT 규칙이 없다면 다음 명령어가 실행된다.

```bash
iptables -A INPUT -p tcp --dport 80 -j ACCEPT
```

TCP 80번 포트로 들어오는 패킷을 허용하는 규칙을 추가한다.

---

## 5. if문 핵심 코드 분석

### ① 프로토콜 조건 검사

```bash
if [ "$protocol" = "tcp" ] || [ "$protocol" = "udp" ]; then
```

| 구문 | 의미 |
|---|---|
| `$protocol` | 입력받은 프로토콜 변수 |
| `=` | 문자열이 같은지 비교 |
| `\|\|` | OR 조건, 둘 중 하나라도 참이면 참 |
| `then` | 조건이 참일 때 실행 |

TCP 또는 UDP일 때만 다음 작업을 진행한다.

### ② 포트 번호 검사

```bash
if [[ "$port" =~ ^[0-9]+$ ]] &&
   (( 10#$port >= 1 && 10#$port <= 65535 )); then
```

- `[[ ... ]]` : Bash 조건식
- `=~` : 정규표현식 비교
- `^[0-9]+$` : 숫자로만 이루어졌는지 검사
- `&&` : AND 조건, 두 조건 모두 참이어야 함
- `10#` : 숫자를 10진수로 해석
- `>=`, `<=` : 숫자 범위 비교

포트 번호가 1부터 65535 사이일 때만 다음 명령어를 실행한다.

### ③ 기존 규칙 존재 여부 확인

```bash
if iptables -C INPUT -p "$protocol" --dport "$port" -j ACCEPT 2>/dev/null; then
```

`iptables -C`는 지정한 규칙이 존재하는지 확인한다.

- 규칙이 있으면 → `then` 실행
- 규칙이 없으면 → `else` 실행

`2>/dev/null`은 확인 과정에서 발생하는 오류 메시지를 화면에 출력하지 않도록 한다.

### ④ 새로운 규칙 추가

```bash
iptables -A INPUT -p "$protocol" --dport "$port" -j ACCEPT
```

입력된 포트와 프로토콜을 이용해 방화벽 허용 규칙을 추가한다.

---

## 6. iptables 방화벽 해제 스크립트 — fw_iptables_disable.sh

### ① 스크립트 생성

```bash
vi fw_iptables_disable.sh
```

### ② 전체 코드

```bash
#!/bin/bash

echo 'input service: '
read -r serv

echo 'input port: '
read -r port

echo 'input protocol[tcp|udp]: '
read -r protocol

# 프로토콜 및 포트 번호 확인
if [[ "$protocol" = "tcp" || "$protocol" = "udp" ]] &&
   [[ "$port" =~ ^[0-9]+$ ]] &&
   (( 10#$port >= 1 && 10#$port <= 65535 )); then

    # 기존 규칙이 존재하는지 확인
    if iptables -C INPUT -p "$protocol" --dport "$port" -j ACCEPT 2>/dev/null; then

        # 방화벽 규칙 제거
        if iptables -D INPUT -p "$protocol" --dport "$port" -j ACCEPT; then
            echo "$serv 서비스의 $port/$protocol 규칙 제거 완료"
        else
            echo "방화벽 규칙 제거 실패"
        fi

    else
        echo "등록되지 않은 규칙입니다."
    fi

else
    echo "프로토콜 또는 포트 번호가 올바르지 않습니다."
fi

# 현재 방화벽 규칙 확인
iptables -L INPUT -n -v --line-numbers
```

### ③ 실행

```bash
chmod 744 fw_iptables_disable.sh
./fw_iptables_disable.sh
```

입력 예시:

```text
input service:
http
input port:
80
input protocol[tcp|udp]:
tcp
```

실행되는 규칙 삭제 명령어:

```bash
iptables -D INPUT -p tcp --dport 80 -j ACCEPT
```

해당하는 ACCEPT 규칙 한 개를 제거한다.

---

## 7. iptables 허용 및 해제 비교

| 구분 | 허용 스크립트 | 해제 스크립트 |
|---|---|---|
| 파일명 | `fw_iptables_enable.sh` | `fw_iptables_disable.sh` |
| 목적 | 규칙 추가 | 규칙 삭제 |
| 규칙 확인 | `iptables -C` | `iptables -C` |
| 실제 작업 | `iptables -A` | `iptables -D` |
| 프로토콜 | TCP / UDP | TCP / UDP |
| 포트 지정 | `--dport` | `--dport` |
| 결과 확인 | `iptables -L` | `iptables -L` |

---

## 8. 실습 핵심 요약

**셸 스크립트 실행 과정**

1. `#!/bin/bash` — Bash 인터프리터 지정
2. `echo` — 사용자에게 입력 안내
3. `read` — 입력값을 변수에 저장
4. `if` — 입력된 프로토콜 및 포트 검사
5. `iptables -C` — 기존 방화벽 규칙 존재 여부 확인
6. `iptables -A` 또는 `-D` — 규칙 추가 및 제거
7. `iptables -L` — 실행 결과 확인

### 실습 시 참고사항

- `iptables -A`로 추가한 규칙은 별도의 영구 저장을 하지 않으면 재부팅 후 사라질 수 있다.
- `iptables -C`는 동일한 규칙의 존재 여부를 확인할 뿐, 실제 트래픽이 허용되는지까지 보장하지 않는다.
- 서버에서 firewalld가 활성화되어 있다면 iptables와 규칙이 함께 적용될 수 있으므로 주의한다.
- `iptables -A`로 추가한 규칙은 기존 차단 규칙보다 뒤에 위치할 수 있다.
- 본 실습에서 `serv` 변수는 안내 메시지에만 사용하며, 실제 방화벽 규칙은 입력된 포트와 프로토콜을 기준으로 처리한다.
- SSH 접속 중 방화벽 규칙을 수정할 때는 22번 포트 접근이 차단되지 않도록 주의한다.

**최종 정리:** 이번 실습은 Bash의 `read`, 변수 확장, `if` 조건문을 활용하여 iptables 방화벽 규칙을 자동으로 추가하고 제거하는 셸 스크립트를 작성하는 것이 목적이다.

````


```bash
history

[root@server1 LABs]# history
    1  ping 192.0.2.102
    2  ifconfig
    3  ping google.com,
    4  ping google.com
    5  vi /etc/hosts
    6  exit
    7  cd LABs/
    8  echo 'welcome to lunux' > echo-test
    9  cat echo-test
   10  echo 'welcome to lunux2' > echo-test
   11  cat echo-test
   12  set -o noclobber
   13  echo 'welcome to lunux3' > echo-test
   14  set +o noclobber
   15  echo 'welcome to lunux3' > echo-test
   16  who
   17  lsattr
   18  echo 'welcome to lunux1' > attr-test
   19  lsattr attr-test
   20  echo 'welcome to lunux2' > attr-test
   21  cat attr-test
   22  chattr +i attr-test
   23  lsattr attr-test
   24  echo 'welcome to lunux2' > attr-test
   25  chattr -i attr-test
   26  echo 'welcome to lunux3' > attr-test
   27  cd
   28  ls
   29  pwd
   30  cd LABs/
   31  alias
   32  ll
   33  cd
   34  alias mee-log='tail -f /var/log/messages'
   35  mess-log
   36  mee-log
   37  alias
   38  top
   39  clear
   40  ps -ef | grep sshd
   41  alias pschk='ps -ef | grep sshd'
   42  alias pschk
   43  pschk
   44  alias pschk='ps -ef | grep $procname'
   45  alias pschk
   46  pschk sshd
   47  pschk rsylog
   48  pwd
   49  cd LABs/
   50  alias logtime='echo [$(date +%T)] 현재 작업 디렏토리: $pwd'
   51  logtime
   52  alias logtime='echo [$(date +%T)] 현재 작업 디렏토리: $PWD'
   53  logtime
   54  clear
   55  yum -y install httpd
   56  clear
   57  systemctl status httpd
   58  systemctl start httpd
   59  systemctl status httpd
   60  curl localhost:80
   61  clear
   62  netstat -ntlp | grep 80
   63  firewall-cmd  --add-port=80/tcp --permanent
   64  firewall-cmd  --reload
   65  firewall-cmd  --list-all
   66  firewall-cmd  --remove-port=80/tcp --permanent
   67  firewall-cmd  --list-all
   68  firewall-cmd  --reload
   69  firewall-cmd  --list-all
   70  firewall-cmd  --add-port=80/tcp --permanent
   71  firewall-cmd  --reload
   72  firewall-cmd  --list-all
   73  vi index.html
   74  firewall-cmd  --list-all
   75  cp index.html /var/www/html/index.html
   76  clear
   77  ls
   78  cd 'what is your motto'
   79  cd 'What is your motto'
   80  ls
   81  vi index.html
   82  cp -r * /var/www/html
   83  cd
   84  cd LABs/
   85  ls
   86  cd /var/www/html
   87  ls
   88  pschk httpd
   89  alias pschk='ps -ef |grep -v grep | grep $procname'
   90  pschk httpd
   91  systemctl status httpd
   92  cd
   93  cd LABs/
   94  vi start-proc.sh
   95  ls -l
   96  ls-ll
   97  chmod 744 start-proc.sh
   98  ls -l
   99  ./start-proc.sh
  100  vi start-proc.sh
  101  ./start-proc.sh
  102  ls -l
  103  vi start-proc.sh
  104  ./start-proc.sh
  105  vi start-proc.sh
  106  ./start-proc.sh
  107  cat -n start-proc.sh
  108  vi start-proc.sh
  109  ./start-proc.sh
  110  vi fw_enavle.sh
  111  ls -l
  112  chmod 744 fw_enavle.sh
  113  ls -l
  114  ./ fw_enavle.sh
  115  ./fw_enavle.sh
  116  cp fw_enavle.sh fw_disable.sh
  117  vi fw_disable.sh
  118  ./fw_enavle.sh
  119  ./fw_disable.sh
  120  vi fw_disable.sh
  121  ./fw_disable.sh
  122  ./fw_enavle.sh
  123  vi fw_enavle.sh
  124  history
[root@server1 LABs]# !113
ls -l
total 2832
-rw-r--r--. 1 root root    469 Oct 15 13:54  10to20.txt
-rw-r--r--. 1 root root  27171 Oct 15 13:56  10to500.txt
-rw-r--r--. 1 root root   1047 Oct 15 15:56  20261015-sar.txt
-rw-r--r--. 1 root root     18 Oct 19 10:19  attr-test
-rw-r--r--. 1 root root     18 Oct 19 09:47  echo-test
-rwxr--r--. 1 root root    286 Oct 19 14:17  fw_disable.sh
-rwxr--r--. 1 root root    280 Oct 19 14:20  fw_enavle.sh
-rw-r--r--. 1 root root     45 Oct 19 12:03  index.html
-rw-r--r--. 1 root root     34 Oct 15 15:49  niceday
-rwx------. 1 root root   1630 Oct 15 16:55  perf_report.sh
-rw-r--r--. 1 root root    887 Oct 15 15:59  s1-sar-.txt
-rw-r--r--. 1 root root 701707 Oct 15 15:51  service3
-rw-r--r--. 1 root root 701707 Oct 15 15:52  service4
-rw-r--r--. 1 root root 701707 Oct 15 13:42  services
-rwxr--r--. 1 root root     96 Oct 19 14:05  start-proc.sh
-rw-r--r--. 1 root root   4021 Oct 15 16:56  system_performance_report.txt
-rw-r--r--. 1 root root 701707 Oct 15 13:52  test-service1.txt
drwxr-xr-x. 5 root root   4096 Oct 19 12:14 'What is your motto'

```


```bash
[root@server1 LABs]# su - kebyin
Last login: Mon Oct 19 14:50:57 KST 2026 on pts/0
[kebyin@server1 ~]$ vi .bash_profile
[kebyin@server1 ~]$ source .bash_profile
(14:58:15:server1.cloude.com-w)$. .bash_profile



vi--
# .bash_profile

# Get the aliases and functions
if [ -f ~/.bashrc ]; then
    . ~/.bashrc
fi

# User specific environment and startup programs
export PS1='[(\!)]|(\t)==@\u{\w}]\$ '


source ~/.bash_profile   ==    . ~/.bash_profile

```


시스템 레벨 설정 파일(all user)

etc/profile → 시스템 설정 값을 저장
etc/bashrc → alias, functions 를 설정하는 파일 이다


<p>
사용자 환경 파일 
</p>

<ul>
<li>
rw-------. 1 root root 81 Oct 15 15:12 .bash\_history
-rw-r--r--. 1 root root 18 Feb 12 2025 .bash\_logout
-rw-r--r--. 1 root root 141 Feb 12 2025 .bash\_profile
-rw-r--r--. 1 root root 429 Feb 12 2025 .bashrc

</li>
<li></li>
</ul>


```bash
# .bashrc

# Source global definitions
if [ -f /etc/bashrc ]; then
        . /etc/bashrc
fi

# User specific environment
if ! [[ "$PATH" =~ "$HOME/.local/bin:$HOME/bin:" ]]
then
    PATH="$HOME/.local/bin:$HOME/bin:$PATH"
fi
export PATH

# Uncomment the following line if you don't like systemctl's auto-paging feature:
# export SYSTEMD_PAGER=

# User specific aliases and functions

alias rm='rm -i'
alias cp='cp -i'
alias mv='mv -i'

alias pschk='ps -ef | grep $procname'
alias logtime='echo [$(date +%T)] 현재 작업 디렉토리: $PWD'
alias netport='netstat -nltp | grep $portnum'

~
~
~
~
~
- >>>>>>>
[root@server1 ~]# vi .bashrc
[root@server1 ~]# source .bashrc
[root@server1 ~]# alias
alias cp='cp -i'
alias egrep='grep -E --color=auto'
alias fgrep='grep -F --color=auto'
alias grep='grep --color=auto'
alias l.='ls -d .* --color=auto'
alias ll='ls -l --color=auto'
alias logtime='echo [$(date +%T)] 현재 작업 디렉토리: $PWD'
alias ls='ls --color=auto'
alias mee-log='tail -f /var/log/messages'
alias mv='mv -i'
alias pschk='ps -ef | grep $procname'
alias rm='rm -i'
alias which='(alias; declare -f) | /usr/bin/which --tty-only --read-alias --read-functions --show-tilde --show-dot'
alias xzegrep='xzegrep --color=auto'
alias xzfgrep='xzfgrep --color=auto'
alias xzgrep='xzgrep --color=auto'
alias zegrep='zegrep --color=auto'
alias zfgrep='zfgrep --color=auto'
alias zgrep='zgrep --color=auto'
[root@server1 ~]#



시스템 은 /etc/bashrc 에서 설정 해야한다 -전역설정-
. .bashrc 로 실행안된다 시스템은 source .bashrc를 해야한다
```


시나리오 A사의 시스템 관리자다. 현재 서버에 접속하는 모든사용자의 흔적 명령어등을 수집하고자 한다. 수집된 자료는 모두 증거용으로 활용된다.


```bash
[root@server1 ~]# useradd user1
[root@server1 ~]# useradd user2
[공개 제외: 인증·접속 관련 내용]
[공개 제외: 인증·접속 관련 내용]
[공개 제외: 인증·접속 관련 내용]
[공개 제외: 인증·접속 관련 내용]
[공개 제외: 인증·접속 관련 내용]
[공개 제외: 인증·접속 관련 내용]
[공개 제외: 인증·접속 관련 내용]
[공개 제외: 인증·접속 관련 내용]
[공개 제외: 인증·접속 관련 내용]
[공개 제외: 인증·접속 관련 내용]
[root@server1 ~]# vi /etc/bashrc
[root@server1 ~]# source /etc/bashrc
[root@server1 ~]# pschk reyslog
root      187195    3058  0 16:56 pts/0    00:00:00 grep --color=auto reyslog
[root@server1 ~]# vi /etc/rsyslog.conf

/bin/bash: line 1: 68: command not found

shell returned 127

Press ENTER or type command to continue
[root@server1 ~]# touch /var/log/cmdlog.log
[root@server1 ~]# systemctl restart  rsyslog.service


Oct 19 17:00:52 server1 user1[189332]: [user1][/home/user1][188877]: pwd [0]

1. 로그 하나씩 분석
로그 내용	의미
Oct 19 17:00:52	로그가 기록된 날짜와 시간
server1	로그를 기록한 서버 이름
user1	logger가 사용한 로그 식별자
[189332]	logger 프로세스 PID
[user1]	명령어를 실행한 사용자
[/home/user1]	현재 작업 디렉터리
[188877]	Bash 셸의 PID ($$)
pwd	사용자가 실행한 명령어
[0]	직전 명령어의 종료 상태 (정상 종료)

# Oct 19 17:00:52 : 로그 발생 날짜 및 시간
# server1 : 서버 호스트 이름
# user1[189332] : 로그 식별자 및 logger 프로세스 PID
# [user1] : 명령어 실행 사용자
# [/home/user1] : 현재 작업 디렉터리
# [188877] : Bash 셸 PID
# pwd : 실행한 명령어
# [0] : 명령어 정상 종료 (종료 상태 0)
```


</details>


<details markdown="1">
<summary>리눅스 서버 운용에 필요한 명령어 10/20</summary>


리눅스 서버 운용에 필요한 명령어 10/20 (원본 하위 자료)


운용업무?

상황1) Disk Full error! → R/W 작업이 중단(suspend)
            -e-commerce → 결제 중단
            해결? df /du /truncate

상황2) 느려요\~
             서버 리소스 부족 /네트워크지연  /특정 프로세스의 자원 독점
             해결?  top  → 특정 프로세스의 과대한 자원소비 관측
                         → 해당 프로세스의 자원 사용량 체크 → 제한설정 \| 코드튜닝
                         → kill -9 \_ \_ \_ \_
                         ㄴ 특정사용자에 대한 자원소비 되는게 있는지 확인 하는법
                                                                  ㄴ ss -antp \| grep ESTAB \| wc -l

상황3) 권한 설정 실수로 인한 보안 사고 
            ㄴchmod , chown, getfacl  / setfacl , ….

-명령어를 암기하지 말고, 직접 경험해라! 
-에러 메시지는 적이 아니라 가이드다!

file → 파일 타입을 볼수 있는 명령어 
file 10to20.txt


# 디스크

디스크를 포맷하는 이유는 파일 시스템을 생성하여 데이터를 체계적으로 저장하고 관리하기 위해서야.

## 1. 디스크를 포맷하는 이유

- 파일 시스템 종류: <code>ext4</code>, <code>XFS</code>, <code>NTFS</code> 등
- 파일 시스템은 데이터를 블록(Block) 단위로 관리
- 리눅스에서는 파일 시스템 블록 크기로 4KB를 많이 사용
- 단, 블록 크기는 파일 시스템과 설정에 따라 달라질 수 있음

### 블록(Block)이란?

파일 시스템에서 데이터를 저장하고 관리하는 단위

## 2. 블록 I/O란?

- \*Block I/O(Input/Output)\*\*는 디스크에 데이터를 읽거나 쓰는 작업을 의미해.
- Read: 디스크에서 데이터 읽기
- Write: 디스크에 데이터 쓰기

## 3. 디스크 성능 지표

| 지표 | 의미 |
| --- | --- |
| IOPS | 초당 처리하는 I/O 작업 수 |
| MB/s | 초당 읽거나 쓰는 데이터의 양 |
| Latency | I/O 작업 하나를 처리하는 데 걸리는 시간 |

K - M - G  -  T  -  Peta  -  Exa  -  Zeta  -  Yota


```bash
[root@server1 LABs]# ls -li
total 2832
262435 -rw-r--r--. 1 root root    469 Oct 15 13:54  10to20.txt
262436 -rw-r--r--. 1 root root  27171 Oct 15 13:56  10to500.txt
262447 -rw-r--r--. 1 root root   1047 Oct 15 15:56  20261015-sar.txt
262372 -rw-r--r--. 1 root root     18 Oct 19 10:19  attr-test
262331 -rw-r--r--. 1 root root     18 Oct 19 09:47  echo-test
262687 -rwxr--r--. 1 root root    286 Oct 19 14:17  fw_disable.sh
262688 -rwxr--r--. 1 root root    280 Oct 19 14:20  fw_enavle.sh
262403 -rw-r--r--. 1 root root     45 Oct 19 12:03  index.html
262442 -rw-r--r--. 1 root root     34 Oct 15 15:49  niceday
262453 -rwx------. 1 root root   1630 Oct 15 16:55  perf_report.sh
262448 -rw-r--r--. 1 root root    887 Oct 15 15:59  s1-sar-.txt
262445 -rw-r--r--. 1 root root 701707 Oct 15 15:51  service3
262446 -rw-r--r--. 1 root root 701707 Oct 15 15:52  service4
262430 -rw-r--r--. 1 root root 701707 Oct 15 13:42  services
262684 -rwxr--r--. 1 root root     96 Oct 19 14:05  start-proc.sh
262452 -rw-r--r--. 1 root root   4021 Oct 15 16:56  system_performance_report.txt
262434 -rw-r--r--. 1 root root 701707 Oct 15 13:52  test-service1.txt
262385 drwxr-xr-x. 5 root root   4096 Oct 19 12:14 'What is your motto'

왼쪽 숫자는 파일위치의 값이다 파일은 논리고 물리적인건 블락이다 
OS의 커널에서 관리 한다 


```

파일과 디렉터리의 차이점 
파일은 관련있는 정보들의 집합
디렉터리는 해당 디렉터리에 저장되는 파일이나 하위 디렉터리에 대한 주소(inode) 정보가 저장

# 바이너리 파일과  텍스트파일

바이너리는 명령어가 실행되서 저장되는 파일 왜 바이너리파일로 하냐면 텍스트 보다 가볍기 때문이다.

텍스트 파일은 VI 편집기로 언제든지 수정이 가능함
파일 이동할때 는 각파일의 아이노드: 주소를 보고 이동한다 


\[원본 이미지: 원본 페이지에서 확인\]

## 링크파일 (hard / soft link)

## 장치 파일 (/dev)

---

<h1>
디렉터리 계층 구조  
</h1>

<p>
/ → root
.. → 상위 디렉터리

현재 경로를 기준으로 이동하는 방식 -?  상대경로 
무조건  /로부터 출발  -? 절대경로 
</p>

자주 들어가는 파일위치
>> home → 사용자 홈 디렉터리가 생성되는 디렉터리 
>> root  → root계정의 홈 디렉터리
>> sys  →Linux 커널과 관련된 파일이 있는 디렉터리 
>> usr  → 기본 실행 파일과 라이브러리 파일, 헤더 파일등  많은 파일이 있다. 참고로 usr은 Unix System Resource의 약자 
>> boot → 부팅에 필요한 커널 파일을 가지고 있다.
>> etc → Linux 설정을 위한 각종 파일을 가지고 있다.
>> proc → 프로세스 정보 등 커널 관련 정보가 저장되는 디렉터리이다.
>> var → 시스템 운영 중에 발생하는 데이터나 로그 등이 저장되는 디렉터리이다.

# ls

<p>
ls —help
man ls   → q로 종료 
</p>

```bash
[root@server1 LABs]# ls -l
total 2836
-rw-r--r--. 1 root root    469 Oct 15 13:54  10to20.txt
-rw-r--r--. 1 root root  27171 Oct 15 13:56  10to500.txt
-rw-r--r--. 1 root root   1047 Oct 15 15:56  20261015-sar.txt
-rw-r--r--. 1 root root     18 Oct 19 10:19  attr-test
drwxr-xr-x. 3 root root   4096 Oct 20 10:48  dir1
-rw-r--r--. 1 root root     18 Oct 19 09:47  echo-test
-rwxr--r--. 1 root root    286 Oct 19 14:17  fw_disable.sh
-rwxr--r--. 1 root root    280 Oct 19 14:20  fw_enavle.sh
-rw-r--r--. 1 root root     45 Oct 19 12:03  index.html
-rw-r--r--. 1 root root     34 Oct 15 15:49  niceday
-rwx------. 1 root root   1630 Oct 15 16:55  perf_report.sh
-rw-r--r--. 1 root root    887 Oct 15 15:59  s1-sar-.txt
-rw-r--r--. 1 root root 701707 Oct 15 15:51  service3
-rw-r--r--. 1 root root 701707 Oct 15 15:52  service4
-rw-r--r--. 1 root root 701707 Oct 15 13:42  services
-rwxr--r--. 1 root root     96 Oct 19 14:05  start-proc.sh
-rw-r--r--. 1 root root   4021 Oct 15 16:56  system_performance_report.txt
-rw-r--r--. 1 root root 701707 Oct 15 13:52  test-service1.txt
drwxr-xr-x. 5 root root   4096 Oct 19 12:14 'What is your motto'

이렇게 ls -l 치면 앞에 파일 타입이 나온다 

filetype       
-              rw-         r--      r-- 
d              rwx         r-x      r-x
```


<p>
mkdir test1 test2 test3   → 이렇게 한칸뛰고 여러개 한번에 만들수 있다 
예를 들어 한번에 10개 파일에 백업파일을 만드려고 한다 
</p>

mkdir backup\_\{01..10\}  >>이런식으로 만들면 된다.
응용해서 보면 이렇게 만들수 있다

```bash
[root@server1 LABs]# mkdir -p project/{src,js,css}
[root@server1 LABs]# tree
.
├── 10to20.txt
├── 10to500.txt
├── 20261015-sar.txt
├── attr-test
├── dir1
│   └── dir2
│       └── dir3
│           └── dir4
│               └── dir5
│                   └── a.txt
├── echo-test
├── fw_disable.sh
├── fw_enavle.sh
├── index.html
├── niceday
├── perf_report.sh
├── project
│   ├── css
│   ├── js
│   └── src


```

```bash
[root@server1 LABs]# mkdir webtest && cd $_
[root@server1 webtest]#
파일을 만들고 바로 들어가라는 명령어 
```

```bash
[root@server1 webtest]# mkdir project_{frontend,backend}_{dev,prod}
[root@server1 webtest]# tree
.
├── project_backend_dev
├── project_backend_prod
├── project_frontend_dev
└── project_frontend_prod
이런식으로도 응용이 가능하다 .

```

```bash
rm -rf 
하위 디렉토리까지 다 삭제해라 
```

```bash
cat 명령어는 다 보여주지만 아래 명령어로 페이지네이션으로 보여준다 
-- 스페이스바로는 1줄씩 넘길수 있고 엔터로는 페이지네이션으로 넘긴다.
[root@server1 ~]# more /etc/services
[root@server1 ~]# less /etc/services
```

```bash
--실시간으로 로그를 팔로잉 한다 -- 푸티로 접속해보니로그 뜨는것을 확인 가능하다 

[root@server1 ~]# tail -f /var/log/secure
Oct 20 09:07:14 server1 sshd[1300]: Server listening on :: port 22.
Oct 20 09:07:14 server1 (systemd)[1614]: pam_unix(systemd-user:session): session opened for user gdm(uid=42) by gdm(uid=0)
Oct 20 09:07:15 server1 gdm-launch-environment][1505]: pam_unix(gdm-launch-environment:session): session opened for user gdm(uid=42) by (uid=0)
[공개 제외: 인증·접속 관련 내용]
Oct 20 09:07:18 server1 (systemd)[3030]: pam_unix(systemd-user:session): session opened for user root(uid=0) by root(uid=0)
Oct 20 09:07:18 server1 sshd-session[1340]: pam_unix(sshd:session): session opened for user root(uid=0) by root(uid=0)
[공개 제외: 인증·접속 관련 내용]
Oct 20 09:07:18 server1 sshd-session[3026]: pam_unix(sshd:session): session opened for user root(uid=0) by root(uid=0)
Oct 20 09:28:03 server1 su[16947]: pam_unix(su-l:session): session opened for user kebyin(uid=1000) by root(uid=0)
Oct 20 09:31:42 server1 su[16947]: pam_unix(su-l:session): session closed for user kebyin
Oct 20 11:53:07 server1 sshd-session[76923]: Invalid user kevyin from 192.0.2.102 port 38816
Oct 20 11:53:20 server1 sshd-session[76923]: pam_unix(sshd:auth): check pass; user unknown
Oct 20 11:53:20 server1 sshd-session[76923]: pam_unix(sshd:auth): authentication failure; logname= uid=0 euid=0 tty=ssh ruser= rhost=192.0.2.102
[공개 제외: 인증·접속 관련 내용]
Oct 20 11:53:27 server1 sshd-session[76923]: pam_unix(sshd:auth): check pass; user unknown
[공개 제외: 인증·접속 관련 내용]
Oct 20 11:53:37 server1 sshd-session[76923]: pam_unix(sshd:auth): check pass; user unknown
[공개 제외: 인증·접속 관련 내용]
Oct 20 11:53:39 server1 sshd-session[76923]: Connection closed by invalid user kevyin 192.0.2.102 port 38816 [preauth]
Oct 20 11:53:39 server1 sshd-session[76923]: PAM 2 more authentication failures; logname= uid=0 euid=0 tty=ssh ruser= rhost=192.0.2.102

```

```bash
Q1
현재 운영중인 웹서버의 접근 기록 파일을 /BACKUP/access.log로 복사 저장한후 
server3의 BACKUP로 전달(SCP) 하세요

cp /var/log/httpd/access_log /BACKUP/access.log
scp /BACKUP/access.log server3:/BACKUP

Q2
server1 의 LABs 디렉터리를 server3의 /BACKUP 경로로 복사 하세요

---------------------결과--------------------

# Linux 파일 백업 및 SCP 원격 전송 실습

# ========================================
# Q1. Apache 웹서버 접근 로그 백업
# ========================================

# 목적
# 웹서버에 HTTP 요청을 보낸 클라이언트의
# IP, 접속 시간, 요청 URL, 응답 코드 등이
# 기록된 로그 파일을 백업하고 server3으로 전송


# 1. 웹서버 접근 로그 확인
cat /var/log/httpd/access_log
# 1-1 실시간 웹서버 접근 로그 확인
tail -f /var/log/httpd/access_log

# 2. 접근 로그 파일 백업 (server1)
cp /var/log/httpd/access_log /BACKUP/access.log

# cp : 파일 복사
# /var/log/httpd/access_log : 원본 로그 파일
# /BACKUP/access.log : 백업 파일 경로


# 3. server3으로 로그 파일 전송 (server1)
scp /BACKUP/access.log server3:/BACKUP/

# scp : SSH를 이용한 원격 파일 복사
# /BACKUP/access.log : 전송할 원본 파일
# server3:/BACKUP/ : server3의 저장 경로


# 4. 백업 파일 확인 (server3)
ls -l /BACKUP/access.log


# ========================================
# Q2. LABs 디렉터리 백업 및 원격 전송
# ========================================

# 목적
# server1의 LABs 디렉터리 전체를
# 백업한 후 server3으로 전송


# 1. LABs 디렉터리 백업 (server1)
cp -r /root/LABs /BACKUP/BACKLABs

# cp : 파일 및 디렉터리 복사
# -r : 하위 디렉터리와 파일까지 복사
# /root/LABs : 원본 디렉터리
# /BACKUP/BACKLABs : 백업 경로


# 2. server3으로 디렉터리 전송 (server1)
scp -r /BACKUP/BACKLABs server3:/BACKUP/

# scp : 원격 서버로 파일 전송
# -r : 디렉터리 전체 전송
# /BACKUP/BACKLABs : 전송할 디렉터리
# server3:/BACKUP/ : 원격 저장 경로


# 3. 전송 결과 확인 (server3)
ls -al /BACKUP/BACKLABs


# ========================================
# 절대경로와 상대경로
# ========================================

# 현재 위치가 /root일 경우

# 절대경로
cp -r /root/LABs /BACKUP/BACKLABs

# 상대경로
cp -r LABs ../BACKUP/BACKLABs

# / : 최상위 디렉터리
# . : 현재 디렉터리
# .. : 상위 디렉터리
# ~ : 현재 사용자의 홈 디렉터리


# ========================================
# 주요 명령어 정리
# ========================================

# pwd     : 현재 디렉터리 확인
# ls -al  : 파일 및 디렉터리 상세 확인
# cat     : 파일 내용 출력
# cp      : 같은 서버 내 파일 복사
# cp -r   : 같은 서버 내 디렉터리 전체 복사
# scp     : SSH를 이용한 원격 파일 복사
# scp -r  : 원격 서버로 디렉터리 전체 복사
# ssh     : 원격 서버 접속


# ========================================
# 최종 정리
# ========================================

# Q1 : 접근 로그 확인 → cp → scp → 확인
# Q2 : LABs 폴더 → cp -r → scp -r → 확인

# cp  = 같은 서버에서 복사
# scp = 다른 서버로 복사
# -r  = 디렉터리 전체 복사

# 주의사항
# 1. server1과 server3의 /BACKUP은 미리 생성
# 2. 전송 계정에 읽기/쓰기 권한 필요
# 3. BACKLABs가 이미 존재하면 그 안에
#    LABs 디렉터리가 중첩될 수 있음
# 4. SCP는 이동이 아닌 복사이므로 원본 유지
```


```bash
rm  == 롤백이 안된다
반드시 상위 직급자에게 보고 후 수행 바람!

기능 -> 파일을 삭제한다

alias rm = rm -i   << 이렇게 자체적으로 붙어있어 파일을 삭제할떄 i명령어 떄문에 
                        물어본다 삭제할것인지
  rm 은 파일 삭제고
  디렉터리 삭제 하려면 rm -rf를 붙여 삭제 해야한다
```

# 파일링크

```bash

소프트링크  == 바로가기키 가 목적
[root@server1 LABs]# mkdir link-test && cd $_
[root@server1 link-test]# touch sfile
[root@server1 link-test]# ls -l
total 0
-rw-r--r--. 1 root root 0 Oct 20 13:40 sfile
[root@server1 link-test]# ln -s sfile sfile-link
[root@server1 link-test]# ls -l
total 0
-rw-r--r--. 1 root root 0 Oct 20 13:40 sfile
lrwxrwxrwx. 1 root root 5 Oct 20 13:40 sfile-link -> sfile

윈도우에 바로가기 키랑 똑같다 만약 sfile 을 삭제하면 화살표로 가리키고 있는부분이 
빨간색으로 바뀐다 

[공개 제외: 인증·접속 관련 내용]


[root@server1 ~]# useradd atom1
[root@server1 ~]# adduser atom2
[root@server1 ~]#
[root@server1 ~]# which useradd
/usr/sbin/useradd
[root@server1 ~]# which adduser
/usr/sbin/adduser
[root@server1 ~]# ls -l /usr/sbin/useradd
-rwxr-xr-x. 1 root root 141384 Feb 23  2026 /usr/sbin/useradd
[root@server1 ~]# ls -l /usr/sbin/adduser
lrwxrwxrwx. 1 root root 7 Feb 23  2026 /usr/sbin/adduser -> useradd

->>>> 이렇게 소프트 링크로 아이노드 번호도 다르고 소프트링크에 대한 원본이
      없어지면 소프트링크가 의미가 없어진다 이처럼 단축키가 어려운것도 이렇게 
      소프트링크로 설정을 할수가 있다
      
```

# 하드링크

```bash
[root@server1 ~]# touch hfile
[root@server1 ~]# mkdir hdir
[root@server1 ~]# ln hfile hfile-link
[root@server1 ~]# ls -li
total 60
262152 -rw-------. 1 root root 1473 Oct 14 16:24 anaconda-ks.cfg
262154 drwxr-xr-x. 2 root root 4096 Oct 15 10:32 Desktop
262158 drwxr-xr-x. 2 root root 4096 Oct 15 10:32 Documents
262155 drwxr-xr-x. 2 root root 4096 Oct 15 10:32 Downloads
262706 drwxr-xr-x. 2 root root 4096 Oct 20 13:50 hdir
262705 -rw-r--r--. 2 root root    0 Oct 20 13:50 hfile
262705 -rw-r--r--. 2 root root    0 Oct 20 13:50 hfile-link
262429 drwxr-xr-x. 7 root root 4096 Oct 20 13:40 LABs
262159 drwxr-xr-x. 2 root root 4096 Oct 15 10:32 Music
262160 drwxr-xr-x. 2 root root 4096 Oct 15 10:32 Pictures
262157 drwxr-xr-x. 2 root root 4096 Oct 15 10:32 Public
262451 -rw-r--r--. 1 root root 2852 Oct 15 16:42 s1-resource-2026-10-15.txt
262450 -rw-r--r--. 1 root root 1047 Oct 15 16:05 s1-sar-2026-10-15.txt
262449 -rw-r--r--. 1 root root  329 Oct 15 16:00 s1-sar-.txt
262156 drwxr-xr-x. 2 root root 4096 Oct 15 10:32 Templates
262437 drwxr-xr-x. 2 root root 4096 Oct 15 14:34 test
262161 drwxr-xr-x. 2 root root 4096 Oct 15 10:32 Videos
[root@server1 ~]#
[root@server1 ~]#
[root@server1 ~]# rm -rf hfile
[root@server1 ~]# ls -li
total 60
262152 -rw-------. 1 root root 1473 Oct 14 16:24 anaconda-ks.cfg
262154 drwxr-xr-x. 2 root root 4096 Oct 15 10:32 Desktop
262158 drwxr-xr-x. 2 root root 4096 Oct 15 10:32 Documents
262155 drwxr-xr-x. 2 root root 4096 Oct 15 10:32 Downloads
262706 drwxr-xr-x. 2 root root 4096 Oct 20 13:50 hdir
262705 -rw-r--r--. 1 root root    0 Oct 20 13:50 hfile-link
262429 drwxr-xr-x. 7 root root 4096 Oct 20 13:40 LABs
262159 drwxr-xr-x. 2 root root 4096 Oct 15 10:32 Music
262160 drwxr-xr-x. 2 root root 4096 Oct 15 10:32 Pictures
262157 drwxr-xr-x. 2 root root 4096 Oct 15 10:32 Public
262451 -rw-r--r--. 1 root root 2852 Oct 15 16:42 s1-resource-2026-10-15.txt
262450 -rw-r--r--. 1 root root 1047 Oct 15 16:05 s1-sar-2026-10-15.txt
262449 -rw-r--r--. 1 root root  329 Oct 15 16:00 s1-sar-.txt
262156 drwxr-xr-x. 2 root root 4096 Oct 15 10:32 Templates
262437 drwxr-xr-x. 2 root root 4096 Oct 15 14:34 test
262161 drwxr-xr-x. 2 root root 4096 Oct 15 10:32 Videos
[root@server1 ~]#
[root@server1 ~]# ln hdir hdir-link
ln: hdir: hard link not allowed for directory

하드링크는 아이노드 번호가 같고 원본이 삭제되어도 문제가 없다 
디렉토리로 하드링크를 못만든다 왜냐하면 무한순환 발생할수도 있어서 


```

# grep

```bash
[root@server1 ~]# ps -ef | grep httpd
root       79805       1  0 11:59 ?        00:00:00 /usr/sbin/httpd -DFOREGROUND
apache     79935   79805  0 12:00 ?        00:00:00 /usr/sbin/httpd -DFOREGROUND
apache     79936   79805  0 12:00 ?        00:00:02 /usr/sbin/httpd -DFOREGROUND
apache     79937   79805  0 12:00 ?        00:00:01 /usr/sbin/httpd -DFOREGROUND
apache     79939   79805  0 12:00 ?        00:00:01 /usr/sbin/httpd -DFOREGROUND
root       81941    3052  0 12:04 pts/0    00:00:00 tail -f /var/log/httpd/access_log
apache     82408   79805  0 12:05 ?        00:00:01 /usr/sbin/httpd -DFOREGROUND
root      131084   82141  0 14:01 pts/1    00:00:00 grep --color=auto httpd
[root@server1 ~]# ss -antp | grep estab
[root@server1 ~]# ss -antp | grep -i estab
ESTAB  0      0      192.0.2.101:22    192.0.2.1:58678 users:(("sshd-session",pid=3051,fd=4),("sshd-session",pid=3026,fd=4))
ESTAB  0      0      192.0.2.101:22    192.0.2.1:58653 users:(("sshd-session",pid=3049,fd=4),("sshd-session",pid=1340,fd=4))
ESTAB  0      0      192.0.2.101:22    192.0.2.1:59748 users:(("sshd-session",pid=82148,fd=4),("sshd-session",pid=82137,fd=4))
ESTAB  0      64     192.0.2.101:22    192.0.2.1:59747 users:(("sshd-session",pid=82140,fd=4),("sshd-session",pid=82130,fd=4))
[root@server1 ~]#

이렇게 조회가 가능하다   |   이표시는 AND연산자라고 생각하면 된다 -i 는
대소문자 구분 안하고 검색되게 끔 할수 있다.


[root@server1 ~]# ps -ef | grep rsyslogd
root        1374       1  0 09:07 ?        00:00:01 /usr/sbin/rsyslogd -n
root      132688   82141  0 14:05 pts/1    00:00:00 grep --color=auto rsyslogd
[root@server1 ~]# ps -ef | grep -v grep | grep rsyslogd
root        1374       1  0 09:07 ?        00:00:01 /usr/sbin/rsyslogd -n
[root@server1 ~]#

또한 이렇게 -v로 해당 문자가 포함된 줄을 제한해서 보여줘라라는뜻이다 

--------------------------------------------
[root@server1 ~]# cat << 'EOF' > server.log
[2026-06-06 10:00:01] [INFO] Server started successfully on port 8080
[2026-06-06 10:05:22] [WARNING] High memory usage detected: 85%
[2026-06-06 10:10:45] [ERROR] Database connection timeout (IP: 198.51.100.50)
[2026-06-06 10:11:00] [INFO] User login success: user_id=admin
[2026-06-06 10:15:30] [ERROR] NullPointerException in payment module
[2026-06-06 10:20:00] [DEBUG] Cache cleared by system
[2026-06-06 10:25:12] [FATAL] Disk full on /var/log partition
EOF

[root@server1 ~]# cat -n server.log
     1  [2026-06-06 10:00:01] [INFO] Server started successfully on port 8080
     2  [2026-06-06 10:05:22] [WARNING] High memory usage detected: 85%
     3  [2026-06-06 10:10:45] [ERROR] Database connection timeout (IP: 198.51.100.50)
     4  [2026-06-06 10:11:00] [INFO] User login success: user_id=admin
     5  [2026-06-06 10:15:30] [ERROR] NullPointerException in payment module
     6  [2026-06-06 10:20:00] [DEBUG] Cache cleared by system
     7  [2026-06-06 10:25:12] [FATAL] Disk full on /var/log partition
  번호까지 출력해서 보여준다   
  
[root@server1 ~]# grep -n "ERROR" server.log
3:[2026-06-06 10:10:45] [ERROR] Database connection timeout (IP: 198.51.100.50)
5:[2026-06-06 10:15:30] [ERROR] NullPointerException in payment module

[root@server1 ~]# grep -n -i "ERROR" server.log
3:[2026-06-06 10:10:45] [ERROR] Database connection timeout (IP: 198.51.100.50)
5:[2026-06-06 10:15:30] [ERROR] NullPointerException in payment module
-> 대소문자 구분 안하고 출력 번호까지 출력

[root@server1 ~]# grep -ni "ERROR" server.log
3:[2026-06-06 10:10:45] [ERROR] Database connection timeout (IP: 198.51.100.50)
5:[2026-06-06 10:15:30] [ERROR] NullPointerException in payment module
-> 붙여서 해도 상관없는걸 보여줌


[root@server1 ~]# grep -vin "INFO" server.log
2:[2026-06-06 10:05:22] [WARNING] High memory usage detected: 85%
3:[2026-06-06 10:10:45] [ERROR] Database connection timeout (IP: 198.51.100.50)
5:[2026-06-06 10:15:30] [ERROR] NullPointerException in payment module
6:[2026-06-06 10:20:00] [DEBUG] Cache cleared by system
7:[2026-06-06 10:25:12] [FATAL] Disk full on /var/log partition
-> 배웠던걸 활용해서 INFO를 제외한 나머지 출력 
[공개 제외: 인증·접속 관련 내용]


[root@server1 ~]# grep -C 1 -i 'fatal' server.log
[2026-06-06 10:20:00] [DEBUG] Cache cleared by system
[2026-06-06 10:25:12] [FATAL] Disk full on /var/log partition
--> 이런식으로 -C 1 이렇게 하면 에러로그가 나올시 그위에 파탈로그 1개를 보여준다
    에러 대응 할때 무조건 필수
    
[root@server1 ~]# grep -E -i "error|fatal" server.log
[2026-06-06 10:10:45] [ERROR] Database connection timeout (IP: 198.51.100.50)
[2026-06-06 10:15:30] [ERROR] NullPointerException in payment module
[2026-06-06 10:25:12] [FATAL] Disk full on /var/log partition
-> 이렇게 | == or 조건으로 에러를 찾을수도 있다 

[root@server1 ~]# grep -ni "error" server.log | wc -l
2
에러가 몇건인지 확인 하고 싶다면 wc -l 을 추가해서 치면 된다 


# grep : 기본 정규표현식 검색
grep 'error' test.txt

# egrep = grep -E
# 확장 정규표현식 사용
grep -E 'error|warning' test.txt

# fgrep = grep -F
# 특수문자를 해석하지 않고 그대로 검색
grep -F 'error|warning' test.txt

# grep -v : 해당 문자열이 포함된 줄 제외
grep -v 'error' test.txt

# grep -i : 대소문자 구분 없이 검색
grep -i 'ERROR' test.txt

# grep -n : 검색 결과의 줄 번호 출력
grep -n 'error' test.txt
```

# find 명령어

```bash
find 경로 검색조건 [동작]
-type 파일종류 : 디렉터리 OR 파일
-user loginID : 지정한 사용자가 소유한 모든 파일을 검색한다.
-perm 접근 권한 : 지정한 사용권한과 일치하는 파일을 검색한다.


find /  -> / 부터 하위까지 모든 경로에서 찾아라 
-type f -> 파일찾아라(d)
\( -perm -04000 -o -perm -02000 \) ->4000 or 2000 권한을 갖은 파일 찾아라
-exec ls -l {} \;
 |
 /bin/mail -s "SUID/SGID LIST" root

------>실습

[root@server1 ~]# dnf -y install epel-release
[root@server1 ~]# dnf makecache
[root@server1 ~]# dnf -y install sendmail sendmail-cf
[root@server1 ~]# systemctl enable sendmail.service
[root@server1 ~]# systemctl  start  sendmail.service
[root@server1 ~]# systemctl  status sendmail.service
[root@server1 ~]# cd LABs/
[root@server1 LABs]# ./fw_enavle.sh
input service:
(없음)
input port:
25
input protocol[tcp|udp]:
tcp
Error: INVALID_SERVICE: Zone 'public': '' not among existing services
success
success
public (default, active)
  target: default
  ingress-priority: 0
  egress-priority: 0
  icmp-block-inversion: no
  interfaces: enp0s3 enp0s8
  sources:
  services: cockpit dhcpv6-client http ssh
  ports: 80/tcp 25/tcp
  protocols:
  forward: yes
  masquerade: no
  forward-ports:
  source-ports:
  icmp-blocks:
  rich rules:
[root@server1 LABs]# echo "Test email from Sendmail on Rocky Linux" | mail -s "Test Email" root
bash: mail: command not found...
Install package 's-nail' to provide command 'mail'? [N/y] y


 * Waiting in queue...
 * Loading list of packages....
The following packages have to be installed:
 s-nail-14.9.24-12.el10.x86_64  Environment for sending and receiving mail, providing functionality of POSIX mailx
Proceed with changes? [N/y] y


 * Waiting in queue...
 * Waiting for authentication...
 * Waiting in queue...
 * Downloading packages...
 * Requesting data...
 * Testing changes...
 * Installing packages...
s-nail: Null message body; hope that's ok


You have mail in /var/spool/mail/root
[root@server1 LABs]#
[root@server1 LABs]# find / -type f \( -perm -04000 -o -perm -02000 \) -exec ls -l {} \; | /bin/mail -s "SUID/SGID LIST" root
find: ‘/run/user/42/doc’: Permission denied
find: ‘/proc/163189/task/163189/fdinfo/5’: No such file or directory
find: ‘/proc/163189/fdinfo/6’: No such file or directory
[root@server1 LABs]# vi /vYou have new mail in /var/spool/mail/root
[root@server1 LABs]# vi /var/spool/mail/root


```

# 퀴즈

```bash
1./etc 디렉토리에서 10k 파일이나 디렉토리의 모든 파일을 찾아 /tmp/findfiles 디렉토
리로 복사 합니다.

[root@server1 ~]# mkdir -p /tmp/findfiles
[root@server1 ~]# find /etc/ -type f -size 10k -exec cp {} /tmp/findfiles \;
[root@server1 ~]# find /etc/ -type d -size 10k -exec cp -r {} /tmp/findfiles \;
[root@server1 ~]# ls -lh /tmp/findfiles/
total 216K
-rwxr-xr-x. 1 root root 9.2K Oct 20 15:28 00_header
-rw-r--r--. 1 root root 9.3K Oct 20 15:28 cs.ttb
-rw-r--r--. 1 root root 9.6K Oct 20 15:28 de.ttb
-rw-r--r--. 1 root root 9.5K Oct 20 15:28 en_GB.ttb
-rw-r--r--. 1 root root 9.2K Oct 20 15:28 en_US.ttb
-rw-r--r--. 1 root root 9.2K Oct 20 15:28 fi.ttb
-rw-r--r--. 1 root root 9.1K Oct 20 15:28 fr_CA.ttb
-rw-r--r--. 1 root root 9.3K Oct 20 15:28 fr_FR.ttb
-rw-r--r--. 1 root root 9.2K Oct 20 15:28 is.ttb
-rw-r--r--. 1 root root 9.2K Oct 20 15:28 it.ttb
-rw-r--r--. 1 root root 9.7K Oct 20 15:28 nl_BE.ttb
-rw-r--r--. 1 root root 9.2K Oct 20 15:28 nl_NL.ttb
-rw-r--r--. 1 root root 9.5K Oct 20 15:28 pl.ttb
-rw-r--r--. 1 root root 9.2K Oct 20 15:28 pt.ttb
-rw-r--r--. 1 root root 9.7K Oct 20 15:28 _python-argcomplete
-rw-r--r--. 1 root root 9.6K Oct 20 15:28 sl.ttb
-r--r--r--. 1 root root 9.4K Oct 20 15:28 s-nail.rc
-rw-r--r--. 1 root root  10K Oct 20 15:28 xmldsig-core-schema.xsd
[root@server1 ~]#

설명->


-------------------------------
2. 소유자가 kebyin 인 모든 파일이나 디렉토리를 찾아 /tmp/findfiles 디렉토리로
복사합니다 /etc 내에 kevin 소유 파일이 없으면 출력 결과 없음
[root@server1 ~]# find /etc -type f -user kebyin -exec cp {} /tmp/findfiles \;
[root@server1 ~]# find /etc -type d -user kebyin -exec cp -r {} /tmp/findfiles \;
[root@server1 ~]# ls -lh /tmp/findfiles/
total 216K
-rwxr-xr-x. 1 root root 9.2K Oct 20 15:28 00_header
-rw-r--r--. 1 root root 9.3K Oct 20 15:28 cs.ttb
-rw-r--r--. 1 root root 9.6K Oct 20 15:28 de.ttb
-rw-r--r--. 1 root root 9.5K Oct 20 15:28 en_GB.ttb
-rw-r--r--. 1 root root 9.2K Oct 20 15:28 en_US.ttb
-rw-r--r--. 1 root root 9.2K Oct 20 15:28 fi.ttb
-rw-r--r--. 1 root root 9.1K Oct 20 15:28 fr_CA.ttb
-rw-r--r--. 1 root root 9.3K Oct 20 15:28 fr_FR.ttb
-rw-r--r--. 1 root root 9.2K Oct 20 15:28 is.ttb
-rw-r--r--. 1 root root 9.2K Oct 20 15:28 it.ttb
-rw-r--r--. 1 root root 9.7K Oct 20 15:28 nl_BE.ttb
-rw-r--r--. 1 root root 9.2K Oct 20 15:28 nl_NL.ttb
-rw-r--r--. 1 root root 9.5K Oct 20 15:28 pl.ttb
-rw-r--r--. 1 root root 9.2K Oct 20 15:28 pt.ttb
-rw-r--r--. 1 root root 9.7K Oct 20 15:28 _python-argcomplete
-rw-r--r--. 1 root root 9.6K Oct 20 15:28 sl.ttb
-r--r--r--. 1 root root 9.4K Oct 20 15:28 s-nail.rc
-rw-r--r--. 1 root root  10K Oct 20 15:28 xmldsig-core-schema.xsd
[root@server1 ~]#

설명->

{}와 \;를 사용하는 이유


추가로 알아두면 좋은 명령어

한번에 처리하는명령어
ㄴ find /etc \( -type d -o -type f \) -size 10k -exec cp {} /tmp/findfiles \;
ㄴ find /etc \( -type d -o -type f \) -user kevyin -exec cp {} /tmp/findfiles \;
```

# \$PATH → 절대경로

```bash
$PATH ($PATH 환경변수)
useradd 나 find와 같이 리눅스의 명령어들은 $PATH 설정된 명령어여서 바로 실행 가능
하다

[root@server1 ~]# echo $PATH
/root/.local/bin:/root/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin
  ㄴ 절대경로($PATH)에 포함된 실행파일은 시스템 전역에서 실행 가능하다.
  
  
  
  
1번쨰 등록하는방법  
[root@server1 LABs]# PATH=$PATH:/root/LABs
[root@server1 LABs]# echo $PATH
/root/.local/bin:/root/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/root/LABs

2번째 등록하는 방법
[root@server1 LABs]# cd
[root@server1 ~]# ls
anaconda-ks.cfg  Desktop  Documents  Downloads  hdir  hfile-link  LABs  Music  Pictures  Public  s1-resource-2026-10-15.txt  s1-sar-2026-10-15.txt  s1-sar-.txt  server.log  Templates  test  Videos
[root@server1 ~]# mkdir bin && cd $_
[root@server1 bin]# pwd
/root/bin
[root@server1 bin]# cp ../LABs/*.sh
cp: target '../LABs/time.sh': Not a directory
[root@server1 bin]# ls
[root@server1 bin]# cp ../LABs/*.sh .
[root@server1 bin]# ls
fw_disable.sh  fw_enavle.sh  perf_report.sh  start-proc.sh  time.sh
[root@server1 bin]#


------
사용자 PATH 등록하여 사용자들이 LABs 폴더 안에 있는 실행가능한 쉘 스크립트를 어디에
서나 실행 가능하다

[root@server1 ~]# vi .bash_profile
[root@server1 ~]# pwd
/root
[root@server1 ~]# . .bash_profile
[root@server1 ~]# echo $PATH
/root/.local/bin:/root/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/root/LABs:/root/LABs
[root@server1 ~]#


```


# 오라클 설정방법

```bash
설명 ->

[root@server1 ~]# useradd oracle
[root@server1 ~]# mkdir -p /u01/app/oracle/product/19.2.0/db_1/bin
[root@server1 ~]# chown -R oracle:oracle /u01
[root@server1 ~]# ls -l
total 68
-rw-------. 1 root root 1473 Oct 14 16:24 anaconda-ks.cfg
drwxr-xr-x. 2 root root 4096 Oct 20 16:01 bin
drwxr-xr-x. 2 root root 4096 Oct 15 10:32 Desktop
drwxr-xr-x. 2 root root 4096 Oct 15 10:32 Documents
drwxr-xr-x. 2 root root 4096 Oct 15 10:32 Downloads
drwxr-xr-x. 2 root root 4096 Oct 20 13:50 hdir
-rw-r--r--. 1 root root    0 Oct 20 13:50 hfile-link
drwxr-xr-x. 7 root root 4096 Oct 20 15:54 LABs
drwxr-xr-x. 2 root root 4096 Oct 15 10:32 Music
drwxr-xr-x. 2 root root 4096 Oct 15 10:32 Pictures
drwxr-xr-x. 2 root root 4096 Oct 15 10:32 Public
-rw-r--r--. 1 root root 2852 Oct 15 16:42 s1-resource-2026-10-15.txt
-rw-r--r--. 1 root root 1047 Oct 15 16:05 s1-sar-2026-10-15.txt
-rw-r--r--. 1 root root  329 Oct 15 16:00 s1-sar-.txt
-rw-r--r--. 1 root root  459 Oct 20 14:08 server.log
drwxr-xr-x. 2 root root 4096 Oct 15 10:32 Templates
drwxr-xr-x. 2 root root 4096 Oct 15 14:34 test
drwxr-xr-x. 2 root root 4096 Oct 15 10:32 Videos
[root@server1 ~]# ls -l /
total 80
dr-xr-xr-x.   2 root   root    4096 Apr  2  2025 afs
drwxr-xr-x.   4 root   root    4096 Oct 20 12:10 BACKUP
lrwxrwxrwx.   1 root   root       7 Apr  2  2025 bin -> usr/bin
dr-xr-xr-x.   5 root   root    4096 Oct 16 09:27 boot
drwxr-xr-x.   2 root   root       6 Oct 14 16:17 DATA
drwxr-xr-x.  18 root   root    3320 Oct 20 09:07 dev
drwxr-xr-x. 157 root   root   12288 Oct 20 16:17 etc
drwxr-xr-x.  10 root   root    4096 Oct 20 16:17 home
lrwxrwxrwx.   1 root   root       7 Apr  2  2025 lib -> usr/lib
lrwxrwxrwx.   1 root   root       9 Apr  2  2025 lib64 -> usr/lib64
drwx------.   2 root   root   16384 Oct 14 16:17 lost+found
drwxr-xr-x.   2 root   root    4096 Apr  2  2025 media
drwxr-xr-x.   2 root   root    4096 Apr  2  2025 mnt
drwxr-xr-x.   3 root   root    4096 Oct 15 12:28 opt
dr-xr-xr-x. 326 root   root       0 Oct 20 09:07 proc
dr-xr-x---.  18 root   root    4096 Oct 20 16:16 root
drwxr-xr-x.  55 root   root    1540 Oct 20 15:17 run
lrwxrwxrwx.   1 root   root       8 Apr  2  2025 sbin -> usr/sbin
drwxr-xr-x.   2 root   root    4096 Apr  2  2025 srv
dr-xr-xr-x.  13 root   root       0 Oct 20 09:07 sys
drwxrwxrwt.  18 root   root    4096 Oct 20 16:16 tmp
drwxr-xr-x.   3 oracle oracle  4096 Oct 20 16:18 u01
drwxr-xr-x.  12 root   root    4096 Oct 14 16:18 usr
drwxr-xr-x.  21 root   root    4096 Oct 19 11:48 var
[root@server1 ~]# su - oracle
[oracle@server1 ~]$ vi .bash_profile
[oracle@server1 ~]$ . .bash_profile
[oracle@server1 ~]$ env | grep ORACLE
ORACLE_HOME=/u01/app/oracle/product/19.2.0/db_1
[oracle@server1 ~]$ echo $PATH
/home/oracle/.local/bin:/home/oracle/bin:/usr/local/bin:/usr/bin:/usr/local/sbin:/usr/sbin:/home/oracle/.local/bin:/home/oracle/bin:/u01/app/oracle/product/19.2.0/db_1/bin
[oracle@server1 ~]$ vi sqlplus
[oracle@server1 ~]$ vi sqlplus
[oracle@server1 ~]$ chmod +x sqlplus
[oracle@server1 ~]$ mv sqlplus /u
u01/ usr/
[oracle@server1 ~]$ mv sqlplus /u
u01/ usr/
[공개 제외: 인증·접속 관련 내용]
[oracle@server1 ~]$ sqlplus
DB connection.
SQL>
[oracle@server1 ~]$
```

# 권한-chmod 777

```bash
directory 의 기본 권한은 755 = 777 -022(umask)
file 의 기본 권한은 644 = 666 -022(umask)

umask 를 조절할수가 있다 umask 가 올라갈수록 보안이 올라간다
```

# IP계산방법 - 2진수

```bash
192.0.2.101 -> IP 계산 방법이 2진수로 처리
-> CIDR 계산법
100이라는 10진수가 있다
```


회의 


</details>


<details markdown="1">
<summary>Process</summary>


Process (원본 하위 자료)

자원(CPU,Memory,Disk,Network) 소비에 대한 모니터링
스케쥴러? 업무 자동화 (특정명령어)


프로세스: 현재 시스템에서 실행 중인 프로그램

ㄴ 프로그램이 코드집합이면 프로세스는 프로그램을 실행시켜 정적인 프로그램이 동적으로
변환되어 실행되는 상태를 의미, 즉 컴퓨터에서 작업(동작) 중인 프로그램을 의미

```bash
[root@server1 etc]# ps -ef | grep httpd
root        1417       1  0 09:16 ?        00:00:01 /usr/sbin/httpd -DFOREGROUND
apache      3112    1417  0 09:16 ?        00:00:00 /usr/sbin/httpd -DFOREGROUND
apache      3113    1417  0 09:16 ?        00:00:04 /usr/sbin/httpd -DFOREGROUND
apache      3114    1417  0 09:16 ?        00:00:04 /usr/sbin/httpd -DFOREGROUND
apache      3121    1417  0 09:16 ?        00:00:04 /usr/sbin/httpd -DFOREGROUND
root       96040   11787  0 13:19 pts/0    00:00:00 grep --color=auto httpd
[root@server1 etc]# ls /proc/1417/
arch_status         environ            mem            personality   status
attr                exe                mountinfo      projid_map    syscall
autogroup           fd                 mounts         root          task
auxv                fdinfo             mountstats     sched         timens_offsets
cgroup              gid_map            net            schedstat     timers
clear_refs          io                 ns             sessionid     timerslack_ns
cmdline             ksm_merging_pages  numa_maps      setgroups     uid_map
comm                ksm_stat           oom_adj        smaps         wchan
coredump_filter     limits             oom_score      smaps_rollup
cpu_resctrl_groups  loginuid           oom_score_adj  stack
cpuset              map_files          pagemap        stat
cwd                 maps               patch_state    statm
[root@server1 etc]# systemctl stop httpd
[root@server1 etc]# ls /proc/1417/
ls: cannot access '/proc/1417/': No such file or directory
[root@server1 etc]# systemctl start httpd
[root@server1 etc]# ps -ef | grep httpd
root       97613       1  0 13:21 ?        00:00:00 /usr/sbin/httpd -DFOREGROUND
apache     97737   97613  0 13:22 ?        00:00:00 /usr/sbin/httpd -DFOREGROUND
apache     97738   97613  0 13:22 ?        00:00:00 /usr/sbin/httpd -DFOREGROUND
apache     97739   97613  0 13:22 ?        00:00:00 /usr/sbin/httpd -DFOREGROUND
apache     97764   97613  0 13:22 ?        00:00:00 /usr/sbin/httpd -DFOREGROUND
root       97965   11787  0 13:22 pts/0    00:00:00 grep --color=auto httpd
[root@server1 etc]# ls /proc/97613/
arch_status         environ            mem            personality   status
attr                exe                mountinfo      projid_map    syscall
autogroup           fd                 mounts         root          task
auxv                fdinfo             mountstats     sched         timens_offsets
cgroup              gid_map            net            schedstat     timers
clear_refs          io                 ns             sessionid     timerslack_ns
cmdline             ksm_merging_pages  numa_maps      setgroups     uid_map
comm                ksm_stat           oom_adj        smaps         wchan
coredump_filter     limits             oom_score      smaps_rollup
cpu_resctrl_groups  loginuid           oom_score_adj  stack
cpuset              map_files          pagemap        stat
cwd                 maps               patch_state    statm
[root@server1 etc]#

```

## 프로세스와 메모리에 차이점

프로세스와 스레드의 주요 차이점은 다음과 같습니다.
프로세스는 일반적으로 독립적이지만, 스레드는 프로세스의 하위 집합으로 존재합니다.
각 프로세스는 자체 메모리 공간을 가지며, 같은 프로세스에 속한 스레드는 같은 메모리를 공유합니다.
프로세스는 무거운 작업입니다. 생성하고 종료하는 데 시간이 더 많이 걸립니다.
프로세스 간의 컨텍스트 전환은 비용이 더 많이 듭니다.
스레드 간 통신은 스레드에서 더 빠릅니다.

# 스레드를 쓰는이유

<p>
쿠팡에서 결제처리를 할때 초당 1만건 정도 발생한다 그래서 결제가 실패되면 안되니 그 작업을 스레드에 맡겨서 작업을 한다 트랜젝션이 실패되면 안되서 
</p>

\[원본 이미지: 원본 페이지에서 확인\]

\[원본 이미지: 원본 페이지에서 확인\]

# 프로세스 관리 명령

```bash
[root@server1 ~]# bash
bash: /root: Is a directory
bash: /root: Is a directory
[root@server1 ~]# cd
[root@server1 ~]# pstree -p | grep bash
           |-sshd(1310)-+-sshd-session(43058)---sshd-session(43062)---bash(43063)
           |            |-sshd-session(124550)---sshd-session(124563)-+-bash(124565)---bash(125073)-+-grep(125281)
           |            |                                             `-bash(124629)---sleep(125282)
[root@server1 ~]# bash
bash: /root: Is a directory
bash: /root: Is a directory
[root@server1 ~]# cd
[root@server1 ~]# pstree -p | grep bash
           |-sshd(1310)-+-sshd-session(43058)---sshd-session(43062)---bash(43063)
           |            |-sshd-session(124550)---sshd-session(124563)-+-bash(124565)---bash(125073)---bash(125494)-+-grep(125562)
           |            |                                             `-bash(124629)---sleep(125560)
[root@server1 ~]# exit
exit
[root@server1 ~]# pstree -p | grep bash
           |-sshd(1310)-+-sshd-session(43058)---sshd-session(43062)---bash(43063)
           |            |-sshd-session(124550)---sshd-session(124563)-+-bash(124565)---bash(125073)-+-grep(125748)
           |            |                                             `-bash(124629)---sleep(125746)
[root@server1 ~]# exit
exit
[root@server1 ~]# pstree -p | grep bash
           |-sshd(1310)-+-sshd-session(43058)---sshd-session(43062)---bash(43063)
           |            |-sshd-session(124550)---sshd-session(124563)-+-bash(124565)-+-grep(125865)
           |            |                                             `-bash(124629)---sleep(125863)
[root@server1 ~]#

-> 이렇게 세션으로 나뉘는 것을 볼수가 있다 


```

```bash

   #종료 -> 시스템, 프로세스, 컨테이너 등
   ㄴ 정상종료 -> graceful shutdown -> 1) SIGHUP / 15) SIGTERM
   ㄴ 비정상 종료 -> force shutdown -> 9) SIGKILL
 
        1) SIGHUP            9) SIGKILL           15) SIGTERM
        
    *ex) kill -9 _root의 PID**를 하면 원래 되던 192.0.2.101이 안됨
  → 다시 **systemctl restart httpd**를 하면 살아남 
   (꺼졌는지 살아났는지는 kill을 하기 전과 후에 pschk httpd를 해서 보기)
만약 root가 아닌 애의 PID를 kill -9하면? self recovery가 되기 때문에 
다른 pid?로 바뀜

-> 자식 프로세스 중 하나를 kill -9 한 경우 자체 복구됨.
                         -> self-Healing 자체복구)
-> systemctl stop xxx → start xxx → restart=stop+start xxx(중단 후 재시작)
 → reload(무중단 재시작)
```

```bash
물리적 Memory -> process 작업공간

Swap -> 가상메모리(pagefile)

메모리에서 디스크 스왑으로 들어가는과정 Swap Out (SO)
디스크 스왑 에서 메모리로 들어가는과정 Swap In (SI)

# RAM과 Swap 사용량 확인
# available: 새 작업에 사용할 수 있는 메모리의 추정치
free -h
free -mt 

# 1초 간격으로 메모리·Swap 상태 확인
vmstat 1

# 메모리를 많이 쓰는 프로세스 확인
# 실행 후 Shift + M을 누르면 메모리 사용량 순으로 정렬
top

빈번하면
1.과대 메모리 프로세스 튜닝하여 공간확보
2.메모리 증설
```

# awk

```bash
[root@server1 ~]# cd bin/
[root@server1 bin]# ls
fw_disable.sh  fw_enavle.sh  perf_report.sh  start-proc.sh  time.sh
[root@server1 bin]# vi top_processes.sh
[root@server1 bin]# ./top_processes.sh
-bash: ./top_processes.sh: Permission denied
[root@server1 bin]# chmod 700 top_processes.sh
[root@server1 bin]# ./top_processes.sh
Top 5 CPU-Consuming Processes:
    PID COMMAND         %CPU
 124629 bash             0.3
   2170 gnome-shell      0.1
 124563 sshd-session     0.1
   3307 python3          0.1
   3298 pmdaproc         0.1

Top 5 Memory-Consuming Processes:
    PID COMMAND         %MEM
   2170 gnome-shell      6.1
   2878 mutter-x11-fram  2.6
   1204 firewalld        1.2
   2566 Xwayland         1.0
   2924 ibus-x11         1.0
[root@server1 bin]#

[공개 제외: 인증·접속 관련 내용]

[root@server1 bin]# vi srvmon.sh
[root@server1 bin]# chmod 744 srvmon.sh
[root@server1 bin]# ./srvmon.sh > s1_srvmon_$(date '+%y-%m-%d').txt

[root@server1 bin]# ssh 192.0.2.103
[공개 제외: 인증·접속 관련 내용]
Web console: https://server3:9090/ or https://203.0.113.15:9090/

Last login: Tue Oct 20 12:11:58 2026 from 192.0.2.1
[root@server3 ~]# pwd
/root
[root@server3 ~]# cd /BACKUP/
[root@server3 BACKUP]# mkdir -p server1/resource
[root@server3 BACKUP]# exit
logout
Connection to 192.0.2.103 closed.
[root@server1 bin]# scp s1_srvmon_$(date '+%y-%m-%dd').txt server3:/BACKUP/server1/resource
scp: stat local "s1_srvmon_26-10-21d.txt": No such file or directory
[root@server1 bin]# scp s1_srvmon_$(date '+%y-%m-%dd').txt server3:/BACKUP/server1/resource
scp: stat local "s1_srvmon_26-10-21d.txt": No such file or directory
[root@server1 bin]# scp s1_srvmon_$(date '+%y-%m-%d').txt server3:/BACKUP/server1/resource
[공개 제외: 인증·접속 관련 내용]
s1_srvmon_26-10-21.txt                                                                                                                                                      100%  102   139.4KB/s   00:00
[root@server1 bin]# ssh server3
[공개 제외: 인증·접속 관련 내용]
Web console: https://server3:9090/ or https://203.0.113.15:9090/

Last login: Wed Oct 21 16:39:03 2026 from 192.0.2.101
[root@server3 ~]# cd /BACKUP/s
sar-complete/ server1/
[root@server3 ~]# cd /BACKUP/s
sar-complete/ server1/
[root@server3 ~]# cd /BACKUP/server1/resource/
[root@server3 resource]# ls-l
bash: ls-l: command not found...
[root@server3 resource]# ls
s1_srvmon_26-10-21.txt
[root@server3 resource]# cat s1_srvmon_26-10-21.txt
Memory          Disk            CPU
28.72%          13%             0.33%
28.78%          13%             0.31%
28.81%          13%             0.28%
28.81%          13%             0.26%
[root@server3 resource]#

쉘스크립트로 생성한 메모리 각각 관제 프로그램을 짜서 서버 3에만든 폴더에 저장시켜
본다
두번째는 원격으로 뿌려주는 실습이다

```

# 실습

\[원본 이미지: 원본 페이지에서 확인\]

\[원본 이미지: 원본 페이지에서 확인\]


<h1>
10/22 
</h1>


```bash
Stream DAta -> 예방 -> 예측

```


</details>


<details markdown="1">
<summary>스케줄러</summary>


스케줄러 (원본 하위 자료)


```bash
특정한 시간에 작업을 수행하도록 예약할 수 있는 두가지 방법

at: 정해진 시간에 한 번만 수행
cron : 정해진 시간에 반복,주기적(정기적)으로 수행

CronTab  -> Crond  -> var/log/cron

클러스터 = 분산시스템


```


카프카 - 데이터 정재 
엘라스틱 - 서치 검색속도 빨라짐  - 몽고 디비를 써야 호환이 잘된다 비정형 데이터

```bash
실습 : 각 서버들은 시간 동기화가 되야 작업도 이루어진다 그래서 시간동기화 서버 
쉘을 만들어 사용하는 실습이다 회사들은 시간동기화 서버를 한대 가지고 있다

[root@server1 ~]# cd bin/
[root@server1 bin]# vi chrony-sync.sh
[root@server1 bin]# cd
[root@server1 ~]# date -s 2023-09-03
Sun Sep  3 12:00:00 AM KST 2023
[root@server1 ~]# date
Sun Sep  3 12:00:03 AM KST 2023
[root@server1 ~]# systemctl restart chronyd
[root@server1 ~]# systemctl status chronyd
● chronyd.service - NTP client/server
     Loaded: loaded (/usr/lib/systemd/system/chronyd.service; enabled; preset: >
     Active: active (running) since Sun 2023-09-03 00:00:26 KST; 3 years 1 mont>
 Invocation: c63cab97d80e49f49fb76d84a28a552d
       Docs: man:chronyd(8)
             man:chrony.conf(5)
   Main PID: 21299 (chronyd)
      Tasks: 1 (limit: 22992)
     Memory: 1020K (peak: 2.9M)
        CPU: 48ms
     CGroup: /system.slice/chronyd.service
             └─21299 /usr/sbin/chronyd -n -F 2

Sep 03 00:00:26 server1.cloude.com systemd[1]: Starting chronyd.service - NTP c>
Sep 03 00:00:26 server1.cloude.com chronyd[21299]: chronyd version 4.8 starting>
Sep 03 00:00:26 server1.cloude.com chronyd[21299]: Frequency -4.358 +/- 0.181 p>
Sep 03 00:00:26 server1.cloude.com chronyd[21299]: Loaded seccomp filter (level>
Sep 03 00:00:26 server1.cloude.com systemd[1]: Started chronyd.service - NTP cl>
Sep 03 00:00:30 server1.cloude.com chronyd[21299]: Selected source 193.123.243.>
Sep 03 00:00:30 server1.cloude.com chronyd[21299]: System clock wrong by 989713>
Oct 22 12:02:44 server1.cloude.com chronyd[21299]: System clock was stepped by >
[root@server1 ~]# chronyc source -v
Unrecognized command
[root@server1 ~]# chronyc sourcestats -v
                             .- Number of sample points in measurement set.
                            /    .- Number of residual runs with same sign.
                           |    /    .- Length of measurement set (time).
                           |   |    /      .- Est. clock freq error (ppm).
                           |   |   |      /           .- Est. error in freq.
                           |   |   |     |           /         .- Est. offset.
                           |   |   |     |          |          |   On the -.
                           |   |   |     |          |          |   samples. \
                           |   |   |     |          |          |             |
Name/IP Address            NP  NR  Span  Frequency  Freq Skew  Offset  Std Dev
[공개 제외: 인증·접속 관련 내용]
any.time.nl                 0   0     0     +0.000   2000.000     +0ns  4000ms
193.123.243.2               4   4     6    +71.381    658.818  +3423us    83us
240b:400d:48:a500:453a:e>   0   0     0     +0.000   2000.000     +0ns  4000ms
mail.zeroweb.kr             4   3     6    -16.425   3247.349   -124us   313us
^C2401:c080:1c00:24a1:5400>   0   0     0     +0.000   2000.000     +0ns  4000ms
506 Cannot talk to daemon
[root@server1 ~]# chronyc tracking
Reference ID    : C17BF302 (193.123.243.2)
Stratum         : 4
Ref time (UTC)  : Thu Oct 22 03:03:50 2026
System time     : 0.000150662 seconds slow of NTP time
Last offset     : -0.000152096 seconds
RMS offset      : 0.000152096 seconds
Frequency       : 4.358 ppm slow
Residual freq   : +0.523 ppm
Skew            : 0.218 ppm
Root delay      : 0.006334527 seconds
Root dispersion : 0.000849920 seconds
Update interval : 64.3 seconds
Leap status     : Normal
[root@server1 ~]# chronyc -a makestep
200 OK
[root@server1 ~]# date
Thu Oct 22 12:04:11 PM KST 2026
[root@server1 ~]# status
bash: status: command not found...
[root@server1 ~]# timedatectl status
               Local time: Thu 2026-10-22 12:04:38 KST
           Universal time: Thu 2026-10-22 03:04:38 UTC
                 RTC time: Thu 2026-10-22 03:04:39
                Time zone: Asia/Seoul (KST, +0900)
System clock synchronized: no
              NTP service: active
          RTC in local TZ: no
[root@server1 ~]# cd bin/
[root@server1 bin]# chmod 700 chrony-sync.sh
[root@server1 bin]# chrony-sync.sh
Checking and Restarting chronyd service...
● chronyd.service - NTP client/server
     Loaded: loaded (/usr/lib/systemd/system/chronyd.service; enabled; preset: enabled)
     Active: active (running) since Thu 2026-10-22 12:05:15 KST; 6ms ago
 Invocation: 70c47c22cf8147789d2e140826a63cea
       Docs: man:chronyd(8)
             man:chrony.conf(5)
   Main PID: 23909 (chronyd)
      Tasks: 2 (limit: 22992)
     Memory: 1M (peak: 2.9M)
        CPU: 23ms
     CGroup: /system.slice/chronyd.service
             └─23909 /usr/sbin/chronyd -n -F 2

Oct 22 12:05:15 server1.cloude.com systemd[1]: Starting chronyd.service - NT…...
Oct 22 12:05:15 server1.cloude.com chronyd[23909]: chronyd version 4.8 start…UG)
Oct 22 12:05:15 server1.cloude.com chronyd[23909]: Frequency -4.358 +/- 0.22…ift
Oct 22 12:05:15 server1.cloude.com chronyd[23909]: Loaded seccomp filter (le… 2)
Oct 22 12:05:15 server1.cloude.com systemd[1]: Started chronyd.service - NTP…er.
Hint: Some lines were ellipsized, use -l to show in full.

------------------------------------------
Fetching chrony sources and stats...

  .-- Source mode  '^' = server, '=' = peer, '#' = local clock.
 / .- Source state '*' = current best, '+' = combined, '-' = not combined,
| /             'x' = may be in error, '~' = too variable, '?' = unusable.
||                                                 .- xxxx [ yyyy ] +/- zzzz
||      Reachability register (octal) -.           |  xxxx = adjusted offset,
||      Log2(Polling interval) --.      |          |  yyyy = measured offset,
||                                \     |          |  zzzz = estimated error.
||                                 |    |           \
MS Name/IP address         Stratum Poll Reach LastRx Last sample
[공개 제외: 인증·접속 관련 내용]
^? 122.45.50.38                  0   6     0     -     +0ns[   +0ns] +/-    0ns
^? 115.15.44.33                  0   6     0     -     +0ns[   +0ns] +/-    0ns
^? 2401:c080:1c00:24a1:5400>     0   6     0     -     +0ns[   +0ns] +/-    0ns
^? 240b:400d:48:a500:453a:e>     0   6     0     -     +0ns[   +0ns] +/-    0ns
^? 240b:400d:48:a500:453a:e>     0   6     0     -     +0ns[   +0ns] +/-    0ns
^? any.time.nl                   0   6     0     -     +0ns[   +0ns] +/-    0ns
^* 121.134.215.104               2   6     7     1   +131us[  +47us] +/- 2926us

                             .- Number of sample points in measurement set.
                            /    .- Number of residual runs with same sign.
                           |    /    .- Length of measurement set (time).
                           |   |    /      .- Est. clock freq error (ppm).
                           |   |   |      /           .- Est. error in freq.
                           |   |   |     |           /         .- Est. offset.
                           |   |   |     |          |          |   On the -.
                           |   |   |     |          |          |   samples. \
                           |   |   |     |          |          |             |
Name/IP Address            NP  NR  Span  Frequency  Freq Skew  Offset  Std Dev
[공개 제외: 인증·접속 관련 내용]
122.45.50.38                4   4     6    +33.163   9599.750  +1190us  1075us
115.15.44.33                4   3     6    +28.783  15535.243  +1106us  2805us
2401:c080:1c00:24a1:5400>   0   0     0     +0.000   2000.000     +0ns  4000ms
240b:400d:48:a500:453a:e>   0   0     0     +0.000   2000.000     +0ns  4000ms
240b:400d:48:a500:453a:e>   0   0     0     +0.000   2000.000     +0ns  4000ms
any.time.nl                 0   0     0     +0.000   2000.000     +0ns  4000ms
121.134.215.104             3   3     4   -162.082   5380.345   -313us    14us

------------------------------------------
Current tracking status:
Reference ID    : 7986D768 (121.134.215.104)
Stratum         : 3
Ref time (UTC)  : Thu Oct 22 03:05:20 2026
System time     : 0.000000001 seconds fast of NTP time
Last offset     : -0.000083681 seconds
RMS offset      : 0.000083681 seconds
Frequency       : 4.358 ppm slow
Residual freq   : -162.082 ppm
Skew            : 0.228 ppm
Root delay      : 0.005494004 seconds
Root dispersion : 0.000610943 seconds
Update interval : 0.0 seconds
Leap status     : Normal

------------------------------------------
Forcefully stepping the system clock if needed...
200 OK

------------------------------------------
Final System Date:
Thu Oct 22 12:05:23 PM KST 2026

Full Time/Date Status:
               Local time: Thu 2026-10-22 12:05:23 KST
           Universal time: Thu 2026-10-22 03:05:23 UTC
                 RTC time: Thu 2026-10-22 03:05:23
                Time zone: Asia/Seoul (KST, +0900)
System clock synchronized: no
              NTP service: active
          RTC in local TZ: no
[root@server1 bin]# scp chrony-sync.sh server2:/root/bin
[공개 제외: 인증·접속 관련 내용]
chrony-sync.sh                                100% 1011     2.7MB/s   00:00
[root@server1 bin]# scp chrony-sync.sh server3:/root/bin
[공개 제외: 인증·접속 관련 내용]
chrony-sync.sh                                100% 1011     2.5MB/s   00:00
[root@server1 bin]#

코드에대한 설명

```

## crontab

## Crontab 기본 형식 (가로 정리)

| 분 (Minute) | 시 (Hour) | 일 (Day) | 월 (Month) | 요일 (Week) | 명령어 |
| --- | --- | --- | --- | --- | --- |
| <code>0~59</code> | <code>0~23</code> | <code>1~31</code> | <code>1~12</code> | <code>0~7</code> | 실행할 명령어 |
| <code>*</code> | <code>*</code> | <code>*</code> | <code>*</code> | <code>*</code> | <code>command</code> |
| 분 설정 | 시간 설정 | 날짜 설정 | 월 설정 | 요일 설정 | 실행 작업 |

요일: <code>0,7=일</code> / <code>1=월</code> / <code>2=화</code> / <code>3=수</code> / <code>4=목</code> / <code>5=금</code> / <code>6=토</code>

## Crontab 실행 예시

| 분 | 시 | 일 | 월 | 요일 | 실행 시간 |
| --- | --- | --- | --- | --- | --- |
| <code>*</code> | <code>*</code> | <code>*</code> | <code>*</code> | <code>*</code> | 매분 |
| <code>*/5</code> | <code>*</code> | <code>*</code> | <code>*</code> | <code>*</code> | 5분마다 |
| <code>0</code> | <code>*</code> | <code>*</code> | <code>*</code> | <code>*</code> | 매시간 정각 |
| <code>0</code> | <code>9</code> | <code>*</code> | <code>*</code> | <code>*</code> | 매일 오전 9시 |
| <code>30</code> | <code>9</code> | <code>*</code> | <code>*</code> | <code>1-5</code> | 평일 오전 9시 30분 |
| <code>0</code> | <code>0</code> | <code>1</code> | <code>*</code> | <code>*</code> | 매월 1일 자정 |
| <code>0</code> | <code>0</code> | <code>*</code> | <code>*</code> | <code>0</code> | 매주 일요일 자정 |


\[원본 이미지: 원본 페이지에서 확인\]

### HotSpot 현상이란?

HotSpot(핫스팟) 현상은 특정 디스크나 저장 영역에 I/O 요청이 집중되어 성능이 저하되는 현상쉽게 말하면 특정 디스크에 읽기(Read)와 쓰기(Write) 작업이 몰려서 병목현상이 발생하는 것

### 3. /var/log와 HotSpot의 관계

리눅스의 <code>/var/log</code> 디렉터리에는 시스템과 서비스에서 발생하는 로그가 저장돼.

| 로그 파일/디렉터리 | 역할 |
| --- | --- |
| <code>/var/log/messages</code> | 시스템 메시지 기록 |
| <code>/var/log/secure</code> | SSH 로그인 및 인증 기록 |
| <code>/var/log/cron</code> | Crontab 실행 기록 |
| <code>/var/log/maillog</code> | 메일 서비스 기록 |
| <code>/var/log/audit/</code> | 보안 감사 로그 |

예를 들어 서버에서 오류가 반복적으로 발생하면:

1. 오류가 계속 발생함
2. <code>/var/log</code>에 로그가 지속적으로 기록됨
3. 디스크 쓰기 I/O가 증가함
4. 디스크 처리 한계를 초과하면 I/O 대기가 증가함
5. 서버 성능이 저하될 수 있음

주의: 로그 파일이 많이 쌓여 디스크 공간이 부족해지는 현상과, I/O 요청이 집중되어 느려지는 HotSpot 현상은 서로 다른 문제야. 두 문제가 동시에 발생할 수도 있어.

### 4. 리눅스 확인 명령어

| 명령어 | 설명 |
| --- | --- |
| <code>iostat -x 2 5</code> | 디스크 I/O 사용량 및 대기시간 확인 |
| <code>df -h</code> | 디스크 전체 사용률 확인 |
| <code>du -sh /var/log</code> | 로그 디렉터리 용량 확인 |
| <code>du -ah /var/log \| sort -rh \| head</code> | 용량이 큰 로그 파일 확인 |
| <code>journalctl --disk-usage</code> | systemd 저널 로그 사용량 확인 |

### 5. 해결 방법

| 방법 | 설명 |
| --- | --- |
| <code>logrotate</code> | 오래된 로그를 순환·압축·삭제하여 용량 관리 |
| 로그 레벨 조정 | 불필요한 로그 기록 감소 |
| 디스크 분리 | 로그와 주요 데이터의 I/O 부하 분산 |
| I/O 모니터링 | <code>iostat</code>으로 병목 확인 |
| 저장장치 성능 개선 | 디스크 처리 성능 향상 |

<h3>
핵심 요약 
</h3>


HotSpot 현상

특정 디스크에 I/O(Read/Write) 요청이 집중되어 병목현상이 발생하고 서버 성능이 저하되는 현상.

리눅스에서는 <code>/var/log</code>에 로그가 과도하게 기록될 경우 디스크 쓰기 I/O가 증가할 수 있다.

- I/O 집중 → 요청 처리 지연 → 서버 성능 저하
- 로그 누적 → 디스크 용량 부족 가능
- 확인: <code>iostat</code>, <code>df</code>, <code>du</code>
- 관리: <code>logrotate</code>, 로그 레벨 조정, 디스크 부하 분산

핵심: 디스크 용량이 꽉 차는 것과 HotSpot으로 I/O 성능이 저하되는 것은 구분해야 한다.


# SSH\_Key 생성

\[원본 이미지: 원본 페이지에서 확인\]

```bash
[공개 제외: 인증·접속 관련 내용]

[root@server1 ~]# cd .ssh/
[root@server1 .ssh]# /usr/bin/ssh-keygen -t rsa
Generating public/private rsa key pair.
Enter file in which to save the key (/root/.ssh/id_rsa): ★엔터★
[공개 제외: 인증·접속 관련 내용]
[공개 제외: 인증·접속 관련 내용]
Your identification has been saved in /root/.ssh/id_rsa.
Your public key has been saved in /root/.ssh/id_rsa.pub.
The key fingerprint is:
SHA256:yekaXWPWHv6O0R4AY4Sk8VL9nqHQI+KHSwIvBVxbqEU user@example.invalid
The key's randomart image is:
+---[RSA 2048]----+
| . oE.o.oo.      |
|  o oo =...      |
|   +. o ..+.     |
|  o . .oo+o+o    |
|   + . oSo=++o   |
|  . o +o.+.+o+   |
|   . o.oo   + o  |
|      .o     = . |
|      .     ..+  |
+----[SHA256]-----+
[root@server1 .ssh]#


[root@server1 .ssh]# ssh server1 cat /root/.ssh/id_rsa.pub >> authorized_keys
The authenticity of host 'server1 (192.0.2.101)' can't be established.
ECDSA key fingerprint is SHA256:9rhqPNtu7ePM/+OBI9IQJrOILo6jOZDH32XZFmHbcys.
ECDSA key fingerprint is MD5:53:42:f3:a0:bb:35:eb:ea:75:b5:a4:c2:f6:e7:aa:18.
Are you sure you want to continue connecting (yes/no)? yes
Warning: Permanently added 'server1,192.0.2.101' (ECDSA) to the list of known hosts.
[공개 제외: 인증·접속 관련 내용]
[root@server1 .ssh]#

[공개 제외: 인증·접속 관련 내용]
[root@server2 ~]# /usr/bin/ssh-keygen -t rsa
[root@server2 ~]# ssh server2 cat /root/.ssh/id_rsa.pub >> authorized_keys

[공개 제외: 인증·접속 관련 내용]
[root@server3 ~]# /usr/bin/ssh-keygen -t rsa
[root@server3 ~]# ssh server3 cat /root/.ssh/id_rsa.pub >> authorized_keys

[공개 제외: 인증·접속 관련 내용]
[root@server4 ~]# /usr/bin/ssh-keygen -t rsa
[root@server4 ~]# ssh server4 cat /root/.ssh/id_rsa.pub >> authorized_keys


-- 확인 --
[root@server1 .ssh]# scp authorized_keys server2:/root/.ssh/
[공개 제외: 인증·접속 관련 내용]
authorized_keys                                                   100% 1012     1.1MB/s   00:00

[공개 제외: 인증·접속 관련 내용]
[root@server1 LABs]# scp [아무파일이나..] server2:/BACKUP
[아무파일이나..]                                         100%  115KB  16.4MB/s   00:00

[root@server1 LABs]# ssh server2
[root@server2 ~]# 
```


</details>


<details markdown="1">
<summary>시스템 Booting &amp; shutdown</summary>


시스템 Booting & shutdown (원본 하위 자료)

전원 버튼누르면 바이오스가 켜진다 운영체제를 부른다(부트로더) 로더가 커널을 부른다 부르면 커널에 초기화 단계가 시작한다   systemd PID=1 이 올라오면서 그 하위 프로세스들이 올라온다 그게 부팅 과정이다



<details markdown="1">
<summary>부팅순서</summary>


## 1. 리눅스 부팅 절차 전체 정리

| 순서 | 실행 단계 | 관련 파일 및 프로그램 | 주요 역할 |
| --- | --- | --- | --- |
| 1 | Power On | 전원 버튼 | 컴퓨터 전원을 켜고 부팅 시작 |
| 2 | BIOS 작동 | BIOS, POST, MBR | 하드웨어 검사 및 부팅 장치 탐색 |
| 3 | Boot Loader | LILO 등 | 운영체제의 커널을 메모리에 로드 |
| 4 | Kernel 작동 | Linux Kernel | 하드웨어 초기화 및 루트 파일시스템 마운트 |
| 5 | init 실행 | <code>/sbin/init</code> | 시스템 초기화 및 서비스 실행 관리 |
| 6 | 시스템 초기화 | <code>/etc/rc.d/rc.sysinit</code> | 디스크 검사, 네트워크 초기화, 파일시스템 마운트 |
| 7 | Run Level 설정 | <code>/etc/inittab</code> | 기본 실행 레벨 확인 |
| 8 | 서비스 실행 | <code>/etc/rc.d/rc</code> | 실행 레벨에 맞는 서비스 시작 |
| 9 | 로그인 화면 | <code>/sbin/mingetty</code> | 사용자 ID 입력 화면 출력 |
[공개 제외: 인증·접속 관련 내용]
| 11 | Shell 실행 | <code>/bin/bash</code> | 사용자 명령어 입력 환경 제공 |
| 12 | 시스템 종료 | Power Off | 시스템 종료 및 전원 차단 |

## 2. 단계별 상세 설명

| 단계 | 실행 과정 | 상세 설명 | 관련 파일 |
| --- | --- | --- | --- |
| 1 | 전원 켜기 | 사용자가 전원을 켜면 컴퓨터가 부팅을 시작함 | - |
| 2 | BIOS | POST를 통해 하드웨어 상태를 검사하고 부팅 장치를 찾음 | BIOS, MBR |
| 3 | MBR | 디스크의 파티션 정보와 부팅 코드를 이용해 다음 부팅 단계 진행 | MBR, Partition Table |
| 4 | Boot Loader | 커널을 메모리에 불러와 실행하고 제어권을 전달 | Boot Loader, Kernel Image |
| 5 | Kernel | 장치 및 내부 자료구조 초기화, 루트 파일시스템 탐색 및 마운트 | Kernel, Root FS |
| 6 | init | 시스템 초기화 프로그램 실행 | <code>/sbin/init</code> |
| 7 | sysinit | 디스크 검사(fsck), 커널 모듈 로드, 스왑 및 네트워크 초기화 | <code>/etc/rc.d/rc.sysinit</code>, <code>/etc/fstab</code> |
| 8 | Run Level | 기본 런레벨을 확인하고 필요한 스크립트 실행 | <code>/etc/inittab</code>, <code>/etc/rc.d/rc</code> |
| 9 | mingetty | 로그인 프롬프트를 표시하여 사용자 ID 입력받음 | <code>/sbin/mingetty</code>, <code>/etc/issue</code> |
[공개 제외: 인증·접속 관련 내용]
| 11 | bash | 사용자 로그인 후 셸을 실행하고 환경설정 적용 | <code>/etc/profile</code>, <code>/etc/bashrc</code>, <code>$HOME</code> 설정 파일 |
| 12 | 작업 가능 | 사용자가 명령어를 입력하여 리눅스 시스템 사용 | <code>/bin/bash</code> |

## 3. 부팅 관련 주요 파일 정리

| 파일 경로 | 역할 | 언제 사용되는가? |
| --- | --- | --- |
| <code>/etc/inittab</code> | 기본 런레벨 및 초기화 설정 | 구형 init 실행 시 |
| <code>/etc/rc.d/rc.sysinit</code> | 시스템 기본 초기화 | 구형 SysV 부팅 중 |
| <code>/etc/rc.d/rc</code> | 런레벨별 스크립트 실행 | 서비스 시작 시 |
| <code>/etc/fstab</code> | 파일시스템 마운트 정보 | 부팅 중 파일시스템 마운트 |
| <code>/etc/issue</code> | 로컬 로그인 전 안내 메시지 | 로그인 화면 출력 시 |
| <code>/etc/issue.net</code> | 원격 로그인용 안내 메시지 | 지원하는 원격 로그인 서비스에서 |
[공개 제외: 인증·접속 관련 내용]
[공개 제외: 인증·접속 관련 내용]
| <code>/etc/motd</code> | 로그인 후 안내 메시지 | 로그인 시 |
| <code>/etc/profile</code> | 시스템 전체 로그인 셸 환경설정 | 로그인 셸 시작 시 |
| <code>/etc/profile.d/*</code> | 개별 환경설정 스크립트 | 로그인 셸 초기화 시 |
| <code>/etc/bashrc</code> | 시스템 전체 Bash 환경설정 | Bash 설정 로드 시 |
| <code>~/.bash_profile</code> | 개인 로그인 셸 환경설정 | 사용자 로그인 시 |
| <code>~/.bashrc</code> | 개인 Bash 설정 및 별칭 | Bash 설정 로드 시 |

```bash
[Power On]
    ↓
[BIOS]
    │
    ├── POST 하드웨어 검사
    └── MBR 부팅 정보 확인
    ↓
[Boot Loader]
    │
    └── Kernel 메모리에 로드
    ↓
[Linux Kernel]
    │
    ├── 장치 초기화
    ├── Root Filesystem 마운트
    └── init 실행
    ↓
[/sbin/init]
    │
    ├── /etc/inittab 확인
    ├── /etc/rc.d/rc.sysinit 실행
    └── /etc/rc.d/rc 실행
    ↓
[Run Level 진입]
    │
    └── 서비스 시작
    ↓
[/sbin/mingetty]
    │
    └── 사용자 ID 입력
    ↓
[/bin/login]
    │
[공개 제외: 인증·접속 관련 내용]
[공개 제외: 인증·접속 관련 내용]
    ↓
[/bin/bash]
    │
    ├── /etc/profile
    ├── ~/.bash_profile
    └── ~/.bashrc
    ↓
[사용자 명령어 실행 가능]

```

## 5. Rocky Linux에서 실제 사용하는 부팅 절차

현재 공부하는 Rocky Linux에서는 구형 <code>init</code> 방식 대신 <code>systemd</code>를 사용하기 때문에 아래 표도 함께 노션에 저장하면 좋아.

| 순서 | 구형 리눅스 | Rocky Linux (현대 방식) |
| --- | --- | --- |
| 1 | BIOS | BIOS / UEFI |
| 2 | MBR | MBR / GPT 등 |
| 3 | LILO 등 | GRUB2 |
| 4 | Linux Kernel | Linux Kernel + initramfs |
| 5 | <code>/sbin/init</code> | systemd (PID 1) |
| 6 | <code>/etc/rc.d/rc.sysinit</code> | systemd 초기화 유닛 |
| 7 | <code>/etc/inittab</code> | systemd target |
| 8 | <code>/etc/rc.d/rc</code> | systemd service unit |
| 9 | mingetty | agetty 또는 Display Manager |
| 10 | login | login / PAM 등 |
| 11 | Bash | Bash 또는 설정된 사용자 셸 |

핵심적으로 기억할 것: 부팅은 단순히 전원을 켜는 과정이 아니라, 하드웨어 초기화 → 커널 실행 → 시스템 서비스 실행 → 사용자 로그인 환경 준비까지 이어지는 과정


\[원본 이미지: 원본 페이지에서 확인\]


</details>



## KVM (Kernel-based Virtual Machine)

KVM은 리눅스 커널 기반 가상 머신이라는 뜻으로, 리눅스 서버 한 대에서 여러 개의 가상 머신(VM)을 실행할 수 있게 해주는 가상화 기술이야.

### 1. KVM 핵심 개념

1. KVM: 리눅스 커널을 하이퍼바이저로 활용해 여러 가상 머신을 실행하도록 지원하는 기술.
2. CPU 가상화: Intel VT-x, AMD-V 기술을 활용해 가상 머신이 물리 CPU를 효율적으로 사용하도록 지원.
3. 독립적인 VM: 하나의 물리 서버에서 Linux, Windows 등 여러 운영체제를 독립적으로 실행할 수 있음.

부트로더단계 : /boot디렉터리 아래에 GRUB (GRand Unified Bootload) 와 LILO

<p>
커널 초기화 단계 
</p>

\[원본 이미지: 원본 페이지에서 확인\]

- 리눅스 커널은 프로세스, 메모리, 파일시스템, 네트워크, 입출력 장치 등을 관리하며 소프트웨어와 하드웨어를 연결하는 핵심 역할을 합니다.
- 동작 원리는 사용자 프로그램의 요청을 시스템 콜(System Call)로 전달받아 커널 내부의 각 기능과 장치 드라이버를 통해 CPU, RAM, 디스크 등 하드웨어를 제어하는 구조입니다

cgroup : 자원할당 제어 커널기술

<p>
프로세스들은 커널에 못들어온다 호출에 의해서만 호출이 된다 프로세스들은 커널의 펑션으로 
</p>


yum / dnf / apt → online(network) package

<p> </p>

```javascript

systemctl set-default multi-user.target

```

```javascript
[공개 제외: 인증·접속 관련 내용]
booting 할때 e를 눌러서 single mode로 진입
4번째 라인 rhgb quiet 지우고 거기에 
rw init=/bin/baxh selinux=0 입력후 컨트롤 x

[공개 제외: 인증·접속 관련 내용]
sync
exec /sbin/init
```

```javascript
247365-online seevice 유지(무중단서비스)  24시간 7일 365시간
전원을 끈다 -> 최우의수단! 예) 정기 유지보수 작업 시 사용(계획된 정비)

Planed M = 계획된 정비 
Unplaned = 계획되지 않은 정비
```


</details>


<details markdown="1">
<summary>10/27 사용자 명령</summary>


10/27 사용자 명령 (원본 하위 자료)


\[원본 이미지: 원본 페이지에서 확인\]

<p>
이파일에 로그인 을 할수 있는 설정이 있다
PermitRootLogin yes
[공개 제외: 인증·접속 관련 내용]
요거를 다 반대로 설정하면된다 
</p>

\[원본 이미지: 원본 페이지에서 확인\]

2222 설정 하면 222번으로 설정가능하다 근데 다만 설정할게 남아있다.


```javascript
[root@server1 ~]# vi /etc/ssh/sshd_config
[root@server1 ~]# dnf install policycoreutils-python-utils -y
\Last metadata expiration check: 0:22:38 ago on Tue 27 Oct 2026 10:35:34 AM KST.
Package policycoreutils-python-utils-3.10-2.el10_2.noarch is already installed.
Dependencies resolved.
Nothing to do.
Complete!
[root@server1 ~]# semanage port -a -t ssh_port_t -p tcp 2222
[root@server1 ~]# semanage port -l | grep ssh
ssh_port_t                     tcp      2222, 22
[root@server1 ~]# fw_enavle.sh
input service:
ssh
input port:
2222
input protocol[tcp|udp]:
tcp
Warning: ALREADY_ENABLED: ssh
success
success
success
public (default, active)
  target: default
  ingress-priority: 0
  egress-priority: 0
  icmp-block-inversion: no
  interfaces: enp0s3 enp0s8
  sources:
  services: cockpit dhcpv6-client http ssh
  ports: 80/tcp 25/tcp 2222/tcp
  protocols:
  forward: yes
  masquerade: no
  forward-ports:
  source-ports:
  icmp-blocks:
  rich rules:
[root@server1 ~]# systemctl restart sshd
[root@server1 ~]# ssh -p 2222 root@localhost
The authenticity of host '[localhost]:2222 ([::1]:2222)' can't be established.
ED25519 key fingerprint is SHA256:ft6JPdsDRGlEyJFI300KTiS4QHM2ncLqAqq8sUZarjw.
This host key is known by the following other names/addresses:
    ~/.ssh/known_hosts:5: 192.0.2.101
    ~/.ssh/known_hosts:12: server1
Are you sure you want to continue connecting (yes/no/[fingerprint])? tes
Please type 'yes', 'no' or the fingerprint: ㅛ te
Please type 'yes', 'no' or the fingerprint: yes
Warning: Permanently added '[localhost]:2222' (ED25519) to the list of known hosts.
Web console: https://server1.cloude.com:9090/ or https://203.0.113.15:9090/

Last login: Tue Oct 27 09:39:14 2026 from 192.0.2.1
-bash: /root: Is a directory
-bash: /root: Is a directory
[root@server1 ~]# exit
logout
Connection to localhost closed.
[root@server1 ~]# ssh-keygen -t ed25519 -f ~/.ssh/my_rock_key
Generating public/private ed25519 key pair.
[공개 제외: 인증·접속 관련 내용]
[공개 제외: 인증·접속 관련 내용]
Your identification has been saved in /root/.ssh/my_rock_key
Your public key has been saved in /root/.ssh/my_rock_key.pub
The key fingerprint is:
SHA256:gLH5NKq6e/Av1EEAl1HQ1+/2OghOck3J4mA+196HTgw user@example.invalid
The key's randomart image is:
+--[ED25519 256]--+
|..=Bo  .         |
| .. o=. .        |
|   .+.+. o       |
|    ++.o+ .      |
|   +.+.=E.       |
|. ..= * ooo      |
| +.  B o +oo     |
| .+   . o.+ o    |
|++ o.    .o+     |
+----[SHA256]-----+
[root@server1 ~]# ssh-copy-id -i ~/.ssh/my_rock_key.pub root@server2
/usr/bin/ssh-copy-id: INFO: Source of key(s) to be installed: "/root/.ssh/my_rock_key.pub"
/usr/bin/ssh-copy-id: INFO: attempting to log in with the new key(s), to filter out any that are already installed
/usr/bin/ssh-copy-id: INFO: 1 key(s) remain to be installed -- if you are prompted now it is to install the new keys
[공개 제외: 인증·접속 관련 내용]

Number of key(s) added: 1

Now try logging into the machine, with: "ssh -i /root/.ssh/my_rock_key 'root@server2'"
and check to make sure that only the key(s) you wanted were added.

[root@server1 ~]# vi /etc/ssh/sshd_config
[root@server1 ~]# systemctl restart sshd
[root@server1 ~]# cat /root/.ssh/authorized_keys
[공개 제외: 인증·접속 관련 내용]
[공개 제외: 인증·접속 관련 내용]
[root@server1 ~]# vi /root/.ssh/authorized_keys

--서버2 --
[root@server2 ~]# ssh -p 2222 root@192.0.2.101
The authenticity of host '[192.0.2.101]:2222 ([192.0.2.101]:2222)' can't be established.
ED25519 key fingerprint is SHA256:ft6JPdsDRGlEyJFI300KTiS4QHM2ncLqAqq8sUZarjw.
This host key is known by the following other names/addresses:
    ~/.ssh/known_hosts:4: server1
Are you sure you want to continue connecting (yes/no/[fingerprint])? yes
Warning: Permanently added '[192.0.2.101]:2222' (ED25519) to the list of known hosts.
[공개 제외: 인증·접속 관련 내용]
Web console: https://server1.cloude.com:9090/ or https://203.0.113.15:9090/

Last login: Tue Oct 27 11:01:25 2026 from ::1
-bash: /root: Is a directory
-bash: /root: Is a directory
[root@server1 ~]# scp /root/.ssh/my_rock_key root@server2:/root/.ssh/
[공개 제외: 인증·접속 관련 내용]
my_rock_key                                                                                                                                                                 100%  419   872.6KB/s   00:00
[root@server1 ~]# scp /root/.ssh/my_rock_key.pub root@server2:/root/.ssh/
[공개 제외: 인증·접속 관련 내용]
my_rock_key.pub                                                                                                                                                             100%  105   103.5KB/s   00:00
[root@server1 ~]# cd .ssh/
[root@server1 .ssh]# ls
authorized_keys  id_rsa  id_rsa.pub  known_hosts  known_hosts.old  my_rock_key  my_rock_key.pub
[root@server1 .ssh]# ssh -i ~/.ssh/my_rock_key root@server2
Web console: https://server2:9090/ or https://203.0.113.15:9090/

Last login: Tue Oct 27 11:01:46 2026 from 192.0.2.1
[root@server2 ~]# exit
logout
Connection to server2 closed.
[root@server1 .ssh]# ssh -p 2222 -i ~/.ssh/my_rock_key root@server1
[공개 제외: 인증·접속 관련 내용]
Web console: https://server1.cloude.com:9090/ or https://203.0.113.15:9090/

Last login: Tue Oct 27 11:02:14 2026 from 192.0.2.102
-bash: /root: Is a directory
-bash: /root: Is a directory
[root@server1 ~]# exot
bash: exot: command not found...
[root@server1 ~]# exit
logout
Connection to server1 closed.
[root@server1 .ssh]# ssh -p 2222 -i ~/.ssh/my_rock_key root@server1
[공개 제외: 인증·접속 관련 내용]
[root@server1 .ssh]# ssh -p 2222 -i ~/.ssh/my_rock_key root@server1
[공개 제외: 인증·접속 관련 내용]
[root@server1 .ssh]# ssh -i ~/.ssh/my_rock_key root@server2
Web console: https://server2:9090/ or https://203.0.113.15:9090/

Last login: Tue Oct 27 11:17:12 2026 from 192.0.2.101
[root@server2 ~]# exit
logout
Connection to server2 closed.
[root@server1 .ssh]# exit
logout
Connection to 192.0.2.101 closed.
[root@server2 ~]# ssh -p 2222 -i ~/.ssh/my_rock_key root@server1
[공개 제외: 인증·접속 관련 내용]
[root@server2 ~]# ls -l ~/.ssh/my_rock_key
-rw------- 1 root root 419 Oct 27 11:15 /root/.ssh/my_rock_key
[root@server2 ~]# ls -l ~/.ssh/my_rock_key.pub
-rw-r--r-- 1 root root 105 Oct 27 11:16 /root/.ssh/my_rock_key.pub
[root@server2 ~]# chmod 600 ~/.ssh/my_rock_key
[root@server2 ~]# ssh-keygen -y -f ~/.ssh/my_rock_key
[공개 제외: 인증·접속 관련 내용]
[root@server2 ~]# ssh-keygen -y -f ~/.ssh/my_rock_key > ~/.ssh/my_rock_key.pub
[root@server2 ~]# cat ~/.ssh/my_rock_key.pub
[공개 제외: 인증·접속 관련 내용]
[root@server2 ~]# ssh -p 2222 -i ~/.ssh/my_rock_key root@server1
Web console: https://server1.cloude.com:9090/ or https://203.0.113.15:9090/

Last login: Tue Oct 27 11:18:59 2026 from 192.0.2.103
-bash: /root: Is a directory
-bash: /root: Is a directory
[root@server1 ~]#

설명->
```


| 파일 | 역할 |
| --- | --- |
| <code>my_rock_key</code> | 내 신원을 증명하기 위한 개인키 |
| <code>authorized_keys</code> | 이 서버에 접속하도록 허용한 공개키 목록 |

## 2. 각 명령어의 역할

| 명령어 | 수행한 작업 | 필요한 이유 |
| --- | --- | --- |
| <code>dnf install policycoreutils-python-utils -y</code> | SELinux 관리 도구 설치 | <code>semanage</code> 사용 |
| <code>semanage port -a -t ssh_port_t -p tcp 2222</code> | SELinux에 SSH 포트 등록 | sshd가 2222를 바인딩하도록 허용 |
| <code>semanage port -l \| grep ssh</code> | SSH 허용 포트 확인 | 22, 2222 등록 검증 |
| <code>fw_enavle.sh</code> | 방화벽 2222/tcp 허용 | 외부 접속 가능하도록 설정 |
| <code>systemctl restart sshd</code> | SSH 서비스 재시작 | 변경된 설정 적용 |
| <code>ssh -p 2222 root@localhost</code> | 로컬 접속 테스트 | 2222 포트 동작 확인 |
| <code>ssh-keygen -t ed25519 -f ~/.ssh/my_rock_key</code> | SSH 키 쌍 생성 | 공개키 인증 준비 |
| <code>ssh-copy-id -i ... root@server2</code> | Server2에 공개키 등록 | Server1에서 Server2로 키 인증 |
| <code>vi /etc/ssh/sshd_config</code> | SSH 설정 편집 | 포트와 인증 정책 설정 |
| <code>vi /root/.ssh/authorized_keys</code> | 접속 허용 키 편집 | Server1에 접속할 클라이언트의 키 등록 |

\[원본 이미지: 원본 페이지에서 확인\]


```javascript
[root@server1 ~]# cd /etc/pam.d/
[root@server1 pam.d]# ls
[공개 제외: 인증·접속 관련 내용]
[공개 제외: 인증·접속 관련 내용]
[공개 제외: 인증·접속 관련 내용]
[공개 제외: 인증·접속 관련 내용]
config-util  gdm-fingerprint   gdm-smartcard                  other                         remote         smtp.postfix    sudo              vlock
[root@server1 pam.d]#

PAM -> 플러그 로 시작 플러그를 꽃다 라고 생각하면됨  su 파일에 보면 설정하는게 있다 

vi /etc/ssh/sshd_config
```

## 1. 두 설정 파일의 차이

| 구분 | <code>/etc/pam.d/su</code> | <code>/etc/ssh/sshd_config</code> |
| --- | --- | --- |
| 담당 | PAM 인증 정책 | SSH 서버 설정 |
| 주요 명령 | <code>su</code>, <code>su -</code> | <code>ssh</code>, <code>scp</code>, <code>sftp</code> |
| 목적 | 사용자 계정 전환 제어 | 원격 로그인 제어 |
[공개 제외: 인증·접속 관련 내용]
| 적용 시점 | <code>su</code> 실행 시 | SSH 연결 및 인증 시 |
| 재시작 | 일반적으로 불필요 | 설정 변경 후 sshd 재로드 또는 재시작 |


</details>


<details markdown="1">
<summary>패키지</summary>


패키지 (원본 하위 자료)


```javascript
online 자동 install ? RedHat(yum, dnf), Debian(apt)
 ㄴ패키지 저장소(Repository) -> Network 으로 접근 -> 해당패키지를 로컬에 download
   -> 설치
    ㄴ /etc/yum.repos.d 저장소 파일의 url
    
offline install?
ㄴ ISO file (CD)
ㄴ Local Repository
ㄴ 

Local Repo -> 폐쇄망
					 -> 
					 
					 
#RPM

1) 
rpm {옵션} 패키지명.rpm
1) 설치
			-Uvh  -> 설치안된 패키지 또는, 기존패키지 Update
			-ivh  ->  설치안된 패키지 설치 시 사용
			예) rpm -Uvh sysstat-12.7.6-4.el10.x86_64
			
2)  정보조회

			-qa -> 설치된패키지 조회
			예) rpm -qa | grep sysstat
			
			-ql -> 설치된 패키지 경로 조회
			
			-qi 설치된 패키지 정보 조회
			
3) 삭제
  -e 패키지 삭제
			  단, 의존성 문제 시 --nodeps 옵션추가
	 예) 패키지 삭제 
			 단 의존성 문제			
			 
			 
yum -u update -> update 가능한 패키지설치
주의사항) 기업에서 사용되는 서비스 패키지들은 대부분 버전 협의에 의해 사용됨
-> 고정(HOLD) yum -y install python3-dnf-plugin-versionlock


yum versionlock add httpd
yum versionlock list

yum versionlock delete httpd

			vi Rocky-Appstream.repo
			vi Rocky-BaseOS.repo
```


</details>


<details markdown="1">
<summary>10/26 수업 내용 (1)</summary>


10/26 수업 내용 (1) (원본 하위 자료)

10/26(월)\~

- 사용자와 관련된 파일과 디렉토리

[공개 제외: 인증·접속 관련 내용]


[공개 제외: 인증·접속 관련 내용]

\[원본 이미지: 원본 페이지에서 확인\]

→ 로그인 실패한거 조회하고 BACKUP/authn.failed.log에 저장하기


3. /etc/login.defs : 윈도우의 secpol.msc(보안 정책)과 비슷

UID와 GIU는 1000 이상부터 일반 ID, 0\~999는 관리자 계정으로 구분한다.200 이하는 리눅스가 직접적으로 만드는 계정(ex) bin, daemon 같은 것들)


4. /etc/group : 모든 리눅스 계정은 group에 소속된다.

부서는 여러 사원들이 존재 → 사원 : 부서 = 1 : N(다) 관계


5. /etc/default/useradd

[공개 제외: 인증·접속 관련 내용]

→ root 사용자(super user)는 업무에 사용 금지!

→ 그럼 관리 어떻게 해? A) 별도의 관리자 계정을 만들고, 권한을 부여해서 사용


[공개 제외: 인증·접속 관련 내용]

[공개 제외: 인증·접속 관련 내용]

[공개 제외: 인증·접속 관련 내용]

useradd -D = /etc/default/useradd에 들어가서 변경하는 것과 동일 : 기본 설정 값 확인


6. /etc/skel(디렉토리) : useradd할 때, 자동으로 사용자의 홈 디렉터리에 기본 파일과 설정을 복사해 줌

cat /etc/shells 했을 때 없는 shell들은 사용 불가!(보통 /bin/sh과 /bin/bash 사용)

useradd -e -f: f 뒤 숫자 일 뒤 만료

useradd와 usermod 옵션 같음

[공개 제외: 인증·접속 관련 내용]

→ -r: 홈 디렉토리와 mail file도 삭제, -f: 사용자가 로그인 중이어도 강제로 삭제

find / -user 1000 -exec ls -l; rm -r \{\} \\; > uid1000-rm.txt : 홈이 아닌 다른 곳에 위치한 사용자 계정 소유의 파일 검색하여 삭제하는 것이 좋다 → 문서화 작업(이건 kevin?root? 삭제 예시라 우리가 실습하지 말기!!!)

groupdel(그룹 삭제): 소속된 계정들 모두 삭제하고 실행하기!


\[원본 이미지: 원본 페이지에서 확인\]

- oracle2라는 owner ID 설정하고 메인 그룹, 서브 그룹 만들고 grep으로 /bin/bash, /etc/group 확인하기


- 실습 예제(10/26 카톡 11:35)

```javascript
[root@server1 ~]# groupadd -g 5001 Admin
[root@server1 ~]# groupadd -g 6001 Analysts
[root@server1 ~]# groupadd -g 7001 Payment
// 그룹 만들기
[root@server1 ~]# useradd -u 5001 -g Admin Zhang
[root@server1 ~]# useradd -u 5002 -g Admin Maria
[root@server1 ~]# useradd -u 6001 -g Analysts Richard
[root@server1 ~]# useradd -u 6002 -g Analysts Ana
[root@server1 ~]# useradd -u 6003 -g Analysts -G Payment Shirley
[root@server1 ~]# useradd -u 7001 -g Payment Michael
[root@server1 ~]# useradd -u 7002 -g Payment -G Admin Abel
// 사용자 추가하기

[root@server1 ~]# grep -E 'Admin|Analysts|Payment' /etc/group
Admin:x:5001:Abel
Analysts:x:6001:
Payment:x:7001:Shirley
[공개 제외: 인증·접속 관련 내용]
Zhang:x:5001:5001::/home/Zhang:/bin/bash
Maria:x:5002:5001::/home/Maria:/bin/bash
Richard:x:6001:6001::/home/Richard:/bin/bash
Ana:x:6002:6001::/home/Ana:/bin/bash
Shirley:x:6003:6001::/home/Shirley:/bin/bash
Michael:x:7001:7001::/home/Michael:/bin/bash
Abel:x:7002:7001::/home/Abel:/bin/bash
// 그룹, 사용자 올바르게 됐는지 확인하기

[root@server1 ~]# id Shirley
uid=6003(Shirley) gid=6001(Analysts) groups=6001(Analysts),7001(Payment)
[공개 제외: 인증·접속 관련 내용]
Zhang:x:5001:5001::/home/Zhang:/bin/bash
// 개별로 확인하기 ex)
```


- 실습 예제2 - 협업 프로젝트 디렉토리 관리) 카톡 12시 3분\~12시 6분 사진들

---

13:30\~14:20

<ul>
<li>
실습 예제3: 카톡 1:32, 1:48에 있는 사진 참고 
</li>
</ul>


수신: inbound, ingress / 송신: outbound, egress


- 실습 예제4(3-tier project 권한 설정) : 2시 3분, 2시 15분에 있는 사진 참고

---

14:30\~15:20

chgrp : 소속된 그룹 변경 / 보안 - 관리적 & 물리적 & 기술적


- 서버 담당자의 주기적 업무

[공개 제외: 인증·접속 관련 내용]

[공개 제외: 인증·접속 관련 내용]


\[원본 이미지: 원본 페이지에서 확인\]

[공개 제외: 인증·접속 관련 내용]

[공개 제외: 인증·접속 관련 내용]

최소 개수인 것들은 음수 사용(위는 모두 최소 1개 이상이므로 -1 사용)


[공개 제외: 인증·접속 관련 내용]

[공개 제외: 인증·접속 관련 내용]

---

15:30\~16:20

who \| wc -l : 3 → 3명의 접속자

w: 사용자의 정보와 작업 정보 출력 → /var/run/utmp를 읽어서 화면에 표시

last(/var/log/wtmp): → 사용자 접속 성공!에 관한 정보 출력 , lastb(/var/log/btmp): 접속 실패에 관한 정보, lastlog(/var/log/lastlog): 접속 시도를 판단하는 정보 → never logged in과 접속하는 계정을 구분해야 함!

따라서 lastb(접속 실패)가 실무에서 더 중요하다!


- sudo: 관리자가 지정하는 특정 작업을 수행할 수 있는 권한 부여

→ /etc/sudoers(vi sudo) 파일에서 설정

PoLP: principles of least privelage: 업무적으로 필요한 권한만 부여하라! = 최소 권한의 원칙


\[원본 이미지: 원본 페이지에서 확인\]

\[원본 이미지: 원본 페이지에서 확인\]

→ 특정 사용자에게 특별 권한 및 전체 관리자 권한(sudo) 실습

중간에 vi 안되면 visudo로 하기!

---

16:30\~17:20

- 실습3 : 에러 로그 접근 권한 부여

[공개 제외: 인증·접속 관련 내용]

[공개 제외: 인증·접속 관련 내용]


4시 48분 사진 → 그룹 사용자 권한 관리하기


<p>
[공개 제외: 인증·접속 관련 내용]

[공개 제외: 인증·접속 관련 내용]
</p>


- chown: 소유권 변경
- SSH(22) vs Telnet(23)

<p>
[공개 제외: 인증·접속 관련 내용]
</p>

반드시 SSH 접근만 허용된다! → 22번 포트 사용 금지!(누구나 22번인걸 아니까..) → ssh를 이용한 root 접근 차단!

---

10/27 09:30\~10:20

- 실습: Linux 사용자 보안 관리 → SSH 원격 접근 제어 구성: 정보보안감사사(CISA)


</details>


<details markdown="1">
<summary>10/28</summary>


10/28 (원본 하위 자료)

\[원본 이미지: 원본 페이지에서 확인\]

DBMS → SQL (Query→질의-조회→분석)

<p>
정형 : Oracle, MySQL, MariaDB, PostgreSQL,  …
비정형 : MongoDB 
</p>


<p>
디비 테이블이 생성될때  cd /var/lib/mysql/
IBD ⇒ 데이터가 저장되는 파일 바이너리 데이터로 되있다 = 바이너리 데이터는 해당소프트웨어가만든다.
frm ⇒ 
</p>


# 파일시스템

<p>
xfs ⇒ aws기본 파일시스템 ext계열보다 쓰기 속도가 빠르다 
</p>

AI = GCP
애플리케이션 = AWS

\[원본 이미지: 원본 페이지에서 확인\]

\[원본 이미지: 원본 페이지에서 확인\]

```javascript
[root@server1 ~]# lsblk
NAME   MAJ:MIN RM  SIZE RO TYPE MOUNTPOINTS
sda      8:0    0  100G  0 disk
├─sda1   8:1    0    1M  0 part
├─sda2   8:2    0   60G  0 part /
├─sda3   8:3    0   20G  0 part /DATA
├─sda4   8:4    0   10G  0 part /BACKUP
└─sda5   8:5    0    8G  0 part [SWAP]
sdb      8:16   0   10G  0 disk
sr0     11:0    1  8.6G  0 rom

2.
[root@server1 ~]# fdisk -l
Disk /dev/sdb: 10 GiB, 10737418240 bytes, 20971520 sectors
Disk model: VBOX HARDDISK
Units: sectors of 1 * 512 = 512 bytes
Sector size (logical/physical): 512 bytes / 512 bytes
I/O size (minimum/optimal): 512 bytes / 512 bytes


Disk /dev/sda: 100 GiB, 107374182400 bytes, 209715200 sectors
Disk model: VBOX HARDDISK
Units: sectors of 1 * 512 = 512 bytes
Sector size (logical/physical): 512 bytes / 512 bytes
I/O size (minimum/optimal): 512 bytes / 512 bytes
Disklabel type: gpt
Disk identifier: F127CDC8-1F7E-4DCA-9801-DB10D8640559

Device         Start       End   Sectors Size Type
/dev/sda1       2048      4095      2048   1M BIOS boot
/dev/sda2       4096 125833215 125829120  60G Linux root (x86-64)
/dev/sda3  125833216 167776255  41943040  20G Linux filesystem
/dev/sda4  167776256 188747775  20971520  10G Linux filesystem
/dev/sda5  188747776 205524991  16777216   8G Linux swap
[root@server1 ~]#

3.  파티션 생성
[root@server1 ~]# fdisk /dev/sdb

4.
Command (m for help): n

5.
Partition number (1-4, default 1): 1

6.
Select (default p): p

7.
Partition number (1-4, default 1): 1
8.
엔터
9엔터

10.
First sector (2048-20971519, default 2048): w


[root@server1 ~]# fdisk -l
Disk /dev/sdb: 10 GiB, 10737418240 bytes, 20971520 sectors
Disk model: VBOX HARDDISK
Units: sectors of 1 * 512 = 512 bytes
Sector size (logical/physical): 512 bytes / 512 bytes
I/O size (minimum/optimal): 512 bytes / 512 bytes
Disklabel type: dos
Disk identifier: 0x9543a36c

Device     Boot Start      End  Sectors Size Id Type
/dev/sdb1        2048 20971519 20969472  10G 83 Linux


Disk /dev/sda: 100 GiB, 107374182400 bytes, 209715200 sectors
Disk model: VBOX HARDDISK
Units: sectors of 1 * 512 = 512 bytes
Sector size (logical/physical): 512 bytes / 512 bytes
I/O size (minimum/optimal): 512 bytes / 512 bytes
Disklabel type: gpt
Disk identifier: F127CDC8-1F7E-4DCA-9801-DB10D8640559

Device         Start       End   Sectors Size Type
/dev/sda1       2048      4095      2048   1M BIOS boot
/dev/sda2       4096 125833215 125829120  60G Linux root (x86-64)
/dev/sda3  125833216 167776255  41943040  20G Linux filesystem
/dev/sda4  167776256 188747775  20971520  10G Linux filesystem
/dev/sda5  188747776 205524991  16777216   8G Linux swap
[root@server1 ~]# ^C

--파티션을 ext4 형식으로 포맷--
[root@server1 ~]# mkfs.ext4 /dev/sdb1
mke2fs 1.47.1 (20-May-2024)
Creating filesystem with 2621184 4k blocks and 655360 inodes
Filesystem UUID: e40c36eb-f6db-48d0-b181-545b5f98c19a
Superblock backups stored on blocks:
        32768, 98304, 163840, 229376, 294912, 819200, 884736, 1605632

Allocating group tables: done
Writing inode tables: done
Creating journal (16384 blocks): done
Writing superblocks and filesystem accounting information: done

[root@server1 ~]# lsblk
NAME   MAJ:MIN RM  SIZE RO TYPE MOUNTPOINTS
sda      8:0    0  100G  0 disk
├─sda1   8:1    0    1M  0 part
├─sda2   8:2    0   60G  0 part /
├─sda3   8:3    0   20G  0 part /DATA
├─sda4   8:4    0   10G  0 part /BACKUP
└─sda5   8:5    0    8G  0 part [SWAP]
sdb      8:16   0   10G  0 disk
└─sdb1   8:17   0   10G  0 part
sr0     11:0    1  8.6G  0 rom

--파일시스템을 디렉터리에 연결--
[root@server1 ~]# mkdir /volume1
[root@server1 ~]# mount /dev/sdb1 /volume1
[root@server1 ~]# lsblk
NAME   MAJ:MIN RM  SIZE RO TYPE MOUNTPOINTS
sda      8:0    0  100G  0 disk
├─sda1   8:1    0    1M  0 part
├─sda2   8:2    0   60G  0 part /
├─sda3   8:3    0   20G  0 part /DATA
├─sda4   8:4    0   10G  0 part /BACKUP
└─sda5   8:5    0    8G  0 part [SWAP]
sdb      8:16   0   10G  0 disk
└─sdb1   8:17   0   10G  0 part /volume1
sr0     11:0    1  8.6G  0 rom

[root@server1 ~]# vi /etc/fstab
[root@server1 ~]# blkid
/dev/sda2: UUID="327caf77-1650-488d-a8f9-adade38d210b" BLOCK_SIZE="4096" TYPE="ext4" PARTUUID="d1e1f5e0-b629-4ff0-a736-63d89169efa8"
/dev/sdb1: UUID="e40c36eb-f6db-48d0-b181-545b5f98c19a" BLOCK_SIZE="4096" TYPE="ext4" PARTUUID="9543a36c-01"
/dev/sr0: BLOCK_SIZE="2048" UUID="2025-11-14-18-42-09-00" LABEL="Rocky-10-1-x86_64-dvd" TYPE="iso9660" PTTYPE="PMBR"
/dev/sda4: UUID="bc3cc852-a537-4251-ab9a-839ff6a64d72" BLOCK_SIZE="4096" TYPE="ext4" PARTUUID="c43d46a9-f878-4416-9762-8df93cf5296a"
/dev/sda5: UUID="e7df6c32-bc7d-4218-ae73-ad134a5a349a" TYPE="swap" PARTUUID="8d0d088c-ced9-42c3-b0fa-d48be50d113a"
/dev/sda3: UUID="41a36efb-eee2-44bc-abcb-8eba52082e1a" BLOCK_SIZE="512" TYPE="xfs" PARTUUID="5f588a0f-696e-4001-b8ac-ff127cd17a10"
/dev/sda1: PARTUUID="91c5700b-ce53-41f6-b5f6-93a3c79e1d9d"
[root@server1 ~]# vi /etc/fstab  
-> 해당되는 UUID         /volume1      ext4  defaults   0 0

```

```javascript
RAID 개념
  ㄴ0  스트라이핑 -> (펼친다) 분산 <> HotSpot(한곳에 집중)
  ㄴ1  미러 -> 이중화 
  ㄴ0+1,  1+0
  
  RAID 10 (1+0)
  ㄴ높은데이터 안정성과 빠른처리 속도
  RAID 10 (1+0)
  ㄴ
```


RAID10_정리 (원본 하위 자료)


fstab = filesystem table

<p>
UUID=719312e7-33fa-4aec-8476-6a9fe8c9cbc0 /                       ext4    defaults        1 1 
</p>

| 칸 | 항목 | 값 | 의미 |
| --- | --- | --- | --- |
| 1 | 장치명 | <code>UUID=719312e7-33fa-4aec-8476-6a9fe8c9cbc0</code> | 마운트할 장치를 고유번호(UUID)로 지정. <code>/dev/sda1</code> 같은 이름은 부팅 때 바뀔 수 있어서 UUID를 쓰는 게 안전함 (<code>blkid</code>로 확인) |
| 2 | 마운트 포인트 | <code>/</code> | 연결할 디렉터리. <code>/</code>는 루트(최상위) 파일시스템 |
| 3 | 파일 시스템 종류 | <code>ext4</code> | 포맷 형식 (ext4, xfs, swap 등) |
| 4 | 옵션 | <code>defaults</code> | 기본 옵션 묶음: rw(읽기·쓰기), suid, dev, exec, auto(부팅 시 자동 마운트), nouser, async |
| 5 | dump | <code>1</code> | <code>dump</code> 백업 프로그램의 백업 대상 여부. 1 = 대상, 0 = 제외 (요즘은 거의 안 써서 보통 0) |
| 6 | 파일 점검 순서 (fsck) | <code>1</code> | 부팅 시 <code>fsck</code> 검사 순서. 0 = 검사 안 함, 1 = 가장 먼저(루트 <code>/</code>용), 2 = 그다음(나머지 파티션) |

| 장치명 | 마운트 포인트 | 종류 | 옵션 | dump | fsck |
| --- | --- | --- | --- | --- | --- |
| <code>/dev/md0</code> | <code>/mnt/raid</code> | <code>ext4</code> | <code>defaults</code> | <code>0</code> | <code>0</code> |

# NFS

### 왜 하는가: 여러 서버가 같은 폴더를 함께 쓰기 위해

회사에 서버가 3대(Server1\~3) 있고, 각 서버에서 만든 파일을 <b>모두가 똑같이 봐야</b> 하는 상황입니다. 예를 들어 웹서버 3대가 같은 업로드 이미지를 보여줘야 하는 경우입니다.

서버마다 파일을 따로 저장하면 Server1에 올린 파일이 Server2에는 없습니다. 그래서 <b>저장 전용 서버(S4-storage)를 하나 두고, 나머지 서버들은 네트워크로 그 폴더를 빌려 쓰는</b> 구조를 만듭니다. 이게 NFS(Network File System)입니다.

Server1 /mnt/nfs ─┐
Server2 /mnt/nfs ─┼── 네트워크 ──→ S4-storage /srv/nfs   (실제 파일은 여기에만 있음)
Server3 /mnt/nfs ─┘


# SWAP

OOM ⇒ Swap 공간이 모두 가득차서 더이상 새로운 프로세스에 메모리를 할당하거나 기존 프로세스를 유지할 수 없는 상태를 말한다  ⇒ OOM Killer 라는 매커니즘을 작동시킨다.


# Linux 디스크 관리 — SWAP 파티션 생성 및 설정

실습 환경: Rocky Linux 10.2 / VirtualBox / server1

## 1. SWAP이란?

SWAP은 물리 메모리(RAM)가 부족하거나 메모리 관리가 필요할 때 디스크 일부를 가상 메모리 공간으로 사용하는 기능이다.

RAM (물리 메모리)

프로세스가 사용하는 빠른 메모리

SWAP (디스크 공간)

일부 메모리 페이지를 임시로 보관

SWAP은 메모리 부족으로 인한 프로세스 종료 가능성을 줄이는 데 도움이 되지만, 디스크는 RAM보다 느리므로 SWAP 사용량이 많아지면 시스템 성능이 저하될 수 있다.

## 2. 현재 실습 환경 확인

실행한 명령어:

```txt
lsblk
```

주요 결과:

```txt
NAME    SIZE TYPE MOUNTPOINTS
sda     100G disk
├─sda2   60G part /
├─sda3   20G part /DATA
├─sda4   10G part /BACKUP
└─sda5    8G part [SWAP]

sdb      10G disk
└─sdb1   10G part /volume1

sdc       8G disk
```

| 디스크 | 크기 | 용도 |
| --- | --- | --- |
| <code>/dev/sda</code> | 100GB | 운영체제 및 기존 파티션 |
| <code>/dev/sda5</code> | 8GB | 기존 SWAP |
| <code>/dev/sdb1</code> | 10GB | 일반 저장공간 |
| <code>/dev/sdc</code> | 8GB | 새로 추가한 SWAP 실습 디스크 |

이번 목표는 <code>/dev/sdc</code> 전체를 하나의 SWAP 파티션으로 구성하는 것이야.

## 3. SWAP 파티션 생성 — fdisk

### ① 파티션 관리 도구 실행

```txt
# /dev/sdc 디스크의 파티션 편집
fdisk /dev/sdc
```

<code>fdisk</code>는 디스크 파티션을 생성·삭제하고 파티션 유형을 변경하는 도구다.

### ② 새로운 파티션 생성

```txt
Command (m for help): n

Partition type
   p   primary
   e   extended

Select (default p): p
Partition number (1-4, default 1): 1
First sector (2048-16777215, default 2048):
Last sector (2048-16777215, default 16777215):
```

각 항목의 의미는 다음과 같아.

| 입력값 | 의미 |
| --- | --- |
| <code>n</code> | 새로운 파티션 생성 |
| <code>p</code> | Primary(주 파티션) 선택 |
| <code>1</code> | 첫 번째 파티션 번호 |
| First sector → Enter | 시작 위치 기본값 |
| Last sector → Enter | 남은 공간 전체 사용 |

결과:

```txt
Created a new partition 1 of type 'Linux'
and of size 8 GiB.
```

여기까지는 일반 Linux 파티션을 생성한 상태야.

### ③ 파티션 유형 변경

```txt
Command (m for help): t
Selected partition 1

Hex code or alias (type L to list all): 82

Changed type of partition 'Linux'
to 'Linux swap / Solaris'.
```

여기서 중요한 명령어는 <code>t</code>와 <code>82</code>야.

- <code>t</code>: 파티션 유형 변경
- <code>82</code>: MBR 파티션 테이블에서 Linux SWAP을 나타내는 유형 코드

참고로 네가 처음에 <code>82</code>를 바로 입력했을 때 오류가 발생한 이유는 <code>82</code>가 fdisk의 독립 명령어가 아니기 때문이야. 먼저 <code>t</code>를 입력한 뒤 유형 코드 <code>82</code>를 지정해야 해.

### ④ 파티션 확인 및 저장

```txt
Command (m for help): p
```

결과:

```txt
Device      Start       End     Size Id Type
/dev/sdc1    2048  16777215      8G 82 Linux swap / Solaris
```

이후:

```txt
Command (m for help): w
```

<code>w</code>를 입력하면 파티션 테이블 변경 내용을 디스크에 저장해.

참고: 위 과정은 MBR(DOS) 파티션 테이블 기준이야. GPT 디스크에서는 SWAP 파티션 유형 지정 방식이 다르다.

## 4. SWAP 공간 초기화 — mkswap

여기부터는 네가 올린 로그 이후에 추가로 진행해야 하는 작업이야.

파티션 유형을 SWAP으로 변경했다고 해서 바로 SWAP 공간으로 사용할 수 있는 건 아니야.

먼저 SWAP 영역을 초기화해야 해.

```txt
# SWAP 영역 초기화
mkswap /dev/sdc1
```

<code>mkswap</code>은 해당 파티션에 SWAP 시그니처와 메타데이터를 생성한다.

주의: 대상 파티션의 기존 데이터가 손상될 수 있으니 <code>/dev/sdc1</code>이 맞는지 반드시 확인해야 한다.

## 5. SWAP 활성화 — swapon

```txt
# 생성한 SWAP 활성화
swapon /dev/sdc1

# 현재 SWAP 공간 확인
swapon --show

# 시스템 메모리 및 SWAP 사용량 확인
free -h
```

기존에 <code>/dev/sda5</code> 8GB SWAP이 활성화된 상태라면 새 8GB SWAP까지 합쳐서 총 약 16GB의 SWAP 공간이 표시될 수 있어.

### 명령어 차이

| 명령어 | 역할 |
| --- | --- |
| <code>fdisk</code> | 파티션 생성 및 유형 지정 |
| <code>mkswap</code> | SWAP 공간 초기화 |
| <code>swapon</code> | SWAP 활성화 |
| <code>swapoff</code> | SWAP 비활성화 |
| <code>swapon --show</code> | 활성화된 SWAP 목록 확인 |
| <code>free -h</code> | RAM과 SWAP 사용량 확인 |

## 6. 재부팅 후에도 SWAP 자동 활성화하기

<code>swapon /dev/sdc1</code>만 실행하면 재부팅 후 자동 활성화가 보장되지 않아.

그래서 <code>/etc/fstab</code>에 등록하는 거야.

### ① UUID 확인

```txt
blkid /dev/sdc1
```

출력 예시:

```txt
/dev/sdc1: UUID="xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx" TYPE="swap"
```

### ② fstab 설정

```txt
vi /etc/fstab
```

아래 형식으로 추가해.

```txt
# SWAP 자동 활성화
UUID=실제-SWAP-UUID none swap defaults 0 0
```

UUID는 <code>blkid /dev/sdc1</code>에서 확인한 실제 값으로 바꿔야 해.

| 항목 | 의미 |
| --- | --- |
| UUID | SWAP 파티션 고유 식별자 |
| <code>none</code> | 일반 디렉터리에 마운트하지 않음 |
| <code>swap</code> | SWAP 영역 지정 |
| <code>defaults</code> | 기본 옵션 |
| <code>0 0</code> | dump 및 fsck 검사 대상 제외 |

### ③ 설정 검증

```txt
# fstab 설정 검증
findmnt --verify --verbose

# fstab에 등록된 SWAP 활성화
swapon -a

# 활성화 상태 확인
swapon --show
```

## 7. SWAP 전체 실습 명령어 모음

아래 코드는 노션에 별도로 저장해 두면 복습할 때 편해.

```txt

# ==========================================
# Linux SWAP 디스크 구성
# 서버: server1
# 대상 디스크: /dev/sdc (8GB)
# ==========================================

# 1. 디스크 및 기존 SWAP 확인
lsblk
swapon --show

# 2. 새 디스크 파티션 생성 (대화형)
fdisk /dev/sdc

# fdisk 내부에서 입력할 순서
# n     : 새로운 파티션 생성
# p     : Primary 파티션 선택
# 1     : 파티션 번호 지정
# Enter : 시작 섹터 기본값
# Enter : 종료 섹터 기본값
# t     : 파티션 유형 변경
# 82    : Linux SWAP 유형
# p     : 파티션 구성 확인
# w     : 변경 내용 저장

# 3. 파티션 생성 결과 확인
lsblk /dev/sdc

# 4. SWAP 공간 초기화
mkswap /dev/sdc1

# 5. SWAP 활성화
swapon /dev/sdc1

# 6. SWAP 상태 확인
swapon --show
free -h

# 7. SWAP UUID 확인
blkid /dev/sdc1

# 8. 부팅 시 자동 활성화 설정
vi /etc/fstab

# fstab에 UUID=... none swap defaults 0 0 등록

# 9. fstab 검증
findmnt --verify --verbose
swapon -a

# 10. 최종 확인
swapon --show
```

## 8. 일반 파일시스템과 SWAP의 차이

| 구분 | 일반 파일시스템 | SWAP |
| --- | --- | --- |
| 초기화 | <code>mkfs.ext4</code> | <code>mkswap</code> |
| 활성화 | <code>mount</code> | <code>swapon</code> |
| 해제 | <code>umount</code> | <code>swapoff</code> |
| 용도 | 사용자 파일 저장 | 메모리 페이지 저장 |
| 마운트 경로 | <code>/DATA</code>, <code>/mnt/raid</code> 등 | 없음 |
| fstab 유형 | <code>ext4</code> | <code>swap</code> |

핵심은 SWAP은 일반적인 파일 저장 공간이 아니기 때문에 <code>mkfs.ext4</code>나 <code>mount</code>를 사용하지 않는다는 점이야.

## 9. 최종 요약

물리 디스크 <code>/dev/sdc</code> 준비

fdisk → <code>/dev/sdc1</code> 생성 (유형 82)

mkswap → SWAP 공간 초기화

swapon → SWAP 활성화

/etc/fstab → 재부팅 후 자동 활성화

현재 네 실습 진행 상태: <code>/dev/sdc1</code>을 8GB Linux SWAP 유형으로 만드는 데까지 성공했어.

이제 다음 세 명령어를 실행하면 실제 SWAP으로 사용할 수 있어.

```txt
mkswap /dev/sdc1
swapon /dev/sdc1
swapon --show
```

그리고 <code>/etc/fstab</code>까지 등록하면 재부팅 후에도 자동으로 활성화할 수 있어.


```javascript

# ========================================
# Linux SWAP 파일 생성 실습
# 기존 디스크를 활용하여 4GiB SWAP 확장
# ========================================

# 1. 기존 SWAP 확인
swapon --show
free -h

# 2. 4GiB 크기의 SWAP 파일 생성
# if = 입력 데이터
# of = 출력 파일
# bs = 블록 크기
# count = 블록 개수
dd if=/dev/zero of=/swapfile bs=1G count=4

# 3. 파일 권한 설정
# 소유자만 읽기/쓰기 가능
chmod 600 /swapfile

# 4. SWAP 파일 초기화
# SWAP 헤더 및 메타데이터 생성
mkswap /swapfile

# 5. SWAP 활성화
swapon /swapfile

# 6. SWAP 상태 확인
swapon --show
free -mt

# 7. 재부팅 후 자동 활성화 설정
vi /etc/fstab

# 아래 내용 추가
# /swapfile none swap defaults 0 0

# 8. 설정 검증
findmnt --verify --verbose
swapon -a

```


8장_파일시스템_정리 (원본 하위 자료)


</details>



Cloud & DevOps Portfolio | 더비즈온 8기 (원본 하위 자료)

---

# PART B. Network & Security

네트워크 통신, 주소 변환, 부하 분산 및 접근 제어를 이해하고 실습한다.

## 핵심 용어

| 용어 | 개념 | 역할 |
| --- | --- | --- |
| OSI | 통신 기능을 7개 계층으로 나눈 참조 모델 | 계층별 장애 분석 |
| NIC | 네트워크 인터페이스 | 서버의 네트워크 연결 |
| NAT | IP 주소 변환 | 내부와 외부 네트워크 연결 |
| SNAT | 출발지 주소 변환 | 내부 요청의 외부 전송 |
| DNAT | 목적지 주소 변환 | 외부 요청을 내부 서버에 전달 |
| HAProxy | 프록시 및 로드밸런서 | 요청 분산과 헬스체크 |
| IAM | 신원 및 접근 권한 관리 | 최소 권한 부여 |
| Firewall | 네트워크 접근 제어 | 허용·차단 규칙 적용 |

## 대표 실습

<b>NAT + HAProxy</b> — 외부 요청을 내부 웹 서버로 전달하고 분산한다. 원본 설정 및 검증 방법은 아래 NAT+HAProxy 챕터에 있다.

```bash
ip addr
ip route
ping -c 2 8.8.8.8
sudo iptables -t nat -L -n -v
```

위 명령은 네트워크 상태 및 NAT 규칙을 확인하기 위한 참고 명령이다.

---

# Network 상세 학습 자료



<details markdown="1">
<summary>OSI</summary>


OSI (원본 하위 자료)

LAN카드 → NIC카드 → 네트워크 인터페이스 카드 network interface card

\[원본 이미지: 원본 페이지에서 확인\]

복제후 hostname 및 ip 변경
hostnamectl set-hostname [server3.cloud.com](http://server3.cloud.com)  -호스트네임 변경
hostname  - 지금호스트네임이 뭔지
ifconfig  - 인터페이스 구성
ping 192.0.2.1 -c 2   - 핑테스트 카운트 2번
ping 8.8.8.8 -c 2  -구글 DNS 변

ping 이란 Packet Internet Gropher

DNS 192.126.63.1\~3  —— KT DNS

198.51.100.50


브릿지모드 로 네부네트워크끼리 같이 쓰고 싶을때

\[원본 이미지: 원본 페이지에서 확인\]

\[원본 이미지: 원본 페이지에서 확인\]


<p>
터미널에서 설정하는방법 
</p>

yum -y install openssh-server

systemctl start sshd

systemctl status sshd

vi /etc/ssh/sshd\_config

vi 들어가서 PermitRootLoing yes

\[원본 이미지: 원본 페이지에서 확인\]


\[원본 이미지: 원본 페이지에서 확인\]

<p>
세션클릭 → SSH 
</p>

\[원본 이미지: 원본 페이지에서 확인\]


\[원본 이미지: 원본 페이지에서 확인\]

윈드서퍼 새사이트 누른후 SCP 선택 
호스트 이름 192.0.2.101
사용자 이름 root
[공개 제외: 인증·접속 관련 내용]


분산시스템 → cluster → Kubernetes


</details>


<details markdown="1">
<summary>NAT+HAproxy정리</summary>


NAT+HAproxy정리 (원본 하위 자료)

| 서버 | IP | 역할 | OS |
| --- | --- | --- | --- |
| HAProxy | 192.0.2.105 | 로드밸런서 (WEB1/WEB2로 요청 분산) | Rocky Linux 10 |
| NAT | 192.0.2.106 | 외부 요청을 HAProxy로 전달 | Rocky Linux 10 |
| WEB1 | 192.0.2.107 | 웹 서버 1 (WEB-01 페이지) | Rocky Linux 10 |
| WEB2 | 192.0.2.108 | 웹 서버 2 (WEB-02 페이지) | Rocky Linux 10 |

- 네트워크: VirtualBox 호스트 전용 네트워크(192.0.2.0/24). Windows에서 4대 모두 직접 접속할 수 있습니다.
- 각 VM에는 인터넷용 NAT 어댑터(203.0.113.15)가 따로 있어서 <code>dnf</code> 설치가 됩니다.

<p> </p>

```javascript
# 1) MobaXterm → Session → SSH
# 2) Remote host  : 서버 IP (예: 192.0.2.107)
#    Username     : root      ← 서버 이름(HAproxy 등)이 아니라 "로그인 계정"을 넣어야 함
# 3) 4대 모두 접속해서 탭 4개 생성
#    탭 7  = HAProxy (.105)
#    탭 11 = NAT     (.106)
#    탭 10 = WEB1    (.107)
#    탭 12 = WEB2    (.108)
```

```javascript
# Apache 웹 서버 설치 (Rocky에서는 패키지 이름이 httpd)
dnf install -y httpd

# Apache를 지금 실행하고, 재부팅해도 자동으로 켜지게 설정
systemctl enable --now httpd

# 방화벽에서 http(80번 포트)를 영구적으로 허용
firewall-cmd --permanent --add-service=http

# 바꾼 방화벽 설정을 바로 적용
firewall-cmd --reload

# MobaXterm 왼쪽 SFTP 창(/root/)에
# C:\Users\hi\Desktop\haproxy_web_pages\server1\index.html 을 끌어다 놓음


# SFTP로 올린 파일(/root)을 Apache 웹 루트(/var/www/html)로 복사
#  → Apache는 /var/www/html 안의 파일만 웹으로 보여주기 때문
cp ~/index.html /var/www/html/index.html

# 맞는 파일이 들어갔는지 확인 (WEB-01이 나와야 정상)
grep WEB- /var/www/html/index.html


```


```javascript
2단계. WEB2 설정 (탭 12, 192.0.2.108)
# WEB1과 동일하게 Apache 설치, 실행, 방화벽 허용
dnf install -y httpd
systemctl enable --now httpd
firewall-cmd --permanent --add-service=http
firewall-cmd --reload

index.html 업로드:

# 반드시 "탭 12"를 먼저 클릭해서 SFTP 창이 WEB2를 가리키게 한 뒤
# C:\Users\hi\Desktop\haproxy_web_pages\server2\index.html 을 끌어다 놓음
# 업로드가 제대로 됐는지 확인 (파일 정보가 나와야 함)
ls -l ~/index.html

# 웹 루트로 복사
cp ~/index.html /var/www/html/index.html

# 확인 (WEB-02가 나와야 정상)
grep WEB- /var/www/html/index.html

겪었던 문제: 처음에는 SFTP 창이 WEB1을 가리킨 상태에서 파일을 올려서 cp: cannot stat '/root/index.html' 오류가 났습니다. 탭 12에서 다시 업로드하고 ls -l로 확인하니 해결됐습니다.
브라우저 확인: http://192.0.2.108에서 파란색 WEB-02 화면이 나와야 합니다.

참고: Apache 동작 원리
# Apache 실행 상태 확인 (active (running)이면 정상, q로 종료)
systemctl status httpd

# 웹 루트 위치 확인 → DocumentRoot "/var/www/html"
#  (Apache 기본 설정이라 따로 바꾸지 않았음)
grep ^DocumentRoot /etc/httpd/conf/httpd.conf
SFTP 경로를 /var/www/html/로 바꾸고 바로 올리면 cp 단계는 생략할 수 있습니다.
```

3-1

```javascript
3-1. HAProxy 설치와 사전 설정
# HAProxy 설치
dnf install -y haproxy

# SELinux가 HAProxy의 8404(통계 페이지) 포트 사용과 백엔드 접속을 막지 않도록 허용
#  (-P: 재부팅 후에도 유지)
setsebool -P haproxy_connect_any 1

# 방화벽에서 80(웹), 8404(통계 페이지) 포트를 영구 허용하고 바로 적용
firewall-cmd --permanent --add-port=80/tcp --add-port=8404/tcp
firewall-cmd --reload

# 원본 설정 파일 백업 (문제가 생기면 되돌릴 수 있게)
cp /etc/haproxy/haproxy.cfg /etc/haproxy/haproxy.cfg.bak

setsebool은 몇 초 정도 걸릴 수 있습니다. 아무 메시지 없이 끝나면 정상입니다.

```

```javascript
3-2. 설정 파일 작성
아래 블록을 cat으로 시작하는 줄부터 EOF까지 통째로 복사해서 터미널에 붙여넣으세요. MobaXterm에서는 마우스 우클릭이 붙여넣기입니다. 마지막 EOF 줄까지 들어가야 파일 작성이 끝납니다.

cat > /etc/haproxy/haproxy.cfg <<'EOF'
[공개 제외: 인증·접속 관련 내용]
# global : HAProxy 프로세스 전체에 적용되는 설정
[공개 제외: 인증·접속 관련 내용]
global
    log         127.0.0.1 local2       # 로그 전송 위치
    chroot      /var/lib/haproxy       # 보안을 위해 이 폴더 안에 가둬서 실행
    pidfile     /var/run/haproxy.pid
    maxconn     4000                   # 최대 동시 접속 수
    user        haproxy                # root가 아닌 haproxy 계정으로 실행
    group       haproxy
    daemon                             # 백그라운드로 실행

[공개 제외: 인증·접속 관련 내용]
# defaults : 아래 frontend/backend에 공통으로 적용되는 기본값
[공개 제외: 인증·접속 관련 내용]
defaults
    mode                http           # HTTP(L7) 모드로 동작
    log                 global
    option              httplog        # HTTP 요청 단위로 로그 기록
    option              dontlognull    # 빈 연결(헬스체크 등)은 로그 생략
    option              forwardfor     # 원래 클라이언트 IP를 X-Forwarded-For 헤더로 전달
    timeout connect     5s             # 백엔드 서버 연결 대기 시간
    timeout client      30s            # 클라이언트 응답 대기 시간
    timeout server      30s            # 백엔드 서버 응답 대기 시간

[공개 제외: 인증·접속 관련 내용]
# frontend : 클라이언트 요청을 받는 입구
[공개 제외: 인증·접속 관련 내용]
frontend web_front
    bind *:80                          # 모든 IP의 80번 포트로 요청을 받음
    default_backend web_back           # 받은 요청을 web_back 그룹으로 전달

[공개 제외: 인증·접속 관련 내용]
# backend : 실제 요청을 처리할 웹 서버 그룹
[공개 제외: 인증·접속 관련 내용]
backend web_back
    balance roundrobin                 # 요청을 WEB1 → WEB2 → WEB1 ... 순서로 번갈아 분배
    option httpchk GET /               # 서버가 살아있는지 GET / 요청으로 주기적으로 검사
    http-response set-header Cache-Control no-store   # 브라우저 캐시 방지 (새로고침마다 실제로 서버에 요청)
    # check : 헬스체크 사용 / inter 2s : 2초마다 검사
    # fall 2 : 2번 연속 실패하면 DOWN / rise 2 : 2번 연속 성공하면 다시 UP
    server web1 192.0.2.107:80 check inter 2s fall 2 rise 2
    server web2 192.0.2.108:80 check inter 2s fall 2 rise 2

[공개 제외: 인증·접속 관련 내용]
# stats : 서버 상태를 웹에서 볼 수 있는 모니터링 페이지
[공개 제외: 인증·접속 관련 내용]
listen stats
    bind *:8404                        # 8404 포트로 접속
    stats enable
    stats uri /stats                   # 접속 주소: http://192.0.2.105:8404/stats
    stats refresh 3s                   # 3초마다 자동 새로고침
EOF
붙여넣은 뒤 제대로 들어갔는지 확인합니다.

# 작성된 파일 내용 확인
cat /etc/haproxy/haproxy.cfg
3-3. 문법 검사 후 실행
# 설정 파일 문법 검사 → "Configuration file is valid"가 나와야 함
haproxy -c -f /etc/haproxy/haproxy.cfg

# HAProxy 실행 + 재부팅 시 자동 실행
systemctl enable --now haproxy

# 실행 상태 확인 → active (running)이면 정상 (q로 빠져나오기)
systemctl status haproxy
```

### 3-4. 동작 확인

<b>① HAProxy 서버 안에서 확인:</b>

```javascript
# HAProxy(자기 자신)에 6번 요청을 보내서 어느 서버가 응답했는지 출력

for i in 1 2 3 4 5 6; do curl -s http://localhost | grep -o 'WEB-0[12]' | head -1; done
-> WEB-01, WEB-02, WEB-01, WEB-02 ... 처럼 번갈아 나오면 성공입니다.

② Windows 브라우저에서 확인:

http://192.0.2.105에서 새로고침 테스트 버튼을 누를 때마다 청록색(WEB-01)과 파란색(WEB-02) 화면이 번갈아 나와야 합니다.
http://192.0.2.105:8404/stats에서는 web_back 표의 web1, web2가 초록색(UP)이어야 합니다.
```

### 문제가 생기면

| 증상 | 확인할 것 |
| --- | --- |
| 문법 검사 오류 | 붙여넣기가 중간에 잘렸을 수 있습니다. <code>cat</code>으로 파일을 보고 3-2를 다시 붙여넣으세요. |
| <code>systemctl</code> 실행 실패 | <code>journalctl -u haproxy -n 30</code>으로 로그를 확인하세요. |
| 503 Service Unavailable | WEB 서버에 연결이 안 되는 상태입니다. HAProxy에서 <code>curl 192.0.2.107</code>, <code>curl 192.0.2.108</code>이 되는지 확인하세요. |
| 한 서버만 계속 나옴 | stats에서 한쪽이 빨간색(DOWN)인지 확인하세요. 브라우저에서는 Ctrl+F5로 새로고침해 보세요. |

### 4단계에서 할 일

```txt
[Windows] → 192.0.2.106:80 (NAT) → 192.0.2.105:80 (HAProxy) → WEB1 / WEB2
```

NAT 서버로 들어온 80번 요청을 HAProxy로 넘겨줍니다. 여기에는 두 가지 설정이 필요합니다.

- <b>DNAT(포트포워딩):</b> 도착지 주소를 .106에서 .105로 바꿉니다.
- <b>MASQUERADE:</b> 출발지 주소를 NAT 서버(.106)로 바꿉니다.

> <b>이전 안내에서 바뀐 점:</b> 처음에는 <code>--direct</code> 규칙으로 MASQUERADE를 안내했습니다. 그런데 Rocky 10에서는 이 방식이 지원되지 않을 수 있습니다. 그래서 같은 역할을 하는 firewalld 기본 기능인 <code>--add-masquerade</code>로 바꿨습니다.


```javascript
4-1. 인터페이스와 방화벽 존 확인
# 인터페이스 이름과 IP 확인 → 192.0.2.106이 붙은 인터페이스 이름을 확인 (보통 enp0s8)
ip -br a

# 각 인터페이스가 어떤 방화벽 존(zone)에 속해 있는지 확인
firewall-cmd --get-active-zones

보통은 이렇게 나옵니다.
public
  interfaces: enp0s3 enp0s8
  
 4-2. IP 포워딩 켜기
# 리눅스가 받은 패킷을 다른 서버로 넘길 수 있게 함 (라우터 역할)
#  /etc/sysctl.d/ 에 파일로 저장 → 재부팅해도 유지

echo 'net.ipv4.ip_forward=1' > /etc/sysctl.d/99-ip-forward.conf

# 설정을 지금 바로 적용
sysctl -p /etc/sysctl.d/99-ip-forward.conf

# 확인 → net.ipv4.ip_forward = 1 이 나와야 함
sysctl net.ipv4.ip_forward
```

### <b>4-3. DNAT + MASQUERADE 설정</b>

```txt
# [DNAT] NAT 서버 80번 포트로 들어온 요청을 HAProxy(192.0.2.105)의 80번 포트로 전달
[공개 제외: 인증·접속 관련 내용]

# [MASQUERADE] NAT 서버를 거쳐 나가는 패킷의 출발지 IP를 NAT 서버 IP(.106)로 바꿈
#  → 이게 없으면 HAProxy가 응답을 NAT를 거치지 않고 Windows로 바로 보내서 접속이 멈춤
#    (NAT 서버와 HAProxy가 같은 네트워크 대역에 있기 때문)
firewall-cmd--permanent--add-masquerade

# 설정 적용
firewall-cmd--reload

# 적용 결과 확인
firewall-cmd--list-all
```

- <code>-list-all</code> 결과에서 아래 두 줄을 확인하세요.

```txt
  masquerade: yes
  forward-ports:
        port=80:proto=tcp:toport=80:toaddr=192.0.2.105
```

### 4-4. 동작 확인

<b>Windows 브라우저</b>에서 아래 주소로 접속합니다. <b>NAT 서버 주소</b>라는 점에 주의하세요.

```txt
http://192.0.2.106
```

<b>새로고침 테스트</b> 버튼을 누를 때마다 WEB-01과 WEB-02가 번갈아 나오면 성공입니다.

이 경우 요청은 <b>Windows → NAT(.106) → HAProxy(.105) → WEB1/WEB2</b> 순서로 지나갑니다.

<b>PowerShell에서 확인할 수도 있습니다.</b>

```txt
1..6 | % { (curl.exe -s http://192.0.2.106 | Select-String -Pattern "WEB-0\d").Matches[0].Value }
```

---

### 문제가 생기면

| 증상 | 확인할 것 |
| --- | --- |
| 접속이 계속 로딩만 됨 | <code>firewall-cmd --list-all</code>에서 <code>masquerade: yes</code>인지 확인하세요. |
| 연결 거부(Connection refused) | forward-ports 줄이 있는지 확인하세요. 4-1에서 인터페이스가 <code>public</code> 존인지도 확인하세요. |
| <code>.105</code>로는 되는데 <code>.106</code>으로는 안 됨 | <code>sysctl net.ipv4.ip_forward</code>가 1인지 확인하세요. NAT 서버에서 <code>curl 192.0.2.105</code>가 되는지도 확인하세요. |

---

## 1\~2단계. WEB1 / WEB2: 웹 서버 만들기

> <b>설명할 때 한 문장:</b> “WEB1과 WEB2에 Apache 웹 서버를 설치하고, 서로 다른 페이지를 넣어 어느 서버가 응답했는지 구분할 수 있게 했습니다.”

```txt
dnf install -y httpd
```

- <code>dnf</code>는 Rocky Linux의 <b>패키지 설치 도구</b>입니다(Windows의 프로그램 설치와 비슷).
- <code>httpd</code>가 <b>Apache 웹 서버</b> 패키지 이름입니다.
- <code>y</code>는 "설치할까요?" 질문에 자동으로 Yes를 답합니다.

```txt
systemctl enable --now httpd
```

- <code>systemctl</code>은 리눅스에서 <b>서비스(프로그램)를 켜고 끄는 명령</b>입니다.
- <code>enable</code>은 <b>재부팅해도 자동 실행</b>되게 등록합니다.
- <code>-now</code>는 등록과 동시에 <b>지금 바로 실행</b>합니다.

```txt
firewall-cmd --permanent --add-service=http
firewall-cmd --reload
```

- Rocky는 방화벽(firewalld)이 기본으로 켜져 있어서 <b>외부 접속이 막혀</b> 있습니다.
- <code>-add-service=http</code>는 웹 포트인 <b>80번을 엽니다</b>.
- <code>-permanent</code>는 재부팅해도 유지되게 <b>설정 파일에 저장</b>합니다. 대신 바로 적용되지는 않습니다.
- <code>-reload</code>로 저장한 설정을 <b>지금 적용</b>합니다.

```txt
cp ~/index.html /var/www/html/index.html
```

- <code>cp</code>는 <b>파일 복사</b>입니다.
- <code>~/index.html</code>은 SFTP로 올린 파일입니다(<code>~</code>는 홈 폴더, root는 <code>/root</code>).
- <code>/var/www/html</code>은 <b>Apache가 웹 페이지를 찾는 폴더(DocumentRoot)</b>입니다. 이 폴더에 넣어야 브라우저에 보입니다.

```txt
grep WEB- /var/www/html/index.html
```

- <code>grep</code>은 파일에서 <b>특정 글자가 들어간 줄을 찾는</b> 명령입니다.
- WEB1에는 <code>WEB-01</code>, WEB2에는 <code>WEB-02</code>가 나오면 맞는 파일이 들어간 겁니다.

---

## 3단계. HAProxy: 로드밸런서 만들기

> <b>설명할 때 한 문장:</b> “HAProxy가 80번 포트로 요청을 받아서 WEB1과 WEB2에 번갈아 나눠 주고, 2초마다 서버 상태를 검사해서 죽은 서버는 자동으로 제외합니다.”

```txt
dnf install -y haproxy
```

- HAProxy(로드밸런서 프로그램)를 설치합니다.

```txt
setsebool -P haproxy_connect_any 1
```

- Rocky에는 <b>SELinux</b>라는 보안 기능이 있어서, 프로그램이 정해진 포트 외에는 쓰지 못하게 막습니다.
- 이 설정으로 HAProxy가 <b>8404(통계 페이지) 같은 포트를 쓰고 다른 서버에 접속하는 것</b>을 허용합니다.
- <code>P</code>는 재부팅 후에도 유지되게 합니다.

```txt
firewall-cmd --permanent --add-port=80/tcp --add-port=8404/tcp
firewall-cmd --reload
```

- 방화벽에서 <b>80(웹)</b>과 <b>8404(통계 페이지)</b> 포트를 엽니다.

```txt
cp /etc/haproxy/haproxy.cfg /etc/haproxy/haproxy.cfg.bak
```

- 원래 설정 파일을 <b>백업</b>합니다. 문제가 생기면 이 파일로 되돌릴 수 있습니다.

```txt
cat > /etc/haproxy/haproxy.cfg <<'EOF'
...
EOF
```

- <code>cat > 파일 <<'EOF' ... EOF</code>는 <b>EOF 사이의 내용으로 파일을 새로 쓰는</b> 방법입니다. vi로 고치는 대신 붙여넣기 한 번으로 끝납니다.

#### 설정 파일 핵심 부분

```txt
frontend web_front
    bind *:80
    default_backend web_back
```

- <b>frontend는 입구</b>입니다. 80번 포트로 들어온 요청을 <code>web_back</code> 그룹으로 보냅니다.

```txt
backend web_back
    balance roundrobin
    option httpchk GET /
    http-response set-header Cache-Control no-store
    server web1 192.0.2.107:80 check inter 2s fall 2 rise 2
    server web2 192.0.2.108:80 check inter 2s fall 2 rise 2
```

- <b>backend는 요청을 실제로 처리할 서버 목록</b>입니다.
- <code>balance roundrobin</code>은 <b>WEB1 → WEB2 → WEB1...</b> 순서로 번갈아 보냅니다. 새로고침할 때마다 화면이 바뀌는 이유입니다.
- <code>option httpchk GET /</code>는 각 서버에 <code>GET /</code> 요청을 보내서 <b>살아 있는지 검사</b>합니다(헬스체크).
- <code>Cache-Control no-store</code>는 브라우저가 페이지를 <b>저장해 두지 못하게</b> 합니다. 그래야 새로고침할 때마다 실제로 서버에 요청이 갑니다.
- <code>check inter 2s fall 2 rise 2</code>는 2초마다 검사하고, <b>2번 연속 실패하면 DOWN</b>, <b>2번 연속 성공하면 UP</b>으로 판단합니다.

```txt
listen stats
    bind *:8404
    stats enable
    stats uri /stats
    stats refresh 3s
```

- <code>listen</code>은 입구와 처리를 한 번에 정의하는 블록입니다.
- <code>http://192.0.2.105:8404/stats</code>에서 <b>서버 상태 모니터링 페이지</b>를 보여주고, 3초마다 자동으로 새로고침합니다.

```txt
haproxy -c -f /etc/haproxy/haproxy.cfg
```

- <code>c</code>(check)는 실행하지 않고 <b>설정 파일 문법만 검사</b>합니다.
- <code>f</code>는 검사할 설정 파일을 지정합니다.
- <code>Configuration file is valid</code>가 나오면 정상입니다.

```txt
systemctl enable --now haproxy
```

- HAProxy를 지금 실행하고, 재부팅할 때도 자동으로 실행되게 합니다.

```txt
for i in 1 2 3 4 5 6; do curl -s http://localhost | grep -o 'WEB-0[12]' | head -1; done
```

- <code>for ... do ... done</code>은 <b>6번 반복</b>합니다.
- <code>curl -s http://localhost</code>는 HAProxy에 <b>웹 요청</b>을 보냅니다(<code>s</code>는 진행 표시 숨김).
- <code>grep -o 'WEB-0[12]'</code>는 응답에서 <code>WEB-01</code>이나 <code>WEB-02</code> <b>글자만 뽑아냅니다</b>.
- <code>head -1</code>은 그중 <b>첫 줄만</b> 보여줍니다.
- 결과가 WEB-01, WEB-02로 번갈아 나오면 roundrobin이 동작한다는 증거입니다.

---

## 4단계. NAT: 주소 변환 서버 만들기

> <b>설명할 때 한 문장:</b> "사용자는 NAT 서버 주소만 알고 접속합니다. NAT 서버가 요청의 도착지를 HAProxy로 바꾸고(DNAT), 출발지를 자기 자신으로 바꿔서(MASQUERADE) 응답이 다시 NAT를 거쳐 돌아오게 했습니다."

```txt
ip -br a
firewall-cmd --get-active-zones
```

- <code>ip -br a</code>는 인터페이스별 IP를 <b>간단히(brief)</b> 보여줍니다.
- <code>-get-active-zones</code>는 각 인터페이스가 <b>어느 방화벽 존</b>에 속하는지 보여줍니다. 설정이 적용될 존을 확인하려는 것입니다.

```txt
echo 'net.ipv4.ip_forward=1' > /etc/sysctl.d/99-ip-forward.conf
sysctl -p /etc/sysctl.d/99-ip-forward.conf
```

- 리눅스는 기본적으로 <b>자기한테 온 패킷만 처리</b>하고, 다른 서버로 넘기지 않습니다.
- <code>ip_forward=1</code>로 바꾸면 <b>받은 패킷을 다른 서버로 넘길 수 있습니다</b>. 라우터 역할을 하게 되는 것입니다.
- <code>echo ... ></code>는 설정을 <b>파일로 저장</b>합니다(재부팅해도 유지).
- <code>sysctl -p</code>는 저장한 설정을 <b>지금 적용</b>합니다.

```txt
firewall-cmd --permanent --add-forward-port=port=80:proto=tcp:toaddr=192.0.2.105:toport=80
```

- <b>DNAT(포트포워딩)</b> 설정입니다.
- NAT 서버의 <b>80번 포트</b>로 들어온 TCP 요청을 <b>192.0.2.105(HAProxy)의 80번</b>으로 넘깁니다.
- 패킷의 <b>도착지 주소</b>가 <code>.106</code>에서 <code>.105</code>로 바뀝니다.

```txt
firewall-cmd --permanent --add-masquerade
```

- <b>MASQUERADE(출발지 변환)</b> 설정입니다.
- NAT를 거쳐 나가는 패킷의 <b>출발지 주소</b>를 Windows에서 <b>NAT 자신(.106)</b>으로 바꿉니다.
- 이 설정이 없으면 HAProxy가 응답을 Windows로 바로 보내고, Windows는 요청을 보낸 적 없는 <code>.105</code>의 응답이라 버립니다. 그래서 접속이 멈춥니다.

```txt
firewall-cmd --reload
firewall-cmd --list-all
```

- 설정을 적용하고, <code>masquerade: yes</code>와 <code>forward-ports</code> 줄이 생겼는지 확인합니다.

---

## 전체 흐름 정리

```txt
① Windows ──요청──▶ NAT(.106)
                     │  DNAT: 도착지 .106 → .105
                     │  MASQUERADE: 출발지 Windows → .106
② NAT ──────────▶ HAProxy(.105)
                     │  roundrobin으로 서버 선택 (헬스체크로 살아있는 서버만)
③ HAProxy ──────▶ WEB1(.107) 또는 WEB2(.108)
                     │  /var/www/html/index.html 응답
④ 응답은 왔던 길을 거꾸로: WEB → HAProxy → NAT → Windows
```

| 서버 | 핵심 명령/설정 | 역할 |
| --- | --- | --- |
| WEB1/WEB2 | <code>dnf install httpd</code>, /var/www/html/index.html | 실제 웹 페이지 제공 |
| HAProxy | <code>balance roundrobin</code>, <code>check</code> | 요청 분산 + 헬스체크 |
| NAT | <code>ip_forward</code>, <code>add-forward-port</code>, <code>add-masquerade</code> | 외부 요청을 내부로 전달 + 주소 변환 |
| 모든 서버 | <code>firewall-cmd --add-...</code>, <code>--reload</code> | 필요한 포트만 열기 |

\[원본 이미지: 원본 페이지에서 확인\]


</details>


<details markdown="1">
<summary>보안</summary>


보안 (원본 하위 자료)

보안(security)
 ㄴ IAM (Identity and Access Management)
 ㄴ 인가(권한, Authorization → AuthZ)
          ㄴ접근 제어(ACL)
                 ㄴ업무에 필요한 권한만 부여
                  =최소 권한의 원칙(PoLP)
PoLP = Principle of Least Privilege


chmod \[-R\] xxx file \| directory

xxx → 숫자 표기

(u \| g \| o) → r,w,x

---

chmod +x file  → all user에 실행권한 부여
chmod u+x file → 소유자만 실행권한 부여
chmod u+x,g+x file → 소유자,그룹사용자만 실행권한 부여

chmod 700 dir-test → dir-test 만 권한변경
chmod -R 700 dir-test -> dir-test 디렉터리 하위에 모든 파일에 상속


Q) 방화벽 관련 shellscript를 생성했다. 이 스크립트는 관리자(소유자)인
나만 읽고,쓰고,실행 가능해야 한다.
-> chmod 700 [abc.sh](http://abc.sh/)

---

```bash
root@server1 ~]# mkdir -p /opt/se_lab/webroot /opt/se_lab/scripts
[root@server1 ~]# touch /opt/se_lab/scripts/deploy.sh
[root@server1 ~]# touch /opt/se_lab/webroot/index.html
[root@server1 ~]# ls -l /opt/se_lab/webroot
-rw-r--r--. 1 root root 0 Oct 21 10:00 index.html

Q1) webserver 문서(index.html)는 누구나 읽을 수 있어야 하지만, 수정은 소유자만
  가능해야 하며, 디렉토리는 실행권한이 필수적이다.
  1) /opt/se_lab/webroot 권한 -> 소유자 r/w/x, 그룹/기타 r/x 	=> 
	chmod 755 /opt/se_lab/webroot

  2) /opt/se_lab/webroot/index.html -> 소유자 r/w, 그룹/기타 r 	=>  
	chmod 644 /opt/se_lab/webroot/index.html
	
[root@server1 ~]# ls -l /opt/se_lab/webroot


Q2) 배포 자동화 스크립트(deploy.sh)는 외부 유출 및 임의 변조를 막기 위해 소유자 외에는 어떠한 권한도 주지 않고, 실행 권한만 추가해야한다.
요구사항:
	1) 초기 권한을 완전히 차단 (ugo-rwx 또는 000)
	2) 소유자(User)에게만 읽기, 쓰기, 실행 권한 부여
	3) 기호 방식(Symbolic mode)을 사용하여 실행 권한 추가 테스트
-> 정답

--정리--
#!/bin/bash

[공개 제외: 인증·접속 관련 내용]
# 리눅스 사용자(User), 그룹(Group), 파일 권한(Permission) 정리
[공개 제외: 인증·접속 관련 내용]

# [1] 사용자와 그룹의 개념
#
# root   : 리눅스 시스템 관리자 계정
# User   : 리눅스에 생성된 사용자 계정 (user1, user2 등)
# Group  : 여러 사용자 계정을 묶어 관리하는 단위
# Others : 파일 소유자도 아니고 파일 소유 그룹에도 속하지 않은 사용자
#
# 파일 권한은 다음 3가지 대상으로 나누어 관리함
#
# u (User)   : 파일 소유자 (사용자 계정 1명)
# g (Group)  : 파일에 지정된 그룹에 속한 사용자
# o (Others) : 소유자도 아니고 해당 그룹에도 속하지 않은 사용자
#
# ※ root는 관리자 권한으로 일반적인 파일 접근 제한을 우회할 수 있음


# [2] 사용자 및 그룹 관리 구조
#
#                 root (관리자)
#                       |
#              사용자 및 그룹 생성
#                       |
#          +------------+------------+
#          |                         |
#     developers 그룹           designers 그룹
#          |                         |
#     +----+----+               +----+----+
#     |         |               |         |
#   user1     user2           user3     user4
#
# 하나의 사용자는 여러 그룹에 소속될 수도 있음


# [3] 그룹 생성
#
# groupadd : 새로운 그룹을 생성하는 명령어
#
# developers 그룹 생성
groupadd developers

# designers 그룹 생성
groupadd designers


# [4] 사용자 계정 생성
#
# useradd : 새로운 사용자 계정 생성
#
# 일반적으로 사용자를 생성하면 기본 그룹도 지정됨
# Rocky Linux에서는 기본 설정에 따라 사용자 전용 그룹이 생성될 수 있음

useradd user1
useradd user2
useradd user3
useradd user4


# [5] 사용자 계정을 그룹에 추가
#
# usermod : 사용자 계정 정보 변경
# -a      : 기존 보조 그룹 유지 (append)
# -G      : 보조 그룹 지정
#
# -aG     : 기존 보조 그룹을 유지하면서 새 그룹에 추가

usermod -aG developers user1
usermod -aG developers user2

usermod -aG designers user3
usermod -aG designers user4


# [6] 사용자 및 그룹 확인

# 현재 로그인한 사용자 확인
whoami

# user1의 UID, GID, 소속 그룹 확인
id user1

# 예시 결과
# uid=1001(user1) gid=1001(user1) groups=1001(user1),1005(developers)
#
# UID    : 사용자 식별 번호
# GID    : 기본 그룹 식별 번호
# groups : 사용자가 소속된 모든 그룹

# 시스템 사용자 목록 확인
[공개 제외: 인증·접속 관련 내용]

# 시스템 그룹 목록 확인
cat /etc/group


# [7] 파일 생성 시 소유자와 그룹
#
# 일반적으로 파일을 생성한 사용자가 소유자가 됨
# 파일의 그룹은 생성 당시 기본 그룹 또는 부모 디렉터리의
# SGID 설정 등에 따라 결정됨

# 예시: user1 계정에서 파일 생성
su - user1
touch ~/deploy.sh

# 파일 소유자와 그룹 확인
ls -l ~/deploy.sh

# 예시 결과
# -rw-r--r-- 1 user1 user1 0 Oct 21 deploy.sh
#               |     |
#             소유자  그룹

# 관리자 계정으로 돌아가기
exit


# [8] 파일 소유자와 그룹 변경
#
# chown : 파일 소유자 변경
# chgrp : 파일 소유 그룹 변경
#
# 소유자 변경은 일반적으로 root 권한이 필요함

# user1의 파일을 root 계정에서 변경
chown user2 /home/user1/deploy.sh

# 파일 소유 그룹 변경
chgrp developers /home/user1/deploy.sh

# 소유자와 그룹 동시에 변경
chown user1:developers /home/user1/deploy.sh

# 변경 결과 확인
ls -l /home/user1/deploy.sh


# [9] 파일 권한의 종류
#
# r (Read)    = 4 : 읽기
# w (Write)   = 2 : 쓰기 및 수정
# x (Execute) = 1 : 실행
#
# 권한 숫자
#
# 7 = 4+2+1 = rwx (읽기, 쓰기, 실행)
# 6 = 4+2   = rw- (읽기, 쓰기)
# 5 = 4+1   = r-x (읽기, 실행)
# 4 = 4     = r-- (읽기)
# 0 =       = --- (권한 없음)


# [10] chmod 명령어로 파일 권한 설정
#
# chmod : 파일 및 디렉터리 권한 변경

# 소유자 : rwx (7)
# 그룹   : r-x (5)
# 기타   : --- (0)
chmod 750 /home/user1/deploy.sh

# 예상 권한
# -rwxr-x--- 1 user1 developers deploy.sh
#
# user1                 : 읽기, 쓰기, 실행 가능
# developers 그룹의 다른 사용자 : 읽기, 실행 가능
# 기타 사용자            : 접근 불가능


# [11] deploy.sh 보안 권한 설정
#
# 문제:
# 소유자 외에는 어떠한 권한도 주지 않고,
# 소유자에게 실행 권한만 추가해야 한다.
#
# u+x : 소유자의 기존 권한을 유지하면서 실행 권한 추가
# go= : 그룹과 기타 사용자의 모든 권한 제거

chmod u+x,go= /home/user1/deploy.sh

# 소유자에게 rwx를 모두 부여하는 경우
chmod 700 /home/user1/deploy.sh

# 700 = rwx------
#
# 소유자 : 읽기, 쓰기, 실행 가능
# 그룹   : 모든 권한 없음
# 기타   : 모든 권한 없음


# [12] 핵심 명령어 정리
#
# useradd  : 사용자 생성
[공개 제외: 인증·접속 관련 내용]
# groupadd : 그룹 생성
# usermod  : 사용자 계정 및 그룹 정보 변경
# whoami   : 현재 사용자 확인
# id       : UID, GID, 그룹 확인
# chown    : 파일 소유자 변경
# chgrp    : 파일 소유 그룹 변경
# chmod    : 파일 접근 권한 변경
# ls -l    : 파일 권한, 소유자, 그룹 확인
#
[공개 제외: 인증·접속 관련 내용]
# 최종 핵심 정리
[공개 제외: 인증·접속 관련 내용]
#
# 1. root 권한으로 사용자 계정과 그룹을 생성할 수 있음
#
# 2. 사용자를 원하는 그룹에 추가하여 관리할 수 있음
#
# 3. 사용자 한 명은 여러 그룹에 소속될 수 있음
#
# 4. 파일에는 소유자 1명과 소유 그룹 1개가 지정됨
#
# 5. 파일 소유자는 사용자 계정이며 그룹은 사용자들의 모임임
#
# 6. chown은 파일 소유자와 소유 그룹을 지정하는 명령어
#
# 7. chmod는 파일을 읽고, 쓰고, 실행할 권한을 지정하는 명령어
#
# 8. 그룹 구성원이라도 그룹에 권한이 없으면 접근할 수 없음
#
# ※ 이 코드는 학습용 명령어 모음이므로
#    이미 존재하는 사용자나 그룹을 다시 생성하면 오류가 발생할 수 있음
#    실제 실습에서는 각 명령어를 필요한 순서대로 실행할 것
[공개 제외: 인증·접속 관련 내용]
```


# UMASK

```bash
[공개 제외: 인증·접속 관련 내용]
# UMASK (User File Creation Mask)
# 새 파일과 디렉터리를 생성할 때 권한을 제한하는 값
[공개 제외: 인증·접속 관련 내용]

# chmod  : 이미 존재하는 파일/디렉터리 권한 변경
# umask  : 앞으로 생성할 파일/디렉터리의 기본 권한 제한

# 기본 생성 권한
# 일반 파일   : 666 (rw-rw-rw-)
# 디렉터리    : 777 (rwxrwxrwx)

# UMASK 022 의미
# 첫 번째 0 : 소유자 권한 제한 없음
# 두 번째 2 : 그룹 쓰기(w) 권한 제거
# 세 번째 2 : 기타 사용자 쓰기(w) 권한 제거

umask 022

# 결과
# 새 일반 파일 : 644 (rw-r--r--)
# 새 디렉터리  : 755 (rwxr-xr-x)

# 현재 UMASK 값 확인
umask

# 기호 형태로 확인
umask -S

# UMASK 077 설정
# 소유자를 제외한 그룹 및 기타 사용자 권한 제거
umask 077

# 결과
# 새 일반 파일 : 600 (rw-------)
# 새 디렉터리  : 700 (rwx------)

# 주의
# umask 명령어로 변경한 값은 일반적으로
# 현재 셸과 그 자식 프로세스에 적용됨
# 로그인 시 설정 파일에 의해 다시 변경될 수 있음
#
# 새 일반 파일에는 기본적으로 실행(x) 권한이 부여되지 않음
# 실행 권한이 필요하다면 chmod +x 등을 사용
[공개 제외: 인증·접속 관련 내용]

한 줄 암기: chmod는 만들어진 파일의 권한을 변경하고, 
umask는 앞으로 만들어질 파일의 기본 권한을 제한
```

# SUID=4000  SGID= 2000 스티키비트

```bash
SUID = 사용자의 권한이 아니라 소유자 권한으로
ls -l 을 쳤을때 권한설정에 s가 붙음 
이걸로 악용하는 사례가있음 왜냐 아무나 다 사용이 가능하게 바꿔주니까
그래서 메일 실습할때 SUID랑 SGID를 메일로 보내는 걸로 보내 원래 권한갯수가 바뀌면 
의심해볼수 있다


스티키비트는 /tmp 디렉터리가 대표적이다  - 공유되는 파일
파일은 파일을 생성한 계정으로 소유자가 설정되며,다른 사용자가 생성한 파일은 삭제 
불가
ls -l을 쳤을때 t가 붙는다 

실습
->
[root@server1 ~]# cd /DATA/
[root@server1 DATA]# vi update_log.c
[root@server1 DATA]# gcc -o update_log update_log.c
[root@server1 DATA]# chown root:root update_log
[root@server1 DATA]# chmod 4755 update_log
[root@server1 DATA]# ls -l
total 24
-rwsr-xr-x. 1 root root 17104 Oct 21 11:01 update_log
-rw-r--r--. 1 root root   720 Oct 21 11:01 update_log.c
[root@server1 DATA]# su - kebyin
Last login: Tue Oct 20 09:28:03 KST 2026 on pts/0
(11:03:15:server1.cloude.com-w)$/DATA/update_log


```



<details markdown="1">
<summary>실습</summary>


```bash
설명 -> 

■ sXid를 이용하여 suid/sgid 모니터링


1. sxid 다운 및 압축해제

-- monitoring 대상 생성 ----------------------------------------
[root@server1 ~]# cd /tmp/
[root@server1 tmp]# touch file_su
[root@server1 tmp]# touch file_sg
[root@server1 tmp]# ls -al file*
-rw-r--r-- 1 root root 0 Jun 10 11:23 file_sg		
-rw-r--r-- 1 root root 0 Jun 10 11:23 file_su
		
[root@server1 tmp]# chmod 4644 file_su		//setuid
[root@server1 tmp]# chmod 2644 file_sg		//setguid
[root@server1 tmp]# ls -al file*
-rw-r-Sr-- 1 root root 0 Jun 10 11:23 file_sg
-rwSr--r-- 1 root root 0 Jun 10 11:23 file_su


[공개 제외: 인증·접속 관련 내용]
[root@server1 ~]# cp sxid-4.20130802.tar.gz  /usr/local/src/
[root@server1 ~]# cd /usr/local/src/
[root@server1 src]# ls
sxid-4.20130802.tar.gz
[root@server1 src]# tar xvzf sxid-4.20130802.tar.gz
...
[root@server1 src]# ls
sxid-4.20130802  sxid-4.20130802.tar.gz
[root@server1 src]# cd sxid-4.20130802
[root@server1 sxid-4.20130802]# ls
aclocal.m4  configure     COPYING  examples     Makefile.in  README.md
autogen.sh  configure.ac  depcomp  install-sh   missing      src
ChangeLog   contrib       docs     Makefile.am  NEWS
[root@server1 sxid-4.20130802]#

 
[공개 제외: 인증·접속 관련 내용]
Compile version : 
./configure(소스파일추출) >> make(소스파일을 *.c) >> make install(실행)
[공개 제외: 인증·접속 관련 내용]


2. sxid 설치
 
[root@server1 Desktop]# cd /usr/local/src
[root@server1 src]# ls
sxid-4.20130802
[root@server1 src]# cd sxid-4.20130802/
[root@server1 sxid-4.20130802]# ls
Makefile  acconfig.h  configure     debian  install-sh  sxid.spec
README    aclocal.m4  configure.in  docs    source

[root@server1 sxid-4.20130802]# ./configure --help
Usage: configure [options] [host]
Options: [defaults in brackets after descriptions]
Configuration:
  --cache-file=FILE       cache test results in FILE
  --help                  print this message
  --no-create             do not create output files
  --quiet, --silent       do not print `checking...' messages
  --version               print the version of autoconf that created configure
Directory and file names:
  --prefix=PREFIX         install architecture-independent files in PREFIX  - 기본적으로 /usr/local/ 에 설치된다.
                          [/usr/local]

- 중략 

[root@server1 sxid-4.20130802]# ./configure	★★		

[root@server1 sxid-4.20130802]# make 	★★

[root@server1 sxid-4.20130802]# make install 	★★

[root@server1 sxid-4.20130802]# whereis sxid	
sxid: /usr/local/bin/sxid



3. sxid 환경 설정 파일
[root@server1 sxid-4.20130802]# cd /usr/local/etc
[root@server1 etc]# ls
[root@server1 etc]# vi sxid.conf		<<< 아래 내용 모두(4번 전까지) 이 파일에 저장

# Configuration file for sXid
# Note that all directories must be absolute with no trailing /'s

# Where to begin our file search
SEARCH = "/" - 파일을 찾을 경로 설정

# Which subdirectories to exclude from searching
EXCLUDE = "/proc /mnt /cdrom /floppy" - 검색에서 제외할 디렉토리 설정

# Who to send reports to
EMAIL = "root" - 작성된 보고서를 수신할 e-mail 주소

# Always send reports, even when there are no changes?
ALWAYS_NOTIFY = "no" - 변경할 내용이 없더라도 메일을 보낼 것인지 설정

# Where to keep interim logs. This will rotate 'x' number of
# times based on KEEP_LOGS below
LOG_FILE = "/var/log/sxid.log"

# How many logs to keep
KEEP_LOGS = "5" - 얼마나 많은 로그파일을 만들 것인지 설정

# Rotate the logs even when there are no changes?
ALWAYS_ROTATE = "no" - 변화가 없을 때도 로그를 순환할 것인지 설정

# Directories where +s is forbidden (these are searched
# even if not explicitly in SEARCH), EXCLUDE rules apply
FORBIDDEN = "/home /tmp" - +s 가 금지된 디렉토리 설정

# Remove (-s) files found in forbidden directories?
ENFORCE = "no" - 금지된 디렉토리에서 발견시 s비트 제거 설정

# This implies ALWAYS_NOTIFY. It will send a full list of
# entries along with the changes
LISTALL = "no" - 변경된 것과 함께 모든 항목의 리스트를 발송

# Ignore entries for directories in these paths
# (this means that only files will be recorded, you
# can effectively ignore all directory entries by
# setting this to "/"). The default is /home since
# some systems have /home g+s.
IGNORE_DIRS = "/home" - 이 경로에서의 디렉토리 항목을 무시하고 파일만 기록한다.

# File that contains a list of (each on it's own line)
# other files that sxid should monitor. This is useful
# for files that aren't +s, but relate to system
# integrity (tcpd, inetd, apache...).
# EXTRA_LIST = "/etc/sxid.list" - sxid 가 모니터링 해야할 파일 목록이 정의된 파일 설정

# Mail program. This changes the default compiled in
# mailer for reports. You only need this if you have changed
# it's location and don't want to recompile sxid.
# MAIL_PROG = "/usr/bin/mail"  - 메일 프로그램

 



4. sXid 실행

[root@server1 ~]# whereis sxid
sxid: /usr/local/bin/sxid /usr/local/etc/sxid.conf


1) 위에서 생성한 setuid, setgid, stickybit 모니터링 수행

[root@server1 etc]# cd
[root@server1 ~]# sxid
[root@server1 ~]# sxid -k
sXid Vers  : 4.20130802
Check run  : Wed Jun 10 11:29:32 2015
This host  : server1
Spotcheck  : /root
Excluding  : /proc /mnt /cdrom /floppy
Ignore Dirs: /home
Forbidden  : /home /tmp


Checking for any additions or removals:
 + /tmp/file_su                    *root:root          4644
 + /tmp/file_sg                    root:*root          2644


Checking for changed attributes or sums/inodes:


Checking for no user/group matches:


Checking for forbidden s[ug]id items:
   /tmp/file_su                    *root:root          4644
   /tmp/file_sg                    root:*root          2644
```


</details>



# 접근제어 ACL

```bash
[root@server1 ~]# useradd jeff
useradd: user 'jeff' already exists

[root@server1 ~]# mkdir /ACLdir
[root@server1 ~]# touch /ACLdir/aclfile
[root@server1 ~]# ls -ld /ACLdir/aclfile
-rw-r--r--. 1 root root 0 Oct 21 11:55 /ACLdir/aclfile
[root@server1 ~]# cd /ACLdir/
[root@server1 ACLdir]# chmod 700 aclfile
[root@server1 ACLdir]# ls -l
total 0
-rwx------. 1 root root 0 Oct 21 11:55 aclfile

--유저 jeff를 생성후 디렉토리 ACLdir을 만든후 빈파일을 만들어 소유자
만 rwx권한을 주었다 --

[root@server1 ACLdir]# su - kebyin
Last login: Wed Oct 21 11:03:15 KST 2026 on pts/0
(11:56:40:server1.cloude.com-w)$cd /ACLdir/
(11:56:48:server1.cloude.com-w)$cat aclfile
cat: aclfile: Permission denied
(11:56:59:server1.cloude.com-w)$exit
logout
[root@server1 ACLdir]# su - jeff
[jeff@server1 ~]$ cd /ACLdir/
[jeff@server1 ACLdir]$ cat aclfile
cat: aclfile: Permission denied
[jeff@server1 ACLdir]$ exit
logout

-> 이렇게 보니까 권한을 소유자만 주니까 케빈이랑 제프는 기타사용자
에 해당되서 다 denied된다 



[root@server1 ACLdir]# setfacl -m u:jeff:rw- aclfile
[root@server1 ACLdir]# ls -l
total 4
-rwxrw----+ 1 root root 0 Oct 21 11:55 aclfile
[root@server1 ACLdir]# getfa
getfacl   getfattr
[root@server1 ACLdir]# getfacl  aclfile
# file: aclfile
# owner: root
# group: root
user::rwx
user:jeff:rw-
group::---
mask::rw-
other::---

[root@server1 ACLdir]# su - kebyin
Last login: Wed Oct 21 11:56:40 KST 2026 on pts/0
(11:58:50:server1.cloude.com-w)$cat aclfile
cat: aclfile: No such file or directory
(11:58:55:server1.cloude.com-w)$cd /ACLdir/
(11:58:59:server1.cloude.com-w)$cat aclfile
cat: aclfile: Permission denied
(11:59:00:server1.cloude.com-w)$exit
logout
[root@server1 ACLdir]# su - jeff
Last login: Wed Oct 21 11:57:16 KST 2026 on pts/0
[jeff@server1 ~]$ cd /ACLdir/
[jeff@server1 ACLdir]$ cat aclfile
[jeff@server1 ACLdir]$ exit
logout

-> 이렇게 jeff만 setfacl 명령어로 rw 권한을 읽고 쓰기만 줬더니 
cat명령어로 들어갈수 있다


[root@server1 ACLdir]# setfacl -x u:jeff aclfile
[root@server1 ACLdir]# getfacl aclfile
# file: aclfile
# owner: root
# group: root
user::rwx
group::---
mask::---
other::---

--> 실습해보고 유저에 대한 권한 삭제를 한다 
```



<details markdown="1">
<summary>SUID,SGID,스티키비트 정리본</summary>


```bash
[공개 제외: 인증·접속 관련 내용]
# 리눅스 특수 권한(SUID / SGID / Sticky Bit) 및 UMASK 정리
[공개 제외: 인증·접속 관련 내용]

# [0] 기본 개념
#
# 일반 권한:
# r = 4 = 읽기
# w = 2 = 쓰기
# x = 1 = 실행 (디렉터리에서는 진입 및 경로 탐색)
#
# 특수 권한:
# SUID       = 4000
# SGID       = 2000
# Sticky Bit = 1000
#
# chmod 숫자 구조:
#
# chmod 4755 파일명
#       ||||
#       |||+-- 기타 사용자 권한
#       ||+--- 그룹 권한
#       |+---- 소유자 권한
#       +----- 특수 권한
#
# 특수 권한은 맨 앞 숫자로 설정함.
# 일반 권한과 별도로 작동함.


[공개 제외: 인증·접속 관련 내용]
# [1] SUID (Set User ID) = 4000
[공개 제외: 인증·접속 관련 내용]

# 역할:
# 프로그램을 실행할 때 파일 소유자의 유효 사용자 권한으로 실행
#
# 예시:
# 파일 소유자 = root
# 실행 사용자 = jeff
#
# jeff가 SUID 프로그램을 실행하면
# 해당 프로그램은 root의 유효 사용자 권한으로 동작함.
#
# 주의:
# jeff 계정 자체가 root로 변경되는 것은 아님.
# 프로그램이 실행되는 동안 적용되는 권한임.


# SUID 설정 예시
chmod 4755 program

# 4 = SUID 설정
# 7 = 소유자 rwx
# 5 = 그룹 r-x
# 5 = 기타 사용자 r-x
#
# 결과:
# -rwsr-xr-x
#    |
#    s = SUID 설정 + 소유자 실행 권한(x) 있음


# 실행 권한이 없는 경우
chmod 4644 program

# 4 = SUID
# 6 = 소유자 rw-
# 4 = 그룹 r--
# 4 = 기타 r--
#
# 결과:
# -rwSr--r--
#    |
#    S = SUID는 있지만 소유자 실행 권한(x)이 없음
#
# 4644에서는 일반 사용자가 프로그램을 실행할 수 없음.
# SUID를 설정했다고 다른 사용자가 소유자의
# 읽기·쓰기 권한을 직접 얻는 것은 아님.


# [SUID 핵심]
#
# - 주로 실행 가능한 프로그램에 사용
# - 파일 소유자의 유효 사용자 권한으로 실행
# - Linux 디렉터리에서는 일반적으로 효과 없음
# - root 소유 파일에 잘못 설정하면 보안 위험 발생 가능
#
# ※ 실제 실행 파일이어야 하며 nosuid 등 보안 설정에
#    따라 SUID의 실행 효과가 제한될 수 있음.


[공개 제외: 인증·접속 관련 내용]
# [2] SGID (Set Group ID) = 2000
[공개 제외: 인증·접속 관련 내용]

# SGID는 파일과 디렉터리에서 역할이 다름.


[공개 제외: 인증·접속 관련 내용]
# 2-1. 파일에 SGID 설정
[공개 제외: 인증·접속 관련 내용]

# 역할:
# 프로그램을 실행하면 파일 소유 그룹의
# 유효 그룹 권한으로 실행됨.
#
# 예시:
#
# 파일 소유자 = root
# 파일 소유 그룹 = developers
# 실행 사용자 = jeff
#
# jeff가 실행하면 프로그램의 유효 그룹이 developers가 됨.
# jeff 계정 자체가 developers 그룹에 추가되는 것은 아님.


chmod 2755 program

# 2 = SGID
# 7 = 소유자 rwx
# 5 = 그룹 r-x
# 5 = 기타 r-x
#
# 결과:
# -rwxr-sr-x
#       |
#       s = SGID 설정 + 그룹 실행 권한(x) 있음


# 그룹 실행 권한이 없는 경우
chmod 2644 program

# 결과:
# -rw-r-Sr--
#       |
#       S = SGID 설정 + 그룹 실행 권한(x) 없음
#
# 2644는 실행 권한이 없는 파일에
# SGID 비트만 설정한 상태임.


[공개 제외: 인증·접속 관련 내용]
# 2-2. 디렉터리에 SGID 설정
[공개 제외: 인증·접속 관련 내용]

# 역할:
# SGID 디렉터리 안에 새로운 파일이나 폴더를 생성하면
# 소유 그룹이 부모 디렉터리의 그룹을 상속함.
#
# 파일 소유자는 실제로 파일을 생성한 사용자로 지정됨.
#
# 예시:
#
# developers 그룹:
#  - user1
#  - user2
#
# /project 디렉터리:
#  - 소유자: root
#  - 소유 그룹: developers


# 그룹 생성 (이미 존재하면 생략)
groupadd developers

# 디렉터리 생성
mkdir -p /project

# 디렉터리 소유자 및 소유 그룹 지정
chown root:developers /project

# SGID 및 소유자/그룹 rwx 권한 설정
chmod 2770 /project

# 2 = SGID
# 7 = 소유자 rwx
# 7 = 그룹 rwx
# 0 = 기타 사용자 권한 없음
#
# 결과:
# drwxrws---
#       |
#       s = SGID 설정 + 그룹 탐색(x) 권한 있음


# [파일 생성 결과 예시]
#
# /project/
#   |
#   +-- test1.txt  → user1:developers
#   |
#   +-- test2.txt  → user2:developers
#
# user1이 만든 파일:
#   소유자 = user1
#   그룹   = developers
#
# user2가 만든 파일:
#   소유자 = user2
#   그룹   = developers
#
# 새 하위 디렉터리도 SGID를 상속하는 것이 일반적임.


# [디렉터리에서 x 권한이 중요한 이유]
#
# 일반 파일의 x = 프로그램 실행
# 디렉터리의 x = 디렉터리 진입 및 경로 탐색
#
# 디렉터리에서:
#
# r   = 파일 이름 목록 확인
# x   = 디렉터리 진입 및 내부 경로 접근
# w+x = 파일 생성·삭제·이름 변경
#
# x가 포함된 숫자:
#
# 1 = --x
# 3 = -wx
# 5 = r-x
# 7 = rwx
#
# 주의:
# SGID는 x가 없어도 설정 가능함.
# 하지만 그룹 구성원이 디렉터리 내부에서 작업하려면
# 적절한 x 및 w 권한이 필요함.
#
# SGID만으로 새 파일에 쓰기 권한이 자동 부여되지는 않음.
# 실제 파일 권한은 umask 및 ACL 등의 영향을 받음.


[공개 제외: 인증·접속 관련 내용]
# [3] Sticky Bit = 1000
[공개 제외: 인증·접속 관련 내용]

# 역할:
# 여러 사용자가 함께 사용하는 공용 디렉터리에서
# 다른 사용자가 소유한 파일을 마음대로
# 삭제하거나 이름을 변경하지 못하도록 제한함.
#
# 주로 디렉터리에 사용함.


[공개 제외: 인증·접속 관련 내용]
# 3-1. Sticky Bit가 없는 경우
[공개 제외: 인증·접속 관련 내용]

# 공용 디렉터리 생성
mkdir -p /shared

# 모든 사용자에게 rwx 권한 부여
chmod 777 /shared

# 결과:
# drwxrwxrwx
#
# user1이 파일 생성
# /shared/user1.txt
#
# user2도 /shared에 w+x 권한이 있으므로
# user1의 파일을 삭제할 수 있음.
#
# 이유:
# 파일 삭제는 파일 자체의 w 권한이 아니라
# 부모 디렉터리의 w+x 권한에 의해 결정되기 때문.


[공개 제외: 인증·접속 관련 내용]
# 3-2. Sticky Bit 설정
[공개 제외: 인증·접속 관련 내용]

chmod 1777 /shared

# 1 = Sticky Bit
# 7 = 소유자 rwx
# 7 = 그룹 rwx
# 7 = 기타 rwx
#
# 결과:
# drwxrwxrwt
#          |
#          t = Sticky Bit + 기타 사용자 x 권한 있음


# [적용 결과]
#
# user1 → user1.txt 생성
# user2 → user2.txt 생성
#
# user1은 자신의 파일 삭제 가능
# user2는 자신의 파일 삭제 가능
#
# user1이 user2.txt 삭제 → 일반적으로 불가능
# user2가 user1.txt 삭제 → 일반적으로 불가능
#
# 파일 소유자, 디렉터리 소유자,
# 적절한 관리자 권한이 있는 사용자는 삭제 가능
#
# ※ Sticky Bit는 삭제와 이름 변경을 제한함.
#    파일 내용의 읽기나 수정을 제한하는 기능은 아님.


# [실제 사용 예시]
#
# /tmp 디렉터리
#
# 여러 사용자가 임시 파일을 생성할 수 있지만
# 다른 사용자의 파일을 마음대로 삭제하지 못하도록 설정

ls -ld /tmp

# 일반적인 결과:
# drwxrwxrwt


# [대문자 T와 소문자 t]

# t = Sticky Bit 설정 + 기타 사용자 x 권한 있음
# T = Sticky Bit 설정 + 기타 사용자 x 권한 없음

chmod 1777 /shared
# drwxrwxrwt

chmod 1776 /shared
# drwxrw-rwT


[공개 제외: 인증·접속 관련 내용]
# [4] 특수 권한을 동시에 적용하는 방법
[공개 제외: 인증·접속 관련 내용]

# 특수 권한은 숫자를 조합하여 설정할 수 있음.
#
# 1 = Sticky Bit
# 2 = SGID
# 3 = SGID + Sticky Bit
# 4 = SUID
# 5 = SUID + Sticky Bit
# 6 = SUID + SGID
# 7 = SUID + SGID + Sticky Bit


# 예시:
# SGID + Sticky Bit 동시 적용

chown root:developers /shared
chmod 3770 /shared

# 3 = SGID(2) + Sticky Bit(1)
# 7 = 소유자 rwx
# 7 = 그룹 rwx
# 0 = 기타 권한 없음
#
# 결과:
# drwxrws--T
#
# SGID:
# 새 파일과 디렉터리가 developers 그룹을 상속
#
# Sticky Bit:
# 다른 사용자가 소유한 파일 삭제·이름 변경 제한
#
# developers 그룹 사용자만 일반적인 접근 가능
#
# 기타 사용자는 x 권한이 없으므로
# Sticky Bit가 대문자 T로 표시됨.


[공개 제외: 인증·접속 관련 내용]
# [5] UMASK (User File Creation Mask)
[공개 제외: 인증·접속 관련 내용]

# 역할:
# 새 파일이나 디렉터리를 생성할 때
# 기본적으로 부여될 권한을 제한하는 설정값
#
# chmod = 이미 생성된 파일의 권한 변경
# umask = 앞으로 생성할 파일의 기본 권한 제한


[공개 제외: 인증·접속 관련 내용]
# 5-1. 파일과 디렉터리의 기본 생성 권한
[공개 제외: 인증·접속 관련 내용]

# 일반적인 기본 생성 기준:
#
# 일반 파일 : 666 = rw-rw-rw-
# 디렉터리  : 777 = rwxrwxrwx
#
# 일반 파일은 기본적으로 실행(x) 권한 없이 생성됨.
#
# UMASK는 기본 권한에서 특정 권한 비트를 제거함.


[공개 제외: 인증·접속 관련 내용]
# 5-2. UMASK 022
[공개 제외: 인증·접속 관련 내용]

umask 022

# 0 = 소유자 권한 제한 없음
# 2 = 그룹 쓰기(w) 권한 제거
# 2 = 기타 쓰기(w) 권한 제거
#
# 결과:
#
# 일반 파일 : 644 = rw-r--r--
# 디렉터리  : 755 = rwxr-xr-x

# 파일 생성
touch test.txt

# 디렉터리 생성
mkdir testdir

# 확인
ls -l test.txt
ls -ld testdir


[공개 제외: 인증·접속 관련 내용]
# 5-3. UMASK 077
[공개 제외: 인증·접속 관련 내용]

umask 077

# 0 = 소유자 권한 제한 없음
# 7 = 그룹의 모든 권한 제거
# 7 = 기타 사용자의 모든 권한 제거
#
# 결과:
#
# 일반 파일 : 600 = rw-------
# 디렉터리  : 700 = rwx------
#
# 소유자만 접근하도록 새 파일을 만들 때 유용함.


[공개 제외: 인증·접속 관련 내용]
# 5-4. UMASK 값 비교
[공개 제외: 인증·접속 관련 내용]

# UMASK      일반 파일       디렉터리
# ----------------------------------------
# 000        666 (rw-rw-rw-) 777 (rwxrwxrwx)
# 022        644 (rw-r--r--) 755 (rwxr-xr-x)
# 027        640 (rw-r-----) 750 (rwxr-x---)
# 077        600 (rw-------) 700 (rwx------)


[공개 제외: 인증·접속 관련 내용]
# 5-5. 현재 UMASK 확인
[공개 제외: 인증·접속 관련 내용]

# 현재 설정값 확인
umask

# 기호 형식으로 확인
umask -S

# 주의:
# umask 명령어 변경은 일반적으로 현재 셸과
# 해당 셸에서 실행한 자식 프로세스에 적용됨.
#
# 시스템의 로그인 설정이나 사용자 설정 파일에 따라
# 새로운 로그인 시 값이 다시 변경될 수 있음.
#
# 실제 생성 권한은 프로그램의 생성 모드와
# 기본 ACL 등의 영향도 받을 수 있음.


[공개 제외: 인증·접속 관련 내용]
# [6] 최종 핵심 비교
[공개 제외: 인증·접속 관련 내용]

# SUID (4000)
# → 실행 파일에서 소유자 권한으로 프로그램 실행
#
# SGID (2000)
# → 실행 파일: 소유 그룹 권한으로 프로그램 실행
# → 디렉터리 : 새로운 파일/폴더의 그룹 상속
#
# Sticky Bit (1000)
# → 공용 디렉터리에서 다른 사람 파일 삭제·이름 변경 제한
#
# UMASK
# → 새 파일/디렉터리 생성 시 기본 권한 제한


# [자주 나오는 chmod 예시]
#
# chmod 4755 program
# → SUID + 소유자 rwx, 그룹/기타 r-x
#
# chmod 2755 program
# → SGID + 소유자 rwx, 그룹/기타 r-x
#
# chmod 2770 /project
# → SGID + 소유자/그룹 rwx, 기타 접근 금지
#
# chmod 1777 /shared
# → Sticky Bit + 모든 사용자 rwx
#
# chmod 3770 /shared
# → SGID + Sticky Bit + 소유자/그룹 rwx
#
# umask 022
# → 새 파일 644, 디렉터리 755
#
# umask 077
# → 새 파일 600, 디렉터리 700


[공개 제외: 인증·접속 관련 내용]
# [7] 시험 암기용 한 줄 요약
[공개 제외: 인증·접속 관련 내용]

# 4000 = SUID       = 파일 소유자 권한으로 실행
# 2000 = SGID       = 파일은 그룹 권한 실행 / 폴더는 그룹 상속
# 1000 = Sticky Bit = 공용 폴더에서 타인 파일 삭제 제한
# UMASK             = 새 파일·폴더의 기본 권한 제한
#
# chmod = 이미 존재하는 파일의 권한 변경
# umask = 앞으로 만들어질 파일의 권한 제한
#
[공개 제외: 인증·접속 관련 내용]
```

# UMASK를 써야 하는 이유 ?

```bash
[공개 제외: 인증·접속 관련 내용]
# UMASK를 사용하는 이유
[공개 제외: 인증·접속 관련 내용]

# 1. 파일/디렉터리 생성 시 기본 권한을 자동으로 제한
# 2. 다른 사용자의 불필요한 접근 방지
# 3. 매번 chmod를 실행할 필요가 없음
# 4. 사용자 및 서버의 기본 보안 정책 설정

# UMASK 022
umask 022
# 새 파일     = 644 (rw-r--r--)
# 새 디렉터리 = 755 (rwxr-xr-x)

# UMASK 077
umask 077
# 새 파일     = 600 (rw-------)
# 새 디렉터리 = 700 (rwx------)

# UMASK 002
umask 002
# 새 파일     = 664 (rw-rw-r--)
# 새 디렉터리 = 775 (rwxrwxr-x)

# chmod = 기존 파일의 권한 변경
# umask = 앞으로 생성되는 파일의 기본 권한 제한
#
# ※ 일반적인 생성 방식이며 프로그램 설정이나
#    기본 ACL에 따라 실제 권한은 달라질 수 있음
[공개 제외: 인증·접속 관련 내용]
```


</details>


</details>


<details markdown="1">
<summary>6 장 Security \[IAM\]</summary>


6 장 Security [IAM] (원본 하위 자료)

system(server) → firewall(iptables, firewall-cmd)
IAM → 계정보안  = 인증(ID/Pass) + 인가(chmod,setfacl)
[공개 제외: 인증·접속 관련 내용]
컨테이너 보안 (쿠버 + 도커)
————————————————————
클라우드 보안(전역 보안)

[공개 제외: 인증·접속 관련 내용]

\[원본 이미지: 원본 페이지에서 확인\]

ㄴ

## 1. 사용자 계정 관리 개념

| 구분 | 설명 |
| --- | --- |
| 사용자 관리 | Linux는 다중 사용자 시스템으로 여러 사용자를 구분하고 관리 |
| 사용자 계정 | 사용자가 Linux 시스템에 접근할 수 있는 식별 수단 |
| 접근 권한 | 사용자마다 파일, 디렉터리, 시스템 자원에 대한 접근 권한을 설정 |
| 사용자 관리 목적 | 보안 강화, 자원 관리, 사용자별 권한 통제 |
[공개 제외: 인증·접속 관련 내용]
[공개 제외: 인증·접속 관련 내용]

## 

[공개 제외: 인증·접속 관련 내용]

사용자 계정 정보는 콜론(<code>:</code>)으로 구분되며, 총 7개 필드로 구성됩니다.

예시: <code>root:x:0:0:root:/root:/bin/bash</code>

| 번호 | ① | ② | ③ | ④ | ⑤ | ⑥ | ⑦ |
| --- | --- | --- | --- | --- | --- | --- | --- |
[공개 제외: 인증·접속 관련 내용]
| 값 | <code>root</code> | <code>x</code> | <code>0</code> | <code>0</code> | <code>root</code> | <code>/root</code> | <code>/bin/bash</code> |
[공개 제외: 인증·접속 관련 내용]

### 핵심 정리

| 항목 | 설명 |
| --- | --- |
[공개 제외: 인증·접속 관련 내용]
[공개 제외: 인증·접속 관련 내용]
| UID | 사용자 식별 번호, root는 <code>0</code> |
| GID | 사용자가 속한 기본 그룹의 번호 |
| <code>/root</code> | root 계정의 홈 디렉터리 |
| <code>/bin/bash</code> | 로그인 시 실행되는 Bash 셸 |

## 3. UID 번호 구분

| UID 범위 | 사용자 유형 | 설명 |
| --- | --- | --- |
| <code>0</code> | root | 시스템 최고 관리자 |
| <code>1~999</code> | 시스템 계정 | 서비스 및 데몬 실행에 주로 사용 |
| <code>1000~</code> | 일반 사용자 | 일반 사용자 계정에 주로 할당 |

## 4. 실습 명령어

| 명령어 | 설명 |
| --- | --- |
[공개 제외: 인증·접속 관련 내용]
[공개 제외: 인증·접속 관련 내용]
[공개 제외: 인증·접속 관련 내용]
| <code>id user1</code> | user1의 UID, GID, 그룹 확인 |
| <code>whoami</code> | 현재 사용자 이름 확인 |
| <code>useradd user1</code> | 새로운 사용자 생성 |
[공개 제외: 인증·접속 관련 내용]
[공개 제외: 인증·접속 관련 내용]

## 5. 핵심 암기 포인트

| 질문 | 핵심 정답 |
| --- | --- |
[공개 제외: 인증·접속 관련 내용]
[공개 제외: 인증·접속 관련 내용]
| UID란? | 사용자를 구분하는 번호 |
| GID란? | 기본 그룹을 구분하는 번호 |
| root의 UID는? | <code>0</code> |
| 일반 사용자 UID는? | 보통 <code>1000</code>부터 |
| <code>/bin/bash</code>란? | 사용자 명령어를 해석하고 실행하는 셸 |
[공개 제외: 인증·접속 관련 내용]

기본권한인 파일들을 수정하면 권한문제가 생길수도 있어서 
systemctl status audit → 누가 접근했는지 볼수 있다.

# Linux Audit란?

- \*Audit(감사)\*\*는 리눅스 시스템에서 누가, 언제, 어떤 파일이나 시스템 자원에 접근하고 어떤 작업을 했는지 기록하는 보안 기능이야

\[원본 이미지: 원본 페이지에서 확인\]

## 2. Audit 관련 명령어

| 명령어 | 역할 |
| --- | --- |
| <code>auditd</code> | 감사 이벤트를 로그 파일에 저장하는 데몬 |
| <code>auditctl</code> | 커널 감사 규칙 등록, 삭제 및 조회 |
| <code>ausearch</code> | 감사 로그에서 특정 사건 검색 |
| <code>aureport</code> | 감사 로그 통계 및 보고서 출력 |
| <code>augenrules</code> | 영구 규칙 파일들을 합쳐 커널에 적용 |

사용자와 관련된 파일과 디렉터리

[공개 제외: 인증·접속 관련 내용]
[공개 제외: 인증·접속 관련 내용]
3. /etc/login.defs
4. /etc/group
5. etc/default/useradd

---

<p>
  6\) /etc/skel
</p>

실제는 루트로 작업 안한다 사용자계정으로 생성후 권한을 준다 sudo를 쓰려면 또 그에맞는 권한을 줘야 한다


</details>



보관 · Network & Security (원본 하위 자료)

Cloud & DevOps Portfolio | 더비즈온 8기 (원본 하위 자료)

---

[과목 목차로 돌아가기](/library/linux/)
