---
title: "01. Cacti와 SNMP 기반 서버 관제"
date: 2026-10-22 00:00:00 +0900
categories: [Monitoring]
tags: [cacti, snmp, rrdtool]
study_order: 10
---

## 구축 구성
Rocky Linux 10.2 실습 기록에는 Cacti 1.2.32 설치 매뉴얼이 있다. 패키지 검색 결과 Cacti가 나오지 않아 공식 소스를 이용하는 설치 방식으로 진행했다.

~~~text
SNMP Agent → Cacti poller → RRDtool → Web UI
                     └→ MariaDB (설정/관리 정보)
~~~

Apache/PHP는 화면, MariaDB는 관리 데이터, SNMP는 대상 지표 수집, RRDtool은 시계열 저장과 그래프에 활용된다.

## 구축 순서
1. OS, IP, 시간대 점검.
2. EPEL/CRB 저장소와 필수 패키지 확인.
3. Apache, MariaDB, PHP, SNMP, RRDtool 준비.
4. Cacti 소스 설치 및 DB 초기 설정.
5. poller 예약 실행과 웹 설치 절차 확인.
6. SNMP 장치 등록, 데이터 수집 및 그래프 확인.

~~~bash
dnf search cacti
systemctl status httpd mariadb snmpd
php -v
rrdtool --version
ss -lntup
~~~

기존 DB에 신규 설치용 초기화 SQL을 반복 실행하지 않는다. SNMP community나 DB 비밀번호 등은 공개 문서에 포함하지 않는다. 운영 환경에서는 SNMPv3 및 관리망 접근 통제를 검토한다.

기록 출처: Linux_Cacti 설치하는방법.
