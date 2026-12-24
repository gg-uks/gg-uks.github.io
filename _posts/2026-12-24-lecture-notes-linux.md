---
title: "강의 필기 정리 · Linux 서버 운영"
date: 2026-12-24 00:00:00 +0900
categories: [Linux]
tags: [lecture-notes, linux, bash, systemd, iam, storage, rpm]
study_order: 5
permalink: /posts/lecture-notes-linux/
---

[강의 필기 전체 목차](/posts/bootcamp-study-index/) · [Linux 학습 기록](/study/linux/) · [기술 서재](/library/linux/)

업로드한 Linux & Network 강의 필기에서 Linux 운영 명령과 실습을 주제별로 재구성했다. 수업 예시와 보완한 안전한 실습 예시를 구분하며, 로그인 정보와 실제 접속 주소는 공개하지 않는다.

## 1. 운영체제와 서버 자원

| 자원 | 역할 | 조회 예시 |
| --- | --- | --- |
| CPU | 명령 실행과 연산 | `lscpu`, `top` |
| Memory | 실행 중인 프로세스의 작업 공간 | `free -h`, `vmstat` |
| Disk | 데이터와 프로그램의 영구 저장 | `lsblk`, `df -h`, `iostat` |
| Network | 외부·내부 통신 | `ip addr`, `ss -lntp` |

Linux는 오픈소스 커널을 기반으로 하며 배포판마다 패키지 및 운영 방식이 다르다. Rocky Linux는 RHEL 계열, Ubuntu는 Debian 계열이다. Hypervisor는 물리 자원 위에 VM을 실행하고 자원을 격리한다. 컨테이너는 VM과 달리 일반적으로 호스트 커널을 공유한다.

VirtualBox에서 VM을 구성한 뒤 복제한 노드의 hostname, IP, 시간 동기화를 확인한다.

~~~bash
hostnamectl
ip -br addr
timedatectl
lsblk -f
~~~

수업의 100GiB 디스크 예시는 root(ext4) 약 60GiB, swap 8GiB, DATA(xfs) 20GiB, BACKUP(ext4) 10GiB, BIOS boot 영역이다. 실제 구성은 부팅 방식, 디스크 용량, 워크로드에 따라 설계한다. swap 용량을 무조건 RAM의 두 배로 할 필요는 없다.

## 2. CLI, vi 및 파일 관리

| 명령 | 의미 |
| --- | --- |
| `pwd` / `echo "$PWD"` | 현재 작업 디렉터리 확인 |
| `mkdir -p` | 상위 디렉터리도 함께 생성 |
| `ls -li` | inode 번호 포함 조회 |
| `cp` / `scp` | 로컬 복사 / SSH 기반 원격 파일 전송 |
| `man ls` / `ls --help` | 명령어 사용법 확인 |
| `:w 파일명` | vi에서 다른 이름으로 저장 |
| `:10,20w 파일명` | 지정 행 범위를 별도 파일에 저장 |
| `:%s/tcp/korea/g` | 파일 전체에서 문자열 치환 |
| `:q!` | 수정사항 저장하지 않고 종료 |

~~~bash
mkdir -p lab/dir1/dir2
cd lab
touch original.txt
ln original.txt hardlink.txt
ln -s original.txt symlink.txt
ls -li
~~~

하드 링크는 같은 inode를 참조하므로 원본 이름을 지워도 다른 링크가 남으면 데이터가 유지된다. 심볼릭 링크는 대상 경로를 가리키므로 대상이 제거되면 dangling link가 된다. 일반적으로 디렉터리의 하드 링크는 허용하지 않는다.

### 로그 검색 실습

~~~bash
grep -ni 'error' server.log
grep -vi 'info' server.log
grep -C 1 -i 'fatal' server.log
grep -Ei 'error|fatal' server.log
grep -ni 'error' server.log | wc -l
~~~

수업의 7줄짜리 예제 로그에는 ERROR 2건과 FATAL 1건이 있었다. `-n`은 줄 번호, `-i`는 대소문자 무시, `-v`는 역선택, `-C`는 전후 문맥이다.

