---
layout: page
title: "OMM | 오늘 뭐 먹지"
permalink: /projects/omm/
mermaid: true
toc: true
---

{% include engineer-case-header.html id="omm" %}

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

<div class="cv-case-header" style="padding:0!important;border:0!important">{% include project-lanes.html id="omm" %}</div>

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

## 6. 서비스와 데이터 설계 상세

### 화면 및 API

| 화면 | 기능 | 연결 API 예시 |
| --- | --- | --- |
| 메인 | 가성비, 트렌드, 인기 메뉴 | GET /api/main |
| 레시피 검색·상세 | 조건 검색, 재료·비용·영양 | GET /api/recipes |
| 냉장고 | 보유 재료와 부족 재료 | POST /api/recipes/by-ingredients |
| 메뉴 상세 | 영양, 관심도, 유사 메뉴 | GET /api/menus/{id} |
| 재료 상세 | 시세, 대체 재료, 궁합 | GET /api/ingredients/{id}/prices |
| 상황 추천 | 문장, 취향, 최근 식사 반영 | POST /api/recommend |
| 식사 기록 | 메뉴 선택 및 기록 | POST /api/meals |
| 분석 | 8가지 데이터 분석 | GET /api/analysis/{type} |
| 관리자 | 적재 상태, 회원, 규칙 관리 | /api/admin/* |

백엔드 README에는 35개 API 구현 현황이 기록되어 있다. 프런트 README의 백엔드 요청 목록도 남아 있으므로 화면과 API의 최종 연동 상태를 전부 검증했다고 단정하지 않는다.

### 데이터 소스와 정제

| 출처 | 활용 |
| --- | --- |
| 만개의레시피 | 레시피와 재료, 맛 표현 |
| KAMIS | 일별·월별 가격 |
| 식약처 | 식품 및 메뉴 영양 |
| YouTube | 키워드 및 관심도 |
| 추가 수집 | 참가격 등 파이프라인에 기록된 데이터 |

표준 재료 ID와 메뉴 ID를 중심으로 여러 출처를 연결했다. PostgreSQL에는 서비스 및 분석에 필요한 정제 값을, MongoDB에는 수집 원문 및 유연한 사용자 데이터 등을 보관한다.

### 데이터베이스 영역

| 영역 | 대표 테이블 |
| --- | --- |
| 레시피/메뉴 | omm_recipes, omm_recipe_ingredients, omm_menus |
| 재료/시세 | omm_ingredients, omm_ingredient_aliases, omm_kamis_prices, omm_price_monthly |
| 영양 | omm_nutrition_foods, omm_menu_nutrition |
| 분석 마트 | omm_recipe_metrics, omm_menu_clusters, omm_taste_words, omm_menu_similarities |
| 트렌드 | omm_trend_keywords, omm_keyword_trend_monthly, omm_youtube_videos |
| 추천/상황 | omm_filter_tags, omm_situation_tags, omm_situation_targets, omm_recommend_logs |
| 사용자 | omm_users, omm_user_preferences, omm_user_meals, omm_orders |
| 운영 | omm_common_codes, omm_etl_runs |

전체 테이블과 각 컬럼의 활용 목적은 [원본 README](https://github.com/gg-uks/Python_Project/blob/main/README.md)에 정리되어 있다.

### 8개 분석 전체 목록 (팀)

| 번호 | 분석 | 원본 |
| --- | --- | --- |
| ① | 조리시간·재료비 메뉴 군집 | [a1_clusters.py](https://github.com/gg-uks/Python_Project/blob/main/backend/report/analyses/a1_clusters.py) |
| ② | 별점 × 재료비 | [a2_rating_cost.py](https://github.com/gg-uks/Python_Project/blob/main/backend/report/analyses/a2_rating_cost.py) |
| ③ | 사람 이름과 인기도 — 담당 | [a3_person.py](https://github.com/gg-uks/Python_Project/blob/main/backend/report/analyses/a3_person.py) |
| ④ | 맛 표현별 주요 재료 — 담당 | [a4_taste.py](https://github.com/gg-uks/Python_Project/blob/main/backend/report/analyses/a4_taste.py) |
| ⑤ | 트렌드 키워드 | [a5_trend.py](https://github.com/gg-uks/Python_Project/blob/main/backend/report/analyses/a5_trend.py) |
| ⑥ | 영양 효율 | [a6_value.py](https://github.com/gg-uks/Python_Project/blob/main/backend/report/analyses/a6_value.py) |
| ⑦ | 재료 네트워크 | [a7_network.py](https://github.com/gg-uks/Python_Project/blob/main/backend/report/analyses/a7_network.py) |
| ⑧ | 계량 신뢰도 | [a8_measure.py](https://github.com/gg-uks/Python_Project/blob/main/backend/report/analyses/a8_measure.py) |

### 수집·정제·이중화

~~~text
Collector -> Kafka -> MongoDB
    -> Normalizer -> PostgreSQL 적재
    -> 분석 마트 계산 -> Elasticsearch 재적재
~~~

원본 파이프라인 README에는 Valkey 임대를 사용한 수집기 소유권 선택, 노멀라이저 main/backup 실행, 수집기 폴더 rsync 및 일일 점검이 기록되어 있다.

| 시간 | 작업 |
| --- | --- |
| 18:00 | 일일 수집 |
| 18:30 | 분석 그림 생성 |
| 20:30 | 노멀라이저 main |
| 21:30 / 23:30 | 당일 미성공 시 backup 실행 |
| 22:00 | 일일 점검 및 Slack 알림 |

이는 팀이 문서화한 실행 일정이다. 분석 생성 시점과 당일 적재 완료 시점이 다르므로 데이터 최신성은 실제 적재 기준으로 확인할 필요가 있다.

### API 캐시와 서비스 운영

백엔드 README에는 Valkey Primary/Replica 및 Sentinel 구성이 기록되어 있다. 응답 캐시, 로그아웃 토큰 차단, 로그인 시도 제한, 인기 집계에 활용한다. 적재 번호를 캐시 키에 포함해 데이터가 갱신되면 새로운 결과를 계산하는 구조도 문서화되어 있다.

### 챗봇과 추천

상황 문장 추천은 사전·규칙 기반 API이며, Gemini 챗봇은 별도 기능이다. 사용자 취향과 최근 식사 기록을 추천 API에 반영한다. 원본 챗봇 흐름도 및 API 소스는 아래 자료에서 확인할 수 있다.

## 7. 전체 기술 문서

| 자료 | 확인할 내용 |
| --- | --- |
| [README](https://github.com/gg-uks/Python_Project) | 전체 서비스, DB 테이블, 서버 구성 |
| [백엔드 README](https://github.com/gg-uks/Python_Project/blob/main/backend/README.md) | API, 캐시, 상황 추천, 실행 방식 |
| [프런트 README](https://github.com/gg-uks/Python_Project/blob/main/frontend/README.md) | 화면, API 연동 및 개발 |
| [파이프라인 README](https://github.com/gg-uks/Python_Project/blob/main/pipeline/README.md) | 수집, 정제, 적재, HA, cron |
| [분석 전체](https://github.com/gg-uks/Python_Project/tree/main/backend/report/analyses) | 8개 분석 코드 |
| [분석 노트북](https://github.com/gg-uks/Python_Project/tree/main/backend/report/notebooks) | 실습 분석 자료 |
| [SQL](https://github.com/gg-uks/Python_Project/tree/main/backend/sql) | API 및 서비스용 SQL |
| [docs](https://github.com/gg-uks/Python_Project/tree/main/docs) | 챗봇 흐름도 |
| [backend](https://github.com/gg-uks/Python_Project/tree/main/backend) | FastAPI 전체 코드 |
| [frontend](https://github.com/gg-uks/Python_Project/tree/main/frontend) | React 전체 코드 |
| [pipeline](https://github.com/gg-uks/Python_Project/tree/main/pipeline) | 실제 수집·정제·HA 코드 |


[팀 프로젝트 README](https://github.com/gg-uks/Python_Project) · [분석 소스](https://github.com/gg-uks/Python_Project/tree/main/backend/report/analyses) · [데이터 파이프라인](https://github.com/gg-uks/Python_Project/tree/main/pipeline)
