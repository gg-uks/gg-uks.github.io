---
layout: page
title: "PLAYLOG | Steam 한국어 리뷰 분석 플랫폼"
permalink: /projects/playlog/
mermaid: true
---

[← 프로젝트 목록](/projects/) · [GitHub 원본](https://github.com/gg-uks/DB_PROJECT)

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

## 7. 원본 자료

[README / ERD](https://github.com/gg-uks/DB_PROJECT) · [인프라 설정](https://github.com/gg-uks/DB_PROJECT/tree/main/infra) · [모니터링](https://github.com/gg-uks/DB_PROJECT/blob/main/docs/MONITORING.md)
