---
layout: page
title: "OSI와 네트워크 연결"
permalink: /library/notes/3faa36097999805a9f95de74e2ca52f9/
render_with_liquid: false
toc: true
library_group: linux
library_order: 3
library_archive: false
library_empty: false
library_summary: "OSI 계층, 호스트 이름, SSH"
---

[← 기술 서재](/library/) · [과목 목차](/library/linux/)

OSI 계층, 호스트 이름, SSH.

## 핵심 정리

- 호스트 이름과 IP 주소, 통신 경로는 서로 다른 설정이다.
- 원격 접속 시 NIC·IP·라우팅·포트·서비스를 순서대로 확인한다.

## 세부 필기와 실습

LAN카드 → NIC카드 → 네트워크 인터페이스 카드 network interface card


복제후 hostname 및 ip 변경
hostnamectl set-hostname `server3.cloud.com`  -호스트네임 변경
hostname  - 지금호스트네임이 뭔지
ifconfig  - 인터페이스 구성
ping 192.0.2.1 -c 2   - 핑테스트 카운트 2번
ping 8.8.8.8 -c 2  -구글 DNS 변

ping 이란 Packet Internet Gropher

DNS 192.126.63.1\~3  —— KT DNS

198.51.100.50


브릿지모드 로 네부네트워크끼리 같이 쓰고 싶을때


터미널에서 설정하는방법 


yum -y install openssh-server

systemctl start sshd

systemctl status sshd

vi /etc/ssh/sshd\_config

vi 들어가서 PermitRootLoing yes


세션클릭 → SSH 


윈드서퍼 새사이트 누른후 SCP 선택 
호스트 이름 192.0.2.101
사용자 이름 root
[공개 제외: 인증·접속 관련 내용]


분산시스템 → cluster → Kubernetes

---

[과목 목차로 돌아가기](/library/linux/)
