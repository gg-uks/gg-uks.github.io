---
layout: page
title: "Docker 2일차 상세 학습 노트"
permalink: /library/notes/42aa3609799981bca0a6d895d1c68572/
render_with_liquid: false
toc: true
library_group: docker
library_order: 3
library_archive: false
library_empty: false
---

[← 기술 서재](/library/) · [과목 목차](/library/docker/)

> Notion 원본 학습 필기. 공개용으로 접속 정보·개인정보를 가렸으며 첨부 이미지와 파일은 이전하지 않았습니다. 실습 당시 기록이므로 운영 환경에 적용하기 전에 검토가 필요합니다.

## 강의 필기

### 1. Image (이미지)

애플리케이션 실행에 필요한 파일과 실행 환경을 패키징한 템플릿이다.

| 핵심 용어 | 개념 | 역할 및 특징 |
| --- | --- | --- |
| Immutable (불변성) | 이미지 자체를 직접 변경하지 않는 특성 | 변경 시 새로운 이미지를 생성한다. |
| Read Only | 읽기 전용 | 이미지 레이어를 보호한다. |
| Packaging | 실행에 필요한 요소를 묶는 작업 | 실행 환경을 일관되게 구성한다. |
| Layer | 이미지를 구성하는 계층 | 여러 레이어를 조합하여 이미지를 구성한다. |

<b>이미지 종류 및 표준</b>

| 종류 | 규격·형식 | 용도 |
| --- | --- | --- |
| Container Image | OCI (Open Container Initiative) | 컨테이너 실행 환경 |
| VM Image | OVF / OVA | 가상 머신 패키징 및 배포 |
| Cloud Image | AMI (Amazon Machine Image) | AWS EC2 인스턴스 생성 |

보충: OVF는 Open Virtualization Format이며, OVA는 OVF 관련 파일을 묶은 아카이브이다. 컨테이너 생성 시에는 읽기 전용 이미지 위에 쓰기 가능한 레이어가 추가된다.



> 원본 이미지·첨부자료 위치 (파일 미이전)



### 2. Docker 기본 작업 순서

| 순서 | 명령어 | 역할 |
| --- | --- | --- |
| 1 | <code>docker login</code> | 이미지 저장소에 로그인 |
| 2 | <code>docker pull nginx</code> | Nginx 이미지 다운로드 |
| 3 | <code>docker images</code> | 로컬 이미지 목록 확인 |
| 4 | <code>docker run -d --name web nginx</code> | 이미지로 컨테이너 생성 및 실행 |
| 5 | <code>docker ps</code> | 실행 중인 컨테이너 확인 |

보충: 공개 이미지는 로그인 없이 내려받을 수 있으며, 로컬에 이미지가 없다면 기본적으로 docker run 과정에서 다운로드한다.



> 원본 이미지·첨부자료 위치 (파일 미이전)


### 3. Container 실행 원리

Docker CLI에서 명령어를 입력하면 Docker Engine과 런타임을 거쳐 Linux 커널에서 컨테이너 프로세스가 실행된다.

```txt
Docker CLI (docker run)
          ↓
dockerd (Docker 데몬)
          ↓
containerd (컨테이너 관리)
          ↓
runc (컨테이너 실행)
          ↓
Host OS — Linux Kernel
  ├─ Namespace : 격리
  ├─ cgroups   : 자원 제어
  └─ Root FS   : 파일시스템 분리
```

※ 이해를 위한 간략한 흐름이며 containerd-shim 등 중간 구성 요소는 생략했다.

<b>Docker 구성 요소</b>

| 용어 | 개념 | 역할 |
| --- | --- | --- |
| CLI | 명령어 인터페이스 | 사용자 요청을 Docker API로 전달 |
| dockerd | Docker 데몬 | 이미지·네트워크·볼륨 및 컨테이너 요청 처리 |
| containerd | 컨테이너 런타임 | 컨테이너 수명 주기 관리 |
| runc | 저수준 OCI 런타임 | Linux 커널 기능으로 컨테이너 프로세스 실행 |

<b>Linux 커널 기술</b>

| 용어 | 개념 | 역할 |
| --- | --- | --- |
| Namespace | 시스템 자원의 가시성을 분리 | 프로세스·네트워크 등 격리 |
| cgroups | 프로세스 그룹의 자원 관리 | CPU·메모리 사용량 제한 및 측정 |
| chroot | 프로세스가 보는 루트 경로 변경 | 파일시스템 경로 분리의 기본 개념 |

보충: chroot만으로 완전한 격리가 이루어지는 것은 아니다. 실제 컨테이너는 mount namespace, pivot\_root 등도 활용한다.


핵심: Docker는 별도의 게스트 커널을 실행하는 대신 호스트 Linux 커널을 공유하며 격리된 프로세스를 실행한다.


<p>
아래 사진 설명
</p>



> 원본 이미지·첨부자료 위치 (파일 미이전)



### 사진 설명 — Container 생성 및 결과 전달 과정 (①\~⑦)

사진의 화살표는 docker run 명령이 전달되어 컨테이너가 생성되고, 실행 결과가 다시 전달되는 과정을 나타낸다.

| 순서 | 전달 방향 | 동작 설명 |
| --- | --- | --- |
| ① | CLI → dockerd | 사용자가 docker run 명령을 입력하면 CLI가 Docker 데몬에 API 요청을 전달한다. |
| ② | dockerd → containerd | Docker 데몬이 컨테이너 실행을 요청한다. containerd는 컨테이너의 수명 주기를 관리한다. |
| ③ | containerd → runc | 저수준 런타임을 통해 컨테이너 프로세스 생성 및 실행을 요청한다. |
| ④ | runc → Linux Kernel | 커널 기능을 이용해 격리 환경, 자원 제어, 루트 파일시스템을 구성하고 프로세스를 실행한다. |
| ⑤ | Linux Kernel → runc | 시스템 호출의 결과가 반환된다. 정상적으로 생성 및 실행되었는지 확인한다. |
| ⑥ | runc → containerd | 실행 결과가 런타임 관리 계층으로 전달된다. containerd가 실행 상태와 수명 주기를 관리한다. |
| ⑦ | containerd → dockerd | 컨테이너 실행 결과와 상태가 Docker 데몬에 전달되고, CLI로 응답이 반환된다. |

<b>요청 방향과 결과 반환 방향</b>

```txt
요청: CLI → dockerd → containerd → runc → Kernel
결과: CLI ← dockerd ← containerd ← runc ← Kernel
```

사진에 표시된 Kernel 기능:

| 기술 | 기억할 내용 |
| --- | --- |
| Namespace | 프로세스·네트워크 등의 가시성을 격리한다. |
| cgroups | CPU·메모리 등 자원 사용량을 제어한다. |
| chroot | 프로세스가 바라보는 루트 경로를 변경한다. |
| rootfs (보충) | 컨테이너가 사용하는 루트 파일시스템 자체이다. chroot와 동일한 개념은 아니다. |


docker run은 컨테이너를 생성하고 실행하는 요청이고, docker ps는 Docker 데몬에 실행 중인 컨테이너 목록을 조회하는 별도의 명령이다.


