---
layout: page
title: "Docker 3일차 상세 학습 노트"
permalink: /library/notes/42aa3609799980998588fc2952b25219/
render_with_liquid: false
toc: true
library_group: docker
library_order: 4
library_archive: false
library_empty: false
---

[← 기술 서재](/library/) · [과목 목차](/library/docker/)

> Notion 원본 학습 필기. 공개용으로 접속 정보·개인정보를 가렸으며 첨부 이미지와 파일은 이전하지 않았습니다. 실습 당시 기록이므로 운영 환경에 적용하기 전에 검토가 필요합니다.

# 🐳 Docker 3일차 \| 이미지 관리 · 네트워크 · 백업


<b>오늘의 핵심</b>

이미지의 레이어 구조와 불변성을 이해하고, Registry를 통해 이미지를 관리하며, 컨테이너 네트워크와 자원을 설정한다. 이미지 백업은 저장 → 원격 전송 → 복원 → 서비스 검증까지 수행한다.


## 01. 핵심 개념 한눈에 보기

| 용어 | 핵심 의미 |
| --- | --- |
| Image | 컨테이너 실행에 필요한 파일 및 설정을 담은 읽기 전용 이미지 |
| Layer | 파일시스템 변경 사항을 담은 계층. 동일한 레이어는 공유 가능 |
| Container | 이미지 + 개별 쓰기 레이어 + 실행 환경 |
| OverlayFS | 여러 파일 계층을 하나의 파일시스템처럼 제공 |
| Volume | 컨테이너의 수명과 독립적으로 데이터를 유지하는 저장 공간 |
| Registry | 이미지 저장 및 배포를 위한 중앙 저장소 |
| cgroups | 컨테이너의 CPU, 메모리, I/O 등 자원 제어 |
| CIDR | IP 주소의 네트워크 범위를 /24, /26 등으로 표현 |

```txt
Container (실행 프로세스)
 ├─ Writable Layer   ← 파일 변경은 여기에 저장
 ├─ Image Layer 3   ← 애플리케이션
 ├─ Image Layer 2   ← 라이브러리
 └─ Image Layer 1   ← 기본 Linux 파일시스템
```

이미지 레이어는 불변이며, 컨테이너의 파일 수정은 쓰기 레이어에 반영된다. 정적 환경은 이미지 기반 파일시스템과 설정, 동적 환경은 실행 프로세스다. 컨테이너는 호스트 커널을 공유한다.

## 02. 이미지 관리 및 Registry

| 명령어 | 용도 |
| --- | --- |
| <code>docker images</code> | 로컬 이미지 확인 |
| <code>docker search httpd</code> | Docker Hub 이미지 검색 |
| <code>docker pull httpd:2.4</code> | 이미지 다운로드 |
| <code>docker history httpd:2.4</code> | 이미지 생성 이력 및 레이어 관련 정보 확인 (원본 Dockerfile 전체는 아님) |
| <code>docker image inspect httpd:2.4</code> | OS, 설정, 레이어 등 메타데이터 확인 |
| <code>docker image inspect --format '{{.Os}}' httpd:2.4</code> | OS 필드만 추출 |
| <code>docker commit 컨테이너 이미지:태그</code> | 쓰기 레이어의 변경 내용을 새 이미지로 저장 (볼륨 제외) |
| <code>docker image prune</code> | 미사용 dangling 이미지 정리 |
| <code>docker system df</code> | Docker 디스크 사용량 확인 |

### Registry 업로드 순서

```bash
docker login -u namguk
# 원본 이미지가 phpserver:1.0인 경우
docker image tag phpserver:1.0 namguk/phpserver:1.0
docker push namguk/phpserver:1.0
```

수업의 원격 Registry 주소 예시:

```bash
docker pull 198.51.100.201:5000/httpd:2.4
docker pull gcr.io/sample/httpd:2.4
```

### 경량 이미지 만들기

- Alpine 또는 slim 기반 이미지 사용 고려 (호환성 확인)
- 필요한 패키지만 설치하고 불필요한 빌드 캐시 제거
- 멀티 스테이지 빌드로 빌드 환경과 실행 환경 분리

### Commit vs Jenkins

