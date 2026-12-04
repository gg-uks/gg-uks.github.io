---
title: "06. 이미지 레이어, 컨테이너 종료와 Registry"
date: 2026-12-02 00:00:00 +0900
categories: [Docker]
tags: [image, registry, runtime]
study_order: 60
---

## 이미지와 실행 상태
OCI 이미지는 읽기 전용 레이어와 실행 설정으로 구성된다. 컨테이너마다 writable layer가 생성된다. Dockerfile은 재현 가능한 이미지 빌드에 사용한다.

~~~bash
docker images
docker image history nginx
docker image inspect nginx
docker ps -a
docker inspect --format '{% raw %}{{.State.ExitCode}}{% endraw %}' myweb1
~~~

## 종료 원인
MySQL 이미지를 /bin/bash로 실행한 실습에서는 셸이 종료되면 컨테이너도 종료될 수 있다는 점을 확인했다. MariaDB 이미지는 기본 설정에서 DB 서버 프로세스를 실행한다. ENTRYPOINT와 CMD가 주 프로세스에 영향을 준다.

~~~bash
docker logs mariadb
docker inspect --format '{% raw %}{{json .Config.Entrypoint}}{% endraw %} {% raw %}{{json .Config.Cmd}}{% endraw %}' mariadb
~~~

## Registry 배포

~~~bash
docker tag myweb:1.0 example-user/myweb:1.0
docker login
docker push example-user/myweb:1.0
~~~

예시 사용자명이다. 저장소에 접근 가능한 계정으로 인증한다. Docker Hub 외에 Harbor 등 사설 Registry를 운영할 수 있다. 공개 이미지와 비공개 이미지 접근 정책을 구분한다.

docker commit은 컨테이너 쓰기 레이어의 변경을 새 이미지로 저장하는 기능이며 볼륨 데이터를 포함하지 않는다. 장기적인 배포는 Dockerfile 및 CI 빌드로 재현할 수 있게 관리한다.

기록 출처: Docker 2~3일차 이미지 및 컨테이너 실습.
