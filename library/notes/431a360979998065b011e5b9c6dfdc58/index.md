---
layout: page
title: "Docker 7일차 · CPU·Memory·Disk 자원 제한"
permalink: /library/notes/431a360979998065b011e5b9c6dfdc58/
render_with_liquid: false
toc: true
library_group: docker
library_order: 8
library_archive: false
library_empty: false
library_summary: "Resource Limit, CPU Shares, Cpuset, Swap, OOM, BPS, IOPS, 부하 테스트"
---

[← 기술 서재](/library/) · [과목 목차](/library/docker/) · [7일차 실습 기록](/posts/docker-day-7/)

## Resource Limit

컨테이너는 호스트 커널과 자원을 공유한다. Cgroups는 자원 사용량의 측정과 제한에 활용되고 Namespace는 자원의 가시성을 격리한다.

| 항목 | 역할 |
|---|---|
| CPU Limit | CPU 사용 시간 상한 |
| CPU Shares | CPU 경합 시 상대적 배분 가중치 |
| Cpuset | 실행 가능한 논리 CPU 지정 |
| Memory Limit | 컨테이너 메모리 사용 상한 |
| Memory Swap | RAM과 Swap을 합한 한도 |
| OOM Killer | 메모리 회수가 어려울 때 프로세스 종료 가능 |
| BPS | 초당 데이터 처리량 |
| IOPS | 초당 I/O 작업 횟수 |
| Cache | 재접근 성능 향상을 위한 임시 저장 |
| Buffer | 처리 속도 차이 완충을 위한 임시 저장 |

CPU는 한도에 도달하면 실행 시간이 제한되고, 메모리는 회수가 불가능하면 OOM이 발생할 수 있다. --memory와 --memory-swap을 같게 설정하면 해당 컨테이너의 Swap 사용이 차단된다. 디스크 BPS 제한은 저장 용량 제한과 별개다.

## 운영 관점

MSA, CI/CD, Multi-Tenant 환경에서 중요 서비스의 자원 경쟁을 줄이고 성능을 예측할 수 있도록 한다. DoS에 대한 피해 완화에는 도움이 되지만 모든 공격을 차단하는 것은 아니다.

CPU, Memory, Disk, Network를 측정하고 서비스별 실제 요구량과 응답 시간을 기준으로 한도를 정한다. 부하 테스트 도구로 stress, JMeter, Locust, k6를 학습했다. 메트릭, 로그, 트레이스와 시각화를 구분하며 cAdvisor 등을 활용해 리소스 사용량을 확인할 수 있다.

실제 CPU 변화, 메모리 부하별 성공·실패, 디스크 속도 비교 및 오류 해결은 [7일차 실습 기록](/posts/docker-day-7/)에 정리했다.