※ ①\~⑦은 강의 사진을 바탕으로 정리한 개념적 흐름이다. 실제 Docker에서는 containerd-shim이 runc 호출 및 실행 상태 관리를 중개하며, runc가 계속 실행되면서 컨테이너를 관리하는 것은 아니다. 파일시스템 격리에는 mount namespace와 pivot\_root 등도 사용된다.


<p>
dockerd 의 역할 
</p>

<ol>
<li>
CLI → 사용자가 던진 모든 명령어를 받아서 처리 
</li>
<li>
SwarmKit
</li>
<li>
Logs → json-file → docker events
</li>
<li>
Storage = Volume → 비휘발성 = 영구저장 : local/cloud/
</li>
<li>
Libnetwork → bridge(local) → swarm(overlay)
</li>
<li>
BuildKit → Dockerfile 을 이용한 image 생성 
</li>
<li>
DXT → Docker Contents Trust → 보안 설정
</li>
<li>
Image 관리 Layer들의 결합 (merge)
</li>
</ol>



> 원본 이미지·첨부자료 위치 (파일 미이전)



[공개 제외: 인증·접속 관련 내용]
Version:    29.10.1
Context:    default
Debug Mode: false
Plugins:
buildx: Docker Buildx (Docker Inc.)
Version:  v0.39.1
Path:     /usr/libexec/docker/cli-plugins/docker-buildx
compose: Docker Compose (Docker Inc.)
Version:  v5.8.1
Path:     /usr/libexec/docker/cli-plugins/docker-compose

Server:
Containers: 0
Running: 0
Paused: 0
Stopped: 0
Images: 1
Server Version: 29.10.1
Storage Driver: overlayfs
driver-type: io.containerd.snapshotter.v1
Logging Driver: json-file
Cgroup Driver: systemd
Cgroup Version: 2
Plugins:
Volume: local
Network: bridge host ipvlan macvlan null overlay
Log: awslogs fluentd gcplogs gelf journald json-file local splunk syslog
CDI spec directories:
/etc/cdi
/var/run/cdi
Swarm: inactive
Runtimes: io.containerd.runc.v2 runc
Default Runtime: runc
Init Binary: docker-init
containerd version: b7a25261e029d68978bbf290df0a62fc819b3c51
runc version: v1.5.3-0-g46365c62
init version: de40ad0
Security Options:
apparmor
Profile: default
seccomp
Profile: builtin
cgroupns
Kernel Version: 7.0.0-44-generic
Operating System: Ubuntu 26.04.1 LTS
OSType: linux
Architecture: x86\_64
CPUs: 4
Total Memory: 3.318GiB
Name: hostos01
ID: 0e9ceeed-0e56-4763-82c9-435e35dd070d
Docker Root Dir: /var/lib/docker
Debug Mode: false
Experimental: false
Insecure Registries:
127.0.0.0/8
::1/128
Live Restore Enabled: false
Firewall Backend: iptables
EnableUserlandProxy: true
UserlandProxyPath: /usr/bin/docker-proxy


```javascript
IMAGE           ID             DISK USAGE   CONTENT SIZE   EXTRA
nginx:1.31.10   a786635fd3c7        243MB         66.8MB
kevin@hostos01:~$ docker run -d --name=myweb1 -p 8001:80 nginx:1.31.10
[공개 제외: 인증·접속 관련 내용]
kevin@hostos01:~$ docker ps
CONTAINER ID   IMAGE           COMMAND                  CREATED         STATUS         PORTS                                     NAMES
8359fbc261fb   nginx:1.31.10   "/docker-entrypoint.…"   5 seconds ago   Up 4 seconds   0.0.0.0:8001->80/tcp, [::]:8001->80/tcp   myweb1
kevin@hostos01:~$

http://192.0.2.101 접속.
1. 우분투 리눅스 접근시도 
2. 8001 open 체크
3. 요청 패킷 전달 -> 도커와 연결됨을 확인
4. Bridge(docker0) -> myweb1 container 연결
5. 192.0.2.101 -> 198.51.100.2  NAT
6. 8001 -> 80 확인  : NAPT
7. sudo iptables -t nat -L -n   -> 확인해보니 진짜 매핑된것을 확인
8. sudo netstat -ntlp | grep 8001   -> 확인해 보니까 PID가 붙고 docker-proxy가 작동중인 것을 확인
9. sudo ps -ef | grep 7427 ->  같은 PID번호로 조회 해보니 도커 프록시가 tcp로  호스트아이피 
전 0.0.0.0 대역인 호스트 8001번 컨테이너 아이피 198.51.100.2 컨테이너 포트 80번을 연결
햊해준다는 것을 확인 할수 있다 

```



> 원본 이미지·첨부자료 위치 (파일 미이전)


> 원본 이미지·첨부자료 위치 (파일 미이전)



#경량의 이미지를 생성해라  alpine 이 붙은걸쓰면 경량유지 가능 근데 안되는것들도 있으니 참고!!
→ MSA


> 원본 이미지·첨부자료 위치 (파일 미이전)