| 방식 | 목적 |
| --- | --- |
| <code>docker commit</code> | 실행 중 변경한 컨테이너를 새 이미지로 저장하는 임시 스냅샷 |
| Jenkins + Dockerfile | Git 소스 기반으로 동일한 환경을 재현하고 테스트·빌드·배포 자동화 |

## 03. 네트워크 실습 \| Python Crawler + MongoDB

```txt
HostOS01
 └─ crawler_network (user-defined bridge)
     ├─ crawler_instance → mongodb_host:27017
     └─ mongodb_host (mongo:8)
```

| 개념 | 설명 |
| --- | --- |
| 기본 bridge | 기본 docker0 브리지에 연결 |
| 사용자 정의 bridge | 컨테이너 이름으로 통신 가능한 독립 네트워크 |
| overlay | Swarm 등에서 여러 Docker 호스트를 연결 |
| /24 | 네트워크 비트 24개, 주소 총 256개 |
| /26 | 네트워크 비트 26개, 주소 총 64개 |

### 실습 순서

```bash
mkdir crawler-mongo && cd crawler-mongo
# requirements.txt, crawler.py, Dockerfile 작성

docker network create crawler_network

docker run -d \
  --name mongodb_host \
  -p 27017:27017 \
  --network crawler_network \
  -e MONGO_INITDB_ROOT_USERNAME=admin \
[공개 제외: 인증·접속 관련 내용]
  mongo:8

docker build -t my-crawler-image:1.0 .
docker images

docker run --rm \
  --name crawler_instance \
  --network crawler_network \
  my-crawler-image:1.0
```

MongoDB 접속 후 확인:

```javascript
use crawling_db
db.news_data.find().pretty()
```

[공개 제외: 인증·접속 관련 내용]

### 원본 실습 사진



> 원본 이미지·첨부자료 위치 (파일 미이전)



## 04. 컨테이너 자원 제한

| 리소스 | 옵션 예시 | 의미 |
| --- | --- | --- |
| CPU | <code>--cpus=0.5</code> | CPU 0.5개 분량의 실행 시간 제한 |
| CPU quota | <code>--cpu-period=100000 --cpu-quota=50000</code> | 100ms 중 50ms 사용 허용 |
| CPU shares | <code>--cpu-shares=512</code> | CPU 경합 시 상대 가중치 |
| Memory | <code>--memory=512m</code> | 메모리 최대 512MiB |
| IOPS | <code>--device-read-iops=/dev/sdb:1000</code> | 초당 읽기 I/O 횟수 |
| BPS | <code>--device-read-bps=/dev/sdb:100mb</code> | 초당 읽기 데이터량 제한 |

```bash
docker run -d --name limited-nginx --cpus=0.5 --memory=512m nginx
docker stats
docker update --cpus=1.0 --memory=1g limited-nginx
```

IOPS는 처리 횟수, BPS는 데이터 처리량이다. I/O 제한은 실제 저장장치와 cgroup 지원 여부를 확인한 후 적용한다. Kubernetes VPA는 컨테이너의 CPU·메모리 요청량을 조정하는 수직 확장 관련 기능이다.

## 05. 이미지 백업 및 복원 \| HostOS01 → HostOS02


<b>실습 결과: 성공</b>

