---
title: "Docker 8일차 실습: Guestbook 이중 로드밸런싱 구축"
date: 2026-12-10 00:00:00 +0900
categories: [Docker]
tags: [docker, nginx, haproxy, round-robin, bridge-network, mongodb, service-discovery, bind-mount, troubleshooting]
study_order: 81
permalink: /posts/docker-guestbook-load-balancing/
---

기존 Guestbook 3-Tier 서비스를 단일 Docker 호스트에서 확장했다. 프론트엔드 앞에는 Nginx, 백엔드 앞에는 HAProxy를 배치하고 각각 세 개의 컨테이너에 요청을 분산했다. Docker Compose나 Swarm은 사용하지 않고 Docker CLI로 직접 구성했다.

[Docker 8일차 저장소 실습](/posts/docker-day-8/) · [Docker 명령어 정리](/library/docker/commands/)

## 1. 전체 구성과 요청 흐름

~~~text
사용자 브라우저
       │ HTTP / 호스트 3001
       ▼
nginx-lb :80
       │ guestbook-fe-net / Round Robin
       ├────────────┬────────────┐
       ▼            ▼            ▼
 frontend01    frontend02    frontend03
   :8000          :8000          :8000
       └────────────┴────────────┘
       │ guestbook-api-net / API 호출
       ▼
haproxy-lb :8000
       │ guestbook-be-net / Round Robin
       ├────────────┬────────────┐
       ▼            ▼            ▼
 backend01     backend02     backend03
   :8000          :8000          :8000
       └────────────┴────────────┘
       │ guestbook-db-net / MongoDB 프로토콜
       ▼
 mongodb :27017
 guestbook.messages
~~~

웹 요청은 Nginx가 받은 뒤 Frontend 한 곳으로 전달한다. Frontend에서 방명록 조회 또는 저장을 위한 API 호출이 필요한 경우 HAProxy로 요청한다. HAProxy가 Backend 한 곳을 선택하고 Backend가 MongoDB를 조회하거나 수정한다. 응답은 각 호출의 역방향으로 돌아온다. CSS 등 정적 파일 요청은 반드시 Backend까지 도달하는 것은 아니다. 두 로드밸런서는 독립적으로 서버를 선택한다.

| 구성 | 개수 | 내부 포트 | 호스트 포트 |
|---|---:|---:|---|
| Nginx | 1 | 80 | 3001 |
| Frontend | 3 | 8000 | 없음 |
| HAProxy | 1 | 8000 | 없음 |
| Backend | 3 | 8000 | 없음 |
| MongoDB | 1 | 27017 | 17017 (기존 실습용) |

총 9개가 신규 구성의 서비스 경로에 참여한다. 기존 Frontend와 Backend는 비교 및 데이터 보존을 위해 처음에는 유지했다.

## 2. 기본 Guestbook 서비스 구축

처음에는 하나의 사용자 정의 Bridge Network에서 웹, API, DB 연동을 확인했다. 다음은 초기 실습 재현용 명령이다. 기존 컨테이너가 있으면 중복 실행하지 않는다.

~~~bash
docker network create devapp-net

docker run -d --name=mongodb --restart=always \
  --network=devapp-net -p 127.0.0.1:17017:27017 mongo:4

docker run -d --name=backend --restart=always \
  --network=devapp-net -e PORT=8000 \
  -e GUESTBOOK_DB_ADDR=mongodb:27017 \
  dbgurum/guestbook:backend_1.0

docker run -d --name=frontend --restart=always \
  --network=devapp-net -p 3000:8000 -e PORT=8000 \
  -e GUESTBOOK_API_ADDR=backend:8000 \
  dbgurum/guestbook:frontend_1.0
~~~

원래 실습에서는 MongoDB를 `-p 17017:27017`로 노출해 Studio 3T에서 Docker 호스트 주소와 17017 포트로 접속했다. 공개 기록의 재현 명령은 안전을 위해 루프백에만 바인딩한다. 원격 DB 도구가 필요하면 SSH 터널 등으로 접근한다. 인증 없는 MongoDB를 외부에 노출하지 않는다. MongoDB 4 및 강의용 애플리케이션 이미지는 실습 목적이며 운영에는 지원 중인 버전과 인증 설정이 필요하다.

~~~bash
docker ps
docker logs --tail 20 frontend
docker logs --tail 20 backend
docker logs --tail 20 mongodb
docker exec -it mongodb mongo
# MongoDB shell: show dbs / use guestbook / show collections
~~~