```javascript
위사진을 표현한 코드 형태.

kevin@hostos01:~$ docker images
                                                                                            i Info →   U  In Use
IMAGE           ID             DISK USAGE   CONTENT SIZE   EXTRA
nginx:1.31.10   a786635fd3c7        243MB         66.8MB
ubuntu:18.04    152dc042452c       97.5MB         25.7MB
kevin@hostos01:~$ docker run -it ubuntu:18.04 echo "Hello world~"
Hello world~
kevin@hostos01:~$ docker run -it ubuntu:18.04 /bin/bash
root@2bf83d7ade31:/# cat /etc/lsb-release
DISTRIB_ID=Ubuntu
DISTRIB_RELEASE=18.04
DISTRIB_CODENAME=bionic
DISTRIB_DESCRIPTION="Ubuntu 18.04.6 LTS"
root@2bf83d7ade31:/# ifconfig
bash: ifconfig: command not found
root@2bf83d7ade31:/# apt-get update
Get:1 http://archive.ubuntu.com/ubuntu bionic InRelease [242 kB]
Get:2 http://security.ubuntu.com/ubuntu bionic-security InRelease [102 kB]
Get:3 http://archive.ubuntu.com/ubuntu bionic-updates InRelease [102 kB]
Get:4 http://archive.ubuntu.com/ubuntu bionic-backports InRelease [102 kB]
Get:5 http://security.ubuntu.com/ubuntu bionic-security/universe amd64 Packages [1622 kB]
Get:6 http://archive.ubuntu.com/ubuntu bionic/multiverse amd64 Packages [186 kB]
Get:7 http://archive.ubuntu.com/ubuntu bionic/restricted amd64 Packages [13.5 kB]
Get:8 http://archive.ubuntu.com/ubuntu bionic/universe amd64 Packages [11.3 MB]
Get:9 http://security.ubuntu.com/ubuntu bionic-security/main amd64 Packages [3328 kB]
Get:10 http://security.ubuntu.com/ubuntu bionic-security/restricted amd64 Packages [1658 kB]
Get:11 http://security.ubuntu.com/ubuntu bionic-security/multiverse amd64 Packages [23.5 kB]
Get:12 http://archive.ubuntu.com/ubuntu bionic/main amd64 Packages [1344 kB]
Get:13 http://archive.ubuntu.com/ubuntu bionic-updates/main amd64 Packages [3735 kB]
Get:14 http://archive.ubuntu.com/ubuntu bionic-updates/universe amd64 Packages [2389 kB]
Get:15 http://archive.ubuntu.com/ubuntu bionic-updates/multiverse amd64 Packages [30.5 kB]
Get:16 http://archive.ubuntu.com/ubuntu bionic-updates/restricted amd64 Packages [1697 kB]
Get:17 http://archive.ubuntu.com/ubuntu bionic-backports/main amd64 Packages [63.4 kB]
Get:18 http://archive.ubuntu.com/ubuntu bionic-backports/universe amd64 Packages [20.5 kB]
Fetched 28.0 MB in 2s (15.0 MB/s)
Reading package lists... Done
root@2bf83d7ade31:/# apt-get install net-tools
Reading package lists... Done
Building dependency tree
Reading state information... Done
The following NEW packages will be installed:
  net-tools
0 upgraded, 1 newly installed, 0 to remove and 1 not upgraded.
Need to get 194 kB of archives.
After this operation, 803 kB of additional disk space will be used.
Get:1 http://archive.ubuntu.com/ubuntu bionic/main amd64 net-tools amd64 1.60+git20161116.90da8a0-1ubuntu1 [194 kB]
Fetched 194 kB in 0s (1108 kB/s)
debconf: delaying package configuration, since apt-utils is not installed
Selecting previously unselected package net-tools.
(Reading database ... 4050 files and directories currently installed.)
Preparing to unpack .../net-tools_1.60+git20161116.90da8a0-1ubuntu1_amd64.deb ...
Unpacking net-tools (1.60+git20161116.90da8a0-1ubuntu1) ...
Setting up net-tools (1.60+git20161116.90da8a0-1ubuntu1) ...
root@2bf83d7ade31:/# apt-get -y install iputils-ping
Reading package lists... Done
Building dependency tree
Reading state information... Done
The following additional packages will be installed:
  libcap2 libcap2-bin libidn11 libpam-cap
The following NEW packages will be installed:
  iputils-ping libcap2 libcap2-bin libidn11 libpam-cap
0 upgraded, 5 newly installed, 0 to remove and 1 not upgraded.
Need to get 142 kB of archives.
After this operation, 537 kB of additional disk space will be used.
Get:1 http://archive.ubuntu.com/ubuntu bionic/main amd64 libcap2 amd64 1:2.25-1.2 [13.0 kB]
Get:2 http://archive.ubuntu.com/ubuntu bionic-updates/main amd64 libidn11 amd64 1.33-2.1ubuntu1.2 [46.6 kB]
Get:3 http://archive.ubuntu.com/ubuntu bionic-updates/main amd64 iputils-ping amd64 3:20161105-1ubuntu3 [54.2 kB]
Get:4 http://archive.ubuntu.com/ubuntu bionic/main amd64 libcap2-bin amd64 1:2.25-1.2 [20.6 kB]
Get:5 http://archive.ubuntu.com/ubuntu bionic/main amd64 libpam-cap amd64 1:2.25-1.2 [7268 B]
Fetched 142 kB in 0s (716 kB/s)
debconf: delaying package configuration, since apt-utils is not installed
Selecting previously unselected package libcap2:amd64.
(Reading database ... 4098 files and directories currently installed.)
Preparing to unpack .../libcap2_1%3a2.25-1.2_amd64.deb ...
Unpacking libcap2:amd64 (1:2.25-1.2) ...
Selecting previously unselected package libidn11:amd64.
Preparing to unpack .../libidn11_1.33-2.1ubuntu1.2_amd64.deb ...
Unpacking libidn11:amd64 (1.33-2.1ubuntu1.2) ...
Selecting previously unselected package iputils-ping.
Preparing to unpack .../iputils-ping_3%3a20161105-1ubuntu3_amd64.deb ...
Unpacking iputils-ping (3:20161105-1ubuntu3) ...
Selecting previously unselected package libcap2-bin.
Preparing to unpack .../libcap2-bin_1%3a2.25-1.2_amd64.deb ...
Unpacking libcap2-bin (1:2.25-1.2) ...
Selecting previously unselected package libpam-cap:amd64.
Preparing to unpack .../libpam-cap_1%3a2.25-1.2_amd64.deb ...
Unpacking libpam-cap:amd64 (1:2.25-1.2) ...
Setting up libcap2:amd64 (1:2.25-1.2) ...
Setting up libidn11:amd64 (1.33-2.1ubuntu1.2) ...
Setting up iputils-ping (3:20161105-1ubuntu3) ...
Setting up libpam-cap:amd64 (1:2.25-1.2) ...
debconf: unable to initialize frontend: Dialog
debconf: (No usable dialog-like program is installed, so the dialog based frontend cannot be used. at /usr/share/perl5/Debconf/FrontEnd/Dialog.pm line 76.)
debconf: falling back to frontend: Readline
debconf: unable to initialize frontend: Readline
debconf: (Can't locate Term/ReadLine.pm in @INC (you may need to install the Term::ReadLine module) (@INC contains: /etc/perl /usr/local/lib/x86_64-linux-gnu/perl/5.26.1 /usr/local/share/perl/5.26.1 /usr/lib/x86_64-linux-gnu/perl5/5.26 /usr/share/perl5 /usr/lib/x86_64-linux-gnu/perl/5.26 /usr/share/perl/5.26 /usr/local/lib/site_perl /usr/lib/x86_64-linux-gnu/perl-base) at /usr/share/perl5/Debconf/FrontEnd/Readline.pm line 7.)
debconf: falling back to frontend: Teletype
Setting up libcap2-bin (1:2.25-1.2) ...
Processing triggers for libc-bin (2.27-3ubuntu1.6) ...
root@2bf83d7ade31:/# ifconfig
eth0: flags=4163<UP,BROADCAST,RUNNING,MULTICAST>  mtu 1500
        inet 198.51.100.2  netmask 255.255.0.0  broadcast 198.51.100.255
        ether a6:7c:71:5e:e9:c4  txqueuelen 0  (Ethernet)
        RX packets 20642  bytes 29467026 (29.4 MB)
        RX errors 0  dropped 0  overruns 0  frame 0
        TX packets 4211  bytes 232636 (232.6 KB)
        TX errors 0  dropped 0 overruns 0  carrier 0  collisions 0

lo: flags=73<UP,LOOPBACK,RUNNING>  mtu 65536
        inet 127.0.0.1  netmask 255.0.0.0
        inet6 ::1  prefixlen 128  scopeid 0x10<host>
        loop  txqueuelen 1000  (Local Loopback)
        RX packets 0  bytes 0 (0.0 B)
        RX errors 0  dropped 0  overruns 0  frame 0
        TX packets 0  bytes 0 (0.0 B)
        TX errors 0  dropped 0 overruns 0  carrier 0  collisions 0

root@2bf83d7ade31:/# ping 192.0.2.1
PING 192.0.2.1 (192.0.2.1) 56(84) bytes of data.
64 bytes from 192.0.2.1: icmp_seq=1 ttl=127 time=0.278 ms
64 bytes from 192.0.2.1: icmp_seq=2 ttl=127 time=0.865 ms
64 bytes from 192.0.2.1: icmp_seq=3 ttl=127 time=0.733 ms
64 bytes from 192.0.2.1: icmp_seq=4 ttl=127 time=0.859 ms
64 bytes from 192.0.2.1: icmp_seq=5 ttl=127 time=0.737 ms
64 bytes from 192.0.2.1: icmp_seq=6 ttl=127 time=0.786 ms
64 bytes from 192.0.2.1: icmp_seq=7 ttl=127 time=0.916 ms
64 bytes from 192.0.2.1: icmp_seq=8 ttl=127 time=0.637 ms
64 bytes from 192.0.2.1: icmp_seq=9 ttl=127 time=0.757 ms
64 bytes from 192.0.2.1: icmp_seq=10 ttl=127 time=0.838 ms
64 bytes from 192.0.2.1: icmp_seq=11 ttl=127 time=0.820 ms
64 bytes from 192.0.2.1: icmp_seq=12 ttl=127 time=0.819 ms
64 bytes from 192.0.2.1: icmp_seq=13 ttl=127 time=0.890 ms
64 bytes from 192.0.2.1: icmp_seq=14 ttl=127 time=0.779 ms
64 bytes from 192.0.2.1: icmp_seq=15 ttl=127 time=0.815 ms
^C
--- 192.0.2.1 ping statistics ---
15 packets transmitted, 15 received, 0% packet loss, time 14914ms
rtt min/avg/max/mdev = 0.278/0.768/0.916/0.150 ms
root@2bf83d7ade31:/#
```

