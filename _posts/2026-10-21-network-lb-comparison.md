---
title: "04. HAProxy와 Nginx 로드밸런싱 비교"
date: 2026-10-21 00:00:00 +0900
categories: [Network]
tags: [haproxy, nginx]
study_order: 40
---

## 실습 단계
초기 실습은 NAT + HAProxy + Apache WEB 2대, 확장 프로젝트는 HAProxy와 Nginx를 비교하고 WEB 3대로 확장하는 구성이다. 서로 다른 시점의 실습 구성을 혼동하지 않는다.

~~~text
외부 요청 → NAT → HAProxy / Nginx → WEB1, WEB2, WEB3
~~~

| 분산 방식 | 기준 |
|---|---|
| Round Robin | 순차 선택 |
| Weighted | 가중치 (실습 5:3:1) |
| Least Connections | 현재 연결 수 |
| Source / IP hash | 출발지 IP 기반 |

HAProxy의 frontend는 요청을 받는 부분, backend는 서버 그룹이다. Nginx는 map과 upstream을 사용해 URL 파라미터에 따라 선택하는 구성을 다뤘다.

~~~bash
haproxy -c -f /etc/haproxy/haproxy.cfg
nginx -t
curl -I http://lab-lb:8080/
~~~

실제 서버를 구분하는 응답 페이지 및 헤더로 분산 결과를 확인한다. HAProxy의 HTTP active health check와 일반적인 Nginx OSS의 passive 장애 판단은 구분한다.

## 장애 분석
502가 발생하면 백엔드 접속, 서비스 수신 포트, SELinux 정책과 Nginx 오류 로그를 확인한다. LB가 단일 VM에 있다면 자체 장애는 별도의 이중화 설계가 필요하다.

[프로젝트 상세](/projects/nat-haproxy/) · [실습 전체 코드](https://github.com/gg-uks/NAT-Haproxy)

기록 출처: NAT+HAProxy정리, NGINX, 순서 요약.
