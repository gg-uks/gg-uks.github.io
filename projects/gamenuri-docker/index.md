---
layout: page
title: "겜누리 | Docker Swarm · DevSecOps 컨테이너화"
permalink: /projects/gamenuri-docker/
mermaid: true
toc: true
---

{% include engineer-case-header.html id="gamenuri-docker" %}

| 구분 | 내용 |
| --- | --- |
| 프로젝트 | 4번째 팀 프로젝트 — 겜누리 Docker 컨테이너화 |
| 기간 | 2026년 12월 (12월 17일 스냅샷 기준) |
| 이전 환경 | 게임 가격 비교 서비스, VM 17대 / systemd |
| 전환 환경 | 물리 PC 2대, Swarm VM 9대(매니저 3대 + 워커 6대), 별도 DevOps VM; 비교 환경은 node0 단일 Compose |
| 개인 기여 | Compose/Swarm 렌더러와 네트워크·DevSecOps 운영 설계, secrets 파일 보호, CI 검증 코드 |
| 원본 | [Dokcer_Project 스냅샷](https://github.com/gg-uks/Dokcer_Project/tree/main-snapshot-2026-12-17) |

## 1. 문제와 목표

기존 게임 가격 비교 서비스는 VM별로 애플리케이션·데이터베이스·수집기·모니터링을 설치하고 systemd로 관리했다. 이를 이미지 기반 배포로 전환해 환경 차이를 줄이고, 무상태 서비스는 복제·배치하며 상태 저장 서비스는 데이터 지속성을 유지하는 것이 목표였다.

- 기존 React/FastAPI 및 데이터 파이프라인의 기능을 유지하면서 컨테이너화한다.
- 동일한 서비스 카탈로그와 이미지를 이용해 단일 VM Compose 및 다중 VM Swarm 설정을 생성한다.
- URL 경로에 따라 API를 도메인별 5개 서비스로 분리하고 서비스별 장애 영향을 줄인다.
- 서비스망 분리, 비밀 관리, 이미지 검사, 자동 배포, 지표·로그 관제를 연결한다.

## 2. 전체 아키텍처 (팀)

<div class="cv-case-header" style="padding:0!important;border:0!important">{% include project-lanes.html id="gamenuri-docker" %}</div>

~~~mermaid
flowchart TD
    U["Client"] -->|"HTTPS"| H["HAProxy / app1"]
    H -->|"8080"| F1["Nginx / app1"]
    H -->|"8080"| F2["Nginx / app2"]
    F1 --> V["Swarm 서비스 VIP"]
    F2 --> V
    subgraph APP["App worker: app1 / app2"]
      V --> A["user-svc"]
      V --> B["game-svc"]
      V --> C["price-svc"]
      V --> D["review-svc"]
      V --> E["event-svc"]
    end
    subgraph DATA["Data workers: data1 / data2 / data3"]
      MDB[("MariaDB Primary / Replica")]
      MONGO[("MongoDB Replica Set")]
      ES[("Elasticsearch")]
      CACHE[("Valkey")]
      K["Kafka / Connect"]
    end
    A --> MDB
    A --> CACHE
    B --> ES
    B --> MDB
    C --> MDB
    D --> MONGO
    E --> K
    E --> ES
    COL["수집기"] --> K
    K --> REF["Refiner / Connect"]
    REF --> MDB
    REF --> MONGO
    MONGO -->|"Monstache"| ES
    APP -. 지표 .-> MON["mon1: Prometheus / Grafana / Loki"]
    DATA -. 지표 .-> MON
    MON --> ALERT["Alertmanager / AI Monitor / Slack"]
    CI["별도 DevOps VM: Gitea / CI / Harbor"] -. 이미지 배포 .-> APP
~~~

*12월 16일 구축 기록과 12월 17일 스냅샷을 바탕으로 주요 데이터·요청 흐름을 단순화했다. Swarm의 서비스 VIP는 서비스별로 존재하며 위 그림에서는 한 상자로 표현했다. 관리 주소와 자격증명은 생략했다.*

### 노드 배치 (12월 16일 팀 구축 기록)

| 구분 | 노드 | 역할 |
| --- | --- | --- |
| Control plane | mgr1, mgr2, mgr3 | Raft 매니저 3대, mgr1 active / 나머지 drain |
| App worker | app1, app2 | Nginx와 도메인별 API, 수집 작업 및 Kafka 투표자 |
| Data worker | data1 | MariaDB Primary, MongoDB Primary, Valkey, Kafka1 |
| Data worker | data2 | Elasticsearch, Monstache, MongoDB Secondary, Kafka2 |
| Data worker | data3 | MariaDB Replica, MongoDB Secondary, Kafka3, Refiner, Backup |
| Monitoring | mon1 | Prometheus, Grafana, Alertmanager, Loki, AI Monitor, Portainer |
| DevOps (Swarm 외부) | devops | Gitea, Harbor, CI runner |

상태가 없는 앱은 `role=app` 라벨과 zone을 사용해 배치한다. 데이터 파일이 로컬 볼륨·바인드 마운트에 묶인 DB/정제기 등은 hostname으로 고정한다. 3대 매니저의 Raft 과반은 2대다. 두 물리 PC에는 2:1로 매니저를 배치하므로 과반이 위치한 물리 PC 전체 장애까지 견디는 구조는 아니다.

## 3. 개인 기여 — 네트워크 및 DevSecOps

GitHub 계정 `gg-uks`의 직접 작성 커밋과 변경 파일을 기준으로 정리했다. 이후 팀원이 수정·보강한 최종 구성과 구분한다.

| 개인 기여 | 구현 및 설계 내용 | 확인 자료 |
| --- | --- | --- |
| 배포 설정 공통화 | 기존 Swarm 스택에서 Compose/Swarm용 설정을 생성하는 Python 렌더러, 실행 및 검증 도구 추가 | [최초 구현 커밋](https://github.com/gg-uks/Dokcer_Project/commit/08d4ab18c216756505ffc6387737c083cf7175e6) |
| 네트워크 분리 | front/back/kafka/db/mon/egress 역할 분리, 고정 CIDR과 MTU, 내부망 및 암호화 overlay 설계 | [네트워크·보안 명세](https://github.com/gg-uks/Dokcer_Project/blob/main-snapshot-2026-12-17/docs/container-network-security.md) · [렌더러](https://github.com/gg-uks/Dokcer_Project/blob/main-snapshot-2026-12-17/deploy/targets/render.py) |
| 접근 제어 | DOCKER-USER와 conntrack 기반으로 특정 publish 포트에 허용된 출발지만 접근하도록 하는 IPv4 방화벽 후보 | [방화벽 스크립트](https://github.com/gg-uks/Dokcer_Project/blob/main-snapshot-2026-12-17/deploy/targets/host-publish-firewall.sh) |
| 비밀 관리 | Compose 호스트 비밀 파일 생성, 소유권/파일 권한 제어, 비밀 파일의 빌드 컨텍스트 제외 | [보호 및 CI 수정 커밋](https://github.com/gg-uks/Dokcer_Project/commit/424c730c3fd1c59ae0887a85099cee3b5ea10a3e) · [비밀 생성 도구](https://github.com/gg-uks/Dokcer_Project/blob/main-snapshot-2026-12-17/deploy/targets/prepare-compose-secrets.py) |
| 배치·검증 | v2 Swarm 노드 설정, 렌더링 테스트와 CI 검증 추가 및 Ruff 수정 | [검증 코드](https://github.com/gg-uks/Dokcer_Project/blob/main-snapshot-2026-12-17/deploy/targets/test_render.py) · [Ruff 수정 커밋](https://github.com/gg-uks/Dokcer_Project/commit/412d5bf251d757e758c59e33f7e5ca237ce9004b) |

개인 기여의 최초 변경은 [PR #1 머지 커밋](https://github.com/gg-uks/Dokcer_Project/commit/e153dc78ff084df46fdf980245df7dbf7c2f42e4)에서도 확인할 수 있다. 방화벽 및 전체 운영 보안 정책은 **구현 후보**로서, 모든 VM에서 적용·검증했다는 의미가 아니다.

## 4. 네트워크 설계 상세

~~~mermaid
flowchart LR
    Client["Client"] --> Edge["HAProxy"]
    Edge --> Front["front-net / Nginx"]
    Front --> Back["back-net / FastAPI"]
    Back --> DB["db-net / DB·검색·캐시"]
    Back --> Kafka["kafka-net / 메시징"]
    Collector["수집기"] --> Kafka
    Collector --> Egress["egress-net"]
    Egress --> API["외부 API"]
    Back -. 지표 .-> Mon["mon-net / 관제"]
    DB -. 지표 .-> Mon
    Kafka -. 지표 .-> Mon
~~~

| 역할망 | 단일 Compose (bridge) | Swarm (overlay) | 용도 |
| --- | --- | --- | --- |
| front-net | 외부 연결 가능 | MTU 1450 | 웹 진입 |
| back-net | internal | internal / encrypted, MTU 1400 | API |
| kafka-net | internal | internal / encrypted, MTU 1400 | 메시징 및 데이터 파이프라인 |
| db-net | internal | internal / encrypted, MTU 1400 | DB·검색·캐시 |
| mon-net | internal | internal / encrypted, MTU 1400 | 관제 |
| egress-net | 외부 연결 가능 | MTU 1450 | 외부 API 등 |

개인 PR의 6개 역할망 설계를 기준으로 작성했다. 최종 렌더러에는 AI Monitor와 Docker API 프록시 용도의 격리된 `sock-net`도 별도로 추가되어 있다. Swarm overlay는 VXLAN으로 VM 간 L2 연결을 제공하며, 암호화망의 추가 오버헤드를 고려해 MTU를 더 작게 설정했다.

- Compose는 한 호스트의 bridge 네트워크를 사용한다. Swarm은 노드 간 overlay와 서비스 디스커버리를 사용한다.
- 서비스망 분리 및 내부망 설정은 서비스 간 세밀한 접근 정책을 완전히 대신하지 않는다. 여러 망에 연결된 서비스의 권한도 별도 제어해야 한다.
- 포트 publish와 내부 컨테이너 포트를 구분해 외부 진입점을 HAProxy로 제한하는 방향을 설계했다.
- 12월 17일 기록상 publish 방화벽은 node0에만 적용되었고 Swarm app 노드 적용은 후속 작업이다. 실제 운영은 제안했던 2개 게이트웨이 VM 없이 구축되었다.

[운영 후보 및 실제 배포 구분](https://github.com/gg-uks/Dokcer_Project/blob/main-snapshot-2026-12-17/deploy/targets/README.md)

## 5. 백엔드 MSA 및 데이터 처리 (팀)

FastAPI 한 코드베이스·한 이미지를 유지하면서 `SERVICE_DOMAINS` 값으로 API 라우터를 선택한다. Nginx `map` 규칙은 요청 경로와 서비스 이름을 연결한다. Swarm 내부에서 각 서비스 VIP를 통해 복제본으로 트래픽이 전달된다.

| 서비스 | 역할 |
| --- | --- |
| user-svc | 로그인, 회원, 찜 및 목표가 알림 |
| game-svc | 게임 목록, 상세, 장르 및 사양 |
| price-svc | 가격·이력·최저가·예측 |
| review-svc | 리뷰·리뷰 요약 |
| event-svc | 이벤트, 검색, 통계 및 클릭스트림 발행 |

데이터는 수집기 → Kafka → Refiner/Connect를 거쳐 MariaDB와 MongoDB로 저장한다. Monstache는 MongoDB 변경 내용을 Elasticsearch 검색 인덱스에 반영하며 Valkey는 캐시·세션 등에 사용한다. 서비스별 API를 분리했지만 DB 자체는 공유하고 있어 Database-per-service까지 달성한 것은 아니다.

[API 라우팅 규칙](https://github.com/gg-uks/Dokcer_Project/blob/main-snapshot-2026-12-17/deploy/config/nginx/default.conf) · [도메인 테스트](https://github.com/gg-uks/Dokcer_Project/blob/main-snapshot-2026-12-17/backend/tests/test_service_domains.py)

## 6. CI/CD 및 운영 관제 (팀)

~~~mermaid
flowchart LR
    G["Gitea"] --> CI["Gitea Actions / 테스트"]
    CI --> Build["이미지 빌드"]
    Build --> Scan["Trivy 검사"]
    Scan --> Harbor["Harbor"]
    Harbor -->|"릴리스 태그"| Deploy["자동 배포"]
    Deploy --> Swarm["Swarm rolling update"]
    Swarm -. 장애 또는 실패 .-> Rollback["Rollback"]
~~~

main 머지는 변경된 이미지의 빌드·검사·등록을 수행하고, 서비스 이미지 버전 배포는 릴리스 태그로 실행하는 방식이다. 초도 배포와 설정 변경은 별도 수동 절차를 사용한다. 모니터링은 Prometheus/Exporter/cAdvisor 지표, Alloy/Loki 로그, Grafana 화면 및 Alertmanager 경보로 구성한다. AI Monitor는 경보와 관련 지표를 Gemini로 요약해 Slack에 안내한다.

[CI](https://github.com/gg-uks/Dokcer_Project/blob/main-snapshot-2026-12-17/.gitea/workflows/ci.yml) · [자동 배포 런북](https://github.com/gg-uks/Dokcer_Project/blob/main-snapshot-2026-12-17/docs/runbooks/auto-deploy.md) · [AI Monitor](https://github.com/gg-uks/Dokcer_Project/blob/main-snapshot-2026-12-17/ai-monitor/README.md)

### 커스텀 NOC(Network Operations Center) 모니터링

겜누리의 운영 관제 화면을 커스텀 대시보드로 구성해 Swarm 서비스의 상태, 메트릭, 로그, 서비스 간 연결 구조 및 배포 상태를 한곳에서 시각화했다. 기존 지표·로그 수집 체계와 함께 운영 현황 및 장애 징후를 확인할 수 있다.

<iframe src="/assets/portfolio-viewer/gamenuri/monitoring.html" title="겜누리 커스텀 NOC 모니터링 캡처 갤러리" loading="lazy" style="display:block;width:100%;height:clamp(480px,65vw,900px);border:1px solid #34414c;border-radius:4px;background:#141b22" allowfullscreen></iframe>

[6개 화면 전체 크기로 열기](/assets/portfolio-viewer/gamenuri/monitoring.html) · [종합 상황판 원본 이미지](/assets/portfolio-viewer/gamenuri/monitoring/overview.webp)

| 화면 | 주요 기능 |
| --- | --- |
| [종합 상황판](/assets/portfolio-viewer/gamenuri/monitoring/overview.webp) | 요청량·오류율·응답 시간, 서비스 상태, 데이터 수집, AI 자동 조치 현황 및 운영 점검 결과를 한 화면에서 확인. |
| [3D 아키텍처](/assets/portfolio-viewer/gamenuri/monitoring/architecture.webp) | HAProxy 진입점부터 프론트엔드·API·데이터 저장소, Kafka 파이프라인과 모니터링까지 연결 관계를 시각화. |
| [Overlay 네트워크](/assets/portfolio-viewer/gamenuri/monitoring/network.webp) | front·back·kafka 등 역할별 네트워크와 소속 서비스를 표시해 연결 및 내부망 구성을 확인. |
| [서비스·컨테이너](/assets/portfolio-viewer/gamenuri/monitoring/containers.webp) | 웹·API·데이터·파이프라인을 역할별로 분류하고 실행 복제본, CPU, 메모리, 실행 시간을 표시. |
| [롤링 배포](/assets/portfolio-viewer/gamenuri/monitoring/deployment.webp) | 새 버전 시작, 헬스체크, 이전 버전 종료, 완료 및 실패 시 롤백 단계를 시각화하고 서비스별 컨테이너 배포 상태를 확인. |
| [로그·접속 기록](/assets/portfolio-viewer/gamenuri/monitoring/logs.webp) | 정상·경고·오류 로그 건수, HTTP 응답 코드 분포, 서비스별 오류, 접속 요청 정보를 한 화면에서 확인. |

캡처 당시 종합 상황판에는 초당 요청 7.1건, p95 응답 시간 95ms, 최근 7일 가용성 100.00%, 실행 중인 컨테이너 61개가 표시되어 있다. 동시에 백엔드 경고도 나타나므로 모든 구성요소가 항상 정상이라는 의미는 아니다. 모든 이미지는 2026년 12월 18일 운영 환경의 캡처이며, 현재 실시간 수치나 별도 부하 시험 결과가 아니다.

## 7. 검증 결과 (팀 측정 기록)

### 12월 16~17일 Swarm 운영 확인

| 검증 항목 | 기록 |
| --- | --- |
| Swarm 구성 | 매니저 3대 + 워커 6대, 서비스 52개, secrets 29개 (12/16 구축 기록) |
| 서비스 진입 | HTTPS /api/health 200, app1/app2 응답 분산 확인 |
| 데이터 복원 | node0 백업에서 Swarm으로 80초; games 1,000개, price_history 857,973건, reviews 465,261건 |
| 커넥터 | 상태 56개 RUNNING |
| 자동 배포 | backend 1.0.3 → 1.0.5, backend 계열 서비스 6개 롤링 교체 |
| 백업 | 12/17 첫 예약 Swarm 백업 및 devops·data3 교차 사본 전송 확인 |

[12/16 Swarm 구축 워크북](https://github.com/gg-uks/Dokcer_Project/blob/main-snapshot-2026-12-17/docs/workbook/한예찬/WORKBOOK-swarm-구축.md) · [12/17 인프라 변경 기록](https://github.com/gg-uks/Dokcer_Project/blob/main-snapshot-2026-12-17/docs/workbook/한예찬/인프라-변경기록-2026-12-17.md)

### 단일 Compose 환경 부하 시험 (12월 15일)

팀이 기록한 Locust 단계별 1회 측정이다. 8 vCPU, 약 12.8 GB 메모리, 단계당 10분, 수집기 정지 조건에서 진행했다. p95는 단계 기록에서 계산한 근삿값이다.

| 동시 사용자 | 요청/초 | 실패율 | p95 |
| ---: | ---: | ---: | ---: |
| 5 | 12.9 | 0% | 410 ms |
| 25 | 56.8 | 0% | 980 ms |
| 50 | 64.1 | 0% | 2,400 ms |
| 100 | 4.3 | 35.2% | 60,000 ms |
| 200 | 6.9 | 45.6% | 60,000 ms |
| 400 | 13.9 | 45.7% | 60,000 ms |

100명 단계부터 가격 API에서 504 타임아웃이 발생했다. 병목 위치는 price-svc로 좁혀졌으나 정확한 원인은 확정되지 않았다. 별도의 25명 고정 부하 메모리 제한 시험에서는 128MB에서 21회, 96MB에서 11회 재시작이 기록되었다. 비교표의 다중 노드 Swarm 측정 칸은 미작성 상태이므로 Swarm이 더 빠르다는 결론은 내리지 않는다.

[팀 부하 시험 원본](https://github.com/gg-uks/Dokcer_Project/blob/main-snapshot-2026-12-17/docs/load-test-single-vs-swarm.md)

### 개인 실습 확인 명령

실습 중 manager에서 app1의 라벨과 서비스 task 배치를 조회했다. 배치 상태를 판단할 때는 이미지 경로, DESIRED/CURRENT STATE, 오류 메시지를 함께 확인한다.

~~~bash
docker node ls
docker node inspect app1 --format '{{json .Spec.Labels}}'
docker node ps app1 --filter desired-state=running
docker stack services gamenuri
docker service ps gamenuri_price-svc --no-trunc
~~~

## 8. 회고와 보완할 점

- 두 물리 PC 구조에서 manager 과반이 있는 PC 전체 장애와 HAProxy 단일 진입점 장애는 남아 있다. DB 복제와 Swarm task 재배치는 각각 다른 장애 대응 기능이다.
- Swarm app publish 포트 방화벽 적용, 내부망 통신의 허용/차단 시험과 전체 보안 설정 검증이 후속 작업이다.
- 상태 저장 서비스의 bind mount와 백업 복원 절차를 별도로 관리해야 한다. 12월 17일 일정 장애 전환은 수동 절차만 준비됐고 실제 전환 시험은 하지 않았다.
- 단일과 다중 VM에서 동일한 자원·데이터·부하 조건으로 성능 시험을 반복하고, 가격 API의 worker·DB 연결 지표를 계측해 병목을 확인할 필요가 있다.
- 팀 전체 구축·측정 결과와 개인 구현 커밋을 분리해 기록하여 설계, 구현, 실측 결과를 구분한다.

## 9. 프로젝트 자료

- [커스텀 모니터링 갤러리 — 운영 화면 6종](/assets/portfolio-viewer/gamenuri/monitoring.html)
- [원본 저장소 — 2026-12-17 스냅샷](https://github.com/gg-uks/Dokcer_Project/tree/main-snapshot-2026-12-17)
- [스택 설정](https://github.com/gg-uks/Dokcer_Project/blob/main-snapshot-2026-12-17/deploy/docker-stack.yml) · [배포 런북](https://github.com/gg-uks/Dokcer_Project/blob/main-snapshot-2026-12-17/deploy/README.md)
- [Compose/Swarm 렌더러](https://github.com/gg-uks/Dokcer_Project/blob/main-snapshot-2026-12-17/deploy/targets/render.py) · [네트워크·DevSecOps 명세](https://github.com/gg-uks/Dokcer_Project/blob/main-snapshot-2026-12-17/docs/container-network-security.md)
- [팀 시험 기록](https://github.com/gg-uks/Dokcer_Project/blob/main-snapshot-2026-12-17/docs/load-test-single-vs-swarm.md)