```javascript
kevin@hostos01:~$ docker pull rockylinux:10
10: Pulling from library/rockylinux
836c867348db: Pull complete
3c5765af92c3: Download complete
[공개 제외: 인증·접속 관련 내용]
Status: Downloaded newer image for rockylinux:10
docker.io/library/rockylinux:10
kevin@hostos01:~$ cat /etc/os-release
PRETTY_NAME="Ubuntu 26.04.1 LTS"
NAME="Ubuntu"
VERSION_ID="26.04"
VERSION="26.04.1 LTS (Resolute Raccoon)"
VERSION_CODENAME=resolute
ID=ubuntu
ID_LIKE=debian
HOME_URL="https://www.ubuntu.com/"
SUPPORT_URL="https://help.ubuntu.com/"
BUG_REPORT_URL="https://bugs.launchpad.net/ubuntu/"
PRIVACY_POLICY_URL="https://www.ubuntu.com/legal/terms-and-policies/privacy-policy"
UBUNTU_CODENAME=resolute
LOGO=ubuntu-logo
kevin@hostos01:~$ yum update
Command 'yum' not found, did you mean:
  command 'gum' from snap gum (0.13.0)
  command 'num' from deb quickcal (2.4-1build1)
  command 'sum' from deb coreutils-from-gnu (0.0.0~ubuntu25)
  command 'sum' from deb coreutils-from-uutils (0.0.0~ubuntu25)
  command 'gum' from deb gum (0.17.0-1)
See 'snap info <snapname>' for additional versions.
kevin@hostos01:~$ cat /etc/os-release
PRETTY_NAME="Ubuntu 26.04.1 LTS"
NAME="Ubuntu"
VERSION_ID="26.04"
VERSION="26.04.1 LTS (Resolute Raccoon)"
VERSION_CODENAME=resolute
ID=ubuntu
ID_LIKE=debian
HOME_URL="https://www.ubuntu.com/"
SUPPORT_URL="https://help.ubuntu.com/"
BUG_REPORT_URL="https://bugs.launchpad.net/ubuntu/"
PRIVACY_POLICY_URL="https://www.ubuntu.com/legal/terms-and-policies/privacy-policy"
UBUNTU_CODENAME=resolute
LOGO=ubuntu-logo
kevin@hostos01:~$ yum update
Command 'yum' not found, did you mean:
  command 'gum' from snap gum (0.13.0)
  command 'sum' from deb coreutils-from-gnu (0.0.0~ubuntu25)
  command 'sum' from deb coreutils-from-uutils (0.0.0~ubuntu25)
  command 'gum' from deb gum (0.17.0-1)
  command 'num' from deb quickcal (2.4-1build1)
See 'snap info <snapname>' for additional versions.
kevin@hostos01:~$ docker run -it --name rocky10 rockylinux:10 /bin/bash
[root@00343039753f /]# cat /etc/os-release
NAME="Rocky Linux"
VERSION="10.3 (Red Quartz)"
RELEASE_TYPE="stable"
ID="rocky"
ID_LIKE="rhel centos fedora"
VERSION_ID="10.3"
PLATFORM_ID="platform:el10"
PRETTY_NAME="Rocky Linux 10.3 (Red Quartz)"
ANSI_COLOR="0;32"
LOGO="fedora-logo-icon"
CPE_NAME="cpe:/o:rocky:rocky:10::baseos"
HOME_URL="https://rockylinux.org/"
VENDOR_NAME="RESF"
VENDOR_URL="https://resf.org/"
BUG_REPORT_URL="https://bugs.rockylinux.org/"
SUPPORT_END="2035-05-31"
ROCKY_SUPPORT_PRODUCT="Rocky-Linux-10"
ROCKY_SUPPORT_PRODUCT_VERSION="10.3"
REDHAT_SUPPORT_PRODUCT="Rocky Linux"
REDHAT_SUPPORT_PRODUCT_VERSION="10.3"
[root@00343039753f /]# yum update
Rocky Linux 10 - BaseOS                                                         4.5 MB/s | 5.7 MB     00:01
Rocky Linux 10 - AppStream                                                      2.3 MB/s | 2.5 MB     00:01
Rocky Linux 10 - Extras                                                         6.2 kB/s | 6.2 kB     00:00
Dependencies resolved.
[공개 제외: 인증·접속 관련 내용]
 Package                      Architecture        Version                             Repository           Size
[공개 제외: 인증·접속 관련 내용]
Upgrading:
 curl                         x86_64              8.12.1-9.el10_3                     baseos              217 k
 expat                        x86_64              2.7.3-2.el10_3.8                    baseos              125 k
 libblkid                     x86_64              2.40.2-24.el10_3.24                 baseos              124 k
 libcurl-minimal              x86_64              8.12.1-9.el10_3                     baseos              296 k
 libfdisk                     x86_64              2.40.2-24.el10_3.24                 baseos              160 k
 libmount                     x86_64              2.40.2-24.el10_3.24                 baseos              157 k
 libsmartcols                 x86_64              2.40.2-24.el10_3.24                 baseos               82 k
 libuuid                      x86_64              2.40.2-24.el10_3.24                 baseos               27 k
 sqlite-libs                  x86_64              3.46.1-7.el10_3                     baseos              745 k
 util-linux                   x86_64              2.40.2-24.el10_3.24                 baseos              1.2 M
 util-linux-core              x86_64              2.40.2-24.el10_3.24                 baseos              523 k
 vim-data                     noarch              2:9.1.083-26.el10_3                 baseos               19 k
 vim-minimal                  x86_64              2:9.1.083-26.el10_3                 baseos              801 k

Transaction Summary
[공개 제외: 인증·접속 관련 내용]
Upgrade  13 Packages

Total download size: 4.4 M
Is this ok [y/N]: yu^H^H^H^H^H^H^H^H^H
Is this ok [y/N]: y
Downloading Packages:
(1/13): libblkid-2.40.2-24.el10_3.24.x86_64.rpm                                 1.5 MB/s | 124 kB     00:00
(2/13): curl-8.12.1-9.el10_3.x86_64.rpm                                         1.8 MB/s | 217 kB     00:00
(3/13): expat-2.7.3-2.el10_3.8.x86_64.rpm                                       1.0 MB/s | 125 kB     00:00
(4/13): libcurl-minimal-8.12.1-9.el10_3.x86_64.rpm                              6.6 MB/s | 296 kB     00:00
(5/13): libfdisk-2.40.2-24.el10_3.24.x86_64.rpm                                 7.7 MB/s | 160 kB     00:00
(6/13): libmount-2.40.2-24.el10_3.24.x86_64.rpm                                 6.4 MB/s | 157 kB     00:00
(7/13): libsmartcols-2.40.2-24.el10_3.24.x86_64.rpm                             3.0 MB/s |  82 kB     00:00
(8/13): libuuid-2.40.2-24.el10_3.24.x86_64.rpm                                  2.0 MB/s |  27 kB     00:00
(9/13): sqlite-libs-3.46.1-7.el10_3.x86_64.rpm                                   29 MB/s | 745 kB     00:00
(10/13): util-linux-2.40.2-24.el10_3.24.x86_64.rpm                               30 MB/s | 1.2 MB     00:00
(11/13): vim-data-9.1.083-26.el10_3.noarch.rpm                                  823 kB/s |  19 kB     00:00
(12/13): util-linux-core-2.40.2-24.el10_3.24.x86_64.rpm                         9.8 MB/s | 523 kB     00:00
(13/13): vim-minimal-9.1.083-26.el10_3.x86_64.rpm                                12 MB/s | 801 kB     00:00
[공개 제외: 인증·접속 관련 내용]
Total                                                                           3.8 MB/s | 4.4 MB     00:01
Running transaction check
Transaction check succeeded.
Running transaction test
Transaction test succeeded.
Running transaction
  Preparing        :                                                                                        1/1
  Upgrading        : libuuid-2.40.2-24.el10_3.24.x86_64                                                    1/26
  Upgrading        : libblkid-2.40.2-24.el10_3.24.x86_64                                                   2/26
  Upgrading        : libmount-2.40.2-24.el10_3.24.x86_64                                                   3/26
  Upgrading        : libsmartcols-2.40.2-24.el10_3.24.x86_64                                               4/26
  Upgrading        : util-linux-core-2.40.2-24.el10_3.24.x86_64                                            5/26
  Upgrading        : libfdisk-2.40.2-24.el10_3.24.x86_64                                                   6/26
  Upgrading        : vim-data-2:9.1.083-26.el10_3.noarch                                                   7/26
  Upgrading        : libcurl-minimal-8.12.1-9.el10_3.x86_64                                                8/26
  Upgrading        : curl-8.12.1-9.el10_3.x86_64                                                           9/26
  Upgrading        : vim-minimal-2:9.1.083-26.el10_3.x86_64                                               10/26
  Upgrading        : util-linux-2.40.2-24.el10_3.24.x86_64                                                11/26
  Running scriptlet: util-linux-2.40.2-24.el10_3.24.x86_64                                                11/26
  Upgrading        : sqlite-libs-3.46.1-7.el10_3.x86_64                                                   12/26
  Upgrading        : expat-2.7.3-2.el10_3.8.x86_64                                                        13/26
  Running scriptlet: util-linux-2.40.2-23.el10_3.x86_64                                                   14/26
  Cleanup          : util-linux-2.40.2-23.el10_3.x86_64                                                   14/26
  Running scriptlet: util-linux-2.40.2-23.el10_3.x86_64                                                   14/26
  Cleanup          : util-linux-core-2.40.2-23.el10_3.x86_64                                              15/26
  Cleanup          : libfdisk-2.40.2-23.el10_3.x86_64                                                     16/26
  Cleanup          : libmount-2.40.2-23.el10_3.x86_64                                                     17/26
  Cleanup          : curl-8.12.1-6.el10.x86_64                                                            18/26
  Cleanup          : libblkid-2.40.2-23.el10_3.x86_64                                                     19/26
  Cleanup          : vim-minimal-2:9.1.083-25.el10_3.x86_64                                               20/26
  Cleanup          : vim-data-2:9.1.083-25.el10_3.noarch                                                  21/26
  Cleanup          : libuuid-2.40.2-23.el10_3.x86_64                                                      22/26
  Cleanup          : libcurl-minimal-8.12.1-6.el10.x86_64                                                 23/26
  Cleanup          : libsmartcols-2.40.2-23.el10_3.x86_64                                                 24/26
  Cleanup          : sqlite-libs-3.46.1-6.el10_2.x86_64                                                   25/26
  Cleanup          : expat-2.7.3-2.el10_3.4.x86_64                                                        26/26
  Running scriptlet: expat-2.7.3-2.el10_3.4.x86_64                                                        26/26

Upgraded:
  curl-8.12.1-9.el10_3.x86_64                              expat-2.7.3-2.el10_3.8.x86_64
  libblkid-2.40.2-24.el10_3.24.x86_64                      libcurl-minimal-8.12.1-9.el10_3.x86_64
  libfdisk-2.40.2-24.el10_3.24.x86_64                      libmount-2.40.2-24.el10_3.24.x86_64
  libsmartcols-2.40.2-24.el10_3.24.x86_64                  libuuid-2.40.2-24.el10_3.24.x86_64
  sqlite-libs-3.46.1-7.el10_3.x86_64                       util-linux-2.40.2-24.el10_3.24.x86_64
  util-linux-core-2.40.2-24.el10_3.24.x86_64               vim-data-2:9.1.083-26.el10_3.noarch
  vim-minimal-2:9.1.083-26.el10_3.x86_64

Complete!
[root@00343039753f /]# yum -y install net-tools
Last metadata expiration check: 0:00:21 ago on Wed Dec  2 05:20:15 2026.
Dependencies resolved.
[공개 제외: 인증·접속 관련 내용]
 Package                      Architecture     Version                                Repository           Size
[공개 제외: 인증·접속 관련 내용]
Installing:
 net-tools                    x86_64           2.0-0.73.20160912git.el10              baseos              304 k
Installing dependencies:
 dbus                         x86_64           1:1.14.10-6.el10                       baseos              6.8 k
 dbus-broker                  x86_64           36-5.el10_3                            baseos              173 k
 dbus-common                  noarch           1:1.14.10-6.el10                       baseos               14 k
 device-mapper                x86_64           10:1.02.215-3.el10                     baseos              146 k
 device-mapper-libs           x86_64           10:1.02.215-3.el10                     baseos              194 k
 libseccomp                   x86_64           2.5.6-1.el10                           baseos               70 k
 rpm-plugin-syslog            x86_64           4.19.1.1-29.el10_3                     baseos               18 k
 systemd                      x86_64           257-33.el10.rocky.0.1                  baseos              5.6 M
 systemd-pam                  x86_64           257-33.el10.rocky.0.1                  baseos              335 k
 xkeyboard-config             noarch           2.41-3.el10                            appstream           998 k
Installing weak dependencies:
 cryptsetup-libs              x86_64           2.8.6-2.el10                           baseos              577 k
 diffutils                    x86_64           3.10-8.el10                            baseos              411 k
 kmod-libs                    x86_64           31-13.el10                             baseos               69 k
 libbpf                       x86_64           2:1.7.0-2.el10                         baseos              196 k
 libxkbcommon                 x86_64           1.7.0-4.el10                           appstream           144 k

Transaction Summary
[공개 제외: 인증·접속 관련 내용]
Install  16 Packages

Total download size: 9.2 M
Installed size: 32 M
Downloading Packages:
(1/16): dbus-1.14.10-6.el10.x86_64.rpm                                           78 kB/s | 6.8 kB     00:00
(2/16): dbus-broker-36-5.el10_3.x86_64.rpm                                      1.9 MB/s | 173 kB     00:00
(3/16): cryptsetup-libs-2.8.6-2.el10.x86_64.rpm                                 5.2 MB/s | 577 kB     00:00
(4/16): dbus-common-1.14.10-6.el10.noarch.rpm                                   606 kB/s |  14 kB     00:00
(5/16): device-mapper-1.02.215-3.el10.x86_64.rpm                                6.4 MB/s | 146 kB     00:00
(6/16): device-mapper-libs-1.02.215-3.el10.x86_64.rpm                           8.8 MB/s | 194 kB     00:00
(7/16): diffutils-3.10-8.el10.x86_64.rpm                                         15 MB/s | 411 kB     00:00
(8/16): kmod-libs-31-13.el10.x86_64.rpm                                         2.5 MB/s |  69 kB     00:00
(9/16): libbpf-1.7.0-2.el10.x86_64.rpm                                          9.9 MB/s | 196 kB     00:00
(10/16): libseccomp-2.5.6-1.el10.x86_64.rpm                                     3.2 MB/s |  70 kB     00:00
(11/16): net-tools-2.0-0.73.20160912git.el10.x86_64.rpm                          13 MB/s | 304 kB     00:00
(12/16): rpm-plugin-syslog-4.19.1.1-29.el10_3.x86_64.rpm                        1.1 MB/s |  18 kB     00:00
(13/16): systemd-pam-257-33.el10.rocky.0.1.x86_64.rpm                            12 MB/s | 335 kB     00:00
(14/16): systemd-257-33.el10.rocky.0.1.x86_64.rpm                                40 MB/s | 5.6 MB     00:00
(15/16): libxkbcommon-1.7.0-4.el10.x86_64.rpm                                    28 kB/s | 144 kB     00:05
(16/16): xkeyboard-config-2.41-3.el10.noarch.rpm                                194 kB/s | 998 kB     00:05
[공개 제외: 인증·접속 관련 내용]
Total                                                                           1.3 MB/s | 9.2 MB     00:07
Running transaction check
Transaction check succeeded.
Running transaction test
Transaction test succeeded.
Running transaction
  Preparing        :                                                                                        1/1
  Installing       : xkeyboard-config-2.41-3.el10.noarch                                                   1/16
  Installing       : libxkbcommon-1.7.0-4.el10.x86_64                                                      2/16
  Installing       : libseccomp-2.5.6-1.el10.x86_64                                                        3/16
  Installing       : libbpf-2:1.7.0-2.el10.x86_64                                                          4/16
  Installing       : kmod-libs-31-13.el10.x86_64                                                           5/16
  Installing       : diffutils-3.10-8.el10.x86_64                                                          6/16
  Installing       : dbus-common-1:1.14.10-6.el10.noarch                                                   7/16
  Running scriptlet: dbus-common-1:1.14.10-6.el10.noarch                                                   7/16
  Installing       : dbus-broker-36-5.el10_3.x86_64                                                        8/16
  Running scriptlet: dbus-broker-36-5.el10_3.x86_64                                                        8/16
  Installing       : dbus-1:1.14.10-6.el10.x86_64                                                          9/16
  Installing       : device-mapper-libs-10:1.02.215-3.el10.x86_64                                         10/16
  Installing       : cryptsetup-libs-2.8.6-2.el10.x86_64                                                  11/16
  Installing       : device-mapper-10:1.02.215-3.el10.x86_64                                              12/16
  Installing       : systemd-pam-257-33.el10.rocky.0.1.x86_64                                             13/16
  Running scriptlet: systemd-257-33.el10.rocky.0.1.x86_64                                                 14/16
  Installing       : systemd-257-33.el10.rocky.0.1.x86_64                                                 14/16
  Running scriptlet: systemd-257-33.el10.rocky.0.1.x86_64                                                 14/16
Creating group 'input' with GID 104.
Creating group 'kvm' with GID 36.
Creating group 'render' with GID 105.
Creating group 'sgx' with GID 106.
Creating group 'systemd-journal' with GID 190.
Creating group 'dbus' with GID 81.
Creating user 'dbus' (System Message Bus) with UID 81 and GID 81.

  Installing       : net-tools-2.0-0.73.20160912git.el10.x86_64                                           15/16
  Running scriptlet: net-tools-2.0-0.73.20160912git.el10.x86_64                                           15/16
  Installing       : rpm-plugin-syslog-4.19.1.1-29.el10_3.x86_64                                          16/16
  Running scriptlet: rpm-plugin-syslog-4.19.1.1-29.el10_3.x86_64                                          16/16

Installed:
  cryptsetup-libs-2.8.6-2.el10.x86_64                    dbus-1:1.14.10-6.el10.x86_64
  dbus-broker-36-5.el10_3.x86_64                         dbus-common-1:1.14.10-6.el10.noarch
  device-mapper-10:1.02.215-3.el10.x86_64                device-mapper-libs-10:1.02.215-3.el10.x86_64
  diffutils-3.10-8.el10.x86_64                           kmod-libs-31-13.el10.x86_64
  libbpf-2:1.7.0-2.el10.x86_64                           libseccomp-2.5.6-1.el10.x86_64
  libxkbcommon-1.7.0-4.el10.x86_64                       net-tools-2.0-0.73.20160912git.el10.x86_64
  rpm-plugin-syslog-4.19.1.1-29.el10_3.x86_64            systemd-257-33.el10.rocky.0.1.x86_64
  systemd-pam-257-33.el10.rocky.0.1.x86_64               xkeyboard-config-2.41-3.el10.noarch

Complete!
[root@00343039753f /]# ifconfig
eth0: flags=4163<UP,BROADCAST,RUNNING,MULTICAST>  mtu 1500
        inet 198.51.100.3  netmask 255.255.0.0  broadcast 198.51.100.255
        ether 26:90:98:25:a1:2d  txqueuelen 0  (Ethernet)
        RX packets 17096  bytes 24008115 (22.8 MiB)
        RX errors 0  dropped 0  overruns 0  frame 0
        TX packets 4142  bytes 277380 (270.8 KiB)
        TX errors 0  dropped 0 overruns 0  carrier 0  collisions 0

lo: flags=73<UP,LOOPBACK,RUNNING>  mtu 65536
        inet 127.0.0.1  netmask 255.0.0.0
        inet6 ::1  prefixlen 128  scopeid 0x10<host>
        loop  txqueuelen 1000  (Local Loopback)
        RX packets 0  bytes 0 (0.0 B)
        RX errors 0  dropped 0  overruns 0  frame 0
        TX packets 0  bytes 0 (0.0 B)
        TX errors 0  dropped 0 overruns 0  carrier 0  collisions 0

[root@00343039753f /]# ping 198.51.100.2
PING 198.51.100.2 (198.51.100.2) 56(84) bytes of data.
64 bytes from 198.51.100.2: icmp_seq=1 ttl=64 time=0.099 ms
64 bytes from 198.51.100.2: icmp_seq=2 ttl=64 time=0.119 ms
64 bytes from 198.51.100.2: icmp_seq=3 ttl=64 time=0.117 ms
64 bytes from 198.51.100.2: icmp_seq=4 ttl=64 time=0.114 ms
64 bytes from 198.51.100.2: icmp_seq=5 ttl=64 time=0.112 ms
^C
--- 198.51.100.2 ping statistics ---
5 packets transmitted, 5 received, 0% packet loss, time 4280ms
rtt min/avg/max/mdev = 0.099/0.112/0.119/0.007 ms
```

