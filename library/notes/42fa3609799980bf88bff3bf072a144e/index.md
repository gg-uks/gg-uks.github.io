---
layout: page
title: "Docker 5일차 · CNM, Bridge, Overlay, veth, DNS와 로드밸런서"
permalink: /library/notes/42fa3609799980bf88bff3bf072a144e/
render_with_liquid: false
toc: true
library_group: docker
library_order: 6
library_archive: false
library_empty: false
library_summary: "CNM, bridge/overlay, veth, ifindex/iflink, Docker DNS 5단계, Service Discovery, ALB/NLB"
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
| 주 사용처 | 단일 호스트 서비스 | 멀티 호스트 통신 |
| 격리 | 네트워크별 격리 | overlay 네트워크별 격리 |

서로 다른 bridge에만 연결된 컨테이너끼리는 기본적으로 직접 통신이 제한된다. 공개 포트 또는 별도의 라우팅/방화벽 구성을 통한 연결은 가능하다. Overlay는 기존 bridge를 무조건 연결하는 것이 아니라 여러 Docker 호스트 위에 공유 논리 네트워크를 만든다. 실제 멀티 호스트 연결에는 별도의 클러스터 네트워크 구성이 필요하다.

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

### Docker DNS의 동작 과정

Service Discovery는 컨테이너의 IP 주소를 직접 관리하는 대신 이름으로 상대 컨테이너를 찾는 기능이다. 사용자 정의 네트워크에서는 Docker 내장 DNS가 이름과 IP 주소의 매핑을 관리한다.

강의 자료의 예시 구성은 다음과 같다. 앞에서 생성한 mynet의 실제 IP 할당 결과와는 별개의 설명용 예시다.

| 컨테이너 | IP 주소 | 소속 네트워크 |
|---|---|---|
| c1 | 172.18.0.2 | Network A |
| c2 | 172.18.0.3 | Network A |
| myweb | 172.19.0.8 | Network B |

~~~text
Network A
  c1 (172.18.0.2)
    |
    | ① ping c2 : 이름 해석 요청
    v
  DNS resolver (/etc/resolv.conf)
    |
    | ② c2 조회
    v
  Docker 내장 DNS (127.0.0.11)
    | ③ 공통 네트워크의 이름-IP 매핑 확인
    |
    +---- ④ 172.18.0.3 반환 ----> c1
                                   |
                                   | ⑤ ICMP 패킷 전송
                                   v
                               c2 (172.18.0.3)

Network B
  myweb (172.19.0.8) — Network A와 별도로 구성
~~~

1. **이름 해석 요청:** c1에서 `ping c2`를 실행하면 시스템의 이름 해석 기능을 통해 c2의 IP 주소를 찾는다.
2. **DNS 질의:** 로컬에서 이름을 해석하지 못하면 컨테이너에 설정된 Docker 내장 DNS로 질의한다.
3. **매핑 확인:** Docker DNS는 요청 컨테이너와 공통으로 연결된 네트워크의 이름 및 alias 정보를 확인한다. 컨테이너 이름은 `--name`, 네트워크 별칭은 `--network-alias`로 설정할 수 있다.
4. **IP 주소 반환:** c1과 c2는 같은 네트워크에 속하므로 c2의 IP 주소인 172.18.0.3을 반환한다.
5. **실제 통신:** ping은 반환된 IP 주소를 목적지로 ICMP 패킷을 전송한다. DNS는 주소를 찾는 역할을 하고 실제 패킷 전송은 별도로 이루어진다.

공통 네트워크가 없는 myweb은 이 네트워크의 컨테이너 이름으로 자동 검색되지 않는다. 기본 bridge(docker0) 역시 사용자 정의 bridge와 달리 자동 이름 해석을 기본 제공하지 않는다.

### DNS 설정과 통신 확인

~~~bash
# 컨테이너 내부 DNS 설정 조회
docker exec c1 cat /etc/resolv.conf

# 이름 기반 통신 확인 (ping이 설치된 경우)
docker exec c1 ping -c 3 c2

# 실습에서 생성한 사용자 정의 네트워크의 연결 정보 조회
docker network inspect mynet
~~~

사용자 정의 네트워크에서 확인할 수 있는 내장 DNS 설정 예시:

~~~text
nameserver 127.0.0.11
~~~

127.0.0.11은 컨테이너 내부에서 사용하는 Docker 내장 DNS 주소다. 호스트의 /etc/resolv.conf 자체가 컨테이너 이름의 매핑 테이블이라는 의미는 아니다.

위 명령은 강의 필기에 추가된 확인 방법이다. 현재 기록에는 c1/c2의 실제 ping 및 resolv.conf 출력이 없으므로 실행 성공 결과로 단정하지 않는다. 이름 해석이 성공하더라도 애플리케이션의 포트나 서비스 상태, ICMP 허용 여부 등에 따라 통신 결과는 달라질 수 있다.

### Service Discovery를 사용하는 이유

- 컨테이너 IP를 일일이 기억하거나 고정할 필요가 줄어든다.
- 컨테이너 재생성 후 동일한 이름이나 alias가 유지되면 다시 이름을 조회해 변경된 IP로 연결할 수 있다.
- 애플리케이션과 데이터베이스 간 연결 설정을 단순화할 수 있다.
- 사용자 정의 네트워크별로 서비스 이름 해석 범위를 구분할 수 있다.

실습 명령과 실제 출력은 [5일차 실습 기록](/posts/docker-day-5/)에 정리했다.

## ALB와 NLB

로드밸런서는 여러 서버에 요청을 분산하여 특정 서버에 부하가 집중되지 않도록 한다. 강의에서는 처리하는 프로토콜과 계층에 따라 ALB와 NLB를 구분했다.

| 구분 | ALB (Application Load Balancer) | NLB (Network Load Balancer) |
|---|---|---|
| 동작 계층 | L7 (애플리케이션 계층) | L4 (전송 계층) |
| 대표 프로토콜 | HTTP / HTTPS | TCP / UDP |
| 분산 기준 | HTTP 경로, 호스트 등 요청 내용 | IP, 포트 등 연결 정보 |
| 활용 예시 | 웹 서버, HTTP API | TCP/UDP 기반 서비스 |

ALB는 HTTP 요청의 내용을 기반으로 분산할 수 있고, NLB는 주로 네트워크 연결 단위로 분산한다. 이는 강의에서 정리한 개념이며 이번 실습에서 로드밸런서를 구축하거나 동작을 검증한 것은 아니다.

## 참고 자료

- [Docker network drivers](https://docs.docker.com/engine/network/drivers/)
- [Bridge network driver](https://docs.docker.com/engine/network/drivers/bridge/)
- [Overlay network driver](https://docs.docker.com/engine/network/drivers/overlay/)
- [veth(4)](https://man7.org/linux/man-pages/man4/veth.4.html)
- [AWS Elastic Load Balancing — ALB와 NLB](https://docs.aws.amazon.com/elasticloadbalancing/latest/APIReference/Welcome.html)
