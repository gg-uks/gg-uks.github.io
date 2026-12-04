---
layout: page
title: "PLAYLOG | Steam 한국어 리뷰 분석 플랫폼"
permalink: /projects/playlog/
mermaid: true
toc: true
---

{% include engineer-case-header.html id="playlog" %}

| 구분 | 내용 |
| --- | --- |
| 기간 | 2026년 11월 |
| 형태 | 3인 팀 DB 프로젝트 |
| 목표 | Steam 한국어 리뷰를 수집하여 키워드 분석, 검색과 추천에 활용 |
| 인프라 | Rocky Linux VM 13대 (최종 README 기준) |
| 담당 | HAProxy, WEB1/WEB2, MySQL Source/Replica, Valkey, Kafka, Elasticsearch |

## 1. 프로젝트 개요

게임 및 회원처럼 관계가 명확한 데이터와 리뷰 본문처럼 문서 형태인 데이터를 분리해 저장했다. 수집 작업은 Kafka를 거치도록 구성하고, 검색과 캐시는 각각 Elasticsearch와 Valkey에 맡겼다.

## 2. 아키텍처

<div class="cv-case-header" style="padding:0!important;border:0!important">{% include project-lanes.html id="playlog" %}</div>

~~~mermaid
flowchart TD
    U[Client] --> N[NAT Gateway]
    N --> LB[HAProxy]
    LB --> W1[WEB 1 / React · Node.js]
    LB --> W2[WEB 2 / React · Node.js]
    W1 --> S[(MySQL Source)]
    W2 --> S
    S -->|GTID 복제| R[(MySQL Replica)]
    W1 --> M[(MongoDB Replica Set)]
    W2 --> M
    W1 --> E[Elasticsearch]
    W2 --> E
    W1 --> V[Valkey]
    W2 --> V
    A[Steam API / Scheduler] --> K[Kafka]
    K -->|Consumer| W1
    K -->|Consumer| W2
    S -. 백업 .-> B[Backup Server]
    M -. 백업 .-> B
~~~

## 3. 개인 담당 업무