```javascript
3번창

kevin@hostos01:~$ docker ps
CONTAINER ID   IMAGE           COMMAND       CREATED              STATUS              PORTS     NAMES
00343039753f   rockylinux:10   "/bin/bash"   About a minute ago   Up About a minute             rocky10
2bf83d7ade31   ubuntu:18.04    "/bin/bash"   7 minutes ago        Up 7 minutes                  lucid_rhodes
kevin@hostos01:~$ ifconfig
docker0: flags=4163<UP,BROADCAST,RUNNING,MULTICAST>  mtu 1500
        inet 198.51.100.1  netmask 255.255.0.0  broadcast 198.51.100.255
        inet6 fe80::47c:f4ff:fe44:dd62  prefixlen 64  scopeid 0x20<link>
        ether 06:7c:f4:44:dd:62  txqueuelen 0  (Ethernet)
        RX packets 8374  bytes 394502 (394.5 KB)
        RX errors 0  dropped 0  overruns 0  frame 0
        TX packets 37745  bytes 53476147 (53.4 MB)
        TX errors 0  dropped 30 overruns 0  carrier 0  collisions 0

enp0s3: flags=4163<UP,BROADCAST,RUNNING,MULTICAST>  mtu 1500
        inet 203.0.113.15  netmask 255.255.255.0  broadcast 203.0.113.255
        inet6 fd17:625c:f037:2:a00:27ff:fe97:1eb2  prefixlen 64  scopeid 0x0<global>
        inet6 fe80::a00:27ff:fe97:1eb2  prefixlen 64  scopeid 0x20<link>
        ether 08:00:27:97:1e:b2  txqueuelen 1000  (Ethernet)
        RX packets 311666  bytes 439472250 (439.4 MB)
        RX errors 0  dropped 0  overruns 0  frame 0
        TX packets 50976  bytes 3493788 (3.4 MB)
        TX errors 0  dropped 0 overruns 0  carrier 0  collisions 0

enp0s8: flags=4163<UP,BROADCAST,RUNNING,MULTICAST>  mtu 1500
        inet 192.0.2.101  netmask 255.255.255.0  broadcast 192.0.2.255
        inet6 fe80::982f:9ea7:122e:10f3  prefixlen 64  scopeid 0x20<link>
        ether 08:00:27:84:7c:2d  txqueuelen 1000  (Ethernet)
        RX packets 99033  bytes 6657479 (6.6 MB)
        RX errors 0  dropped 0  overruns 0  frame 0
        TX packets 187725  bytes 56633613 (56.6 MB)
        TX errors 0  dropped 0 overruns 0  carrier 0  collisions 0

lo: flags=73<UP,LOOPBACK,RUNNING>  mtu 65536
        inet 127.0.0.1  netmask 255.0.0.0
        inet6 ::1  prefixlen 128  scopeid 0x10<host>
        loop  txqueuelen 1000  (Local Loopback)
        RX packets 659  bytes 65883 (65.8 KB)
        RX errors 0  dropped 0  overruns 0  frame 0
        TX packets 659  bytes 65883 (65.8 KB)
        TX errors 0  dropped 0 overruns 0  carrier 0  collisions 0

veth0896314: flags=4163<UP,BROADCAST,RUNNING,MULTICAST>  mtu 1500
        inet6 fe80::188c:76ff:febe:9092  prefixlen 64  scopeid 0x20<link>
        ether 1a:8c:76:be:90:92  txqueuelen 0  (Ethernet)
        RX packets 4234  bytes 234722 (234.7 KB)
        RX errors 0  dropped 0  overruns 0  frame 0
        TX packets 20673  bytes 29469634 (29.4 MB)
        TX errors 0  dropped 0 overruns 0  carrier 0  collisions 0

vethb29a82f: flags=4163<UP,BROADCAST,RUNNING,MULTICAST>  mtu 1500
        inet6 fe80::b072:34ff:fe0b:a5b5  prefixlen 64  scopeid 0x20<link>
        ether b2:72:34:0b:a5:b5  txqueuelen 0  (Ethernet)
        RX packets 4149  bytes 277954 (277.9 KB)
        RX errors 0  dropped 0  overruns 0  frame 0
        TX packets 17104  bytes 24008796 (24.0 MB)
        TX errors 0  dropped 0 overruns 0  carrier 0  collisions 0

kevin@hostos01:~$
kevin@hostos01:~$

```

