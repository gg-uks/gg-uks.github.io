---
layout: page
title: "Docker 8일차 · 마운트 용량 제한과 데이터 볼륨"
permalink: /library/notes/432a36097999807b95e7ed8bbed5f5c0/
render_with_liquid: false
toc: true
library_group: docker
library_order: 9
library_archive: false
library_empty: false
library_summary: "Loop Mount, Loop Device, ext4, Storage Quota, Data Volume Container, volumes-from, 데이터 영속성"
---

[← 기술 서재](/library/) · [과목 목차](/library/docker/) · [8일차 실습 기록](/posts/docker-day-8/)

## 마운트와 저장 용량 관리

| 핵심 키워드 | 의미 |
|---|---|
| Loop Device | 일반 파일을 블록 장치로 연결하는 Linux 가상 장치 |
| Loop Mount | 이미지 파일에 만든 파일시스템을 호스트 디렉터리에 마운트하는 방식 |
| ext4 | Linux 파일시스템 |
| Storage Quota | 데이터 저장 용량을 제한하는 개념 |
| /etc/fstab | 부팅 시 사용할 파일시스템 마운트 설정 |

실습에서는 512MiB 이미지 파일을 ext4로 초기화하고 호스트 디렉터리를 거쳐 컨테이너 /webapp에 Bind Mount했다. 실제 df -h 출력은 488M, 가용 용량 452M이었다. 컨테이너 전체의 저장 용량을 제한한 것이 아니라 특정 마운트 영역의 파일시스템 크기를 제한한 것이다. 자세한 명령어와 결과는 [실습 기록](/posts/docker-day-8/)에서 확인할 수 있다.

## 데이터 볼륨 공유

| 핵심 키워드 | 의미 |
|---|---|
| Data Volume Container | 실행 프로세스 없이 다른 컨테이너에 볼륨 마운트를 제공할 수 있는 참조 컨테이너 |
| docker create | 컨테이너 생성 및 실행 환경 준비, 프로세스 시작 없음 |
| --volumes-from | 지정한 컨테이너의 마운트를 다른 컨테이너에서 재사용 |
| Anonymous Volume | Docker가 이름을 자동 부여하는 볼륨 |
| Named Volume | 사용자 지정 이름을 통해 독립적으로 관리하는 볼륨 |
| Data Persistence | 컨테이너의 수명과 데이터 저장소의 수명을 분리하는 개념 |

datavol을 docker create로 생성한 뒤 두 Ubuntu 컨테이너에서 --volumes-from으로 같은 볼륨을 연결했다. 첫 컨테이너의 파일을 다음 컨테이너에서 읽고 두 번째 파일까지 저장한 것을 확인했다. 두 컨테이너가 동일한 저장소를 바라보는 구조이며 네트워크를 통한 데이터 복제와는 다르다.

## Swarm 관련 복습

Swarm 서비스는 매니저에서 docker service create로 생성한다. 매니저에서 docker run을 사용하더라도 그 자체가 Swarm 서비스가 되는 것은 아니다. 기본 local 볼륨은 노드마다 독립적이고 Bind Mount 경로도 노드에 의존하므로 멀티 노드에서는 스토리지와 배치 정책을 함께 설계한다.

참고: [Docker Volumes](https://docs.docker.com/engine/storage/volumes/) · [Bind mounts](https://docs.docker.com/engine/storage/bind-mounts/).
