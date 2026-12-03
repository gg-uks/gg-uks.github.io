---
title: "04. Linux 백업 전략과 원격 자동화"
date: 2026-10-30 00:00:00 +0900
categories: [Monitoring]
tags: [backup, scp, cron]
study_order: 40
---

## 백업 전략
전체/증분, 온라인/오프라인, 보관 주기를 데이터 성격에 맞춰 결정한다. RPO는 허용 가능한 데이터 손실 범위, RTO는 목표 복구 시간이다. 복구 테스트를 수행해야 실제 복원 가능성을 알 수 있다.

## 아카이브와 원격 전송

~~~bash
tar -czf labs.tar.gz -C /root LABs
tar -tzf labs.tar.gz
scp labs.tar.gz backup-user@backup-server:/BACKUP/
~~~

tar -c는 생성, -t는 목록, -x는 추출, -z는 gzip이다. bzip2는 -j를 사용한다. 압축률과 처리 시간은 데이터에 따라 다르다.

## LAB6 백업 흐름
실습 기록에서는 HTTPD, MariaDB, NPM/Node.js, SystemLog를 종류별로 분리해 별도 서버에 전송하도록 스크립트를 구성했다.

~~~text
대상 선택 → tar 또는 일관성 있는 DB dump → GPG 암호화
         → SCP .part 전송 → 성공 시 이름 변경 → Slack 알림
~~~

전송 도중 중단된 파일을 정상 백업으로 판단하지 않도록 임시 이름을 사용한다. DB 실행 중 데이터 디렉터리 단순 압축은 일관성을 보장하지 않는다.

| 대상 | 실습 일정 |
|---|---|
| SystemLog | 매일 04:00 |
| MariaDB | 매일 01:00 |
| NPM | 즉시 및 월간 05:00 |
| HTTPD | 월간 05:00 |

원본 비밀키, Webhook, 실제 계정과 IP는 공개하지 않는다. 암호화 키 복구 가능성, 전송 실패 시 종료 코드, 백업 용량과 복원 검증을 함께 확인한다.

기록 출처: Backup, 10/20 파일 백업 실습, LAB6 백업 기록.
