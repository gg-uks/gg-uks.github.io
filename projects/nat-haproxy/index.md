---
layout: page
title: "NAT · HAProxy · Nginx 로드밸런싱"
permalink: /projects/nat-haproxy/
mermaid: true
toc: true
---

{% include engineer-case-header.html id="nat-haproxy" %}

| 구분 | 내용 |
| --- | --- |
| 기간 | 2026년 10월 |
| 형태 | 팀 인프라 실습 |
| 목표 | 외부 단일 접점을 통한 내부 웹 서버 접근 및 요청 분산 |
| 환경 | Linux VM, VirtualBox, iptables, HAProxy, Nginx |
| 관제 | Prometheus, node_exporter, Grafana |

## 1. 프로젝트 개요

외부 클라이언트가 각각의 내부 웹 서버에 직접 접속하는 대신 NAT 게이트웨이와 로드밸런서를 거쳐 접근하도록 구성했다. HAProxy와 Nginx를 같은 환경에서 비교하고, URL 파라미터로 분산 방식을 선택할 수 있도록 했다.

## 2. 아키텍처

<div class="cv-case-header" style="padding:0!important;border:0!important">{% include project-lanes.html id="nat-haproxy" %}</div>

~~~mermaid
flowchart TD
    C[외부 클라이언트] --> N[NAT Gateway]
    N -->|80| H[HAProxy]
    N -->|8080| X[Nginx LB]
    H --> W1[WEB 1]
    H --> W2[WEB 2]
    H --> W3[WEB 3]
    X --> W1
    X --> W2
    X --> W3
    P[Prometheus] --> G[Grafana]
    W1 -. 메트릭 .-> P
    W2 -. 메트릭 .-> P
    W3 -. 메트릭 .-> P
~~~

> 두 로드밸런서는 같은 LB VM에 위치하며, 로드밸런서 자체를 이중화한 구성은 아니다.

## 3. 구성 및 실습 범위

| 영역 | 구현 및 확인 항목 |
| --- | --- |
| NAT | DNAT, FORWARD, MASQUERADE 및 중복 규칙 검사 스크립트 |
| HAProxy | ACL, HTTP 헬스체크, roundrobin, weighted, leastconn, source |
| Nginx | map과 upstream, proxy_pass, 응답 헤더로 선택 서버 표시 |
| Web | 서로 다른 서버 식별 페이지를 3대에 배치 |
| 관제 | node_exporter, Prometheus, Grafana로 자원 및 트래픽 확인 |

원본 README에는 개인별 역할 분담이 명시되어 있지 않아 위 표는 팀 실습 범위로 기록했다.

## 4. 문제 해결

**Nginx에서 백엔드 연결이 거부되는 문제**

- 방화벽 포트가 열려 있어도 SELinux 정책에 의해 연결이 거부될 수 있다.
- Nginx 오류 로그의 Permission denied와 SELinux 상태를 확인했다.
- 필요한 정책인 httpd_can_network_connect를 조정하고 백엔드 접근을 다시 확인하는 방식으로 해결했다.

**HAProxy와 Nginx의 수신 포트 충돌 방지**

HAProxy는 80, Nginx 로드밸런서는 8080, Nginx 로컬 기본 페이지는 8081로 분리했다.

## 5. 검증

| 확인 항목 | 확인 방법 |
| --- | --- |
| 웹 서버 연결 | 각 서버의 HTTP 응답 확인 |
| 분산 동작 | 반복 요청 후 응답 서버별 집계 |
| 가중치 | 5:3:1 설정에 따른 분산 경향 확인 |
| 장애 상황 | WEB3 중지, HAProxy 상태 확인, 서비스 재시작 |
| 운영 상태 | 메트릭 및 네트워크 트래픽 관찰 |

위 항목은 README에 명시된 테스트 절차다. 원본에 재현 가능한 테스트 절차는 있으나 이번 정리에서 정확한 처리량이나 장애 전환 시간의 실측 증빙은 확인하지 못했다.

## 6. 상세 구축 기록

### 네트워크와 포트 구성

| 구성 요소 | 역할 및 연결 |
| --- | --- |
| NAT VM | 외부 LAN과 Host-Only 내부망 연결, IPv4 포워딩 |
| LB VM | HAProxy 80, Nginx LB 8080, 로컬 기본 페이지 8081 |
| WEB1~3 | Nginx HTTP 80, 서버 식별 HTML |
| 관제 | Prometheus 수집, Grafana 시각화, 각 서버 node_exporter |