\|

### 4. Docker 네트워크 내부 동작 — Libnetwork와 Linux Kernel

<b>핵심:</b> Docker는 Ubuntu 호스트의 Linux 커널을 복사하거나 별도로 설치하는 것이 아니라, 실행 중인 호스트 커널을 공유한다. Libnetwork가 커널의 네트워크 기능을 이용하여 컨테이너의 네트워크 환경을 자동으로 구성한다.

| 핵심 기술 | 개념 | 역할 및 특징 |
| --- | --- | --- |
| Libnetwork | Docker 내장 네트워크 관리 기능 | 네트워크 드라이버, IPAM, 컨테이너 네트워크 연결을 관리한다. |
| Bridge Driver | Docker의 브리지 네트워크 드라이버 | veth Pair를 구성하고 호스트의 Linux Bridge에 연결한다. |
| Netlink (rtnetlink) | 사용자 영역과 Linux 커널 간 통신 인터페이스 | 가상 인터페이스 생성, 네임스페이스 이동, IP·라우팅 설정 등을 요청한다. |
| veth Driver (Virtual Ethernet) | Linux 커널의 가상 이더넷 드라이버 | 서로 연결된 가상 NIC 두 개를 한 쌍으로 생성한다. |
| Network Namespace | Linux 커널의 네트워크 격리 기능 | 컨테이너마다 인터페이스, IP, 라우팅 테이블 등을 분리한다. |
| Linux Bridge (docker0) | 커널이 제공하는 가상 L2 스위치 | 연결된 인터페이스 사이에서 이더넷 프레임을 전달한다. |
| IPAM | IP Address Management | 네트워크의 IP 주소, 서브넷, 게이트웨이 등을 관리한다. |

