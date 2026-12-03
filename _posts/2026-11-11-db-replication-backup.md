---
title: "03. MySQL 복제, MongoDB Replica Set과 PITR"
date: 2026-11-11 00:00:00 +0900
categories: [Database]
tags: [mysql, mongodb, backup]
study_order: 30
---

## 복제와 백업
복제는 데이터 사본을 유지해 읽기 분산이나 가용성을 지원하고, 백업은 삭제·손상 이전의 데이터 복원을 지원한다. 잘못된 DELETE도 복제될 수 있어 둘 다 필요하다.

| 구성 | PLAYLOG 실습 |
|---|---|
| MySQL | GTID Source → Replica |
| MongoDB | Primary + Secondary 2 |
| 백업 | MySQL/MongoDB 일일 덤프 |
| PITR | binlog 실시간 전송 |

~~~sql
SHOW REPLICA STATUS;
~~~

Replica_IO_Running, Replica_SQL_Running, 지연 및 에러를 확인한다. MySQL Source/Replica 자체가 자동 장애 조치를 보장하지는 않는다.

~~~javascript
rs.status()
rs.conf()
~~~

MongoDB에서는 다수 투표와 데이터 사본이 유지되는지 확인한다. Primary 장애 시 선출이 가능하더라도 애플리케이션 연결 설정과 장애 전환 동안의 오류 처리는 별도로 검토한다.

## 백업 및 복원

~~~bash
mysqldump --single-transaction -u backup_user -p appdb > appdb.sql
mongodump --uri "$MONGO_URI" --out ./mongo-backup
~~~

실제 비밀번호는 환경에 맞게 안전하게 관리한다. PITR는 전체 백업을 복구하고 그 뒤의 binlog 이벤트를 목표 시점까지 적용한다.

PLAYLOG의 팀 복원 리허설에서는 테스트 회원 삭제 후 복구를 확인했다. 운영 DB가 아닌 격리된 복원 환경에서 검증해야 한다.

[백업 설계 전체](https://github.com/gg-uks/DB_PROJECT/blob/main/docs/BACKUP.md)

기록 출처: Database, PLAYLOG 백업 문서.
