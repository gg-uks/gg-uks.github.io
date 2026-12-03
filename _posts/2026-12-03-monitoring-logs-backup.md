---
title: "서버 모니터링, 로그 수집과 백업"
date: 2026-12-03 00:00:00 +0900
categories: [Monitoring]
tags: [cacti, prometheus, grafana, elk, backup]
study_order: 0
---

서버를 구축한 다음에는 장애가 발생했을 때 원인을 확인할 방법이 필요하다. Cacti 설치, 메트릭 수집, 로그 전달, 백업 자동화를 실습하면서 운영 도구의 역할을 나눠 정리했다.

## 관제 도구

| 도구 | 수집 및 활용 |
|---|---|
| Cacti | SNMP 기반 지표와 RRDtool 그래프 |
| Prometheus | 시계열 메트릭 수집 |
| Grafana | 지표 시각화 |
| Filebeat / Logstash | 로그 전달 및 파싱 |
| Elasticsearch / Kibana | 로그 저장·검색 및 탐색 |

## Cacti 설치 중 확인한 점

Rocky Linux 실습에서 패키지 검색으로 Cacti를 찾지 못해 소스 설치 방식을 검토하고 매뉴얼을 작성했다. Apache, MariaDB, PHP, SNMP, RRDtool처럼 각 구성 요소가 따로 동작하므로 서비스 상태를 하나씩 확인해야 한다.

~~~bash
dnf search cacti
systemctl status httpd
systemctl status mariadb
systemctl status snmpd
~~~

## SSH 로그 수집

~~~text
서버의 SSH 인증 로그
    -> Filebeat
    -> Logstash (필드 파싱)
    -> Elasticsearch
    -> Kibana
~~~

SSH 로그인 기록을 검색할 수 있도록 별도 인덱스를 구성하는 실습을 진행했다. 로그는 장애가 발생한 시점과 인증 성공·실패 여부를 확인하는 데 활용한다.

## 원격 백업

실습에서는 웹 서비스, DB, Node.js 관련 파일, 시스템 로그를 종류별로 구분하고 백업 서버에 전송하는 스크립트를 작성했다.

~~~text
백업 대상 선택 -> 압축 또는 DB dump -> 암호화
    -> SCP 임시 파일 전송 -> 이름 변경 -> 결과 알림
~~~

SCP가 도중에 실패했을 때 미완성 파일이 정상 백업처럼 보이지 않도록 임시 파일 이름을 사용했다. DB는 실행 중인 데이터 디렉터리를 무조건 압축하는 대신 DB에 맞는 일관성 있는 덤프 또는 백업 도구를 사용한다.

백업 파일이 존재한다는 것만으로 복구가 보장되는 것은 아니다. 별도의 환경에서 복원하고 실제 서비스와 데이터까지 확인해야 한다.
