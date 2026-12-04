---
layout: page
title: "시스템 로그와 장애 분석"
permalink: /library/notes/408a36097999809e8660fd29bfd02f4c/
render_with_liquid: false
toc: true
library_group: monitoring
library_order: 4
library_archive: false
library_empty: false
library_summary: "Metric, Event, Log, Trace, RCA"
---

[← 기술 서재](/library/) · [과목 목차](/library/monitoring/)

Metric, Event, Log, Trace, RCA.

## 핵심 정리

- 메트릭은 수치, 로그는 발생 기록, 트레이스는 요청 흐름을 살피는 자료다.
- 시스템 로그와 cron 로그를 구분한다.
- 서버 외부로 로그를 전송하면 서버 장애 이후에도 로그를 확인할 수 있다. CloudWatch는 강의에서 다룬 예시다.

## 세부 필기와 실습

모니터링

Metric    (자원)
Event
Log
Trace

messages - 시스템 내부에서 이루어지는 로그들이 담김
cron

RCA = Root Cause Analysis

Amazon CloudWatch 에이전트를 Web Application 적용히여 로그를 Amazon CloudWatch Logs로 Push한다 그래서 Ec2가 죽더라도 에러 로그를 볼수가 있다.

ELK\_Filebeat\_중앙로그관리\_노션실습 (원본 하위 자료)

---

[과목 목차로 돌아가기](/library/monitoring/)
