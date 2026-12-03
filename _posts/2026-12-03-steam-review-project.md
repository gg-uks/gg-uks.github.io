---
title: "프로젝트 기록: Steam 게임 리뷰 추천 서비스"
date: 2026-12-03 00:00:00 +0900
categories: [Projects]
tags: [mysql, mongodb, kafka, elasticsearch, redis]
study_order: 10
---

정형 데이터와 비정형 데이터를 함께 활용하는 DB 프로젝트로 Steam 게임 리뷰 기반 추천 서비스를 구성했다. 게임 정보와 리뷰 본문을 같은 방식으로 저장하기보다는 용도에 따라 저장소를 나눴다.

## 서비스 구성

~~~text
React -> Node.js / Express
          |-- MySQL (게임·회원·관계 데이터)
          |-- MongoDB (리뷰 원문)
          |-- Elasticsearch (검색)
          +-- Valkey (캐시)

Steam API -> 수집기 / Kafka -> 저장 처리
~~~

위 그림은 프로젝트에서 사용하거나 설계한 주요 구성 요소를 요약한 것이다.

| 저장소 | 목적 |
|---|---|
| MySQL | 게임, 장르, 회원, 즐겨찾기 등 관계형 데이터 |
| MongoDB | 리뷰 원문과 수집 시점 등 문서 데이터 |
| Elasticsearch | 키워드 검색 |
| Valkey | 캐시 |
| Kafka | 데이터 수집 흐름 분리 |

## 인프라 담당 범위

HAProxy, 웹 서버, MySQL Source/Replica, Valkey, Kafka, Elasticsearch를 맡아 구성과 연결을 준비했다. MongoDB Replica Set과 백업 서버 등은 팀 단위로 역할을 나눴다.

## 데이터 수집 시 고려한 점

Steam 리뷰의 식별자를 문서 ID로 활용하고, 원문과 정제된 텍스트, 수집 시간을 구분했다. 관계형 리뷰 레코드에는 MongoDB 문서와 연결할 수 있는 식별자를 두었다.

검색 엔진이나 캐시를 추가한다고 해서 원본 DB를 대체하는 것은 아니다. 원본 데이터가 무엇인지, 변경 내용이 다른 저장소에 어떻게 반영되는지까지 설계해야 한다.

## 프로젝트 자료

[GitHub 저장소](https://github.com/gg-uks/DB_PROJECT)

최종 성능 수치나 장애 복구 시간은 측정 자료를 별도로 확인한 뒤 기록한다.
