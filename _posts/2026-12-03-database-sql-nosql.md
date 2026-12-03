---
title: "SQL과 NoSQL: 데이터 모델링부터 백업까지"
date: 2026-12-03 00:00:00 +0900
categories: [Database]
tags: [sql, mysql, postgresql, mongodb]
study_order: 0
---

DB 수업에서는 데이터를 저장하는 방법보다 어떤 구조로 저장하고 어떻게 조회할지가 중요했다. 관계형 DB와 문서형 DB를 함께 다루면서 데이터의 특성에 따라 선택하는 이유를 정리했다.

## 관계형 DB와 문서형 DB

| 구분 | RDBMS | MongoDB |
|---|---|---|
| 저장 단위 | 테이블의 행 | BSON 문서 |
| 관계 | JOIN, 외래 키 | 임베딩 또는 참조 |
| 활용 예 | 회원, 주문, 상품 | 리뷰 원문, 유연한 수집 데이터 |

정규화는 중복과 이상 현상을 줄이기 위한 설계 과정이고, 인덱스는 적절한 검색 조건의 조회 비용을 줄인다. 인덱스도 저장 공간을 차지하고 쓰기 비용이 발생한다.

## SQL 처리 순서

작성 순서와 논리 처리 순서는 다르다.

~~~text
FROM -> WHERE -> GROUP BY -> HAVING -> SELECT -> ORDER BY
~~~

~~~sql
SELECT game_id, COUNT(*) AS review_count
FROM review
GROUP BY game_id
HAVING COUNT(*) >= 10
ORDER BY review_count DESC;
~~~

위 쿼리는 그룹별 리뷰 수를 구하는 복습용 예시다. 실제 실행 계획은 옵티마이저가 결정한다.

## MongoDB 실습

문서 조회, 정렬, 집계 파이프라인, 텍스트 인덱스를 다뤘다.

~~~javascript
db.top200.find().sort({rank: 1}).limit(5)
db.top200.countDocuments({})
~~~

`1`은 오름차순, `-1`은 내림차순이다. 집계에서는 `$match`, `$group`, `$sort` 등의 단계가 순서대로 데이터를 처리한다.

## PostgreSQL 백업과 스키마 추출

OMM 프로젝트에서 전체 DB 덤프와 ERD 작성을 위한 스키마 전용 SQL을 각각 생성했다.

~~~bash
pg_dump -Fc -d omm -f omm.dump
pg_dump --schema-only -d omm -f omm_erd.sql
pg_restore --list omm.dump
~~~

전체 덤프는 복구에 사용하고, 스키마 전용 파일은 테이블 정의와 관계를 확인하는 데 사용한다. 복원 테스트는 운영 DB가 아닌 별도의 DB에서 수행한다.
