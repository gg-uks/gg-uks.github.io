---
layout: page
title: "Linux 서버 운영과 셸 스크립트"
permalink: /library/notes/3fea36097999809e87d0c542eb806532/
render_with_liquid: false
toc: true
library_group: linux
library_order: 7
library_archive: false
library_empty: false
library_summary: "noclobber, chattr, alias, 방화벽 자동화"
---

[← 기술 서재](/library/) · [과목 목차](/library/linux/)

noclobber, chattr, alias, 방화벽 자동화.

## 핵심 정리

- set -o noclobber는 현재 셸의 덮어쓰기 방지, chattr +i는 파일 자체의 변경 제한이다.
- 시스템·사용자·세션 설정 범위를 구분한다.
- read, if, 종료 코드와 포트 검증을 조합해 방화벽 스크립트를 작성했다.

## 세부 필기와 실습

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

## 서비스 이름 입력
echo 'input service(daemon): '
read service_name

## 입력한 서비스 상태 확인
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

## 서비스 이름 입력
echo 'input service: '
read serv

## 포트 번호 입력
echo 'input port: '
read port

## 프로토콜 입력
echo 'input protocol[tcp|udp]: '
read protocol

## 서비스 허용
firewall-cmd --permanent --zone=public --add-service="$serv"

## 포트 허용
firewall-cmd --permanent --zone=public --add-port="$port/$protocol"

## 방화벽 설정 적용
firewall-cmd --reload

## 현재 방화벽 상태 확인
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

## 서비스 이름 입력
echo 'input service: '
read serv

## 포트 번호 입력
echo 'input port: '
read port

## 프로토콜 입력
echo 'input protocol[tcp|udp]: '
read protocol

## 서비스 허용 규칙 제거
firewall-cmd --permanent --zone=public --remove-service="$serv"

## 포트 허용 규칙 제거
firewall-cmd --permanent --zone=public --remove-port="$port/$protocol"

## 방화벽 설정 적용
firewall-cmd --reload

## 현재 방화벽 상태 확인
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

## 서비스 이름 입력
echo 'input service: '
read -r serv

## 포트 번호 입력
echo 'input port: '
read -r port

## 프로토콜 입력
echo 'input protocol[tcp|udp]: '
read -r protocol

## tcp 또는 udp인지 확인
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

## 현재 INPUT 체인 규칙 확인
iptables -L INPUT -n -v --line-numbers
```

### ③ 실행 방법

```bash
chmod 744 fw_iptables_enable.sh
## 스크립트에 실행 권한 부여

./fw_iptables_enable.sh
## 스크립트 실행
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

## 프로토콜 및 포트 번호 확인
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

## 현재 방화벽 규칙 확인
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



사용자 환경 파일 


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

---

[과목 목차로 돌아가기](/library/linux/)