웹에서 작성한 방명록이 Studio 3T의 guestbook.messages 컬렉션에 나타나는 것을 확인했다. 컨테이너 로그도 확인했다. 소스 Bind Mount와 DB 볼륨 이전은 별도 검증 항목으로 남겨두며, DB 재생성 전에 기존 마운트와 백업을 확인해야 한다.

## 3. 네트워크 4개 생성

기존 실습 네트워크를 삭제하려다 active endpoints 오류가 발생했다. 연결된 다른 프로젝트의 DB와 웹 컨테이너를 제거하지 않고 guestbook 접두사를 붙인 별도 네트워크를 만들었다.

~~~bash
mkdir -p ~/docker-capstone-lab/{nginx,haproxy}
cd ~/docker-capstone-lab

docker network create --driver bridge guestbook-fe-net
docker network create --driver bridge --internal guestbook-api-net
docker network create --driver bridge --internal guestbook-be-net
docker network create --driver bridge --internal guestbook-db-net

docker network ls
docker network connect guestbook-db-net mongodb
~~~

| 컨테이너 | FE NET | API NET | BE NET | DB NET |
|---|:---:|:---:|:---:|:---:|
| nginx-lb | O | | | |
| frontend01~03 | O | O | | |
| haproxy-lb | | O | O | |
| backend01~03 | | | O | O |
| mongodb | | | | O |

FE는 외부 접점과 웹 서비스, API는 Frontend와 HAProxy, BE는 HAProxy와 Backend, DB는 Backend와 MongoDB를 연결한다. 각 컨테이너는 필요한 네트워크에만 속하도록 설계했다. 기존 MongoDB는 데이터 보존 때문에 devapp-net에도 연결되어 있고 기존 포트 매핑 역시 유지된 상태였다. 따라서 완전한 격리가 끝났다고 볼 수는 없다.

Docker의 사용자 정의 Bridge는 이름 기반 DNS 조회를 제공한다. IP를 직접 고정하지 않고 컨테이너 이름과 내부 포트로 통신한다. internal은 해당 네트워크의 외부 통신을 제한하지만 다른 네트워크를 함께 사용하는 컨테이너까지 전부 격리하는 것은 아니다.

## 4. Backend 3개 생성

DB부터 준비해야 애플리케이션을 연결할 수 있으므로 Backend를 먼저 생성했다.

~~~bash
for i in 01 02 03
do
  docker run -d \
    --name=backend${i} \
    --hostname=backend${i} \
    --network=guestbook-be-net \
    --network=guestbook-db-net \
    --restart=always \
    -v /etc/localtime:/etc/localtime:ro \
    -e TZ=Asia/Seoul -e PORT=8000 \
    -e GUESTBOOK_DB_ADDR=mongodb:27017 \
    dbgurum/guestbook:backend_1.0
done

docker network inspect guestbook-db-net
docker ps --filter name=backend
~~~

실제 inspect에서 DB 네트워크에 MongoDB 및 Backend 3개의 endpoint가 등록되었고 Internal: true가 표시되었다.

PORT는 애플리케이션 리스닝 포트이고 GUESTBOOK_DB_ADDR는 Backend 애플리케이션이 접속하는 DB 주소다. --network는 Docker 네트워크 연결이고 --hostname은 컨테이너의 호스트명이다. -p를 지정하지 않아 외부 호스트 포트는 Publish하지 않는다. /etc/localtime은 시간대 표시를 맞추기 위한 읽기 전용 마운트다.

## 5. HAProxy 설정과 실행

호스트의 haproxy/haproxy.cfg에 다음 설정을 작성했다.

~~~haproxy
global
    log stdout format raw local0

defaults
    log global
    mode http
    option httplog
    option forwardfor
    timeout connect 5s
    timeout client 30s
    timeout server 30s

frontend api_front
    bind *:8000
    default_backend backend_pool

backend backend_pool
    balance roundrobin
    server backend01 backend01:8000 check
    server backend02 backend02:8000 check
    server backend03 backend03:8000 check
~~~

### 설정 파일이 가리키는 대상

| 지시어 | 참조 대상과 역할 |
|---|---|
| global / defaults | 프로세스 전역 설정 및 공통 프록시 기본값 |
| log stdout / option httplog | HTTP 요청 로그를 표준 출력으로 기록 |
| frontend api_front | HAProxy 내부의 요청 수신 영역 이름 (웹 Frontend 컨테이너와 별개) |
| bind *:8000 | HAProxy 자신의 네트워크 인터페이스에서 8000 포트 수신 |
| default_backend backend_pool | 같은 설정 파일의 backend backend_pool 블록을 참조 |
| balance roundrobin | 정상 서버를 순환하며 선택 |
| server backend01 backend01:8000 check | 첫 backend01은 HAProxy 내부 서버 식별자, 두 번째는 Docker DNS로 찾는 컨테이너 주소와 포트 |
| check | 주기적인 TCP 연결 헬스체크 |
| timeout | 연결 및 요청·응답 대기 시간 제한 |

