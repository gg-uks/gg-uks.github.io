---
layout: page
title: "Database · SQL과 데이터 관리"
permalink: /library/notes/40da360979998012b1c4e79e5d159e8e/
render_with_liquid: false
toc: true
library_group: database
library_order: 1
library_archive: false
library_empty: false
library_summary: "정형·비정형, SQL, 트랜잭션, 인덱스"
---

[← 기술 서재](/library/) · [과목 목차](/library/database/)

정형·비정형, SQL, 트랜잭션, 인덱스.

## 핵심 정리

- SELECT는 열 선택, WHERE는 행 필터링, GROUP BY는 그룹화, HAVING은 집계 조건이다.
- NULL은 IS NULL로 검사한다. 인덱스 사용 여부는 옵티마이저의 비용 판단에 따라 달라진다.
- 트랜잭션의 잠금·undo·읽기 일관성, 백업 주기와 복원 전략을 함께 이해한다.

## 세부 필기와 실습

ㄴ Data 다루는 곳

정형  == SQL
반정형 == 세미스트럭쳐
비정형 == 언 스트럭쳐

CE 버전 커뮤니티 에디션 == 오픈소스
EE 버전 == 엔터프라이즈 에디션

[DB-Engines Ranking - popularity ranking of database management systems](https://db-engines.com/en/ranking)


클라우드 서비스 종류
관리형 서비스 (비싸다)
비관리형 서비스 = 스타트업

클러스터 == 싱크 == 동기화한다 실시간으로

DB Pilot Project 
→ Data 수집, 정제
→ DBMS에 저장 (정형?, 비정형?, 정형+비정형)
서울시 열린 데이터 광장 , 공공데이터 포털
→ AI 임베딩(학습) → 인사이트, 아이디어창출\~

DB infra (VM+Linux)
→ 정형 → wjdgud → MariaDB
→ 비정형 → MongoDB \| ElasticSearch

Table
→ data를 저장하는 장소
→ 테이블 생성 ←-  반드시 데이터 정규화 수행
→ 행(row = data)과  열(colum = structure) 의 집합

SQL  → 구조적 질의어 → Structure Query Langeuge
→ 데이터 저장의 목적은 .. 조회, 분석
→ 구조적 질의어 → 테이블에 질문하는 언어

Performance → DBMS의 성능 저하 1순위? 잘못 작성된 Query (80%)
→ 1 ) 좋은 쿼리 작성 → 적은 블록을 차지해야함(적은 (물리적) Block IO)
→ 2 ) INDEX 도입 (필요 악)

BigData → 3v → Volume, Variety , velocity  → value


NoSQL = Not only = 정형데이터가 아닌 


데이터 → 정보 → 지식 → 지혜 → 경쟁우위 → 생존

OS가 설치된 경로에는 DB와 대량의 Block IO가 발생하는 SW는 피한다!
ㄴ근본적 성능 저희의원인

Oracle관리자 → SYS (system) → oracle


sys( 최고관리자, 모든권한자) 접속 시 
→ 반드시 뒤에 as sysdba(role,역할)와 함께 연결 


[공개 제외: 인증·접속 관련 내용]

[공개 제외: 인증·접속 관련 내용]

[공개 제외: 인증·접속 관련 내용]

[공개 제외: 인증·접속 관련 내용]


## 순서


select   ⇒ 함수 , 서브쿼리 


from    ⇒ 테이블(집합) , subquery(select)  select에 의해 집합되는것

where ⇒ 열에 대한 조건절

group by ⇒ (묶음) 그룹화 대상 열 이름 (\~별로묶어)

having ⇒ 그룹함수에 대한 조건절

order by ⇒ 정렬 열이름 \{ASC \| DESC\}   ⇒ 기본적으로는 오름차순이다.


<h1>
2026-11-04 
</h1>

projection  = select
Selection = where 절을 이용하여 필터링 해라

정규화 = 중복제거 → 적은공간을 차지함 ⇒ 처리속도 상향

Null = 알수없다. unknown = 알수없는 값  —→  null = null → 비교불가 , 연산불가
null + 10 = null

AS 에밖에 “” 더블 쿼테이션을 사용할수 있다 대소문자 구분 공백,특수기호 넣고 싶으면  “ ” \<- 이거를 사용해야한다

문자와 날짜는 ‘ ‘ 싱글쿼터 써야한다.

%b%  b가 포함된 모든것들
\_o% 두번째 글자가 o로 끝나는 것 을 조회

order by department\_id , salary desc;  첫번째꺼에 해당되는 것을 정렬후 두번째 중복된거중에 정렬한다


—작업중—  ACID—

1. 트랜잭션 스타트
2. 해당행 락 을 검
3. 언도 기록
4. CR블럭이 메모리로 올라옴 
5. 다른 트렌젝션을 시도하면 막음 = wait
6. 내부적으로 큐 형태로 동작한다


버퍼와 캐시의 차이점


백업전략→증분백업 , 전체백업  (복구못한 관리자는 용서해도, 백업못한 관리자는 용서못함!!)
→ 백업할때 변경된것만 하는것이 증분백업

online(hot) \| offline(cold) 
시간 / 일 / 주 / 월 / 분기 /상하반기 / 일년


 schema → user boundry → ID →  account
바운더리가 있는데 접근을 하려면 그해당 유저.테이블 이런식으로 조회해야 한다.


index 도입? → create index emp\_lname\_idx on employees(last\_name);
ㄴ 어디에 생성?
     1) 조건으로 자주사용되는 컬럼에 생성
     2) 단, 검색 비중이 일반적으로 10% 이하인 경우에 유리 = 예를들어 똑같은 성이 많을경우 인덱스를 계속조회되니 성능 떨어짐

인덱스 스캔 =  주소를 직접 보고 조회함
풀 스캔  = 주소를 모르고 전체 조회 할때


셀렉할때 옵티마리저가 인덱스 유무를 확인한다 NO - >풀스캔 FTS 풀 테이블 스캔 - > 있다→ 인덱스 스캔  ㄴ 코스트 계산해서 어떤 스캔할지 결정한다 


Claud 3 요소 
SaaS software as a service → 서비스를 위한 소프트 웨어
Pass platform
IaaS infrastructure 


27017  몽고디비포트번호 
3306  mysql mriadb 포트번호
3151 oracle 포트번호


---

[과목 목차로 돌아가기](/library/database/)