## 3. Shell 설정과 자동화

| 범위 | 적용 위치 예시 |
| --- | --- |
| 세션 | 현재 shell의 변수, alias, set 옵션 |
| 사용자 | `~/.bashrc`, `~/.bash_profile` |
| 시스템 | `/etc/profile`, 배포판별 `/etc/bashrc` 또는 `/etc/bash.bashrc` |

~~~bash
set -o noclobber
set +o noclobber
alias logtime='echo "[$(date +%T)] $PWD"'
alias pschk='ps -ef | grep "[s]shd"'
echo "$PATH"
~~~

noclobber는 일반적인 출력 리다이렉션의 기존 파일 덮어쓰기를 제한한다. 모든 파일 변경을 막는 보안 정책은 아니다. 인자를 받는 명령은 alias보다 Bash 함수를 사용하는 편이 명확하다.

~~~bash
# ~/.bashrc에 등록한 뒤 source ~/.bashrc
netport() {
    ss -lntp | grep -F ":$1 "
}
netport 80
~~~

PATH는 명령 검색 디렉터리 목록이다. 사용자 실행 파일은 권한이 적절한 `~/bin` 등에 두고 PATH에서 찾게 한다. 신뢰하지 않는 경로를 PATH에 추가하지 않는다.

## 4. 프로세스와 systemd

~~~bash
ps -ef | grep '[r]syslogd'
top
systemctl status httpd
sudo systemctl start httpd
sudo systemctl enable httpd
systemctl is-enabled httpd
journalctl -u httpd -n 50 --no-pager
~~~

| 작업 | 차이 |
| --- | --- |
| start / stop | 지금 서비스 실행 / 종료 |
| enable / disable | 부팅 시 자동 실행 등록 / 해제 |
| restart | 중지 후 새로 시작 |
| reload | 서비스가 지원하는 경우 설정 다시 읽기 |
| daemon-reload | systemd unit 파일 변경 사항 재로드 |

SIGTERM(15)은 프로그램에 종료할 기회를 주고, SIGKILL(9)은 즉시 강제 종료한다. SIGHUP(1)은 프로그램별 동작이 다르므로 일반적인 정상 종료 신호로 외우지 않는다. 원인을 먼저 확인하고 강제 종료는 최후 수단으로 사용한다.

### 서비스 관리 스크립트

~~~bash
#!/bin/bash
set -e
read -r -p 'Service unit: ' service_name
sudo systemctl enable --now "$service_name"
systemctl status "$service_name" --no-pager
~~~

수업 예시의 서비스 시작과 부팅 영구 설정을 하나의 명령으로 정리한 복습용 예시다. 새로운 unit 파일을 작성했을 때는 먼저 daemon-reload를 수행한다.

## 5. IAM, 계정 및 파일 권한

인증(Authentication)은 신원을 확인하고 인가(Authorization)는 허용할 권한을 판단한다. 최소 권한(PoLP)을 원칙으로 한다.

| 파일 | 역할 |
| --- | --- |
| /etc/passwd | 계정 이름, UID/GID, home, shell |
| /etc/shadow | 암호 해시 및 만료 정보 |
| /etc/group | 그룹 정의 |
| /etc/login.defs | 계정·암호 정책 기본값 |
| /etc/default/useradd | useradd 기본 설정 |
| /etc/skel | 신규 사용자 홈 초기 파일 |

일반 사용자 UID 시작 범위는 배포판 정책에 따라 달라진다. root UID는 0이며 일반 운영은 별도 관리자 계정과 sudo를 사용한다.

~~~bash
id
sudo passwd -l labuser
sudo passwd -u labuser
sudo usermod -L labuser
sudo usermod -U labuser
~~~

암호 잠금만으로 SSH 공개키 등 모든 인증 경로가 차단되는 것은 아니다. 퇴직자 계정은 조직의 계정 폐기 절차에 따라 접근을 검토한다. PAM과 pwquality 설정은 배포판의 적용 방식을 먼저 확인한다.

### 권한 실습

