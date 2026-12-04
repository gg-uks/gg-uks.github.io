---
title: "04. Docker 전용 디스크와 설치 검증"
date: 2026-12-01 00:00:00 +0900
categories: [Docker]
tags: [docker, storage, ubuntu]
study_order: 40
---

## 실습 결과
Ubuntu hostos01에서 별도 디스크 /dev/sdb1을 ext4로 만들어 /var/lib/docker에 마운트하고 fstab에 등록했다. 기록상 98GB 파일시스템에 약 93GB 여유 공간이 확인됐다.

~~~bash
lsblk -f
findmnt /var/lib/docker
df -h /var/lib/docker
docker version
docker info
~~~

Docker가 이미 실행 중인 서버에서 기존 디렉터리를 덮어 마운트하면 기존 데이터가 가려질 수 있다. 신규 구축 또는 별도 마이그레이션 계획이 필요하다.

## 공식 APT 설치 흐름
Ubuntu 배포판에 맞는 Docker 공식 서명 키와 APT 저장소를 등록하고 docker-ce, docker-ce-cli, containerd.io, buildx 및 compose plugin을 설치한다.

~~~bash
sudo systemctl status docker
docker info --format '{% raw %}{{.DockerRootDir}}{% endraw %}'
docker info --format '{% raw %}{{.Driver}}{% endraw %}'
~~~

실습에서 Docker Root Dir은 /var/lib/docker, storage driver는 overlayfs로 표시됐다. containerd 이미지 저장소를 사용할 경우 containerd의 데이터 경로도 별도 확인한다.

## 권한
docker 그룹에 사용자를 추가하면 sudo 없이 명령을 실행할 수 있다. 다만 Docker 소켓 접근은 호스트의 root 수준 권한과 관련 있으므로 신뢰할 수 있는 사용자에게만 부여한다.

[Docker 학습 저장소](https://github.com/gg-uks/Docker_Study)

기록 출처: Docker 1일차 원본 설치 및 검증.
