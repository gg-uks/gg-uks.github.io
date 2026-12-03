---
title: "04. MongoDB CRUD, 집계 파이프라인과 인덱스"
date: 2026-11-18 00:00:00 +0900
categories: [Database]
tags: [mongodb, aggregation]
study_order: 40
---

## MongoDB 문서
BSON 문서가 Collection에 저장된다. _id는 문서 고유 식별자다. Genie 순위 데이터 실습에서 top200 컬렉션의 50건과 상위 순위를 확인했다.

~~~javascript
use genie_chart
db.top200.countDocuments({})
db.top200.find().sort({rank: 1}).limit(5)
~~~

1은 오름차순, -1은 내림차순이다.

## CRUD 예시

~~~javascript
db.lab.insertOne({name: "sample", score: 80})
db.lab.find({score: {$gte: 60}})
db.lab.updateOne({name: "sample"}, {$set: {score: 90}})
~~~

삭제 조건을 먼저 find로 확인한다.

## 집계 파이프라인

~~~javascript
db.orders.aggregate([
  {$group: {
    _id: "$payment_method",
    count: {$sum: 1},
    avgAmount: {$avg: "$amount"}
  }},
  {$project: {count: 1, avgAmount: {$round: ["$avgAmount", 0]}}},
  {$sort: {count: -1}}
])
~~~

$group에서 _id는 묶을 기준, $sum: 1은 그룹 문서 수다. 필드 이름의 오타는 의도하지 않은 null 그룹을 만들 수 있으므로 스키마를 확인한다.

## 인덱스

~~~javascript
db.top200.createIndex({rank: 1})
db.top200.find({rank: 1}).explain("executionStats")
~~~

텍스트 인덱스 실습도 진행했다. MongoDB text index와 Elasticsearch 전문 검색 기능은 목적과 지원 기능이 다르다.

기록 출처: MongoDB 집계·Genie·ecommercedb 실습 대화.