~~~text
Frontend 환경변수 GUESTBOOK_API_ADDR=haproxy-lb:8000
  → HAProxy bind *:8000
  → frontend api_front
  → default_backend backend_pool
  → balance roundrobin
  → server backend01 / backend02 / backend03
  → 선택된 컨테이너의 8000 포트
~~~

~~~bash
docker run -d --name=haproxy-lb --hostname=haproxy-lb \
  --network=guestbook-api-net --network=guestbook-be-net \
  --restart=always \
  -v "$(pwd)/haproxy/haproxy.cfg:/usr/local/etc/haproxy/haproxy.cfg:ro" \
  -v /etc/localtime:/etc/localtime:ro \
  haproxy:3.0-alpine

docker exec haproxy-lb haproxy -c \
  -f /usr/local/etc/haproxy/haproxy.cfg
docker logs haproxy-lb
~~~

공식 이미지의 기본 실행 설정 경로에 호스트 파일을 Bind Mount했다. 파일명만 같다고 자동으로 읽는 것이 아니라 이미지의 실행 명령과 설정 경로가 일치해야 한다. :ro는 컨테이너에서 해당 마운트를 읽기 전용으로 사용한다는 뜻이다.

## 6. Frontend 3개 생성

~~~bash
for i in 01 02 03
do
  docker run -d \
    --name=frontend${i} --hostname=frontend${i} \
    --network=guestbook-fe-net \
    --network=guestbook-api-net \
    --restart=always \
    -v /etc/localtime:/etc/localtime:ro \
    -e TZ=Asia/Seoul -e PORT=8000 \
    -e GUESTBOOK_API_ADDR=haproxy-lb:8000 \
    dbgurum/guestbook:frontend_1.0
done
docker ps --filter name=frontend
~~~

기존 Frontend가 backend:8000으로 직접 요청했던 것과 달리, 신규 Frontend는 haproxy-lb:8000을 호출한다. Nginx와 연결하기 위한 FE 네트워크 및 HAProxy에 접근하기 위한 API 네트워크가 모두 필요하다.

## 7. Nginx 설정과 실행

호스트 nginx/nginx.conf의 최종 설정은 다음과 같다. 최초 설정에는 응답 헤더만 있었으며 이후 로그를 추가했다.

~~~nginx
events {
    worker_connections 1024;
}
http {
    log_format lb_log
        '[$time_local] client=$remote_addr '
        'request="$request" status=$status '
        'upstream=$upstream_addr '
        'response_time=$upstream_response_time';
    access_log /dev/stdout lb_log;
    error_log /dev/stderr warn;

    upstream frontend_pool {
        zone frontend_pool 64k;
        server frontend01:8000;
        server frontend02:8000;
        server frontend03:8000;
    }
    server {
        listen 80;
        location / {
            proxy_pass http://frontend_pool;
            add_header X-Frontend-Server $upstream_addr always;
        }
    }
}
~~~

| 지시어 | 참조 대상과 역할 |
|---|---|
| events / worker_connections | 워커별 최대 연결 수 설정 |
| http | HTTP 관련 설정 영역 |
| upstream frontend_pool | Frontend 서버 그룹의 이름 |
| zone frontend_pool 64k | 워커가 그룹의 런타임 상태를 공유하는 메모리 영역 |
| server frontend01:8000 | Docker DNS로 찾은 Frontend 주소 및 내부 포트 |
| server / listen 80 | Nginx 자체의 HTTP 수신 포트 |
| location / | /로 시작하는 요청에 적용되는 처리 규칙 |
| proxy_pass http://frontend_pool | 위에서 정의한 upstream 그룹으로 요청 전달 |
| add_header X-Frontend-Server | 응답 헤더에 실제 upstream 주소 기록 |
| log_format / access_log | 로그 형식 정의 및 stdout 출력 |
| $upstream_addr | 실제 접속을 시도한 upstream 주소 (재시도 시 여러 주소 가능) |

별도 알고리즘을 지정하지 않았으므로 Nginx는 기본 Round Robin을 사용한다.

~~~text
브라우저 → Docker 호스트:3001
  → Publish 3001:80
  → Nginx listen 80
  → location /
  → proxy_pass http://frontend_pool
  → upstream frontend_pool (Round Robin)
  → frontend01 / frontend02 / frontend03 :8000
  → HTTP 응답 및 X-Frontend-Server 헤더
