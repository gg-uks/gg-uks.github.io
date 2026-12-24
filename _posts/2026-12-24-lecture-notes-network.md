---
title: "강의 필기 정리 · Network 및 SSH 보안"
date: 2026-12-24 00:00:00 +0900
categories: [Network]
tags: [lecture-notes, network, osi, ssh, scp, firewall, http]
study_order: 5
permalink: /posts/lecture-notes-network/
---

[강의 필기 전체 목차](/posts/bootcamp-study-index/) · [Network 학습 기록](/study/network/)

Linux & Network 필기의 네트워크 실습은 서버 인터페이스, IP·hostname 연결, SSH/SCP, 서비스 포트와 방화벽, 접근 제어 순서로 정리한다. 공개용 예시의 hostname과 포트를 사용하며 실제 서버 접속 정보는 생략한다.

## 1. 네트워크 기본

| OSI 계층 | 역할 |
| --- | --- |
| 7 Application | HTTP, DNS 등 애플리케이션 통신 |
| 6 Presentation | 표현 형식 및 인코딩 |
| 5 Session | 세션 관리 |
| 4 Transport | TCP/UDP 포트 및 전송 |
| 3 Network | IP 주소·라우팅 |
| 2 Data Link | MAC·Ethernet 프레임 |
| 1 Physical | 전기·광 등 물리 전송 |

서버의 IP, subnet mask 또는 CIDR, gateway, DNS는 서로 다른 역할이다. 같은 서브넷은 일반적으로 직접 통신하고, 다른 대역으로 보내는 패킷은 라우팅 테이블에 따른다.

~~~bash
ip -br addr
ip route
ip neigh
getent hosts example.com
ping -c 2 example.com
ss -lntp
~~~

ping 응답은 ICMP 도달성을 보여 줄 뿐 특정 서비스나 외부 포트가 정상임을 보장하지 않는다. 네트워크 진단은 인터페이스 → 경로 → 이름 해석 → 포트 → 애플리케이션 순으로 좁혀 간다.

### CIDR 및 진법

IPv4는 32비트 주소다. /24는 전체 256개 주소, /26은 64개 주소, /32는 단일 주소를 뜻한다. 전통적인 일반 IPv4 /24 서브넷에서는 네트워크와 브로드캐스트 주소를 제외한 254개를 호스트 주소로 사용할 수 있다. /31, /32 및 클라우드 예약 정책 등은 예외가 있다.

| 10진수 | 2진수 | 8진수 | 16진수 |
| --- | --- | --- | --- |
| 111 | 01101111 | 157 | 6F |
| 185 | 10111001 | 271 | B9 |
| 199 | 11000111 | 307 | C7 |

## 2. SSH와 hostname 연결

수업에서 SSH로 다른 서버에 연결했지만 짧은 hostname이 해석되지 않아 `Could not resolve hostname` 메시지를 만났다. DNS 또는 /etc/hosts 설정을 확인한다.

~~~bash
# RHEL 계열 실습
sudo dnf install openssh-server
sudo systemctl enable --now sshd
sudo systemctl status sshd
getent hosts backup-server
ssh labuser@backup-server
~~~

SSH 연결 시 호스트 키 지문을 신뢰할 수 있는 경로로 검증한다. `/etc/hosts`는 이름과 주소를 매핑하는 로컬 파일로 여러 서버에서 동일한 이름을 사용할 때 각 노드의 해석 설정이 필요하다.

SSH(22)는 통신 암호화와 인증을 제공한다. Telnet(23)은 평문이므로 관리 접속에 사용하지 않는다. SSH의 Ed25519는 공개키 서명 알고리즘 중 하나이며 패킷 자체의 대칭 암호와 구분한다.

### SSH 접근 제어

수업에서 root 직접 로그인 허용 설정을 테스트했지만 운영 설정에서는 최소 권한으로 별도 관리 사용자와 공개키 인증을 사용한다. 접근 중인 연결을 끊기 전에 새 연결로 설정을 검증한다.

~~~text
# /etc/ssh/sshd_config 또는 배포판의 drop-in 파일
PermitRootLogin no
# 공개키 접속 검증 후 필요 시
# PasswordAuthentication no
~~~

~~~bash
sudo sshd -t
sudo systemctl reload sshd
~~~

서비스 이름은 배포판에서 다를 수 있다. 포트를 변경하는 것만으로 보안이 완성되지 않으며, 인증 정책·접근 범위·로그·방화벽과 함께 관리한다.

## 3. 원격 파일 전송(SCP)

~~~bash
scp report.txt labuser@backup-server:/BACKUP/
scp -r lab/ labuser@backup-server:/BACKUP/
~~~

서버에서 서버로 파일을 전송해 백업을 한 곳에 모으는 수업 실습이다. 파일 크기와 해시를 검증하고 권한을 제한한다.

## 4. 웹 서비스와 포트 확인

강의에서는 Apache(httpd) 및 nginx를 설치하고 HTTP 80 포트로 접근하는 과정에서 서버 내부의 서비스 상태와 외부 방화벽 설정을 구분했다.

~~~bash
sudo systemctl enable --now httpd
systemctl status httpd
curl -I http://localhost:80/
sudo ss -lntp | grep ':80'
~~~

내부 curl이 성공해도 원격 접속은 호스트 방화벽, 네트워크 경로, 라우터, 클라우드 보안그룹에 의해 차단될 수 있다. 외부 공개 시 HTTP는 HTTPS로 전환하고 필요한 포트만 허용한다.

## 5. firewalld 및 포트 정책

firewalld는 정책을 zone 및 service 등으로 관리한다. 런타임 규칙과 영구 설정은 구분된다. 강의에서는 HTTP 80을 추가·제거하고 reload 결과를 확인했다.

~~~bash
sudo firewall-cmd --get-active-zones
sudo firewall-cmd --list-all
sudo firewall-cmd --add-service=http --permanent
sudo firewall-cmd --reload
sudo firewall-cmd --list-all
~~~

테스트가 종료된 경우:

~~~bash
sudo firewall-cmd --remove-service=http --permanent
sudo firewall-cmd --reload
~~~

원문에는 `--add-port=80/tcp`와 `--add-service=http`가 함께 있었다. 동일 HTTP 서비스에 대한 허용 규칙이 중복될 수 있으므로 실제 필요한 방식 하나를 선택하고 제거 시에도 동일 방식을 사용한다. 관리 접속 정책까지 무조건 제거하거나 방화벽 전체를 끄지 않는다.

## 6. 네트워크 진단 체크리스트

| 현상 | 우선 확인 |
| --- | --- |
| hostname 접근 실패 | getent hosts, DNS, /etc/hosts |
| 원격 TCP 접근 실패 | ip route, ss, 서비스 리스닝 주소, 방화벽 |
| localhost만 접속 가능 | 서비스 바인딩 및 외부 접근 정책 |
| SSH 인증 실패 | sshd 설정, 공개키 권한, 계정 정책 및 로그 |
| 연결은 되지만 응답 없음 | HTTP 로그, 애플리케이션 오류, DB 연결 |

NAT와 로드밸런싱 실습은 [Network 학습 기록](/study/network/)에 이미 별도 글로 정리돼 있다.

## 참고

- [OpenSSH 매뉴얼](https://man.openbsd.org/sshd_config)
- [firewalld 공식 문서](https://firewalld.org/documentation/)
- [Network 학습 기록](/study/network/)