~~~bash
mkdir -p lab/webroot lab/scripts
touch lab/webroot/index.html lab/scripts/deploy.sh
chmod 755 lab/webroot
chmod 644 lab/webroot/index.html
chmod 700 lab/scripts/deploy.sh
find lab/webroot -type d -exec chmod 755 {} \;
find lab/webroot -type f -exec chmod 644 {} \;
~~~

umask 022일 때 기본 권한은 일반 파일 644, 디렉터리 755가 일반적이다. 디렉터리의 x는 해당 경로를 통과할 권한이다. 전체 하위 경로를 무조건 동일 권한으로 변경하지 않는다.

~~~bash
sudo find / -type f \( -perm -04000 -o -perm -02000 \) -exec ls -l {} \;
getfacl lab/webroot
~~~

SUID·SGID 권한 파일 목록을 주기적으로 검토한다. 목록 자체가 취약점이라는 의미는 아니며 정상 패키지와 필요 권한을 함께 확인한다.

## 6. 패키지 및 저장소

| 항목 | RHEL 계열 | Debian 계열 |
| --- | --- | --- |
| 온라인 설치 | dnf / yum | apt |
| 로컬 패키지 | rpm | dpkg |
| 저장소 | /etc/yum.repos.d/ | /etc/apt/sources.list.d/ |

~~~bash
rpm -qa | grep sysstat
rpm -ql sysstat
rpm -qi sysstat
dnf repolist
dnf list --installed
~~~

rpm -Uvh는 설치 또는 업그레이드, -ivh는 설치, -e는 제거다. 의존성 해결을 위해 dnf를 우선 사용한다. 강의에서는 여러 nginx RPM과 MariaDB 저장소를 적용했으며 운영에서는 배포판·아키텍처·서명·버전 호환성을 먼저 확인한다. 패키지 버전 고정은 사용하는 dnf 버전에 맞는 versionlock 플러그인 또는 apt-mark hold로 관리한다.

## 7. 파티션·파일시스템·영구 마운트

디스크 → 파티션 → 파일시스템 → 마운트 → fstab 순서로 구성한다.

~~~bash
lsblk -f
sudo fdisk -l
sudo blkid
findmnt
df -h
~~~

실습에서 빈 추가 디스크를 fdisk로 나눈 뒤 ext4를 생성해 /volume1에 마운트했다. 다음은 새로 만든 빈 파티션만 대상으로 하는 예시다. 기존 데이터가 있는 장치를 포맷하면 데이터가 손실된다.

~~~bash
# 실제 빈 장치와 파티션을 확인한 뒤에만 실행
# sudo fdisk /dev/sdX
# sudo mkfs.ext4 /dev/sdX1
sudo mkdir -p /volume1
# sudo mount /dev/sdX1 /volume1
sudo blkid
~~~

/etc/fstab 예시 (UUID 교체 필요):

~~~fstab
UUID=<실제-파일시스템-UUID> /volume1 ext4 defaults 0 2
~~~

설정 후 재부팅 전에 `sudo mount -a`와 `findmnt /volume1`으로 오류를 확인한다. Docker·DB의 데이터 디렉터리를 별도 디스크로 분리하면 용량과 I/O 경합을 관리하기 쉬워진다.

## 8. 운영 점검 및 복습

| 증상 | 첫 확인 |
| --- | --- |
| Disk Full | df -h, df -i, du로 사용량 및 inode 확인 |
| 느린 서비스 | top, sar, vmstat, iostat, ss |
| 접근 거부 | id, ls -l, ACL, SELinux 상태 |
| 로그인 실패 | SSH 서비스 상태, 인증 로그, 계정 정책 |

NTP 기반 시간 동기화와 cron, 모니터링 및 원격 백업은 [Monitoring 강의 필기](/posts/lecture-notes-monitoring/)에서 이어서 정리했다.

## 참고

- [GNU Bash Reference Manual](https://www.gnu.org/software/bash/manual/)
- [systemctl 공식 매뉴얼](https://www.freedesktop.org/software/systemd/man/latest/systemctl.html)
- [Linux 학습 기록](/study/linux/)
