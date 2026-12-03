---
layout: page
title: "OMM | 오늘 뭐 먹지"
permalink: /projects/omm/
mermaid: true
---

[← 프로젝트 목록](/projects/) · [GitHub 원본](https://github.com/gg-uks/Python_Project)

| 구분 | 내용 |
| --- | --- |
| 기간 | 2026년 11월 |
| 형태 | 팀 Python / 데이터 분석 프로젝트 |
| 목표 | 레시피, 시세와 사용자 상황을 활용한 메뉴 추천 |
| 담당 | DB, Elasticsearch, Python 분석 공동 담당 |
| 개인 분석 | ③ 사람 이름과 인기도, ④ 맛 표현별 주재료 |

## 1. 서비스 개요

레시피, KAMIS 시세, 식약처 영양성분, YouTube 트렌드를 활용한다. 기피 음식, 식사 기록, 냉장고 재료 등 사용자 상황을 반영해 메뉴를 추천하는 서비스다.

## 2. 팀 아키텍처

~~~mermaid
flowchart TD
    U[Client] --> H[HAProxy]
    H --> F[WEB 1 / WEB 2 · React]
    H --> A[BACK 1 / BACK 2 · FastAPI]
    F -->|API| A
    A --> P[(PostgreSQL Primary / Replica)]
    A --> V[Valkey]
    A --> E[Elasticsearch]
    A --> G[Gemini API]
    D[외부 데이터 수집기] --> K[Kafka]
    K --> C[Consumer]
    C --> M[(MongoDB Replica Set)]
    M -->|정제 및 적재| P
    P --> R[Python 분석 / 리포트]
~~~

팀 README에 기재된 서버 및 데이터 흐름을 단순화한 그림이다. 관제 영역은 Prometheus, Loki, Tempo, Grafana 및 Slack 알림으로 구성했다.

## 3. 담당 업무와 코드

### 분석 ③ — 레시피 제목의 사람 이름과 인기도

[분석 코드 a3_person.py](https://github.com/gg-uks/Python_Project/blob/main/backend/report/analyses/a3_person.py)

- PostgreSQL의 레시피와 분석값을 JOIN해 사람 이름, 조회수, 별점, 후기 수를 조회한다.
- 이름 있음/없음 그룹으로 나누고 조회수 평균을 비교한다.
- 별점은 후기가 존재하고 1~5점인 레시피만 사용한다.
- 이름별 평균 조회수 비교에는 레시피 10개 이상인 그룹만 포함한다.

~~~sql
SELECT rm.person_name AS nm,
       r.view_count AS v,
       r.avg_rating AS r,
       r.review_count AS rc
FROM omm_recipes r
JOIN omm_recipe_metrics rm USING (recipe_id)
WHERE r.view_count > 0;
~~~

### 분석 ④ — 맛 표현별 주요 재료

[분석 코드 a4_taste.py](https://github.com/gg-uks/Python_Project/blob/main/backend/report/analyses/a4_taste.py)

단순 빈도로 집계하면 여러 요리에 공통으로 사용되는 재료가 상위에 몰릴 수 있다. 양념을 제외하고 전체 평균 대비 특정 맛에서의 사용 비율(lift)을 계산했다.

~~~text
lift = 특정 맛 레시피에서 재료 사용 비율
       / 맛 태그 전체 레시피에서 재료 사용 비율
~~~

- 동일 레시피를 중복 집계하지 않도록 COUNT(DISTINCT recipe_id)를 사용했다.
- 분모와 분자의 분석 대상을 맛 태그가 있는 레시피로 통일했다.
- 드문 재료의 과대평가를 방지하기 위해 최소 20건 및 해당 맛 레시피의 2% 기준을 적용했다.
- 각 맛의 특징적인 주재료 TOP 5를 그래프로 표시한다.

맛 표현과 함께 자주 등장하는 재료를 분석한 것이며, 재료 자체의 맛이나 인과관계를 증명한 것은 아니다.

## 4. 데이터 저장 전략

| 저장소 | 용도 |
| --- | --- |
| MongoDB | 수집 원문, 냉장고·영수증·사용자 이벤트 등 |
| PostgreSQL | 표준 재료, 메뉴, 서비스 및 분석용 데이터 |
| Elasticsearch | 검색 |
| Valkey | 캐시 |
| Kafka | 데이터 수집 파이프라인 |

표준 재료 ID를 중심으로 레시피, 시세, 영양성분 등 서로 다른 출처의 데이터를 연결한다.

## 5. 결과 및 확인할 자료

| 결과물 | 확인 내용 |
| --- | --- |
| 분석 ③ | 조회수·별점 비교, 이름별 상위 5개, 그래프 생성 코드 |
| 분석 ④ | 맛 표현별 주재료 lift 집계, 표본 기준, 그래프 생성 코드 |
| 팀 분석 | 총 8가지 분석 코드 및 노트북 |
| DB | PostgreSQL 스키마와 수집·정제 구조 |

분석 결과 수치와 완성된 그래프 이미지, 서비스 실측 성능은 이번 저장소 검토에서 별도로 검증하지 않았으므로 수치 없이 기록한다. 원본 레시피나 저작권이 있는 사진은 포트폴리오에 복제하지 않는다.

## 6. 원본 자료

[팀 프로젝트 README](https://github.com/gg-uks/Python_Project) · [분석 소스](https://github.com/gg-uks/Python_Project/tree/main/backend/report/analyses) · [데이터 파이프라인](https://github.com/gg-uks/Python_Project/tree/main/pipeline)
