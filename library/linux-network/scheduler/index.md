---
layout: page
title: "스케줄러"
permalink: /library/linux-network/scheduler/
toc: true
render_with_liquid: false
---

[← Linux & Network 목차](/library/linux-network/) · [기술 서재](/library/)

> Notion 원본 필기. LAB-IP는 실제 실습 주소를 가린 표기입니다. 인증정보 및 첨부 이미지 일부를 제외했습니다. 원문 실습 명령은 실행 전 환경을 확인하세요.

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
==============================================================================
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
===============================================================================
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
==============================================================================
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
# [인증 정보 또는 민감한 값 포함 가능성이 있는 줄 생략]
chrony-sync.sh                                100% 1011     2.7MB/s   00:00
[root@server1 bin]# scp chrony-sync.sh server3:/root/bin
# [인증 정보 또는 민감한 값 포함 가능성이 있는 줄 생략]
chrony-sync.sh                                100% 1011     2.5MB/s   00:00
[root@server1 bin]#

코드에대한 설명

```

## crontab

## Crontab 기본 형식 (가로 정리)

| 분 (Minute) | 시 (Hour) | 일 (Day) | 월 (Month) | 요일 (Week) | 명령어 |
| --- | --- | --- | --- | --- | --- |
| `0~59` | `0~23` | `1~31` | `1~12` | `0~7` | 실행할 명령어 |
| `*` | `*` | `*` | `*` | `*` | `command` |
| 분 설정 | 시간 설정 | 날짜 설정 | 월 설정 | 요일 설정 | 실행 작업 |

요일: `0,7=일` / `1=월` / `2=화` / `3=수` / `4=목` / `5=금` / `6=토`

## Crontab 실행 예시

| 분 | 시 | 일 | 월 | 요일 | 실행 시간 |
| --- | --- | --- | --- | --- | --- |
| `*` | `*` | `*` | `*` | `*` | 매분 |
| `*/5` | `*` | `*` | `*` | `*` | 5분마다 |
| `0` | `*` | `*` | `*` | `*` | 매시간 정각 |
| `0` | `9` | `*` | `*` | `*` | 매일 오전 9시 |
| `30` | `9` | `*` | `*` | `1-5` | 평일 오전 9시 30분 |
| `0` | `0` | `1` | `*` | `*` | 매월 1일 자정 |
| `0` | `0` | `*` | `*` | `0` | 매주 일요일 자정 |





> [원본 첨부 이미지 — 공개 검토 전]



### HotSpot 현상이란?

HotSpot(핫스팟) 현상은 특정 디스크나 저장 영역에 I/O 요청이 집중되어 성능이 저하되는 현상쉽게 말하면 특정 디스크에 읽기(Read)와 쓰기(Write) 작업이 몰려서 병목현상이 발생하는 것

### 3. /var/log와 HotSpot의 관계

리눅스의 `/var/log` 디렉터리에는 시스템과 서비스에서 발생하는 로그가 저장돼.

| 로그 파일/디렉터리 | 역할 |
| --- | --- |
| `/var/log/messages` | 시스템 메시지 기록 |
| `/var/log/secure` | SSH 로그인 및 인증 기록 |
| `/var/log/cron` | Crontab 실행 기록 |
| `/var/log/maillog` | 메일 서비스 기록 |
| `/var/log/audit/` | 보안 감사 로그 |

예를 들어 서버에서 오류가 반복적으로 발생하면:

1. 오류가 계속 발생함
2. `/var/log`에 로그가 지속적으로 기록됨
3. 디스크 쓰기 I/O가 증가함
4. 디스크 처리 한계를 초과하면 I/O 대기가 증가함
5. 서버 성능이 저하될 수 있음

주의: 로그 파일이 많이 쌓여 디스크 공간이 부족해지는 현상과, I/O 요청이 집중되어 느려지는 HotSpot 현상은 서로 다른 문제야. 두 문제가 동시에 발생할 수도 있어.

### 4. 리눅스 확인 명령어

| 명령어 | 설명 |
| --- | --- |
| `iostat -x 2 5` | 디스크 I/O 사용량 및 대기시간 확인 |
| `df -h` | 디스크 전체 사용률 확인 |
| `du -sh /var/log` | 로그 디렉터리 용량 확인 |
| `du -ah /var/log \| sort -rh \| head` | 용량이 큰 로그 파일 확인 |
| `journalctl --disk-usage` | systemd 저널 로그 사용량 확인 |

### 5. 해결 방법

| 방법 | 설명 |
| --- | --- |
| `logrotate` | 오래된 로그를 순환·압축·삭제하여 용량 관리 |
| 로그 레벨 조정 | 불필요한 로그 기록 감소 |
| 디스크 분리 | 로그와 주요 데이터의 I/O 부하 분산 |
| I/O 모니터링 | `iostat`으로 병목 확인 |
| 저장장치 성능 개선 | 디스크 처리 성능 향상 |

<h3>
핵심 요약 
</h3>



HotSpot 현상

특정 디스크에 I/O(Read/Write) 요청이 집중되어 병목현상이 발생하고 서버 성능이 저하되는 현상.

리눅스에서는 `/var/log`에 로그가 과도하게 기록될 경우 디스크 쓰기 I/O가 증가할 수 있다.

- I/O 집중 → 요청 처리 지연 → 서버 성능 저하
- 로그 누적 → 디스크 용량 부족 가능
- 확인: `iostat`, `df`, `du`
- 관리: `logrotate`, 로그 레벨 조정, 디스크 부하 분산

핵심: 디스크 용량이 꽉 차는 것과 HotSpot으로 I/O 성능이 저하되는 것은 구분해야 한다.



# SSH\_Key 생성



> [원본 첨부 이미지 — 공개 검토 전]



```bash
# [인증 정보 또는 민감한 값 포함 가능성이 있는 줄 생략]

