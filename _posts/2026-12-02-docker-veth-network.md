---
title: "05. Docker bridge, veth pair와 네트워크 통신"
date: 2026-12-02 00:00:00 +0900
categories: [Docker]
tags: [bridge, veth, network]
study_order: 50
---

## 네트워크 내부 동작
Docker의 Bridge Driver가 Linux 커널 기능을 이용해 veth pair를 구성한다. 가상 NIC 한쪽은 호스트의 브리지, 다른 쪽은 컨테이너의 network namespace에 연결된다.

~~~text
Host Linux
  docker0 (172.17.0.1)
    ├─ vethA ═══ eth0 [container A]
    └─ vethB ═══ eth0 [container B]
~~~

veth pair는 두 개의 인터페이스가 서로 연결된 구조다. 한쪽의 송신은 반대쪽의 수신으로 전달된다. 동일 브리지/서브넷의 통신에는 일반적으로 NAT가 필요하지 않다.

~~~bash
ip link show type veth
ip link show master docker0
docker network ls
docker network inspect bridge
ip route
~~~

Libnetwork는 네트워크 관리 계층이고 Netlink는 커널 네트워크 설정에 활용되는 인터페이스다. 실제 프레임 전달은 커널에서 처리한다.

## 외부 접속과 사용자 정의 bridge

~~~bash
docker network create app-net
docker run -d --name demo-web --network app-net -p 8001:80 nginx
docker network inspect app-net
curl http://localhost:8001
~~~

컨테이너 간에는 이름으로 통신할 수 있으며 외부 공개가 필요하지 않은 DB는 포트 publish를 생략할 수 있다. 다른 VM의 컨테이너와 연결하는 경우에는 overlay, 라우팅 또는 공개 서비스 엔드포인트가 필요하다.

기록 출처: Docker 2일차 Libnetwork/veth/커널 실습.
