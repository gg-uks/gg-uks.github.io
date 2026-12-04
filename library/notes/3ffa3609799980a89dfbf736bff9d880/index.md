---
layout: page
title: "파일 관리와 서버 운영 명령어"
permalink: /library/notes/3ffa3609799980a89dfbf736bff9d880/
render_with_liquid: false
toc: true
library_group: linux
library_order: 8
library_archive: false
library_empty: false
library_summary: "디스크 I/O, inode, 링크, grep·find, 백업"
---

[← 기술 서재](/library/) · [과목 목차](/library/linux/)

디스크 I/O, inode, 링크, grep·find, 백업.

## 핵심 정리

- Disk Full은 df와 du, 성능 저하는 top·ss 등으로 원인을 좁힌다.
- IOPS는 작업 수, MB/s는 처리량, Latency는 응답 시간이다.
- inode와 하드·심볼릭 링크, grep·find, cp·scp의 용도를 구분한다. 운영 파일 삭제나 강제 종료는 원인 확인 후 판단한다.

## 세부 필기와 실습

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


## 디스크

디스크를 포맷하는 이유는 파일 시스템을 생성하여 데이터를 체계적으로 저장하고 관리하기 위해서야.

## 1. 디스크를 포맷하는 이유

- 파일 시스템 종류: `ext4`, `XFS`, `NTFS` 등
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

## 바이너리 파일과  텍스트파일

바이너리는 명령어가 실행되서 저장되는 파일 왜 바이너리파일로 하냐면 텍스트 보다 가볍기 때문이다.

텍스트 파일은 VI 편집기로 언제든지 수정이 가능함
파일 이동할때 는 각파일의 아이노드: 주소를 보고 이동한다 


## 링크파일 (hard / soft link)

## 장치 파일 (/dev)

---

<h1>
디렉터리 계층 구조  
</h1>


/ → root
.. → 상위 디렉터리

현재 경로를 기준으로 이동하는 방식 -?  상대경로 
무조건  /로부터 출발  -? 절대경로 


자주 들어가는 파일위치
>> home → 사용자 홈 디렉터리가 생성되는 디렉터리 
>> root  → root계정의 홈 디렉터리
>> sys  →Linux 커널과 관련된 파일이 있는 디렉터리 
>> usr  → 기본 실행 파일과 라이브러리 파일, 헤더 파일등  많은 파일이 있다. 참고로 usr은 Unix System Resource의 약자 
>> boot → 부팅에 필요한 커널 파일을 가지고 있다.
>> etc → Linux 설정을 위한 각종 파일을 가지고 있다.
>> proc → 프로세스 정보 등 커널 관련 정보가 저장되는 디렉터리이다.
>> var → 시스템 운영 중에 발생하는 데이터나 로그 등이 저장되는 디렉터리이다.

## ls


ls —help
man ls   → q로 종료 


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



mkdir test1 test2 test3   → 이렇게 한칸뛰고 여러개 한번에 만들수 있다 
예를 들어 한번에 10개 파일에 백업파일을 만드려고 한다 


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

## 파일링크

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

## 하드링크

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

## grep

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

## find 명령어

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

## 퀴즈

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

## \$PATH → 절대경로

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


## 오라클 설정방법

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

## 권한-chmod 777

```bash
directory 의 기본 권한은 755 = 777 -022(umask)
file 의 기본 권한은 644 = 666 -022(umask)

umask 를 조절할수가 있다 umask 가 올라갈수록 보안이 올라간다
```

## IP계산방법 - 2진수

```bash
192.0.2.101 -> IP 계산 방법이 2진수로 처리
-> CIDR 계산법
100이라는 10진수가 있다
```

---

[과목 목차로 돌아가기](/library/linux/)