| 영역 | 담당 내용 | 자료 |
| --- | --- | --- |
| 웹 인프라 | HAProxy 및 WEB1/WEB2 구성, nginx/Node.js 연계 | [인프라 문서](https://github.com/gg-uks/DB_PROJECT/blob/main/docs/INFRA.md) |
| 정형 DB | MySQL Source/Replica 구성, 읽기/쓰기 경로 분리 | [SQL 문서](https://github.com/gg-uks/DB_PROJECT/blob/main/docs/QUERIES.md) |
| 메시징 | Kafka KRaft, 2개 파티션 및 Consumer 처리 확인 | [Kafka 구성](https://github.com/gg-uks/DB_PROJECT/blob/main/docs/INFRA.md) |
| 검색·캐시 | Elasticsearch 한국어 형태소 분석, Valkey | [쿼리 문서](https://github.com/gg-uks/DB_PROJECT/blob/main/docs/QUERIES.md) |
| 공동 담당 | DB 설계, 백업 및 모니터링 전략 | [백업 문서](https://github.com/gg-uks/DB_PROJECT/blob/main/docs/BACKUP.md) |

NAT Gateway와 MongoDB Replica Set 구축은 팀원 담당 영역이다.

## 4. 데이터 설계

MySQL에는 게임, 장르, 회원, 즐겨찾기, 리뷰 메타데이터 등을 저장한다. MongoDB에는 리뷰 원문을 저장하고 REVIEW.mongo_id로 연결한다.

- 최종 MySQL 테이블 15개 (로그인 세션 포함)
- GAME_KEYWORD는 화면 조회를 고려한 반정규화 테이블
- 리뷰 검색에는 Elasticsearch의 nori 분석기 활용

[ERD 이미지 원본](https://github.com/gg-uks/DB_PROJECT/blob/main/docs/images/erd.png) · [SQL 스키마](https://github.com/gg-uks/DB_PROJECT/blob/main/backend/db/schema.sql)

## 5. 검증 기록

### Kafka 처리 (2026-11-10)

| 항목 | 기록 |
| --- | ---: |
| 발행 메시지 | 7,495건 |
| WEB1 / 파티션 0 | 3,740건 |
| WEB2 / 파티션 1 | 3,755건 |
| Consumer LAG | 0 |

[실측 출처: INFRA.md](https://github.com/gg-uks/DB_PROJECT/blob/main/docs/INFRA.md)

### SQL 성능 개선 (팀 측정 기록)

| 쿼리 | 변경 전 | 변경 후 |
| --- | ---: | ---: |
| 추천 리뷰 조회 | 1.51 ms | 0.18 ms |
| 플레이 시간대 조회 | 1.45 ms | 0.20 ms |
| 게임별 통계 | 4,971.8 ms | 6.82 ms |

게임별 통계는 JOIN 이후 집계하던 구조에서 중복 행이 증가해 결과가 잘못 계산되는 문제가 있었다. 집계를 먼저 수행한 뒤 JOIN하도록 수정한 결과 정확한 값과 개선된 실행 시간이 기록됐다. 해당 수치는 실습 환경에서 문서화한 쿼리 실행 시간이며 서비스 전체 성능이나 개인 단독 성과를 의미하지 않는다.

[측정 출처: QUERIES.md](https://github.com/gg-uks/DB_PROJECT/blob/main/docs/QUERIES.md)

### 팀 백업 검증

2026-11-11 PITR 리허설에서 테스트 회원을 삽입한 뒤 삭제하고, 덤프와 binlog를 적용해 삭제 전 상태로 복구하는 작업을 검증했다.

[백업 전략 및 검증 문서](https://github.com/gg-uks/DB_PROJECT/blob/main/docs/BACKUP.md)

## 6. 기술 선택 이유

- MySQL 복제는 읽기 분산 및 장애 대비를 위해 구성했다. 자동 승격을 구성했다고 단정하지 않는다.
- Kafka는 수집과 처리 단계를 분리하고 Consumer의 파티션 단위 처리 상태를 확인할 수 있다.
- Elasticsearch는 한국어 리뷰 검색과 형태소 분석에 활용한다.
- 복제는 백업을 대체할 수 없어 전체 덤프와 binlog 기반 복구를 별도로 구성했다.

## 7. 상세 기술 기록

### 서비스 기능과 데이터 수집

| 기능 | 데이터 및 처리 |
| --- | --- |
| 게임 정보 | Steam GetMostPlayedGames / appdetails |
| 리뷰 수집 | GetAppReviews 한국어 리뷰 |
| 키워드 | Elasticsearch nori 명사 추출, MySQL 집계 |
| 검색 | Elasticsearch, 관련 쿼리 |
| 워드클라우드 | terms / significant_text, 장애 시 SQL 집계 |
| 회원 및 찜 | MySQL 회원, 세션, WISHLIST |

2026-11-10 README 수집 결과: 게임 30개, 리뷰 7,493건(추천 3,750 / 비추천 3,743), GAME_KEYWORD 32,322행, Elasticsearch 문서 7,493건. Kafka 발행 7,495건과 최종 리뷰 저장 건수는 서로 다른 지표다.

### 전체 인프라 역할 (13 VM)

| 구분 | VM 수 | 구성 |
| --- | ---: | --- |
| 진입 | 2 | NAT, HAProxy |
| 애플리케이션 | 2 | WEB1, WEB2 (nginx, React, Node.js API, Consumer; WEB1 Scheduler) |
| MySQL | 2 | Source, Replica |
| MongoDB | 3 | Primary + Secondary 2 |
| 미들웨어 | 2 | Kafka + Valkey, Elasticsearch + Kibana |
| 운영 | 2 | 백업 서버, 모니터링 서버 |

원본 README 기준이며 일부 VM에 여러 서비스를 함께 배치했다.

### MySQL 및 ERD

| 영역 | 테이블 |
| --- | --- |
| 게임·분류 | GAME, GENRE, GAME_GENRE, CATEGORY, GAME_CATEGORY, COMPANY, GAME_COMPANY |
| 리뷰·키워드 | REVIEW, KEYWORD, REVIEW_KEYWORD, GAME_KEYWORD |
| 회원·수집 | MEMBER, MEMBER_SESSION, WISHLIST, API_SYNC_LOG |
| 조회 뷰 | V_GAME_SUMMARY |

설계는 요구사항 19문장, 엔티티 8개 및 관계 7개에서 출발해 정규화 및 물리 설계를 거쳤다. GAME_KEYWORD는 조회를 위한 반정규화이고, MEMBER_SESSION에는 세션 토큰 해시와 만료 정보를 보관한다.

[ERD 전체 이미지 열기](https://github.com/gg-uks/DB_PROJECT/blob/main/docs/images/erd.png)

MySQL Source는 쓰기, Replica는 읽기에 사용하며 GTID 기반 복제를 구성했다. MongoDB는 P+S+Arbiter 계획에서 P+S+S로 변경해 세 노드 모두 데이터 사본을 가지도록 했다. MongoDB 구성 및 장애 조치 시험은 팀원 담당 영역이다.

### Kafka 처리 지연 개선

인프라 문서에는 리뷰 한 건마다 Elasticsearch의 refresh=wait_for를 기다리면서 Consumer가 초당 약 한 건만 처리하는 문제가 기록되어 있다. 색인 요청에서 refresh=false로 변경한 패치 적용 후 남은 6,881건을 약 4분에 처리했다고 기록했다. 이 값은 당시 실습 기록이지 동일 환경의 반복 벤치마크를 의미하지 않는다. 재색인은 Consumer LAG가 0이 된 뒤 진행한다.

### 백업 및 복원 전략 (팀)

| 구분 | 정책 |
| --- | --- |
| 전체 | MySQL, MongoDB, Grafana 매일 백업 |
| 증분 | MySQL binlog 실시간 전송 및 PITR |
| 오프라인 | 매월 Secondary / Replica를 잠시 정지해 백업 |
| 보관 | 일 7, 주 4, 월 12, 분기 4, 반기 2, 연 3 (GFS) |
| 분리 보관 | 주 1회 호스트 PC 사본 |
| 검증 | 월 1회 복원 및 PITR 검사 |

팀 백업 문서의 복구 목표(RPO)는 회원·찜 데이터 거의 0, 재수집 가능한 게임·리뷰 데이터 1일이다. 이는 목표이지 모든 장애에서 달성된 SLA가 아니다. Elasticsearch는 재색인 가능한 데이터로 분류했다.

오프라인 백업 실습에서는 MongoDB Secondary 17초, MySQL Replica 8초 정지 기록이 남아 있다. 각각 압축본 32MB, 34MB를 생성하고 복귀 상태를 확인했다.

### 모니터링 및 알림 (팀)

Prometheus는 node, MySQL, MongoDB, HAProxy, Valkey, Kafka, Elasticsearch 지표를 수집한다. Grafana 운영 대시보드 v5와 Alertmanager를 사용하며 최종 문서에는 알림 규칙 17개가 기록되어 있다.

| 감시 | 예시 |
| --- | --- |
| DB | MongoDown, MongoNoPrimary, MySQLReplicationLag |
| 백업 | BackupMissing, RestoreTestOverdue, BinlogStreamDown |
| 웹·미들웨어 | WebBackendDown, RedisDown, KafkaConsumerLag |
| 서버 | DiskUsageHigh |

### 트러블슈팅 상세

| 증상 | 확인 및 대응 |
| --- | --- |
| 502 Bad Gateway | pm2 상태와 Node API 로그 확인 |
| 다른 사이트 응답 | nginx default_server 중복 확인 |
| 정적 파일 403 / API 502 | SELinux 파일 문맥과 네트워크 정책 확인 |
| Redis/Mongo Invalid URL | URI 예약 문자의 URL 인코딩 |
| Kafka 처리 지연 | Elasticsearch refresh 대기 제거 |
| 재색인 충돌 | Consumer LAG 0 확인 후 재색인 |
| Replica 쓰기 실패 | super_read_only 정책 및 초기 동기화 절차 확인 |
| 중복 스케줄러 | pm2 프로세스 개수 확인 |

원본 INFRA.md에는 위 사례 외에도 캐시, DB 덤프, 서비스 이름, SQL 그룹화, 인증, pm2 재시작 등의 사례가 기록되어 있다.

## 8. 전체 기술 문서

| 자료 | 확인할 내용 |
| --- | --- |
| [README](https://github.com/gg-uks/DB_PROJECT) | 전체 아키텍처, 팀 역할, ERD, 수집 결과 |
| [INFRA.md](https://github.com/gg-uks/DB_PROJECT/blob/main/docs/INFRA.md) | 설치 순서, 서비스별 상세 설정, 문제 해결 |
| [QUERIES.md](https://github.com/gg-uks/DB_PROJECT/blob/main/docs/QUERIES.md) | SQL 34개 목록, 검색·캐시·Kafka, EXPLAIN |
| [NAT.md](https://github.com/gg-uks/DB_PROJECT/blob/main/docs/NAT.md) | 네트워크 및 게이트웨이 |
| [MONGODB.md](https://github.com/gg-uks/DB_PROJECT/blob/main/docs/MONGODB.md) | Replica Set 구성 |
| [BACKUP.md](https://github.com/gg-uks/DB_PROJECT/blob/main/docs/BACKUP.md) | GFS, 증분·오프라인 백업, PITR |
| [MONITORING.md](https://github.com/gg-uks/DB_PROJECT/blob/main/docs/MONITORING.md) | Exporter, 알림, Grafana |
| [DB 스키마](https://github.com/gg-uks/DB_PROJECT/blob/main/backend/db/schema.sql) | 테이블, 인덱스, 뷰 |
| [infra](https://github.com/gg-uks/DB_PROJECT/tree/main/infra) | HAProxy, nginx, DB, 검색, Kafka, Valkey 설정 |
| [backend](https://github.com/gg-uks/DB_PROJECT/tree/main/backend) | 서비스 소스와 스크립트 |
| [frontend](https://github.com/gg-uks/DB_PROJECT/tree/main/frontend) | React 소스 |


[README / ERD](https://github.com/gg-uks/DB_PROJECT) · [인프라 설정](https://github.com/gg-uks/DB_PROJECT/tree/main/infra) · [모니터링](https://github.com/gg-uks/DB_PROJECT/blob/main/docs/MONITORING.md)