#### veth와 veth Pair의 차이

| 용어 | 의미 |
| --- | --- |
| veth | 가상 이더넷 인터페이스 한쪽 끝 |
| veth Pair | 서로 연결된 veth 인터페이스 두 개의 한 쌍 |
| eth0 | 컨테이너 네트워크 네임스페이스 안쪽 인터페이스 이름 |
| vethXXXX | 호스트에 남아 Bridge에 연결된 인터페이스 이름 |

veth Pair는 별도의 세 번째 장치가 아니다. 한쪽에서 전송(TX)한 프레임이 반대쪽에서 수신(RX)되는 가상 랜선과 같은 구조이다.

#### 내부 동작 순서 (기본 Bridge 네트워크 기준)

```txt
Docker CLI (docker run)
          ↓
dockerd
          ↓
Libnetwork → Bridge Driver / IPAM
          ↓
Netlink (커널에 네트워크 설정 요청)
          ↓
Ubuntu Host Linux Kernel
  ├─ Network Namespace : 네트워크 격리
  ├─ veth Driver       : veth Pair 생성
  └─ Linux Bridge      : docker0에 연결
```

1. 컨테이너에 독립적인 Network Namespace를 준비한다.
2. Libnetwork와 Bridge Driver가 veth Pair의 생성 및 연결을 구성한다.
3. Netlink를 통해 Linux 커널에 인터페이스 생성과 설정을 요청한다.
4. 커널의 veth 드라이버가 연결된 두 가상 인터페이스를 생성한다.
5. 한쪽은 호스트에 남아 docker0에 연결하고, 다른 쪽은 컨테이너 네임스페이스로 이동하여 eth0으로 사용한다.
6. IPAM에서 관리하는 IP와 게이트웨이를 적용하고 네트워크 통신이 가능하도록 구성한다.