HostOS01에서 이미지 2개를 압축하여 HostOS02로 전송했다. HostOS02에서 두 이미지를 load했고, PHP 컨테이너를 실행하여 [localhost:8005](http://localhost:8005)에서 HTML 응답까지 확인했다.


```txt
HostOS01 (운영 서버)
  docker save → gzip → SCP
                  ↓
HostOS02 (192.0.2.102, 백업 서버)
  /BACKUP/image-backup/
  ├─ phpserver1.tar.gz
  └─ myweb1.tar.gz
                  ↓
  docker load → docker run → curl 검증
```

### STEP 1. HostOS01 \| 이미지 백업

```bash
cd ~/LABs/image-backup
docker images | grep php

docker image save namguk/phpserver:1.0 > phpserver1.tar
docker image save namguk/phpserver:1.0 | gzip > phpserver1.tar.gz
docker image save namguk/phpserver:1.0 | bzip2 > phpserver1.tar.bz2
docker image save namguk/myweb:1.0 | gzip > myweb1.tar.gz
ls -lh
```

| 실제 생성 파일 | 실습 결과 |
| --- | --- |
| phpserver1.tar | 143M |
| phpserver1.tar.gz | 141M |
| [phpserver1.tar.bz](http://phpserver1.tar.bz)2 | 142M |
| myweb1.tar.gz | 61M |

TAR는 파일 경로·데이터·메타데이터를 묶는 아카이브 형식이고, gzip/bzip2는 압축 기술이다. Docker save는 이미지 레이어·설정·태그를 담으므로 load로 이미지를 복원할 수 있다. 압축률은 원본 데이터에 따라 달라진다.

### STEP 2. HostOS02 \| 백업 디렉터리 및 권한 설정

```bash
sudo mkdir -p /BACKUP/image-backup
sudo chown kevin:kevin /BACKUP/image-backup
sudo chmod 755 /BACKUP/image-backup
ls -ld /BACKUP/image-backup
```

### STEP 3. HostOS01 \| SCP 전송

```bash
scp phpserver1.tar.gz kevin@hostos02:/BACKUP/image-backup/
scp myweb1.tar.gz kevin@hostos02:/BACKUP/image-backup/
```

### STEP 4. HostOS02 \| 이미지 복원 및 서비스 검증

```bash
cd /BACKUP/image-backup
ls -lh
docker image load < phpserver1.tar.gz
docker image load < myweb1.tar.gz
docker images

docker run -d --name=phpserver -p 8005:80 namguk/phpserver:1.0
docker ps
curl localhost:8005
```

실제 결과: <code>Loaded image: namguk/phpserver:1.0</code>, <code>Loaded image: namguk/myweb:1.0</code>, PHP 컨테이너 Up, HTML 응답에 <code>Welcome to the Container world~!</code> 확인. 이미지 ID도 PHP의 경우 <code>3d38a689b028</code>로 동일했다.

### 트러블슈팅

| 문제 | 원인 및 해결 |
| --- | --- |
| mkdir: Permission denied | /BACKUP에 쓰기 권한이 없어 sudo mkdir 수행 |
| SCP: dest open Permission denied | root 소유 디렉터리에 kevin이 쓰지 못함 → HostOS02에서 chown 수행 |
| chmod 755 후에도 실패 | 755는 소유자만 쓰기 가능. 소유자가 root이면 kevin은 쓰기 불가 |
| HostOS01에서 chmod: No such file or directory | 목적지 경로는 HostOS02에 존재하므로 원격 서버에서 수정해야 함 |
| curl: Could not resolve host | loclahost 오타 → [localhost:8005](http://localhost:8005)로 수정 |

## 06. 추가 학습 \| 원격 복원 및 Harbor

### SSH 스트리밍 방식 (보충 예시, 실행 미검증)

복구할 서버에서 백업 파일을 로컬에 별도로 저장하지 않고 직접 로드:

```bash
ssh kevin@192.0.2.102 'cat /BACKUP/image-backup/phpserver1.tar.gz' | docker load
```

운영 서버에서 원격 백업 파일로 직접 전송:

```bash
set -o pipefail
docker save namguk/phpserver:1.0 | gzip | ssh kevin@192.0.2.102 'cat > /BACKUP/image-backup/phpserver1-stream.tar.gz'
```

실제 자동화에서는 임시 파일(.part)에 저장한 뒤 전송 및 무결성 확인 후 이름을 변경하고, 기존 정상 백업을 덮어쓰지 않도록 버전별 보관한다.

| 비교 | SSH + TAR | Harbor Registry |
| --- | --- | --- |
| 업로드 | docker save + SSH/SCP | docker push |
| 다운로드 | SSH + docker load | docker pull |
| 보관 방식 | 파일 단위 | 레이어와 메타데이터 |
| 관리 | 파일명, 권한, 스크립트 | 프로젝트, 태그, 접근 제어, 취약점 검사 연동 |
| 목적 | 이미지 아카이브·재해 복구 | 이미지 저장·배포·버전 관리 |

```txt
GitHub → Jenkins → Harbor → Docker Swarm Cluster
                      │             │
                      └──────┬──────┘
                             ↓
                     별도 Backup Server
                 Registry / DB / Volume / Config
```


<b>실무 적용 포인트</b>

백업 전용 서버는 평소 TAR만 보관해도 되며 Docker 설치가 필수는 아니다. load는 복원 가능성 검증 또는 대기 서버 준비에 사용한다. Harbor는 중앙 이미지 배포용이며, Harbor 자체와 DB·볼륨 설정은 별도 백업해야 한다. docker save/load는 컨테이너 실행 상태와 볼륨 데이터를 백업하지 않는다.


## 07. 오케스트레이션 및 복습

| 용어 | 역할 |
| --- | --- |
| Docker Compose | 여러 컨테이너의 설정을 YAML로 관리하고 실행 |
| Docker Stack | Swarm에서 서비스 묶음을 선언하고 배포 |
| Docker Swarm | 여러 Docker 호스트의 서비스 배치와 확장 관리 |

- [x] 이미지 save 및 압축 파일 생성
- [x] 백업 서버 권한 설정 및 SCP 전송
- [x] 이미지 load 및 PHP 컨테이너 실행
- [x] curl 서비스 응답 검증
- [ ] SSH 스트리밍 방식 추가 실습
- [ ] Harbor + Jenkins 연동 실습
- [ ] Volume / DB 별도 백업 및 복구 검증

---

## 08. 원본 필기 및 터미널 로그 (보관)



<details markdown="1">
<summary>수업 원본 필기 펼치기</summary>


도커 레지스트리 에 올리는 순서

1. docker login -u 본인ID
2. 생성한 image에 Tag 설정 → docker image tag 원본 image:tag 본인ID /원본image:tag
3. docker push

경랑의 이미지를 만드는법

1. alpine 키워드가 들어간 이미지 구축
2. ㅁ
3. 멀티스테이지빌드

이미지는 불변이다.
컨테이너를 만들기위한 기본환경을구성
이미지는 레이어로 되있다
이미지는 관리할수 있어야 한다 


볼륨은 비휘발성으로 사용한다.
3\~4가지 기법

네트워크 기본값 브릿지 네으워크드 도커0으로 붙음
서브넷 CIDR  클래스 인터 도메인 라우트

컨테이너 자원리소스 제한
초당처리량  IOPS MBPS 쿠버에서는 VPA로 스케일 업다운 이 가능


컨테이너상태에서 커밋하면 최신화된 상태로 이미지가 생성된다.

docker compose
docker stack

docker pull 198.51.100.201:5000/httpd:2.4
docker pull [gcr.io/sample/httpd:2.4](http://gcr.io/sample/httpd:2.4)

docker search

이미지 히스토리 ⇒ 이미지 생성을 위한 도커파일 정보 제공
이미지 인스팩트 ⇒ 이미지 내부환경 설정 정보 제공 & layer


컨테이너의 실체?
1)이미지의 복제본이다 /var/lib/docker/containers
ㄴ정적환경
2)프로세스다
ㄴ동적 환경

docker image inspect —format =”\{\{.os\}\}” httpd”2.4
이런시그로 포맷을 활용하여 JSON구조에 어떤 건지 볼수 있다.


</details>


<details markdown="1">
<summary>HostOS01 원본 백업·SCP 로그 펼치기</summary>


```txt
이미지 백업 전략 1번 서버 

kevin@hostos01:~/LABs/image-backup$ docker images | grep php
namguk/phpserver:1.0              3d38a689b028        588MB          149MB
kevin@hostos01:~/LABs/image-backup$ docker image save namguk/phpserver:1.0 > phpserver1.tar
kevin@hostos01:~/LABs/image-backup$ ls -lh
total 143M
-rw-rw-r-- 1 kevin kevin 143M Dec  3 16:47 phpserver1.tar
kevin@hostos01:~/LABs/image-backup$ docker image save namguk/phpserver:1.0  | gzip > phpserver1.tar.gz
kevin@hostos01:~/LABs/image-backup$ ls -lh
total 283M
-rw-rw-r-- 1 kevin kevin 143M Dec  3 16:47 phpserver1.tar
-rw-rw-r-- 1 kevin kevin 141M Dec  3 16:49 phpserver1.tar.gz
kevin@hostos01:~/LABs/image-backup$ docker image save namguk/phpserver:1.0  | bzip2 > phpserver1.tar.bz2
kevin@hostos01:~/LABs/image-backup$ sudo scp phpserver1.tar.gz kevin@hostos02:/BACKUP/image-backup
[공개 제외: 인증·접속 관련 내용]
The authenticity of host 'hostos02 (192.0.2.102)' can't be established.
ED25519 key fingerprint is: SHA256:nQnXlQPAucSxMc3x8BW30D4oJx04ezDWaj3IPZd7B6k
This key is not known by any other names.
Are you sure you want to continue connecting (yes/no/[fingerprint])? yes
Warning: Permanently added 'hostos02' (ED25519) to the list of known hosts.
[공개 제외: 인증·접속 관련 내용]
scp: dest open "/BACKUP/image-backup": Permission denied
scp: failed to upload file phpserver1.tar.gz to /BACKUP/image-backup
kevin@hostos01:~/LABs/image-backup$ sudo scp phpserver1.tar.gz kevin@hostos02:/BACKUP/image-backup
[공개 제외: 인증·접속 관련 내용]
scp: dest open "/BACKUP/image-backup/phpserver1.tar.gz": Permission denied
scp: failed to upload file phpserver1.tar.gz to /BACKUP/image-backup
kevin@hostos01:~/LABs/image-backup$ sudo scp phpserver1.tar.gz kevin@hostos02:/BACKUP/image-backup
[공개 제외: 인증·접속 관련 내용]
scp: dest open "/BACKUP/image-backup/phpserver1.tar.gz": Permission denied
scp: failed to upload file phpserver1.tar.gz to /BACKUP/image-backup
kevin@hostos01:~/LABs/image-backup$ sudo chmod 755 /BACKUP/image-backup
chmod: cannot access '/BACKUP/image-backup': No such file or directory
kevin@hostos01:~/LABs/image-backup$ sudo scp phpserver1.tar.gz kevin@hostos02:/BACKUP/image-backup
[공개 제외: 인증·접속 관련 내용]
phpserver1.tar.gz                                                                                                                                       100%  141MB 210.6MB/s   00:00
kevin@hostos01:~/LABs/image-backup$ docker image save namguk/my
namguk/my-nodejs-app:1.0  namguk/my-nodejs:latest   namguk/myweb:1.0
kevin@hostos01:~/LABs/image-backup$ docker image save namguk/my
namguk/my-nodejs-app:1.0  namguk/my-nodejs:latest   namguk/myweb:1.0
kevin@hostos01:~/LABs/image-backup$ docker image save namguk/my
namguk/my-nodejs-app:1.0  namguk/my-nodejs:latest   namguk/myweb:1.0
kevin@hostos01:~/LABs/image-backup$ docker image save namguk/myweb:1.0 | gzip > myweb1.tar.gz
kevin@hostos01:~/LABs/image-backup$ ls -lh
total 486M
-rw-rw-r-- 1 kevin kevin  61M Dec  3 17:02 myweb1.tar.gz
-rw-rw-r-- 1 kevin kevin 143M Dec  3 16:47 phpserver1.tar
-rw-rw-r-- 1 kevin kevin 142M Dec  3 16:50 phpserver1.tar.bz2
-rw-rw-r-- 1 kevin kevin 141M Dec  3 16:49 phpserver1.tar.gz
kevin@hostos01:~/LABs/image-backup$ sudo scp myweb1.tar.gz kevin@hostos02:/BACKUP/image-backup
[공개 제외: 인증·접속 관련 내용]
myweb1.tar.gz                                                                                                                                           100%   60MB 237.1MB/s   00:00
kevin@hostos01:~/LABs/image-backup$

```


</details>


<details markdown="1">
<summary>HostOS02 원본 복구·실행 로그 펼치기</summary>


```txt
2번서버
kevin@hostos02:~$ mkdir /BACKUP/image-backup
mkdir: Permission denied
kevin@hostos02:~$ cd /BACKUP/
kevin@hostos02:/BACKUP$ ls
lost+found
kevin@hostos02:/BACKUP$ mkdir image-backup
mkdir: Permission denied
kevin@hostos02:/BACKUP$ sudo mkdir image-backup
[공개 제외: 인증·접속 관련 내용]
kevin@hostos02:/BACKUP$ sudo chmod 755 /BACKUP/image-backup
kevin@hostos02:/BACKUP$ sudo chown kevin:kevin /BACKUP/image-backup
kevin@hostos02:/BACKUP$ ls -l
total 20
drwxr-xr-x 2 kevin kevin  4096 Dec  3 16:55 image-backup
drwx------ 2 root  root  16384 Dec  1 15:35 lost+found
kevin@hostos02:/BACKUP$ cd image-backup/
kevin@hostos02:/BACKUP/image-backup$ ls -lh
total 141M
-rw-rw-r-- 1 kevin kevin 141M Dec  3 16:55 phpserver1.tar.gz
kevin@hostos02:/BACKUP/image-backup$ docker image load < phpserver1.tar.gz
Loaded image: namguk/phpserver:1.0
kevin@hostos02:/BACKUP/image-backup$ docker images
                                                                                                                                                                      i Info →   U  In Use
IMAGE                      ID             DISK USAGE   CONTENT SIZE   EXTRA
myweb2:latest              0d08e4ff80de       81.8MB         23.5MB    U
namguk/my-nodejs-app:1.0   db8b7fa7a280        189MB           46MB    U
namguk/myweb:1.0           dd92be340b88        241MB         63.9MB
namguk/phpserver:1.0       3d38a689b028        588MB          149MB
kevin@hostos02:/BACKUP/image-backup$ docker run -d --name=phpserver -p 8005:80 namguk/phpserver:1.0
[공개 제외: 인증·접속 관련 내용]
kevin@hostos02:/BACKUP/image-backup$ docker ps
CONTAINER ID   IMAGE                      COMMAND                  CREATED         STATUS         PORTS                                                   NAMES
33fb4406d876   namguk/phpserver:1.0       "docker-php-entrypoi…"   9 seconds ago   Up 8 seconds   0.0.0.0:8005->80/tcp, [::]:8005->80/tcp                 phpserver
3fd041e6e0ae   namguk/my-nodejs-app:1.0   "docker-entrypoint.s…"   5 hours ago     Up 5 hours     8000/tcp, 0.0.0.0:3001->3000/tcp, [::]:3001->3000/tcp   mynode
1d3f23f96d0a   myweb2:latest              "/docker-entrypoint.…"   7 hours ago     Up 7 hours     0.0.0.0:8003->80/tcp, [::]:8003->80/tcp                 webserver1
kevin@hostos02:/BACKUP/image-backup$ curl loclahost:8005
curl: (6) Could not resolve host: loclahost
kevin@hostos02:/BACKUP/image-backup$ curl localhost:8005
<html>
<body>
<div style="font-size:25px">
Container Name : 33fb4406d876<p> Welcome to the Container world~! </p>
</div>
</body>
</html>
kevin@hostos02:/BACKUP/image-backup$ ls
myweb1.tar.gz  phpserver1.tar.gz
kevin@hostos02:/BACKUP/image-backup$ docker image load < myweb1.tar.gz
Loaded image: namguk/myweb:1.0
kevin@hostos02:/BACKUP/image-backup$ docker images
                                                                                                                                                                      i Info →   U  In Use
IMAGE                      ID             DISK USAGE   CONTENT SIZE   EXTRA
myweb2:latest              0d08e4ff80de       81.8MB         23.5MB    U
namguk/my-nodejs-app:1.0   db8b7fa7a280        189MB           46MB    U
namguk/myweb:1.0           dd92be340b88        241MB         63.9MB
namguk/phpserver:1.0       3d38a689b028        588MB          149MB    U
kevin@hostos02:/BACKUP/image-backup$ docker ps -a
CONTAINER ID   IMAGE                      COMMAND                  CREATED         STATUS         PORTS                                                   NAMES
33fb4406d876   namguk/phpserver:1.0       "docker-php-entrypoi…"   5 minutes ago   Up 5 minutes   0.0.0.0:8005->80/tcp, [::]:8005->80/tcp                 phpserver
3fd041e6e0ae   namguk/my-nodejs-app:1.0   "docker-entrypoint.s…"   6 hours ago     Up 6 hours     8000/tcp, 0.0.0.0:3001->3000/tcp, [::]:3001->3000/tcp   mynode
1d3f23f96d0a   myweb2:latest              "/docker-entrypoint.…"   7 hours ago     Up 7 hours     0.0.0.0:8003->80/tcp, [::]:8003->80/tcp                 webserver1
kevin@hostos02:/BACKUP/image-backup$


```


</details>

---

[과목 목차로 돌아가기](/library/docker/)
