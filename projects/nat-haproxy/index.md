---
layout: page
title: "NAT · HAProxy · Nginx 로드밸런싱"
permalink: /projects/nat-haproxy/
mermaid: true
---

[← 프로젝트 목록](/projects/) · [GitHub 원본](https://github.com/gg-uks/NAT-Haproxy)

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

## 6. 개선할 부분

실서비스라면 LB 이중화, TLS, 관리 페이지 접근 제어, 방화벽 규칙 영구 저장, 부하 테스트 결과 기록이 필요하다.

## 7. 원본 자료

[전체 구축 매뉴얼 및 설정 코드](https://github.com/gg-uks/NAT-Haproxy/blob/main/README.md)