NAT 외부 주소는 실습 LAN의 사설 주소였으며 공인 인터넷 공개를 의미하지 않는다.

### 구성 순서

1. VM의 NIC, IP, 라우팅, 방화벽 관리 방식 확인.
2. WEB1~3에 Nginx 설치 및 서로 다른 식별 페이지 구성.
3. LB VM에 HAProxy 및 Nginx 설치, 포트 충돌 제거.
4. HAProxy ACL과 Nginx map으로 알고리즘 선택, upstream 구성.
5. NAT VM에서 IP forwarding과 DNAT/FORWARD/MASQUERADE 설정.
6. 외부 PC에서 반복 요청, 응답 헤더와 서버별 페이지 확인.
7. 장애 상황 및 복구 확인, 모니터링 구성.

### 알고리즘 비교

| 기준 | HAProxy | Nginx |
| --- | --- | --- |
| 순환 | roundrobin | 기본 round robin |
| 가중치 | weight 5 / 3 / 1 | weight=5 / 3 / 1 |
| 연결 수 | leastconn | least_conn |
| 클라이언트 기반 | source | ip_hash |

동일한 분산 목적이더라도 source와 ip_hash의 구현은 다르다. NAT에서 출발지 주소를 변환하면 LB가 보는 클라이언트 주소도 달라질 수 있다.

### 실제 설정의 핵심

~~~nginx
map $arg_algo $selected_backend {
    default     web_roundrobin;
    roundrobin  web_roundrobin;
    weighted    web_weighted;
    leastconn   web_leastconn;
    source      web_source;
}
~~~

Nginx는 응답에 X-LB-Algorithm과 X-LB-Upstream 헤더를 추가하도록 구성했다. 어떤 분산 그룹과 실제 백엔드를 선택했는지 확인하기 위한 설정이다.

### NAT 스크립트 설계

~~~text
입력: NAT 외부 주소, LB 내부 주소, TCP 포트
  -> 입력 형식 검사
  -> 기존 규칙 확인 (-C)
  -> DNAT (PREROUTING)
  -> FORWARD (신규 연결과 반환 패킷)
  -> MASQUERADE (POSTROUTING)
  -> 규칙 및 패킷 카운터 확인
~~~

원본 실습 문서의 스크립트는 중복 규칙 추가를 방지한다. 규칙의 영구 저장은 별도 관리가 필요하다.

### 모니터링 및 부하 확인

Prometheus와 Grafana, node_exporter를 구성하는 절차를 문서화했다. CPU, 메모리, 디스크, 네트워크 수신·송신량을 구분해 보는 것이 목적이었다. stress/stress-ng 부하 테스트 절차도 포함되어 있다.

| 확인 대상 | 원본에 있는 내용 |
| --- | --- |
| Prometheus | 서비스 계정, systemd, 수집 대상, 설정 검사 |
| Grafana | 설치, 데이터 소스, 대시보드 import |
| node_exporter | NAT / LB / WEB1~3 메트릭 |
| 부하 | CPU stress 실행 예시 |

### 운영 점검 명령

~~~bash
haproxy -c -f /etc/haproxy/haproxy.cfg
nginx -t
ss -nltp
ip route
iptables -t nat -L -n -v
iptables -L FORWARD -n -v
getsebool httpd_can_network_connect
~~~

실습에서 사용하는 명령이며, 실제 운영 서버에서는 현재 정책을 확인하고 변경해야 한다.

## 7. 개선할 부분

실서비스라면 LB 이중화, TLS, 관리 페이지 접근 제어, 방화벽 규칙 영구 저장, 부하 테스트 결과 기록이 필요하다.

## 8. 전체 원본 문서

| 자료 | 내용 |
| --- | --- |
| [README 전체](https://github.com/gg-uks/NAT-Haproxy/blob/main/README.md) | 전체 네트워크, HAProxy/Nginx, NAT 스크립트, 검증, 관제, 부하 테스트 |
| [프로젝트 저장소](https://github.com/gg-uks/NAT-Haproxy) | 원본 문서 및 이력 |


[전체 구축 매뉴얼 및 설정 코드](https://github.com/gg-uks/NAT-Haproxy/blob/main/README.md)