[root@server1 ~]# cd .ssh/
[root@server1 .ssh]# /usr/bin/ssh-keygen -t rsa
Generating public/private rsa key pair.
Enter file in which to save the key (/root/.ssh/id_rsa): ★엔터★
# [인증 정보 또는 민감한 값 포함 가능성이 있는 줄 생략]
# [인증 정보 또는 민감한 값 포함 가능성이 있는 줄 생략]
Your identification has been saved in /root/.ssh/id_rsa.
Your public key has been saved in /root/.ssh/id_rsa.pub.
The key fingerprint is:
# [인증 정보 또는 민감한 값 포함 가능성이 있는 줄 생략]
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
The authenticity of host 'server1 (LAB-IP-56-101)' can't be established.
# [인증 정보 또는 민감한 값 포함 가능성이 있는 줄 생략]
ECDSA key fingerprint is MD5:53:42:f3:a0:bb:35:eb:ea:75:b5:a4:c2:f6:e7:aa:18.
Are you sure you want to continue connecting (yes/no)? yes
Warning: Permanently added 'server1,LAB-IP-56-101' (ECDSA) to the list of known hosts.
# [인증 정보 또는 민감한 값 포함 가능성이 있는 줄 생략]
[root@server1 .ssh]#

------ server 2----------------------------------------------------------------
[root@server2 ~]# /usr/bin/ssh-keygen -t rsa
[root@server2 ~]# ssh server2 cat /root/.ssh/id_rsa.pub >> authorized_keys

------ server 3----------------------------------------------------------------
[root@server3 ~]# /usr/bin/ssh-keygen -t rsa
[root@server3 ~]# ssh server3 cat /root/.ssh/id_rsa.pub >> authorized_keys

------ server 4----------------------------------------------------------------
[root@server4 ~]# /usr/bin/ssh-keygen -t rsa
[root@server4 ~]# ssh server4 cat /root/.ssh/id_rsa.pub >> authorized_keys






-- 확인 --
[root@server1 .ssh]# scp authorized_keys server2:/root/.ssh/
# [인증 정보 또는 민감한 값 포함 가능성이 있는 줄 생략]
authorized_keys                                                   100% 1012     1.1MB/s   00:00

# [인증 정보 또는 민감한 값 포함 가능성이 있는 줄 생략]
[root@server1 LABs]# scp [아무파일이나..] server2:/BACKUP
[아무파일이나..]                                         100%  115KB  16.4MB/s   00:00

[root@server1 LABs]# ssh server2
[root@server2 ~]# 
```
