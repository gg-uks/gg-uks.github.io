---
layout: page
title: "Docker 5일차 · CNM, Bridge, Overlay와 veth"
permalink: /library/notes/42fa3609799980bf88bff3bf072a144e/
render_with_liquid: false
toc: true
library_group: docker
library_order: 6
library_archive: false
library_empty: false
library_summary: "CNM, libnetwork, bridge/overlay, veth pair, ifindex/iflink, Service Discovery"
---

[← 기술 서재](/library/) · [과목 목차](/library/docker/) · [5일차 실습 기록](/posts/docker-day-5/)

## CNM (Container Network Model)

Docker의 네트워크 모델인 CNM은 컨테이너의 네트워크 격리와 연결을 추상화한다. libnetwork는 이 모델을 구현하는 Docker 네트워킹 구성 요소다.

| 구성 요소 | 역할 |
|---|---|
| Sandbox | 네트워크 namespace, 인터페이스, IP 및 라우팅 설정 등을 격리하는 환경 |
| Endpoint | Sandbox와 특정 Network를 연결하는 접점 |
| Network | 서로 연결된 Endpoint가 통신하는 논리적 네트워크 |

~~~text
Container A                   Container B
  Sandbox                      Sandbox
     |                            |
  Endpoint A                  Endpoint B
     +---------- Network ---------+
~~~

## Bridge와 Overlay

| 항목 | Bridge | Overlay |
|---|---|---|
| 통신 범위 | 단일 Docker 호스트 | 여러 Docker 호스트 |
| 구성 | Linux bridge 및 veth | 호스트 간 논리적 네트워크 (일반적으로 VXLAN) |
| 주 사용처 | 단일 호스트 서비스 | Swarm 기반 멀티 호스트 통신 |
| 격리 | 네트워크별 격리 | overlay 네트워크별 격리 |

서로 다른 bridge에만 연결된 컨테이너끼리는 기본적으로 직접 통신이 제한된다. 공개 포트 또는 별도의 라우팅/방화벽 구성을 통한 연결은 가능하다. Overlay는 기존 bridge를 무조건 연결하는 것이 아니라 여러 Docker 호스트 위에 공유 논리 네트워크를 만든다. 독립 컨테이너를 overlay에 연결하려면 Swarm 모드와 attachable 네트워크 구성이 필요하다.

## veth pair와 ifindex / iflink

veth는 양쪽이 연결된 가상 Ethernet 인터페이스 쌍이다. 일반적인 Linux bridge 네트워크에서 한쪽은 컨테이너 namespace의 eth0, 다른 한쪽은 호스트의 bridge에 연결된다.

~~~text
Container namespace            Host namespace
 eth0 (iflink = 241) <-------> vethdc3aced (ifindex = 241)
                                      |
                                    docker0
~~~

ifindex는 현재 인터페이스 식별 번호이고, veth의 iflink는 연결된 상대 인터페이스의 index를 나타낸다. 별도 강의 예시에서 두 값이 241이었다. myos4 실습에서는 eth0@if9와 iflink 9를 확인했다.

~~~bash
docker exec myos4 ip a show eth0
docker exec myos4 cat /sys/class/net/eth0/iflink
ip -o link show
bridge link show
~~~

## Linux bridge와 라우팅

bridge는 MAC 주소를 기준으로 L2 프레임을 전달한다. 외부 대역으로 나가는 패킷은 호스트의 IP 라우팅과 방화벽 및 필요한 경우 NAT를 거친다. docker0 자체가 IP 라우터 역할을 한다고 이해하면 부정확하다.

## 사용자 정의 bridge와 Service Discovery

~~~bash
docker network create mynet
docker network ls
docker network inspect mynet
ip route
~~~

실습에서는 mynet이 172.20.0.0/16 대역과 br-db6257adadb0 인터페이스를 생성했다. 사용자 정의 bridge의 장점은 격리와 내장 DNS를 이용한 컨테이너 이름 기반 통신이다. 동일 네트워크에 연결된 컨테이너는 이름 또는 alias로 서로를 찾을 수 있어 고정 IP를 일일이 관리할 필요가 줄어든다.

기본 bridge의 컨테이너 이름 자동 해석과 혼동하지 않아야 한다. 여러 네트워크에 컨테이너를 연결할 경우 각 네트워크마다 인터페이스와 IP가 할당될 수 있으며, 불필요한 연결은 격리 범위를 넓히므로 필요한 네트워크만 사용한다.

실습 명령과 실제 출력은 [5일차 실습 기록](/posts/docker-day-5/)에 정리했다.

## 참고 자료

- [Docker network drivers](https://docs.docker.com/engine/network/drivers/)
- [Bridge network driver](https://docs.docker.com/engine/network/drivers/bridge/)
- [Overlay network driver](https://docs.docker.com/engine/network/drivers/overlay/)
- [veth(4)](https://man7.org/linux/man-pages/man4/veth.4.html)
