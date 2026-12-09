---
layout: page
title: "Docker 6일차 · L4/L7, Reverse Proxy와 서비스 배포"
permalink: /library/notes/430a3609799980819205e5b9e9ef7541/
render_with_liquid: false
toc: true
library_group: docker
library_order: 7
library_archive: false
library_empty: false
library_summary: "L4/L7, Hang, Reverse Proxy, Compose, Swarm Routing Mesh"
---

[← 기술 서재](/library/) · [과목 목차](/library/docker/) · [6일차 실습 기록](/posts/docker-day-6/)

## 핵심 개념

| 용어 | 개념 |
|---|---|
| L4 LB | TCP/UDP 연결과 주소·포트 기반 트래픽 분산 |
| L7 LB | HTTP 경로, Host 등 애플리케이션 요청 기반 분산 |
| Hang | 프로세스가 살아 있지만 응답하지 않는 상태 |
| Reverse Proxy | 클라이언트 대신 내부 서비스에 요청을 전달하는 진입점 |
| Compose | YAML로 여러 컨테이너 서비스를 정의하고 실행 |
| EXPOSE | 이미지의 포트 정보이며 호스트 공개 설정이 아님 |
| Routing Mesh | Swarm ingress published port를 여러 노드에서 접근하도록 구성 |

노션의 원래 필기는 L4/L7 및 Hang 중심이다. 나머지는 해당 시기 실습 대화에 근거한 복습 개념이다. 백엔드는 같은 사용자 정의 네트워크에서 서비스 이름과 내부 포트로 연결하며 불필요한 published port를 줄인다. 프로세스 상태와 애플리케이션 응답 상태는 구분한다.

구성 예시와 오류 해결은 [6일차 실습 기록](/posts/docker-day-6/)에서 확인한다.
