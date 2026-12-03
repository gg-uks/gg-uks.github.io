---
title: "12. cron, at과 Chrony 시간 동기화"
date: 2026-10-23 00:00:00 +0900
categories: [Linux]
tags: [cron, chrony]
study_order: 120
---

## 작업 예약
at은 지정 시간에 한 번, cron은 정기적으로 반복한다. crond가 사용자 crontab을 읽어 실행한다.

| 필드 | 범위 |
|---|---|
| 분 | 0~59 |
| 시 | 0~23 |
| 일 | 1~31 |
| 월 | 1~12 |
| 요일 | 0~7 |

~~~cron
0 4 * * * /usr/local/bin/backup.sh
*/5 * * * * /usr/local/bin/check-service.sh
0 5 1 * * /usr/local/bin/monthly-backup.sh
~~~

~~~bash
crontab -l
crontab -e
systemctl status crond
journalctl -u crond
~~~

/etc/cron.d의 시스템 crontab은 사용자 필드도 요구한다. 실행 경로와 환경변수, 로그, 중복 실행 여부를 확인한다.

## 시간 동기화
여러 서버에 예약 작업과 로그 분석을 적용할 때 서버별 시간이 다르면 장애 시점 추적이 어렵다.

~~~bash
timedatectl
systemctl status chronyd
chronyc tracking
chronyc sources -v
~~~

원본 실습에서는 날짜를 변경한 테스트 환경에서 chronyd 상태와 시간 동기화 동작을 살펴봤다. 운영 서버의 시간을 갑자기 변경하는 방식은 DB, 인증, 스케줄러에 영향을 줄 수 있어 피한다.

## 로그 집중과 Hotspot
특정 디스크나 서비스에 기록이 몰리는 경우 자원 사용량을 확인하고 보관·회전 정책을 검토한다. 예약 작업이 같은 시간에 몰리는 경우 스케줄 분산도 고려한다.

기록 출처: 스케줄러, Chrony 실습.
