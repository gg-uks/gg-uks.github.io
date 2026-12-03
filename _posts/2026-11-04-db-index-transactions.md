---
title: "02. 정규화, 인덱스와 트랜잭션"
date: 2026-11-04 00:00:00 +0900
categories: [Database]
tags: [index, acid, normalization]
study_order: 20
---

## 정규화
1NF는 원자적 값, 2NF는 부분 함수 종속 제거, 3NF는 이행 종속 제거를 중심으로 학습했다. 정규화의 목적은 갱신·삽입·삭제 이상을 줄이고 무결성을 확보하는 것이다. 읽기 성능만을 목적으로 항상 정규화하는 것은 아니다.

## 인덱스와 옵티마이저

~~~sql
CREATE INDEX emp_lname_idx ON employees(last_name);
EXPLAIN SELECT * FROM employees WHERE last_name = 'Kim';
~~~

인덱스가 있다고 무조건 사용하는 것은 아니다. 선택도, 데이터 분포, 접근 비용, 통계를 고려해 실행 계획을 결정한다. 전체 테이블 스캔이 더 효율적일 수도 있다.

## ACID

| 속성 | 의미 |
|---|---|
| Atomicity | 전체 성공 또는 전체 실패 |
| Consistency | 제약 조건 등 일관성 유지 |
| Isolation | 동시 실행 간 영향 제어 |
| Durability | 커밋 데이터의 지속성 |

~~~sql
START TRANSACTION;
UPDATE accounts SET balance = balance - 100 WHERE id = 1;
UPDATE accounts SET balance = balance + 100 WHERE id = 2;
COMMIT;
~~~

위 예시는 개념 설명용이며 잔액 조건, 행 존재 여부, 예외 처리 등이 실제로는 필요하다. 동시 수정에는 잠금 대기가 발생할 수 있다. undo, redo, MVCC의 구체 구현은 DB마다 다르다.

PLAYLOG에서는 GAME_KEYWORD 집계 테이블을 조회 성능을 위해 반정규화했다. [프로젝트 및 실행 계획](/projects/playlog/).

기록 출처: Database 필기, PLAYLOG ERD와 QUERIES.md.