~~~

~~~bash
docker run -d --name=nginx-lb \
  --network=guestbook-fe-net --restart=always \
  -p 3001:80 \
  -v "$(pwd)/nginx/nginx.conf:/etc/nginx/nginx.conf:ro" \
  nginx:alpine

docker exec nginx-lb nginx -t
curl -s -D - -o /dev/null http://localhost:3001/
~~~

실제 VM 접속 주소는 공개 기록에서 제외했다. 외부 브라우저에서는 실습 호스트의 주소와 3001 포트로 접속한다.

## 8. Round Robin 검증: 실제 실행 결과

### Frontend: 응답 헤더 기준 집계

~~~bash
for i in $(seq 1 30)
do
  curl -s -D - -o /dev/null http://localhost:3001/ \
    | grep -i X-Frontend-Server
done | sort | uniq -c
~~~

실제 서로 다른 Frontend IP 세 곳에 각 10회씩 분산되었다. 공개 기록에는 IP 대신 서버 A/B/C를 표시한다. 실제 이름과 IP의 대응 관계는 docker network inspect로 확인할 수 있다.

| Frontend 대상 | 요청 수 |
|---|---:|
| A | 10 |
| B | 10 |
| C | 10 |
| 합계 | 30 |

### Backend: HAProxy 로그 기준 집계

HAProxy에는 호스트 포트를 Publish하지 않았으므로 같은 API 네트워크에 임시 curl 컨테이너를 실행했다.

~~~bash
docker pull curlimages/curl:latest
START=$(date +%s)
docker run --rm --network=guestbook-api-net \
  --entrypoint sh curlimages/curl:latest \
  -c 'for i in $(seq 1 30); do
    curl -sS -o /dev/null -w "HTTP %{http_code}\n" http://haproxy-lb:8000/
  done'

docker logs --since "$START" haproxy-lb 2>&1 \
  | grep -oE 'backend_pool/backend0[123]' \
  | sort | uniq -c
~~~

실제 집계 결과:

~~~text
10 backend_pool/backend01
10 backend_pool/backend02
10 backend_pool/backend03
~~~

두 로드밸런서 모두 독립적인 30회 테스트에서 1:1:1 분산을 확인했다. HAProxy 로그에서는 backend03 → backend02 → backend01 순으로 반복된 기록도 확인했다. Backend의 GET / 응답은 404였다. 이는 해당 경로의 API 성공을 의미하지 않으므로 실제 API 경로에서의 2xx 응답 및 DB 저장 검증과 구분한다.

## 9. 실시간 로그 및 장애 대응

~~~bash
# 터미널 1
docker logs -f --tail 0 nginx-lb
# 터미널 2
docker logs -f --tail 0 haproxy-lb
# 터미널 3
while true; do
  curl -s -o /dev/null http://localhost:3001/
  sleep 1
done
~~~

HAProxy 로그는 실제 API 요청이 발생할 때 나타난다. 브라우저에서 새로고침하거나 방명록을 작성해 실제 API 경로를 확인할 수 있다. 304는 캐시 재검증에 따른 Not Modified 응답이다.

장애 실습 방법:

~~~bash
docker stop backend01
sleep 10
# 위 Backend 30회 테스트 재실행 및 집계
docker start backend01
sleep 10
# 복구 후 재집계

docker stop frontend01
# 위 Frontend 30회 테스트 재실행 및 집계
docker start frontend01
sleep 10
~~~

정상 서버 두 개에만 요청이 들어가면 이상적인 분산은 0:15:15이며 복구 후에는 10:10:10이다. HAProxy는 check를 통한 능동 TCP 헬스체크를, 현재 Nginx 설정은 요청 실패 기반 수동 장애 감지를 사용한다. Nginx는 재시도 주소도 헤더에 포함할 수 있어 장애 테스트에서는 최종 주소와 HTTP 상태를 같이 확인한다. Backend 장애·복구 실습은 수행했다고 확인했으나 장애 상태의 정확한 집계 출력은 남아 있지 않다. Frontend 장애 테스트는 재현 방법으로 기록한다.

## 10. 트러블슈팅: 설정 파일 수정이 컨테이너에 반영되지 않음

### 증상

Nginx의 기본 Access Log에는 클라이언트 주소, HTTP 요청과 304 상태만 나오고 upstream 주소는 보이지 않았다. 호스트 설정 파일에 log_format과 access_log를 추가한 뒤 nginx -t 및 reload를 실행했지만 바뀌지 않았다.

