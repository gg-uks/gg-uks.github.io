---
title: "03. Filebeat + ELK 중앙 SSH 로그 수집 실습"
date: 2026-10-30 00:00:00 +0900
categories: [Monitoring]
tags: [elk, filebeat, logstash]
study_order: 30
---

## 실습 환경
Rocky Linux 10.x, Elasticsearch/Kibana/Logstash/Filebeat 7.17.29를 사용한 중앙 로그 실습이다. 원본에는 2026-10-30 로그 수집 및 Grok 필드 분리 확인이 기록되어 있다.

~~~text
Server1 /var/log/secure
  → Filebeat → TCP 5044 / Logstash
  → Grok → Elasticsearch → Kibana Discover
~~~

SSH 로그인 성공·실패, 사용자명, IP, 포트를 구조화해 검색하는 것이 목적이다.

## Filebeat 설정 예시

~~~yaml
filebeat.inputs:
  - type: log
    enabled: true
    paths:
      - /var/log/secure
output.logstash:
  hosts: ["log-server:5044"]
~~~

실습 당시 버전 기준 예시이며 최신 버전에서는 filestream 등 지원 설정을 확인한다.

## 장애 해결 기록

| 증상 | 원인 및 대응 |
|---|---|
| Logstash 5044 미개방 | queue 경로 쓰기 권한 부족 → 소유권/권한 점검 |
| no route to host | Server3 firewalld 5044 미허용 → 수집 서버만 접근 허용 |
| Discover 사용자/IP 없음 | Grok 추출 전 → 파싱 적용 및 새 이벤트 확인 |
| 일부 값 미표시 | 이벤트 포맷 차이 → 원문과 필터 확인 |
| 인덱스 yellow | 단일 노드 복제 샤드 미할당 여부 확인 |

~~~bash
filebeat test config -e
filebeat test output -e
journalctl -u logstash -n 50 --no-pager
ss -nltp | grep 5044
~~~

Kibana에서 sshd-secure-* 인덱스의 login_result, ssh_user, client_ip 등을 확인했다. 실습 버전과 설정을 신규 운영 환경에 그대로 적용하기보다는 지원 여부와 인증·TLS를 먼저 확인한다.

기록 출처: ELK_Filebeat_중앙로그관리_노션실습.
