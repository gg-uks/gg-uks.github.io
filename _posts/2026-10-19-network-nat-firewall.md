---
title: "02. NAT, iptables와 firewalld 자동화"
date: 2026-10-19 00:00:00 +0900
categories: [Network]
tags: [nat, iptables, firewalld]
study_order: 20
---

## 주소 변환과 체인
SNAT는 출발지 주소, DNAT는 목적지 주소를 변경한다. MASQUERADE는 송신 인터페이스 주소를 사용하는 SNAT 방식이다.

| 구분 | 역할 |
|---|---|
| PREROUTING | 라우팅 결정 전 처리, DNAT 등에 활용 |
| INPUT | 로컬 호스트로 들어오는 트래픽 |
| FORWARD | 다른 호스트로 전달하는 트래픽 |
| OUTPUT | 로컬 호스트에서 생성한 트래픽 |
| POSTROUTING | 송신 직전 처리, SNAT 등에 활용 |

~~~bash
sysctl net.ipv4.ip_forward
sudo iptables -L -n -v
sudo iptables -t nat -L -n -v
sudo firewall-cmd --get-active-zones
sudo firewall-cmd --list-all
~~~

DNAT만 설정하면 반환 패킷 경로가 어긋날 수 있다. 라우팅, FORWARD 규칙 및 필요 시 SNAT를 함께 검토한다.

## firewalld 스크립트 실습
원본 fw_enavle.sh, fw_disable.sh는 서비스명·포트·프로토콜을 입력받아 허용/제거하고 reload하는 방식이다. 다음 예시는 현재 규칙을 확인하는 부분부터 구성했다.

~~~bash
#!/usr/bin/env bash
read -rp 'Port: ' port
read -rp 'Protocol (tcp/udp): ' proto
[[ "$port" =~ ^[0-9]+$ ]] && (( 10#$port >= 1 && 10#$port <= 65535 )) || exit 1
[[ "$proto" == tcp || "$proto" == udp ]] || exit 1
sudo firewall-cmd --query-port="$port/$proto"
~~~

실제 허용은 관리 대상 zone과 접근 출발지를 검토한 후 수행한다. iptables 스크립트에서는 -C로 기존 규칙 확인, -I 또는 -A로 추가, -D로 삭제를 학습했다. firewalld와 직접 iptables 규칙을 혼용하면 정책 적용 및 영구 저장이 달라질 수 있다.

기록 출처: 리눅스 서버 운용, NAT+HAProxy 정리.
