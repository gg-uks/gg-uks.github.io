---
layout: page
title: "Docker 7일차 · 자원 제한과 Volume"
permalink: /library/notes/431a360979998065b011e5b9c6dfdc58/
render_with_liquid: false
toc: true
library_group: docker
library_order: 8
library_archive: false
library_empty: false
library_summary: "Resource Limit, CPU Shares, Cpuset, Swap, OOM, BPS, IOPS, 부하 테스트, Volume, Bind Mount, DB 호환성, Nginx 로그, Anonymous Volume, Sidecar, Timezone"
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

## Storage와 Docker Volume

| 핵심 용어 | 개념 |
|---|---|
| Data Persistence | 컨테이너 수명과 데이터 수명을 분리한다. |
| Bind Mount | 사용자가 지정한 호스트 경로를 컨테이너에 연결한다. |
| Named Volume | Docker가 관리하는 이름 기반 영구 저장소다. |
| Copy-on-write | 이미지 계층을 수정할 때 쓰기 레이어에 복사하는 방식이며 볼륨은 일반적으로 이 레이어를 우회한다. |
| DAS / NAS / SAN | 직접 연결, 네트워크 파일 접근, 네트워크 블록 접근 방식이다. |
| NFS | 네트워크 파일시스템을 공유하는 프로토콜이다. |
| S3 | 객체 저장소이며 로컬 볼륨과 같은 파일시스템 방식은 아니다. |
| Redo Log | InnoDB가 데이터 변경 사항을 복구하는 데 사용하는 로그다. |
| innodb_fast_shutdown | InnoDB의 종료 방식을 제어하며 업그레이드 전에 충분한 정리를 수행할 수 있다. |

DB 저장소, 로그 관리, 파일 공유 및 CI/CD 설정 파일에 마운트를 활용할 수 있다. 파일 기반 로그를 마운트하면 컨테이너에 접속하지 않고 호스트에서 조회할 수 있다.

볼륨은 데이터 영속성을 제공하지만 DB 버전 호환성을 보장하지 않는다. MySQL 5.7/8.0 및 MariaDB 10.2 비교 실습, Redo Log 오류, 정상 종료 후 복사본 검증은 [7일차 실습 기록](/posts/docker-day-7/#7-bind-mount-기반-mysql-데이터-재사용-실습)에 정리했다.

## 로그 관리와 볼륨 경로

노션 실습에서 Nginx의 /var/log/nginx를 호스트의 /home/kevin/nginx-log에 Bind Mount했다. 8011 포트로 접속하고 호스트에서 tail -f access.log를 실행하여 GET / 200 응답과 GET /favicon.ico 404 응답을 확인했다.

| 종류 | 경로 결정 방식 |
|---|---|
| Bind Mount | 호스트 경로와 컨테이너 경로 모두 직접 지정 |
| Named Volume | 이름과 컨테이너 경로 지정, Docker가 호스트 저장 위치 관리 |
| Anonymous Volume | 컨테이너 경로만 지정, Docker가 볼륨 이름과 저장 위치 관리 |

기본 local 볼륨은 Docker 데이터 루트 아래 volumes/볼륨명/_data에 저장된다. 실제 경로는 docker volume inspect로 확인한다. -v에 경로를 하나만 지정해도 호스트의 해당 경로가 자동 연결되는 것은 아니다. [실습 기록](/posts/docker-day-7/)에서 실제 명령어와 로그 결과를 확인할 수 있다.

## Sidecar 패턴

노션에 추가한 로그 수집기 패턴은 메인 컨테이너와 보조 컨테이너의 역할을 분리하는 구조다. nginx_main은 로그를 생성하고 log_sidecar는 동일한 Bind Mount에서 로그를 읽는다. --net container:nginx_main은 네트워크 네임스페이스 공유 옵션이며 파일 공유는 별도 마운트가 필요하다. 수집기에는 읽기 전용 마운트를 고려한다.

| 핵심 용어 | 개념 |
|---|---|
| Sidecar | 메인 서비스에 로그 수집, 프록시 등의 보조 기능을 제공하는 컨테이너 |
| Network Namespace 공유 | IP, localhost 및 포트 공간 공유 |
| Read-only Mount | :ro 옵션으로 마운트 경유 쓰기를 제한 |
| tail -F | 이름을 기준으로 로그 파일 추적 및 재시도 |

실습에서 발생한 이미지 누락 오류와 재현 명령어는 [7일차 실습 기록](/posts/docker-day-7/)에 정리했다. Sidecar의 수정 후 실행 결과는 아직 확인되지 않았다.

## 추가 질의응답: 시간 동기화

동일 호스트의 컨테이너는 일반적으로 시스템 시각을 공유하지만 시간대 표시는 다를 수 있다. 분산 환경에서는 호스트 간 NTP 동기화, UTC 기준 로그, DB 세션 시간대 확인을 구분한다. TZ 설정은 시간대 표시를 변경하는 것이지 실제 시스템 시각을 동기화하는 기능은 아니다.
