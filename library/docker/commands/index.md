---
layout: page
title: "Docker 명령어 정리"
permalink: /library/docker/commands/
toc: true
render_with_liquid: false
---

[← Docker 기술 서재](/library/docker/) · [Docker 학습 기록](/study/docker/)

Docker Engine에서 이미지, 컨테이너와 네트워크를 관리할 때 사용하는 명령어를 정리했다. 정식 명령어와 자주 사용하는 단축 명령어를 함께 표기하고, 실습에서 사용한 이름과 포트를 예제로 활용했다.

[이미지 명령어](#image-commands) · [컨테이너 명령어](#container-commands) · [run 주요 옵션](#run-options) · [실습 예제](#lab-examples) · [오류 해결](#troubleshooting) · [네트워크 명령어](#network-commands) · [리소스 제한](#resource-commands) · [볼륨 관리](#volume-commands)

예제는 명령어별 독립적인 사용 예시다. 전체 코드를 순서대로 실행하는 스크립트가 아니며, 이름 중복이나 포트 충돌을 확인한 뒤 사용한다. `example/myweb`은 자신의 Registry 저장소 이름으로 변경한다.

## 1. 이미지 명령어 (docker image) {#image-commands}

이미지의 생성, 조회, 배포, 저장 및 삭제에 사용한다.

### 이미지 — 생성 및 조회

| 정식 명령어 | 단축 명령어 | 역할 |
|---|---|---|
| [`docker image build`](https://docs.docker.com/reference/cli/docker/image/build/) | `docker build` | Dockerfile을 읽어 이미지를 생성한다. |
| [`docker image ls`](https://docs.docker.com/reference/cli/docker/image/ls/) | `docker images` | 로컬 이미지와 태그를 나열한다. |
| [`docker image inspect`](https://docs.docker.com/reference/cli/docker/image/inspect/) | `docker inspect` | 이미지 설정과 메타데이터를 확인한다. |
| [`docker image history`](https://docs.docker.com/reference/cli/docker/image/history/) | `docker history` | 이미지 생성 이력과 레이어 크기를 확인한다. |

~~~bash
# build — Dockerfile을 읽어 이미지를 생성한다.
docker build -t noderun:1.1 .

# ls — 로컬 이미지와 태그를 나열한다.
docker images

# inspect — 이미지 설정과 메타데이터를 확인한다.
docker image inspect noderun:1.1

# history — 이미지 생성 이력과 레이어 크기를 확인한다.
docker history nginx:1.31.10
~~~

### 이미지 — Registry 및 버전 관리

| 정식 명령어 | 단축 명령어 | 역할 |
|---|---|---|
| [`docker image pull`](https://docs.docker.com/reference/cli/docker/image/pull/) | `docker pull` | 레지스트리에서 이미지를 내려받는다. |
| [`docker image tag`](https://docs.docker.com/reference/cli/docker/image/tag/) | `docker tag` | 기존 이미지에 다른 이름 또는 태그를 붙인다. |
| [`docker image push`](https://docs.docker.com/reference/cli/docker/image/push/) | `docker push` | 레지스트리에 이미지를 업로드한다. |

~~~bash
# pull — 레지스트리에서 이미지를 내려받는다.
docker pull nginx:1.31.10

# tag — 기존 이미지에 다른 이름 또는 태그를 붙인다.
docker tag webfront:1.0 example/myweb:3.0

# push — 레지스트리에 이미지를 업로드한다.
docker push example/myweb:3.0
~~~

### 이미지 — 백업 및 삭제

| 정식 명령어 | 단축 명령어 | 역할 |
|---|---|---|
| [`docker image save`](https://docs.docker.com/reference/cli/docker/image/save/) | `docker save` | 이미지 레이어와 설정을 TAR 아카이브에 저장한다. |
| [`docker image load`](https://docs.docker.com/reference/cli/docker/image/load/) | `docker load` | save로 저장한 이미지와 태그를 복원한다. |
| [`docker image import`](https://docs.docker.com/reference/cli/docker/image/import/) | `docker import` | 파일시스템 TAR에서 새 이미지를 생성한다. |
| [`docker image rm`](https://docs.docker.com/reference/cli/docker/image/rm/) | `docker rmi` | 지정한 이미지 또는 태그를 제거한다. |
| [`docker image prune`](https://docs.docker.com/reference/cli/docker/image/prune/) | — | dangling 이미지를 정리한다. -a는 미사용 이미지까지 대상이다. |

~~~bash
# save — 이미지 레이어와 설정을 TAR 아카이브에 저장한다.
docker save -o noderun.tar noderun:1.1

# load — save로 저장한 이미지와 태그를 복원한다.
docker load -i noderun.tar

# import — 파일시스템 TAR에서 새 이미지를 생성한다.
docker import runnode1-1.tar noderun:1.2

# rm — 지정한 이미지 또는 태그를 제거한다.
docker rmi noderun:1.2

# prune — dangling 이미지를 정리한다. -a는 미사용 이미지까지 대상이다.
docker image prune
~~~

## 2. 컨테이너 명령어 (docker container) {#container-commands}

이미지를 기반으로 생성한 컨테이너의 생명주기, 실행 상태 및 파일시스템을 관리한다.

### 컨테이너 — 생성 및 생명주기

| 정식 명령어 | 단축 명령어 | 역할 |
|---|---|---|
| [`docker container create`](https://docs.docker.com/reference/cli/docker/container/create/) | `docker create` | 컨테이너를 생성하지만 시작하지 않는다. |
| [`docker container run`](https://docs.docker.com/reference/cli/docker/container/run/) | `docker run` | 이미지로 새 컨테이너를 생성하고 시작한다. |
| [`docker container start`](https://docs.docker.com/reference/cli/docker/container/start/) | `docker start` | 정지된 기존 컨테이너를 시작한다. |
| [`docker container stop`](https://docs.docker.com/reference/cli/docker/container/stop/) | `docker stop` | 종료 신호를 보내고 필요시 강제 종료한다. |
| [`docker container restart`](https://docs.docker.com/reference/cli/docker/container/restart/) | `docker restart` | 기존 컨테이너를 종료한 뒤 다시 시작한다. |
| [`docker container kill`](https://docs.docker.com/reference/cli/docker/container/kill/) | `docker kill` | 기본적으로 SIGKILL을 메인 프로세스에 전달한다. |
| [`docker container pause`](https://docs.docker.com/reference/cli/docker/container/pause/) | `docker pause` | 컨테이너의 프로세스 실행을 일시 정지한다. |
| [`docker container unpause`](https://docs.docker.com/reference/cli/docker/container/unpause/) | `docker unpause` | 일시 정지된 프로세스를 재개한다. |
| [`docker container wait`](https://docs.docker.com/reference/cli/docker/container/wait/) | `docker wait` | 컨테이너가 종료될 때까지 기다리고 종료 코드를 출력한다. |

~~~bash
# create — 컨테이너를 생성하지만 시작하지 않는다.
docker create --name demo-web -p 8080:80 nginx:1.31.10

# run — 이미지로 새 컨테이너를 생성하고 시작한다.
docker run -d --name demo-web -p 8080:80 nginx:1.31.10

# start — 정지된 기존 컨테이너를 시작한다.
docker start demo-web

# stop — 종료 신호를 보내고 필요시 강제 종료한다.
docker stop demo-web

# restart — 기존 컨테이너를 종료한 뒤 다시 시작한다.
docker restart demo-web

# kill — 기본적으로 SIGKILL을 메인 프로세스에 전달한다.
docker kill demo-web

# pause — 컨테이너의 프로세스 실행을 일시 정지한다.
docker pause demo-web

# unpause — 일시 정지된 프로세스를 재개한다.
docker unpause demo-web

# wait — 컨테이너가 종료될 때까지 기다리고 종료 코드를 출력한다.
docker wait demo-web
~~~

### 컨테이너 — 상태 및 모니터링

| 정식 명령어 | 단축 명령어 | 역할 |
|---|---|---|
| [`docker container ls`](https://docs.docker.com/reference/cli/docker/container/ls/) | `docker ps` | 컨테이너 목록을 확인한다. -a는 종료된 것까지 표시한다. |
| [`docker container inspect`](https://docs.docker.com/reference/cli/docker/container/inspect/) | `docker inspect` | 컨테이너의 설정, PID, 네트워크 상태를 조회한다. |
| [`docker container logs`](https://docs.docker.com/reference/cli/docker/container/logs/) | `docker logs` | 컨테이너에서 수집된 로그를 확인한다. |
| [`docker container stats`](https://docs.docker.com/reference/cli/docker/container/stats/) | `docker stats` | CPU, 메모리, 네트워크 등 리소스 사용량을 확인한다. |
| [`docker container top`](https://docs.docker.com/reference/cli/docker/container/top/) | `docker top` | 컨테이너 내부의 실행 프로세스를 호스트에서 확인한다. |
| [`docker container port`](https://docs.docker.com/reference/cli/docker/container/port/) | `docker port` | 호스트와 컨테이너의 포트 매핑을 조회한다. |
| [`docker container diff`](https://docs.docker.com/reference/cli/docker/container/diff/) | `docker diff` | 컨테이너 파일시스템 변경 내용을 A/C/D로 확인한다. |

~~~bash
# ls — 컨테이너 목록을 확인한다. -a는 종료된 것까지 표시한다.
docker ps -a

# inspect — 컨테이너의 설정, PID, 네트워크 상태를 조회한다.
docker container inspect demo-web

# logs — 컨테이너에서 수집된 로그를 확인한다.
docker logs -f --tail 100 demo-web

# stats — CPU, 메모리, 네트워크 등 리소스 사용량을 확인한다.
docker stats --no-stream demo-web

# top — 컨테이너 내부의 실행 프로세스를 호스트에서 확인한다.
docker top demo-web

# port — 호스트와 컨테이너의 포트 매핑을 조회한다.
docker port demo-web

# diff — 컨테이너 파일시스템 변경 내용을 A/C/D로 확인한다.
docker diff demo-web
~~~

### 컨테이너 — 접속 및 파일 관리

| 정식 명령어 | 단축 명령어 | 역할 |
|---|---|---|
| [`docker container exec`](https://docs.docker.com/reference/cli/docker/container/exec/) | `docker exec` | 실행 중인 컨테이너에 새 프로세스를 실행한다. |
| [`docker container attach`](https://docs.docker.com/reference/cli/docker/container/attach/) | `docker attach` | 메인 프로세스의 기존 표준 입출력에 연결한다. |
| [`docker container cp`](https://docs.docker.com/reference/cli/docker/container/cp/) | `docker cp` | 호스트와 컨테이너 사이에서 파일을 복사한다. |
| [`docker container commit`](https://docs.docker.com/reference/cli/docker/container/commit/) | `docker commit` | 변경된 컨테이너에서 새로운 이미지를 만든다. |
| [`docker container export`](https://docs.docker.com/reference/cli/docker/container/export/) | `docker export` | 컨테이너 파일시스템을 TAR로 내보낸다. |

~~~bash
# exec — 실행 중인 컨테이너에 새 프로세스를 실행한다.
docker exec -it demo-web /bin/sh

# attach — 메인 프로세스의 기존 표준 입출력에 연결한다.
docker attach demo-web

# cp — 호스트와 컨테이너 사이에서 파일을 복사한다.
docker cp websource/. demo-web:/usr/share/nginx/html/

# commit — 변경된 컨테이너에서 새로운 이미지를 만든다.
docker commit demo-web webfront:1.0

# export — 컨테이너 파일시스템을 TAR로 내보낸다.
docker export -o demo-web.tar demo-web
~~~

### 컨테이너 — 설정 변경 및 삭제

| 정식 명령어 | 단축 명령어 | 역할 |
|---|---|---|
| [`docker container rename`](https://docs.docker.com/reference/cli/docker/container/rename/) | `docker rename` | 기존 컨테이너 이름을 변경한다. |
| [`docker container update`](https://docs.docker.com/reference/cli/docker/container/update/) | `docker update` | CPU, 메모리 제한이나 재시작 정책 등을 변경한다. |
| [`docker container rm`](https://docs.docker.com/reference/cli/docker/container/rm/) | `docker rm` | 정지된 컨테이너를 삭제한다. -f는 실행 중이어도 강제로 제거한다. |
| [`docker container prune`](https://docs.docker.com/reference/cli/docker/container/prune/) | — | 모든 정지된 컨테이너를 정리한다. |

~~~bash
# rename — 기존 컨테이너 이름을 변경한다.
docker rename demo-web demo-web2

# update — CPU, 메모리 제한이나 재시작 정책 등을 변경한다.
docker update --cpus 1 --memory 512m demo-web

# rm — 정지된 컨테이너를 삭제한다. -f는 실행 중이어도 강제로 제거한다.
docker rm demo-web

# prune — 모든 정지된 컨테이너를 정리한다.
docker container prune
~~~

## 3. docker run 주요 옵션 {#run-options}

~~~bash
docker run -d --name runnode1-1 -p 6061:6060 -h noderun noderun:1.1
~~~

| 옵션 | 의미 | 사용 예 |
|---|---|---|
| `-i` | 표준 입력 유지 | `-i` |
| `-t` | 가상 터미널 할당 | `-it` |
| `-d` | 백그라운드 실행 | `-d` |
| `--name` | 컨테이너 이름 지정 | `--name runnode1-1` |
| `-h` | 컨테이너 호스트명 지정 | `-h noderun` |
| `-p` | 호스트 포트:컨테이너 포트 매핑 | `-p 6061:6060` |
| `-P` | 노출된 포트를 임의 호스트 포트에 매핑 | `-P` |
| `--rm` | 종료 시 컨테이너 자동 제거 | `--rm` |
| `--restart` | 재시작 정책 설정 | `--restart unless-stopped` |
| `-e` | 환경 변수 지정 | `-e APP_ENV=dev` |
| `-v` | 볼륨 또는 호스트 경로 마운트 | `-v appdata:/data` |
| `--mount` | 마운트 유형과 경로를 명시 | `--mount type=volume,src=appdata,dst=/data` |
| `--network` | 연결할 네트워크 지정 | `--network app-net` |
| `-w` | 작업 디렉터리 지정 | `-w /app` |
| `--entrypoint` | 이미지 진입점 재정의 | `--entrypoint /bin/sh` |
| `--init` | 시그널 전달과 프로세스 회수를 위한 init 사용 | `--init` |
| `--cpus` | CPU 사용량 제한 | `--cpus 1` |
| `--memory` | 메모리 사용량 제한 | `--memory 512m` |

`-p 6061:6060`에서 왼쪽은 호스트 포트, 오른쪽은 컨테이너 포트다. `EXPOSE`만으로 호스트 포트가 공개되지는 않는다. `--rm`과 `--restart`는 함께 사용할 수 없다.

## 4. 실습 예제 {#lab-examples}

### 웹 소스 복사 및 이미지 배포

~~~bash
# HostOS01
docker cp websource/. webserver8:/usr/share/nginx/html/
docker commit webserver8 webfront:1.0
docker tag webfront:1.0 example/myweb:3.0
docker push example/myweb:3.0

# HostOS02
docker pull example/myweb:3.0
docker run -d --name webserver2 -p 8001:80 example/myweb:3.0
curl localhost:8001
~~~

위 예시는 실습에서 사용한 commit/push 흐름을 tag 명령까지 포함해 재구성한 것이다. Registry 로그인 및 업로드 권한이 필요하다.

### Save / Load — 이미지 백업과 복구

~~~bash
# HostOS01
docker save -o noderun.tar noderun:1.1

# TAR 파일을 전송한 뒤 HostOS02
docker load -i noderun.tar
docker images
~~~

### Export / Import — 파일시스템 복구

~~~bash
# HostOS01
docker export runnode1-1 > runnode1-1.tar

# TAR 파일을 전송한 뒤 HostOS02
cat runnode1-1.tar | docker import - noderun:1.2
~~~

import의 `-`는 파일명 대신 표준 입력(STDIN)을 사용한다는 뜻이다. export/import는 기존 CMD와 ENTRYPOINT를 보존하지 않으므로 실행 명령이 없는 이미지가 만들어질 수 있다.

~~~bash
# CMD를 추가하여 다시 import
docker import --change 'CMD ["node", "/app/runapp.js"]' runnode1-1.tar noderun:1.2

# 실행 설정 확인 및 컨테이너 생성
docker image inspect noderun:1.2 --format '{{json .Config.Cmd}}'
docker run -d --name runnode1-2 -p 6002:6060 noderun:1.2
docker logs runnode1-2
~~~

Dockerfile로 재빌드하거나 run에 명령어를 직접 전달하는 것도 가능하다. 기존 tini 및 WORKDIR을 복구하려면 추가 설정이 필요하다.

| 구분 | save / load | export / import |
|---|---|---|
| 대상 | 이미지 | 컨테이너 파일시스템 |
| 레이어와 CMD/ENTRYPOINT | 보존 | 보존하지 않음 |
| 태그 | 보존 | 새로 지정 가능 |
| 마운트된 볼륨 데이터 | 별도 백업 | 별도 백업 |

실제 진행한 과정과 복구 결과의 확인 범위는 [Docker 4일차 실습 기록](/posts/docker-day-4/)에 정리했다.

## 5. 자주 발생하는 오류 {#troubleshooting}

| 증상 | 확인 및 해결 |
|---|---|
| docker run 이후 docker ps에 없음 | `docker ps -a`, `docker logs 이름`으로 종료 원인 확인 |
| Exited (127) | CMD, ENTRYPOINT, 실행 파일 경로 확인 |
| no command specified | import 과정에서 실행 설정이 유실되었는지 확인하고 CMD 지정 |
| container name is already in use | `docker ps -a`로 기존 이름 확인, 이름 변경 또는 불필요한 컨테이너 삭제 |
| port is already allocated | 사용 중인 호스트 포트를 확인하고 다른 포트로 매핑 |
| docker cp requires 2 arguments | 원본과 목적지 사이 인자 확인. `websource/.` 내부에 공백 금지 |
| open change: no such file or directory | import의 `--change` 옵션 앞 하이픈 확인 |

`docker attach`는 메인 프로세스의 입출력과 연결되므로 단순 로그 조회에는 `docker logs -f`를 사용한다. 대화형 컨테이너에서 기본 분리 키는 Ctrl+P, Ctrl+Q다.

`rm`, `rmi`, `prune`, `kill`은 서비스 중단이나 파일시스템 데이터 삭제로 이어질 수 있다. 대상과 백업을 확인하고 실행한다. 특히 데이터베이스는 정상 종료 및 데이터 전용 백업이 필요하다.

## 6. 네트워크 명령어 (docker network) {#network-commands}

| 명령어 | 역할 |
|---|---|
| [`docker network ls`](https://docs.docker.com/reference/cli/docker/network/ls/) | 네트워크 목록과 드라이버, 범위 확인 |
| [`docker network create`](https://docs.docker.com/reference/cli/docker/network/create/) | 사용자 정의 네트워크 생성 |
| [`docker network inspect`](https://docs.docker.com/reference/cli/docker/network/inspect/) | IPAM 대역, 게이트웨이, 연결된 컨테이너 조회 |
| [`docker network connect`](https://docs.docker.com/reference/cli/docker/network/connect/) | 기존 컨테이너에 네트워크 추가 연결 |
| [`docker network disconnect`](https://docs.docker.com/reference/cli/docker/network/disconnect/) | 지정된 네트워크 연결 해제 |
| [`docker network rm`](https://docs.docker.com/reference/cli/docker/network/rm/) | 사용하지 않는 지정 네트워크 제거 |
| [`docker network prune`](https://docs.docker.com/reference/cli/docker/network/prune/) | 사용하지 않는 네트워크 정리 |

~~~bash
# 5일차 실습: 생성과 조회
docker network create mynet
docker network ls
docker network inspect mynet

# 별도 예제: 대역을 명시하여 생성 (기존 대역과 중복되지 않아야 함)
docker network create --driver bridge --subnet 172.30.0.0/24 app-net

# 생성 시 연결 / 실행 중 추가 연결
docker run -d --name net-web --network app-net nginx:alpine
docker network connect mynet net-web
docker network inspect mynet
docker network disconnect mynet net-web

# 예제 정리: 해당 예제 컨테이너 및 네트워크만 제거
docker rm -f net-web
docker network rm app-net
~~~

`--network`는 생성 시 연결할 네트워크를 지정하고, `connect`는 기존 연결을 유지한 채 새 네트워크를 추가한다. 사용자 정의 bridge에서는 같은 네트워크에 연결된 컨테이너 이름으로 통신할 수 있다. 네트워크를 삭제하거나 prune하기 전 연결 상태와 서비스 의존성을 확인한다.

### Linux 네트워크 검증 명령어

| 명령어 | 역할 |
|---|---|
| `docker exec myos4 ifconfig eth0` | 컨테이너 eth0 주소 확인 (net-tools 필요) |
| `docker exec myos4 ip a show eth0` | IP 및 상대 인터페이스 index 확인 (iproute2 필요) |
| `docker exec myos4 cat /sys/class/net/eth0/iflink` | 컨테이너 veth의 상대 index 확인 |
| `cat /sys/class/net/vethdc3aced/ifindex` | 호스트 측 veth index 확인 (이름은 환경별로 다름) |
| `ip -o link show` | 호스트 네트워크 인터페이스 및 index 조회 |
| `bridge link show` | Linux bridge 포트 소속 조회 |
| `route` / `ip route` | 호스트 라우팅 테이블 조회 |

### Service Discovery 및 DNS 확인

| 명령어 / 옵션 | 역할 |
|---|---|
| `docker exec c1 cat /etc/resolv.conf` | 컨테이너의 DNS 서버 설정 확인 |
| `docker exec c1 ping -c 3 c2` | 이름 해석 및 ICMP 통신 확인 (ping 필요) |
| `docker run --network mynet --name c2 ...` | 사용자 정의 네트워크에 이름을 지정해 연결하는 명령 형태 |
| `--network-alias` | 해당 네트워크에서 사용할 추가 이름 지정 |

사용자 정의 네트워크는 내장 DNS 주소 127.0.0.11을 사용한다. 공통 네트워크 내에서 컨테이너 이름이나 alias로 상대를 찾을 수 있다. 아래는 실제 강의 실행 로그가 아닌 독립적인 복습 예시다.

~~~bash
# 기존 mynet을 사용하는 예제 (동일 이름 컨테이너가 없어야 함)
docker run -d --name dns-web --network mynet --network-alias demo-web nginx:alpine
docker run --rm --network mynet busybox nslookup demo-web
docker run --rm --network mynet busybox wget -qO- http://demo-web:80/
docker rm -f dns-web
~~~

[Docker 5일차 실습 기록](/posts/docker-day-5/)에서 실제 IP 및 iflink 출력과 사용자 정의 bridge 생성 결과를 확인할 수 있다.

## 7. 관련 자료

- [Docker 공식 문서 — Image CLI](https://docs.docker.com/reference/cli/docker/image/)
- [Docker 공식 문서 — Container CLI](https://docs.docker.com/reference/cli/docker/container/)
- [Docker 공식 문서 — Network CLI](https://docs.docker.com/reference/cli/docker/network/)
- [Docker 공식 문서 — docker run](https://docs.docker.com/reference/cli/docker/container/run/)
- [참고: Docker 컨테이너 명령어 정리 (Open-Closed Principle)](https://kimjh0727.tistory.com/entry/Docker-%EC%BB%A8%ED%85%8C%EC%9D%B4%EB%84%88-%EB%AA%85%EB%A0%B9%EC%96%B4-%EC%A0%95%EB%A6%AC)

참고 블로그의 명령어별 분류와 예시 구성 방식을 참고했으며, 명령어 범위는 Docker 공식 CLI 목록에 맞춰 작성했다. 설명과 예제는 학습 및 복습 목적에 맞춰 별도로 구성했다.

## 컨테이너 리소스 제한 {#resource-commands}

[7일차 실습 기록](/posts/docker-day-7/)에서 실제 측정 결과를 확인할 수 있다.

| 명령어 또는 옵션 | 역할 |
|---|---|
| `--cpus=0.5` | 논리 CPU 0.5개 분량의 CPU 시간 상한 |
| `--cpuset-cpus=2` | 2번 논리 CPU에서 실행하도록 지정 |
| `--cpu-shares=1024` | CPU 경합 시 상대적 가중치 |
| `--memory=200m` | 메모리 최대 200MiB |
| `--memory-swap=400m` | RAM과 Swap 합계 400MiB (RAM 200MiB일 때 Swap 최대 200MiB) |
| `--memory-swap=200m` | RAM 200MiB 설정과 함께 사용하면 Swap 차단 |
| `--device-read-bps /dev/sda:1mb` | 장치의 읽기 처리량 제한 |
| `--device-write-bps /dev/sda:1mb` | 장치의 쓰기 처리량 제한 |
| `--device-read-iops`, `--device-write-iops` | 초당 블록 I/O 요청 횟수 제한 |
| `docker update` | 실행 중인 컨테이너의 지원되는 자원 설정 변경 |
| `docker stats` | CPU·메모리·누적 네트워크 및 블록 I/O 확인 |

~~~bash
docker run -d --name batch-job --cpus=1.0 --cpu-shares=256 \
  alpine sh -c "while true; do :; done"
docker stats --no-stream batch-job
docker inspect --format '{{.Name}}: NanoCPUs={{.HostConfig.NanoCpus}}, Shares={{.HostConfig.CpuShares}}' batch-job
docker update --cpus=0.25 --cpu-shares=128 batch-job
docker stats --no-stream batch-job
docker rm -f batch-job
~~~

~~~bash
# 메모리 제한 테스트: Swap 차단, 250MiB 부하
docker run -it --rm --memory=200m --memory-swap=200m \
  leecloudo/stress:1.0 stress --vm 1 --vm-bytes 250m -t 10s
sudo dmesg -T | grep -iE 'oom|killed process'
~~~

~~~bash
# 장치를 확인한 뒤 실습 환경에서 적용
lsblk -f
findmnt -T /var/lib/docker
findmnt -T /var/lib/containerd
docker run -it --rm --device-write-bps /dev/sda:1mb ubuntu:14.04 bash
# 컨테이너 내부
dd if=/dev/zero of=test.out bs=1M count=10 oflag=direct
exit
~~~

CPU shares는 절대 할당량이 아니며, --cpus를 지정하면 NanoCpus로 확인할 수 있다. Swap 사용 가능 여부는 호스트 설정에 의존한다. I/O 제한은 디스크 저장 용량을 제한하지 않으며 장치 위치에 맞춰 적용한다. 네트워크 분리는 대역폭 제한이 아니고 필요 시 별도의 트래픽 제어를 구성한다. 실습 이미지는 운영 환경의 권장 이미지가 아니다.

참고: [Docker resource constraints](https://docs.docker.com/engine/containers/resource_constraints/) · [docker run](https://docs.docker.com/reference/cli/docker/container/run/) · [docker update](https://docs.docker.com/reference/cli/docker/container/update/)

## 볼륨 관리 명령어 {#volume-commands}

| 명령어 | 역할 |
|---|---|
| `docker volume create NAME` | 이름 기반 볼륨 생성 |
| `docker volume ls` | Docker 관리 볼륨 목록 |
| `docker volume inspect NAME` | 볼륨 상세 정보와 Mountpoint 확인 |
| `docker volume rm NAME` | 사용하지 않는 지정 볼륨 삭제 |
| `docker volume prune` | 미사용 익명 볼륨 삭제 (최신 Docker 기준, -a는 이름 기반 포함) |
| `docker system df -v` | 볼륨 등 Docker 저장소 사용량 조회 |
| `docker inspect -f '{{json .Mounts}}' CONTAINER` | 컨테이너의 Bind Mount 및 Volume 확인 |
| `-v /host/path:/container/path` | Bind Mount 지정 |
| `-v NAME:/container/path` | Named Volume 지정 |

~~~bash
docker volume create study-data
docker run --rm -v study-data:/data alpine sh -c 'echo hello > /data/test.txt'
docker run --rm -v study-data:/data alpine cat /data/test.txt
docker volume inspect study-data
~~~

Bind Mount는 docker volume ls에 표시되지 않는다. 삭제 명령은 데이터가 필요 없는지 확인한 뒤 사용한다. 데이터베이스 버전 교체 전에 백업하고 정상 종료한 복사본을 먼저 검증한다. [DB 호환성 실습과 오류 해결](/posts/docker-day-7/) 참고.

### Named Volume 및 Anonymous Volume 경로 확인

~~~bash
docker volume create nginx-log
docker volume inspect -f '{{.Mountpoint}}' nginx-log
docker info --format '{{.DockerRootDir}}'
# 이름 기반 볼륨 (없으면 자동 생성)
docker run -d --name mynginx -v nginx-log:/var/log/nginx -p 8012:80 nginx:1.31.10
# 익명 볼륨: 단일 경로는 컨테이너 경로
docker run -d --name nginx-anonymous -v /var/log/nginx nginx:1.31.10
docker inspect -f '{{range .Mounts}}{{println .Type .Source .Destination}}{{end}}' nginx-anonymous
~~~

### Nginx 파일 로그 Bind Mount 실습

~~~bash
docker run -d -v /home/kevin/nginx-log:/var/log/nginx -p 8011:80 nginx:1.31.10
ls ~/nginx-log
tail -f ~/nginx-log/access.log
~~~

실습에서 access.log, error.log 생성 및 GET / 200 응답을 확인했다. 볼륨에 로그 파일이 기록되는지는 애플리케이션 설정에 따라 달라진다. [7일차 실습 기록](/posts/docker-day-7/) 참고.

### Sidecar 로그 수집기

~~~bash
docker run -d --name=nginx_main -p 8020:80 \
  -v /home/kevin/nginx_logs:/var/log/nginx nginx:1.31.10
docker run -d --name=log_sidecar --net container:nginx_main \
  -v /home/kevin/nginx_logs:/var/log/nginx:ro \
  -u root ubuntu:14.04 \
  tail -F /var/log/nginx/access.log /var/log/nginx/error.log
docker logs -f log_sidecar
docker exec nginx_main readlink /proc/1/ns/net
docker exec log_sidecar readlink /proc/1/ns/net
~~~

--net container:NAME은 이미지가 아닌 기존 컨테이너의 네트워크 공유 옵션이다. IMAGE 인수를 반드시 지정한다. 파일 공유와 네트워크 공유는 독립적이다. 위 Sidecar 재현 명령은 강의 예시를 읽기 전용 마운트로 보완한 것이며 실행 성공 출력은 아직 확인되지 않았다.

### 시간대와 시스템 시각 확인 (추가 복습)

~~~bash
date -u
docker exec nginx_main date -u
timedatectl status
# Chrony 사용 환경
chronyc tracking
~~~

컨테이너 생성 옵션 -e TZ=Asia/Seoul 또는 -v /etc/localtime:/etc/localtime:ro는 시간대 설정 예시다. 실제 시각 동기화는 호스트에서 관리한다.
