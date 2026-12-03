---
title: "NAT와 HAProxy, Nginx 로드밸런싱 실습"
date: 2026-12-03 00:00:00 +0900
categories: [Network]
tags: [nat, haproxy, nginx, iptables]
study_order: 0
---

외부에서는 하나의 주소로 접속하고 내부에서는 여러 웹 서버로 요청을 분산시키는 구조를 구성했다. NAT와 로드밸런서가 각각 무엇을 하는지 구분하는 것이 이번 실습의 핵심이었다.

## 구성

~~~text
Client
  |
NAT Gateway
  |
HAProxy / Nginx
  |------- Web 1
  |------- Web 2
  +------- Web 3
~~~

| 기술 | 역할 |
|---|---|
| DNAT | 요청의 목적지 주소 또는 포트 변경 |
| SNAT | 출발지 주소 변경 |
| HAProxy | 백엔드 서버에 요청 분산 |
| Nginx | 리버스 프록시 및 로드밸런싱 |

## NAT 규칙 예시

아래 주소는 공개용 예시로 대체했다. 실제 환경에서는 IP forwarding과 방화벽의 FORWARD 정책, 응답 경로도 확인해야 한다.

~~~bash
sudo iptables -t nat -A PREROUTING -p tcp \
  -d 192.0.2.10 --dport 80 \
  -j DNAT --to-destination 10.10.0.10:80
sudo iptables -t nat -L -n -v
~~~

## 분산 알고리즘

| 방식 | 분산 기준 |
|---|---|
| roundrobin | 순서대로 요청 분산 |
| weighted | 서버별 가중치 |
| leastconn | 현재 연결 수가 적은 서버 우선 |
| source | 출발지 주소 기반 |

HAProxy와 Nginx를 각각 구성하고 요청을 반복해서 어느 서버로 전달되는지 확인했다. Nginx에서는 요청 파라미터에 따라 upstream을 선택하는 방식도 다뤘다.

~~~bash
for i in $(seq 1 10); do
  curl -s http://192.0.2.10/
done
~~~

## 장애 확인

백엔드 중 하나를 중단하고 헬스체크가 실패한 서버로 새로운 요청이 전달되지 않는지 확인하는 방식으로 검증한다. Nginx 오픈소스의 기본 upstream 장애 감지와 HAProxy의 능동 헬스체크는 동작 방식이 다르다.

단순히 접속이 되는지만 보는 것보다 실제로 어떤 백엔드에 요청이 도착했는지 응답이나 로그로 확인하는 편이 정확하다.
