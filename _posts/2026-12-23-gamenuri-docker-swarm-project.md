---
title: "4번째 프로젝트 기록: 겜누리 Docker Swarm 및 DevSecOps"
date: 2026-12-23 00:00:00 +0900
categories: [Projects]
tags: [docker, swarm, devsecops, networking, harbor, cicd, monitoring]
study_order: 30
mermaid: true
---

기존 게임 가격 비교 서비스 겜누리를 Docker 이미지 기반으로 구성하고 단일 Compose 환경과 다중 VM Swarm 환경으로 전환한 팀 프로젝트다. 2026년 12월 17일의 저장소 스냅샷을 기준으로 정리했다.

## 구성

~~~mermaid
flowchart LR
  U["사용자"] --> H["HAProxy"]
  H --> N["Nginx / app1·app2"]
  N --> A["FastAPI 도메인별 서비스 5개"]
  A --> D["MariaDB / MongoDB / Valkey / ES"]
  A --> K["Kafka"]
  K --> R["Refiner / Connect"]
  R --> D
~~~

Swarm은 매니저 3대와 워커 6대, 별도의 DevOps 서버로 구축했다. 매니저는 Raft 상태를 관리하고, app 노드는 무상태 서비스를, data 노드는 상태 저장 서비스를 맡는다. Compose 단일 VM과 Swarm은 동일한 진입 IP를 사용하므로 실습 환경에서는 동시에 켜지 않는다.

## 개인 기여

- 공통 Swarm 스택을 Compose/Swarm별 설정으로 생성하는 렌더러 추가.
- 서비스 역할별 네트워크 분리, IPAM·MTU 및 encrypted overlay 설계.
- DOCKER-USER 기반 publish 접근 제어 후보, Compose secret 파일 보호, CI 및 렌더링 검증 코드 추가.

개인 업무는 [최초 구현 커밋](https://github.com/gg-uks/Dokcer_Project/commit/08d4ab18c216756505ffc6387737c083cf7175e6)과 [보안·검증 보강 커밋](https://github.com/gg-uks/Dokcer_Project/commit/424c730c3fd1c59ae0887a85099cee3b5ea10a3e)을 기준으로 기록했다.

## 실제 운영 기록 (팀)

| 항목 | 확인값 |
| --- | --- |
| Swarm | VM 9대, 서비스 52개 |
| HTTPS | /api/health 200, app1/app2 분산 응답 |
| 복원 | 단일 환경 백업을 Swarm으로 복원하는 데 80초 |
| 자동 배포 | backend 1.0.3 → 1.0.5, 6개 서비스 교체 |
| 단일 VM Locust | 사용자 50명 실패율 0%, 100명 단계에서 35.2% 실패 |

다중 노드 Swarm과 단일 환경의 동일 조건 성능 비교는 완료되지 않았으며, Swarm app 노드 방화벽 적용도 후속 과제다.

## 커스텀 NOC 모니터링

[![겜누리 커스텀 종합 상황판](/assets/portfolio-viewer/gamenuri/monitoring/overview.webp)](/assets/portfolio-viewer/gamenuri/monitoring.html)

2026년 12월 18일 운영 캡처. 종합 상황판, 3D 아키텍처, 네트워크, 컨테이너, 롤링 배포, 로그를 커스텀 화면에서 확인할 수 있도록 구성했다. 표시된 수치는 캡처 시점의 기록이다.

[모니터링 화면 6종 열람](/assets/portfolio-viewer/gamenuri/monitoring.html)

[상세 포트폴리오 및 아키텍처]({{ '/projects/gamenuri-docker/' | relative_url }}) · [원본 GitHub 스냅샷](https://github.com/gg-uks/Dokcer_Project/tree/main-snapshot-2026-12-17)
