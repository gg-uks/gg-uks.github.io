---
title: "01. OSI, NIC, IP 주소와 SSH 연결"
date: 2026-10-15 00:00:00 +0900
categories: [Network]
tags: [osi, ssh, network]
study_order: 10
---

## OSI 7계층
| 계층 | 대표 역할 |
|---|---|
| 7 Application | HTTP, DNS 등 응용 통신 |
| 6 Presentation | 데이터 표현 |
| 5 Session | 세션 관리 |
| 4 Transport | TCP/UDP |
| 3 Network | IP와 라우팅 |
| 2 Data Link | MAC, Ethernet |
| 1 Physical | 물리 신호 |

실제 TCP/IP 모델과 OSI 계층은 완전히 일대일 대응하지 않는다. 장애 분석에서는 NIC, IP, 경로, 포트, 서비스 순으로 범위를 좁힌다.

~~~bash
ip -br link
ip -br addr
ip route
ip neigh
ping -c 2 10.10.0.1
getent hosts lab-server
ss -lntp
~~~

ping은 ICMP 응답을 확인하며 특정 TCP 서비스의 정상 여부를 증명하지는 않는다.

## 원격 접속
MobaXterm의 SSH/SFTP와 WinSCP를 사용해 VM에 접속하고 파일을 전달했다. hostname 또는 IP 주소를 이용할 수 있다.

~~~bash
ssh labuser@lab-server
scp report.txt labuser@backup-server:/home/labuser/
~~~

기록 출처: OSI, VI 편집기, Linux 설치 필기. 주소는 공개용 예시로 바꿨다.
