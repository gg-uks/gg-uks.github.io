---
layout: page
title: "OSI 및 원격 접속"
permalink: /library/linux-network/osi/
toc: true
render_with_liquid: false
---

[← Linux & Network 목차](/library/linux-network/) · [기술 서재](/library/)

> Notion 원본 필기. LAB-IP는 실제 실습 주소를 가린 표기입니다. 인증정보 및 첨부 이미지 일부를 제외했습니다. 원문 실습 명령은 실행 전 환경을 확인하세요.

LAN카드 → NIC카드 → 네트워크 인터페이스 카드 network interface card



> [원본 첨부 이미지 — 공개 검토 전]



복제후 hostname 및 ip 변경  
hostnamectl set-hostname [server3.cloud.com](http://server3.cloud.com)  -호스트네임 변경  
hostname  - 지금호스트네임이 뭔지  
ifconfig  - 인터페이스 구성  
ping LAB-IP-56-1 -c 2   - 핑테스트 카운트 2번  
ping 8.8.8.8 -c 2  -구글 DNS 변

ping 이란 Packet Internet Gropher

DNS 192.126.63.1\~3  —— KT DNS  
  
LAB-IP-0-50

  
브릿지모드 로 네부네트워크끼리 같이 쓰고 싶을때



> [원본 첨부 이미지 — 공개 검토 전]





> [원본 첨부 이미지 — 공개 검토 전]






터미널에서 설정하는방법 


yum -y install openssh-server

systemctl start sshd

systemctl status sshd

vi /etc/ssh/sshd\_config

vi 들어가서 PermitRootLoing yes



> [원본 첨부 이미지 — 공개 검토 전]







> [원본 첨부 이미지 — 공개 검토 전]




세션클릭 → SSH 




> [원본 첨부 이미지 — 공개 검토 전]







> [원본 첨부 이미지 — 공개 검토 전]



> [인증 정보 또는 민감한 값 포함 가능성이 있는 줄 생략]



분산시스템 → cluster → Kubernetes
