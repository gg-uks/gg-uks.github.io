---
layout: page
title: "보안"
permalink: /library/linux-network/security/
toc: true
render_with_liquid: false
---

[← Linux & Network 목차](/library/linux-network/) · [기술 서재](/library/)

> Notion 원본 필기. LAB-IP는 실제 실습 주소를 가린 표기입니다. 인증정보 및 첨부 이미지 일부를 제외했습니다. 원문 실습 명령은 실행 전 환경을 확인하세요.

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

# ============================================================
# 리눅스 사용자(User), 그룹(Group), 파일 권한(Permission) 정리
# ============================================================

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
cat /etc/passwd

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
# [인증 정보 또는 민감한 값 포함 가능성이 있는 줄 생략]
# groupadd : 그룹 생성
# usermod  : 사용자 계정 및 그룹 정보 변경
# whoami   : 현재 사용자 확인
# id       : UID, GID, 그룹 확인
# chown    : 파일 소유자 변경
# chgrp    : 파일 소유 그룹 변경
# chmod    : 파일 접근 권한 변경
# ls -l    : 파일 권한, 소유자, 그룹 확인
#
# ============================================================
# 최종 핵심 정리
# ============================================================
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
# ============================================================
```



# UMASK

```bash
# ====================================================
# UMASK (User File Creation Mask)
# 새 파일과 디렉터리를 생성할 때 권한을 제한하는 값
# ====================================================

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
# ====================================================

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



실습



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




-- 파일 download 후 설치(compile) 작업 ---------------------------------------------------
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

 
==============================================================
Compile version : 
./configure(소스파일추출) >> make(소스파일을 *.c) >> make install(실행)
==============================================================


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



SUID,SGID,스티키비트 정리본



```bash
# ============================================================
# 리눅스 특수 권한(SUID / SGID / Sticky Bit) 및 UMASK 정리
# ============================================================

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


# ============================================================
# [1] SUID (Set User ID) = 4000
# ============================================================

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


# ============================================================
# [2] SGID (Set Group ID) = 2000
# ============================================================

# SGID는 파일과 디렉터리에서 역할이 다름.


# ------------------------------------------------------------
# 2-1. 파일에 SGID 설정
# ------------------------------------------------------------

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


# ------------------------------------------------------------
# 2-2. 디렉터리에 SGID 설정
# ------------------------------------------------------------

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


# ============================================================
# [3] Sticky Bit = 1000
# ============================================================

# 역할:
# 여러 사용자가 함께 사용하는 공용 디렉터리에서
# 다른 사용자가 소유한 파일을 마음대로
# 삭제하거나 이름을 변경하지 못하도록 제한함.
#
# 주로 디렉터리에 사용함.


# ------------------------------------------------------------
# 3-1. Sticky Bit가 없는 경우
# ------------------------------------------------------------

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


# ------------------------------------------------------------
# 3-2. Sticky Bit 설정
# ------------------------------------------------------------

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


# ============================================================
# [4] 특수 권한을 동시에 적용하는 방법
# ============================================================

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


# ============================================================
# [5] UMASK (User File Creation Mask)
# ============================================================

# 역할:
# 새 파일이나 디렉터리를 생성할 때
# 기본적으로 부여될 권한을 제한하는 설정값
#
# chmod = 이미 생성된 파일의 권한 변경
# umask = 앞으로 생성할 파일의 기본 권한 제한


# ------------------------------------------------------------
# 5-1. 파일과 디렉터리의 기본 생성 권한
# ------------------------------------------------------------

# 일반적인 기본 생성 기준:
#
# 일반 파일 : 666 = rw-rw-rw-
# 디렉터리  : 777 = rwxrwxrwx
#
# 일반 파일은 기본적으로 실행(x) 권한 없이 생성됨.
#
# UMASK는 기본 권한에서 특정 권한 비트를 제거함.


# ------------------------------------------------------------
# 5-2. UMASK 022
# ------------------------------------------------------------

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


# ------------------------------------------------------------
# 5-3. UMASK 077
# ------------------------------------------------------------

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


# ------------------------------------------------------------
# 5-4. UMASK 값 비교
# ------------------------------------------------------------

# UMASK      일반 파일       디렉터리
# ----------------------------------------
# 000        666 (rw-rw-rw-) 777 (rwxrwxrwx)
# 022        644 (rw-r--r--) 755 (rwxr-xr-x)
# 027        640 (rw-r-----) 750 (rwxr-x---)
# 077        600 (rw-------) 700 (rwx------)


# ------------------------------------------------------------
# 5-5. 현재 UMASK 확인
# ------------------------------------------------------------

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


# ============================================================
# [6] 최종 핵심 비교
# ============================================================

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


# ============================================================
# [7] 시험 암기용 한 줄 요약
# ============================================================

# 4000 = SUID       = 파일 소유자 권한으로 실행
# 2000 = SGID       = 파일은 그룹 권한 실행 / 폴더는 그룹 상속
# 1000 = Sticky Bit = 공용 폴더에서 타인 파일 삭제 제한
# UMASK             = 새 파일·폴더의 기본 권한 제한
#
# chmod = 이미 존재하는 파일의 권한 변경
# umask = 앞으로 만들어질 파일의 권한 제한
#
# ============================================================
```

# UMASK를 써야 하는 이유 ?

```bash
# ==================================================
# UMASK를 사용하는 이유
# ==================================================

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
# ==================================================
```