~~~bash
docker exec nginx-lb nginx -t
docker exec nginx-lb nginx -s reload
docker exec nginx-lb nginx -T 2>&1 | grep -A 7 log_format
docker exec nginx-lb cat /etc/nginx/nginx.conf

docker inspect nginx-lb \
  --format '{{range .Mounts}}{{println .Source "->" .Destination}}{{end}}'
ls -li nginx/nginx.conf
docker exec nginx-lb ls -li /etc/nginx/nginx.conf
~~~

마운트 원본 경로는 올바른데 컨테이너 내부 설정은 이전 내용이었다. 실제 확인한 inode와 파일 크기는 다음과 같다.

| 구분 | inode | 크기 |
|---|---:|---:|
| 호스트의 현재 파일 | 1753269 | 681 bytes |
| 컨테이너의 마운트 파일 | 1753268 | 394 bytes |

컨테이너 쪽 파일의 링크 수도 0이었다. 파일 편집 과정에서 새 파일로 교체되면 파일 단위 Bind Mount는 이전 inode를 참조할 수 있다. 정확히 어떤 편집 동작이 파일을 교체했는지는 기록되지 않았지만, 다른 inode와 내용으로 이전 파일 참조 상태를 확인했다.

~~~text
수정 전: 호스트 경로 → inode A ← 컨테이너 Bind Mount
수정 후: 호스트 경로 → inode B (새 설정)
                       inode A ← 컨테이너 Bind Mount (이전 설정)
reload: 컨테이너가 보고 있는 A를 다시 읽음
restart: 마운트를 다시 설정하여 현재 경로의 B를 참조
~~~

### 해결

~~~bash
docker restart nginx-lb
docker exec nginx-lb cat /etc/nginx/nginx.conf
docker exec nginx-lb nginx -t
docker logs -f --tail 0 nginx-lb
~~~

재시작 후 문제가 해결되었다고 확인했다. 설정 경로와 실제 파일 참조가 일치하는지 확인하는 것이 핵심이다. nginx -t는 읽고 있는 파일의 문법 검사일 뿐 호스트 최신 파일을 읽었는지 보장하지 않는다.

예방을 위해 설정 디렉터리 자체를 마운트하고 실행 시 설정 파일을 명시하는 방법도 고려할 수 있다.

~~~bash
# 다음은 향후 재구성 시 적용할 마운트 및 실행 인자 예시
-v "$(pwd)/nginx:/etc/nginx/custom:ro"
# 이미지 이름 뒤 명령
nginx -g 'daemon off;' -c /etc/nginx/custom/nginx.conf
~~~

디렉터리 마운트에서는 디렉터리 내 파일을 교체해도 새 경로를 조회할 수 있다. 기존 컨테이너의 마운트 변경은 재생성이 필요하며, 설정 변경 전 문법 검사와 서비스 중단 가능성을 고려한다.

## 11. 결과와 개선 방향

| 항목 | 확인 결과 |
|---|---|
| 기본 Guestbook DB 저장 | Studio 3T에서 확인 |
| Bridge 네트워크 4개 | 생성 및 DB endpoint 확인 |
| Frontend / Backend 3개씩 확장 | 구성 완료 |
| Nginx / HAProxy Round Robin | 각각 30회 중 10:10:10 |
| Nginx 로그 설정 반영 문제 | inode 비교 후 해결 |
| 신규 구조 전체 API 및 DB 저장 | 실제 API 성공 로그 별도 확인 필요 |

단일 호스트, 단일 Nginx, HAProxy 및 MongoDB는 여전히 단일 장애 지점이다. 컨테이너 재생성으로 IP가 바뀌면 프록시의 DNS 재해석 또는 reload가 필요할 수 있다. 다음 단계에서는 DB 백업과 인증, 기존 네트워크 및 Publish 정리, 지원 이미지 버전, Compose 또는 Swarm 전환을 고려한다.

공식 문서: [Docker Bridge](https://docs.docker.com/engine/network/drivers/bridge/) · [Docker Networking](https://docs.docker.com/engine/network/) · [Bind mounts](https://docs.docker.com/engine/storage/bind-mounts/) · [Nginx HTTP Load Balancing](https://nginx.org/en/docs/http/load_balancing.html) · [Nginx Upstream](https://nginx.org/en/docs/http/ngx_http_upstream_module.html) · [HAProxy Backends](https://www.haproxy.com/documentation/haproxy-configuration-tutorials/proxying-essentials/configuration-basics/backends/) · [HAProxy Health Checks](https://www.haproxy.com/documentation/haproxy-configuration-tutorials/reliability/health-checks/).
