---
title: "강의 필기 정리 · Monitoring · 로그 · 백업"
date: 2026-12-24 00:00:00 +0900
categories: [Monitoring]
tags: [lecture-notes, observability, sysstat, sar, cron, backup, prometheus]
study_order: 5
permalink: /posts/lecture-notes-monitoring/
---

[강의 필기 전체 목차](/posts/bootcamp-study-index/) · [Monitoring 학습 기록](/study/monitoring/)

Linux 수업의 자원 수집, 성능 리포트, 로그 검색 및 예약 백업과 Kubernetes 관제 실습을 주제별로 연결한다.

## 1. Observability

MELT는 시스템에서 관측하는 데이터 유형을 뜻한다.

| 유형 | 예시 |
| --- | --- |
| Metrics | CPU 사용량, 메모리, Disk I/O, 네트워크 |
| Events | 배포, 노드 상태 변경, 경고 이벤트 |
| Logs | 프로그램·서비스의 실행 기록 |
| Traces | 요청이 여러 서비스로 전달되는 경로 |

LGTM 스택에서 Loki는 로그, Grafana는 시각화, Tempo는 트레이스, Mimir는 Prometheus 호환 장기 메트릭 저장·조회 시스템이다. OpenTelemetry는 텔레메트리 생성·수집·전달을 위한 표준과 도구이며 Mimir, Prometheus와 동일한 제품이 아니다.

## 2. 시스템 성능 지표 수집

~~~bash
sar 2 3
vmstat 2 3
iostat -xz 2 3
free -h
df -h
ss -ant
~~~

sar는 시스템 활동 통계, vmstat는 메모리·프로세스·CPU, iostat는 블록 장치 I/O 및 CPU 관련 통계를 확인한다. 일부 도구는 sysstat 패키지가 필요하다. 각 숫자 2와 3은 수집 간격(초)과 반복 횟수다. CPU의 iowait 등 한 가지 값만으로 병목을 단정하지 않는다.

### 시스템 성능 리포트 스크립트

강의의 perf_report.sh 흐름을 보존한 복습용 예시다.

~~~bash
#!/bin/bash
REPORT_FILE="system-performance-$(date +%F).txt"
INTERVAL=2
COUNT=5

{
  echo "LINUX SYSTEM PERFORMANCE REPORT"
  date
  echo "[1] SAR"
  if command -v sar >/dev/null; then
    sar "$INTERVAL" "$COUNT"
  else
    echo "sar is not installed"
  fi
  echo "[2] VMSTAT"
  if command -v vmstat >/dev/null; then
    vmstat "$INTERVAL" "$COUNT"
  else
    echo "vmstat is not installed"
  fi
  echo "[3] IOSTAT"
  if command -v iostat >/dev/null; then
    iostat -xz "$INTERVAL" "$COUNT"
  else
    echo "iostat is not installed"
  fi
} > "$REPORT_FILE"

printf 'Report: %s\n' "$REPORT_FILE"
~~~

~~~bash
chmod 700 perf_report.sh
./perf_report.sh
ls -lh system-performance-*.txt
~~~

## 3. 여러 서버의 리포트 수집

~~~bash
sar 2 10 > "sar-$(date +%F).txt"
scp "sar-$(date +%F).txt" labuser@backup-server:/BACKUP/
~~~

강의에서는 3대 서버의 sar 리포트를 백업 서버로 취합했다. 호스트명이 포함된 파일명으로 충돌을 방지하고 전송 후 파일 수, 크기, 해시를 확인한다.

## 4. 로그 기반 장애 분석

~~~bash
grep -Ein 'error|fatal' server.log
grep -C 1 -i fatal server.log
journalctl -u nginx -n 100 --no-pager
~~~

로그의 사건 발생 시각, 수준(INFO/WARN/ERROR/FATAL), 관련 서비스·요청을 구분한다. 장애가 발생하면 해당 시간대의 메트릭 및 이벤트와 함께 원인을 좁혀 간다. NTP/chrony 등 시간 동기화가 로그의 비교 기준을 맞추는 데 중요하다.

~~~bash
timedatectl
# NTPsec 실습에서:
ntpq -p
~~~

## 5. cron과 예약 백업

~~~cron
# 시간: 매일 오전 4시 (백업 스크립트가 검증된 경우)
0 4 * * * /usr/local/bin/backup.sh
~~~

crontab은 분, 시, 일, 월, 요일 순서로 작성한다. 시스템 cron 사용 시 사용자 지정 필드가 별도로 있을 수 있다. 명령 출력과 오류를 파일에 남기고 PATH 및 권한을 고려한다.

~~~bash
crontab -l
journalctl -u crond -n 50 --no-pager
~~~

서비스 이름과 로그 위치는 배포판에 따라 다르다. 강의의 백업, SCP, 정리 작업을 각각 분 단위로 예약한 방식은 전송 성공 전에 삭제가 시작될 수 있다. 실무에서는 하나의 스크립트가 백업 생성 → 검증 → 전송 성공 확인 → 보존 정책의 순서로 수행하게 한다. DB는 적절한 dump/스냅샷으로 일관성을 보장하고 복원 테스트를 수행한다.

## 6. Kubernetes 관제 도구

강의에서는 Prometheus, Grafana, kube-state-metrics 및 node-exporter를 배포하는 예제를 사용했다.

| 구성 | 역할 |
| --- | --- |
| Prometheus | 메트릭 스크레이프 및 시계열 질의 |
| node-exporter | 노드 OS 자원 지표 제공 |
| kube-state-metrics | Kubernetes 객체의 선언·관측 상태 지표 |
| Grafana | 대시보드와 시각화 |

~~~bash
kubectl -n monitoring get pods,svc -o wide
kubectl -n monitoring get ds
kubectl -n monitoring get events --sort-by=.metadata.creationTimestamp
~~~

강의 로그에서 Grafana, Prometheus 및 node-exporter Pod의 Running 상태가 보였다. 실제 scrape target UP 및 대시보드 지표의 존재까지 따로 확인해야 한다. 외부 매니페스트나 대시보드 파일은 적용 전에 내용과 권한을 검토하고, 관리 UI를 공용 네트워크에 바로 공개하지 않는다.

## 참고

- [Prometheus 공식 문서](https://prometheus.io/docs/introduction/overview/)
- [OpenTelemetry 공식 문서](https://opentelemetry.io/docs/)
- [Monitoring 학습 기록](/study/monitoring/)
