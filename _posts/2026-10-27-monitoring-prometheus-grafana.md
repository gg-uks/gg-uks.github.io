---
title: "02. Prometheus, node_exporter와 Grafana"
date: 2026-10-27 00:00:00 +0900
categories: [Monitoring]
tags: [prometheus, grafana, promql]
study_order: 20
---

## 구조

~~~text
Linux VM / node_exporter :9100
       ↓ scrape
Prometheus :9090
       ↓ query
Grafana :3000
~~~

원본 workbook에서는 Prometheus, Grafana, node_exporter의 설치 및 systemd 등록, 방화벽, 수집 대상 확인, 대시보드 import를 진행했다.

## 설정 예시

~~~yaml
global:
  scrape_interval: 15s
scrape_configs:
  - job_name: node
    static_configs:
      - targets: ['lab-web:9100', 'lab-lb:9100']
~~~

~~~bash
promtool check config /etc/prometheus/prometheus.yml
systemctl status prometheus
curl http://localhost:9090/-/ready
~~~

## 지표와 PromQL
~~~promql
up
100 - (avg by (instance) (rate(node_cpu_seconds_total{mode="idle"}[5m])) * 100)
100 * (1 - node_memory_MemAvailable_bytes / node_memory_MemTotal_bytes)
rate(node_network_receive_bytes_total[5m])
~~~

up=1은 scrape 성공을 의미하며 서비스 전체 정상 여부를 보장하지 않는다. NAT/LB 및 WEB의 네트워크 수신·송신량과 CPU, 메모리, 디스크를 함께 비교한다.

원본 Grafana 대시보드 ID 1860 import 실습과 stress 부하 확인 절차가 있다. 기본 관리 계정은 변경하고 관제 UI는 관리자 접근 범위로 제한한다.

기록 출처: prometheus & grafana workbook, NAT 프로젝트 README.
