---
title: "01. Rocky Linux 설치와 VM 구성"
date: 2026-10-15 00:00:00 +0900
categories: [Linux]
tags: [rocky, virtualbox]
study_order: 10
---

## 실습 환경
VirtualBox에 Rocky Linux 서버를 설치하고 MobaXterm, PuTTY, WinSCP 등으로 원격 관리하는 과정을 진행했다. VM은 하이퍼바이저가 CPU, RAM, 디스크, NIC를 제공하고 독립된 게스트 OS가 실행되는 구조다.

| 자원 | 역할 |
|---|---|
| CPU | 명령 처리 |
| RAM | 실행 중인 프로세스의 작업 공간 |
| Disk | OS 및 영구 데이터 |
| NIC | 서버 간 통신 |

## 설치 당시 디스크 구성
원본 설치 필기에는 100GB 디스크를 다음처럼 구분한 실습이 기록되어 있다.

| 마운트 | 용량 | 파일시스템 |
|---|---:|---|
| / | 60GB | ext4 |
| /DATA | 20GB | XFS |
| /BACKUP | 10GB | ext4 |
| swap | 8GB | swap |
| BIOS boot | 1MB | 부팅 영역 |

swap을 RAM의 두 배로 잡은 것은 실습 환경의 선택이다. 운영 환경에서는 메모리와 워크로드를 기준으로 결정한다.

## 설치 후 점검

~~~bash
cat /etc/os-release
hostnamectl
lsblk -f
df -hT
ip -br addr
ip route
timedatectl
~~~

VM 복제 뒤에는 hostname과 IP 중복을 확인한다. VirtualBox NAT는 인터넷 접속, Host-only는 실습 호스트/VM 간 연결, Bridged는 외부 LAN 연결에 활용했다.

~~~bash
sudo hostnamectl set-hostname lab-server
sudo dnf install -y openssh-server
sudo systemctl enable --now sshd
~~~

설치 화면에서 시간대 Asia/Seoul, 네트워크 주소, 게이트웨이, DNS를 설정했다. 운영 서버는 기본적으로 일반 관리자 계정과 SSH 키를 사용하고 직접 root 로그인은 제한한다.

기록 출처: 리눅스 다운하는방법, Linux ADmin, OSI 필기.