※ 위 흐름은 역할 중심으로 단순화한 개념도이다. 실제 생성 및 설정 순서는 Docker 버전과 네트워크 드라이버에 따라 달라질 수 있다. 기본 Bridge 네트워크 기준이며 host 네트워크는 호스트 네임스페이스를 공유하므로 동일한 veth Pair 구성이 필요하지 않다.

#### 실습 환경의 네트워크 연결

```txt
Ubuntu Host OS (hostos01)
  enp0s8 : 192.0.2.101/24

  docker0 (198.51.100.1/16)
      ├── vethXXXX ═══ eth0 (198.51.100.2/16)
      │                  Ubuntu 18.04 Container
      └── vethYYYY ═══ eth0 (198.51.100.3/16)
                         Rocky Linux 10 Container

  공통 Linux Kernel : 7.0.0-44-generic
```

같은 198.51.100.0/16 서브넷에 속하고 같은 docker0 Bridge에 연결되어 있기 때문에 두 컨테이너는 직접 통신할 수 있다(방화벽 정책 허용 전제). ARP로 상대방 MAC 주소를 확인하고 Bridge가 프레임을 전달한다. 이 같은 서브넷 통신에서는 일반적으로 IP 라우팅이나 NAT가 필요하지 않다.

#### 커널 공유 실습 — 실제 확인 결과

```bash
kevin@hostos01:~$ uname -r
7.0.0-44-generic

kevin@hostos01:~$ docker exec -it rocky10 uname -r
7.0.0-44-generic
```

Ubuntu 호스트와 Rocky Linux 10 컨테이너의 커널 버전이 동일함을 확인했다. Rocky Linux의 사용자 영역(라이브러리, 실행 파일, 패키지 관리자 등)은 독립적이지만 실제 커널은 Ubuntu 호스트의 커널을 사용한다. 이를 OS-level Virtualization(운영체제 수준 가상화)이라고 한다.

#### 확인 명령어

| 명령어 | 확인할 내용 |
| --- | --- |
| <code>uname -r</code> | 호스트의 실행 중인 커널 버전 |
| <code>docker exec -it rocky10 uname -r</code> | 컨테이너가 사용하는 커널 버전 |
| <code>docker exec -it rocky10 cat /etc/os-release</code> | 컨테이너 배포판 정보 |
| <code>ip link show type veth</code> | 호스트 네임스페이스의 veth 인터페이스 |
| <code>bridge link</code> | Bridge 포트 연결 상태 |
| <code>ip link show master docker0</code> | docker0에 연결된 인터페이스 |
| <code>docker network inspect bridge</code> | 기본 Bridge 네트워크의 IPAM 및 컨테이너 연결 정보 |
| <code>ip route</code> | 호스트 라우팅 테이블 |

<b>한 줄 정리:</b> Libnetwork는 Docker의 네트워크 관리자이고, Netlink는 커널에 설정을 전달하는 인터페이스이며, 실제 veth Pair를 생성하고 프레임을 전달하는 기능은 호스트 Linux Kernel이 제공한다.

[공개 제외: 인증·접속 관련 내용]


```javascript
docker run \                                              # 컨테이너 생성 및 실행
--restart=always \                                        # 컨테이너 자동 재시작
--volume=/:/rootfs:ro \                                    # 호스트 루트 파일시스템 읽기 전용 마운트
--volume=/var/run:/var/run:rw \                            # Docker 소켓 및 런타임 정보 접근
--volume=/sys/fs/cgroup:/sys/fs/cgroup:ro \                 # CPU, 메모리 등 자원 사용량 수집
--volume=/var/lib/docker/:/var/lib/docker:ro \             # Docker 저장소 및 컨테이너 정보 접근
--volume=/dev/disk/:/dev/disk:ro \                         # 호스트 디스크 장치 정보 확인
--publish=9559:8080 \                                      # 호스트 9559번 → 컨테이너 8080번 포트 연결
--detach=true \                                           # 백그라운드 실행 (-d)
--name=cadvisor \                                         # 컨테이너 이름 지정
--privileged \                                            # 컨테이너에 확장된 시스템 권한 부여
--device=/dev/kmsg \                                      # Linux 커널 메시지 장치 접근
gcr.io/cadvisor/cadvisor:latest                           # cAdvisor 이미지 및 태그 지정
```


nginx


## 핵심 명령어

<table>

<tr>
<td>
명령어 
</td>
<td>
개념 (한 줄)
</td>
<td>
역할 및 특징 (한 줄)
</td>
</tr>
<tr>
<td></td>
<td></td>
<td></td>
</tr>
</table>

## 실습


## 오류 및 해결


## 복습할 내용

---

[과목 목차로 돌아가기](/library/docker/)
