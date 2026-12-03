---
title: "05. PostgreSQL·MongoDB 덤프와 스키마 추출"
date: 2026-11-30 00:00:00 +0900
categories: [Database]
tags: [postgresql, mongodb, dump]
study_order: 50
---

## PostgreSQL 실습
OMM의 PostgreSQL DB에서 전체 custom-format 덤프와 ERD용 스키마 전용 SQL을 각각 생성했다. 기록상 전체 덤프는 약 18MB였다.

~~~bash
pg_dump -Fc -d omm -f omm.dump
pg_dump --schema-only -d omm -f omm_erd.sql
pg_restore --list omm.dump
~~~

custom-format은 pg_restore로 선택적 복원이 가능하다. schema-only는 테이블, 제약 조건 등을 추출하며 데이터는 포함하지 않는다.

## MongoDB 원격 덤프
quotes_database 실습에서 100개 및 10개 문서가 들어 있는 두 컬렉션의 덤프를 생성했다.

~~~bash
mongodump --host mongo-host --db quotes_database --out ./dump
mongorestore --nsInclude='quotes_database.*' ./dump
~~~

복원 대상은 먼저 확인하고 --drop은 필요한 경우에만 사용한다. 인증 설정에 따라 사용자 및 authSource를 지정한다.

## 원격 파일 전달

~~~powershell
scp -J admin@jump-host admin@db-host:/home/admin/omm_erd.sql D:\PostgreSQL_Backup\
~~~

PowerShell에서 리눅스용 hostname -I를 그대로 실행하면 지원되지 않는다. Windows는 ipconfig로 확인할 수 있다. 원격 전송 시 jump host, 접속 계정, 방화벽과 실제 파일 경로를 확인한다.

기록 출처: PostgreSQL 덤프·MongoDB dump/restore 실습 대화.
