---
layout: page
title: "Docker 4일차 · 이미지 설정, 컨테이너 생명주기와 배포"
permalink: /library/notes/42ca3609799980b59035d41c66c46e6c/
render_with_liquid: false
toc: true
library_group: docker
library_order: 5
library_archive: false
library_empty: false
library_summary: "CI, PID 1, tini, commit, Registry 배포, export/import와 CMD 복구"
---

[← 기술 서재](/library/) · [과목 목차](/library/docker/) · [4일차 실습 기록](/posts/docker-day-4/)

## 이미지 설정 확인

~~~bash
docker image history httpd:2.4
docker image inspect httpd:2.4
~~~

| 항목 | 의미 |
|---|---|
| history | 이미지 레이어 생성 이력 확인 |
| inspect | 이미지 설정 및 메타데이터 확인 |
| CMD | 컨테이너의 기본 실행 명령 또는 인자 |
| ENTRYPOINT | 컨테이너 실행 진입점 |
| WORKDIR | RUN, CMD, ENTRYPOINT 등의 기본 작업 경로 |
| ExposedPorts | 이미지가 선언한 서비스 포트 정보 |

EXPOSE는 실제 호스트 포트를 열지 않는다. 외부 공개에는 `-p` 등의 설정이 필요하다. WORKDIR은 기본 작업 경로이며 exec에서 `-w`로 변경할 수 있다.

## Docker CI workflow

강의에서 사내 형상 관리와 이미지 보안에 사용하는 도구를 학습했다. 아래 역할은 복습용으로 구분한 것이며, 도구를 실제 구축했다는 의미는 아니다.

| 도구 | 역할 |
|---|---|
| Gitea | 자체 Git 서버 및 소스 코드 관리 |
| Jenkins | 빌드·테스트·배포 파이프라인 자동화 |
| Harbor | 사설 컨테이너 이미지 Registry |
| Trivy | 이미지와 의존성의 취약점 검사 |
| SonarQube | 소스 코드 품질 및 정적 분석 |
| OWASP ZAP | 실행 중인 웹 애플리케이션의 보안 테스트 |

~~~text
Git push -> CI Runner -> 검사/테스트 -> 이미지 빌드
                                       |
                                  Registry push
                                       |
                                  테스트/배포 환경
~~~

실제 검사 순서와 배포 방식은 파이프라인 구성에 따라 달라진다. 강의 메모의 '문어'는 정확한 도구명이 확인되지 않아 역할을 단정하지 않았다.

## 컨테이너 생성 및 실행

`docker create`는 이미지 기반의 쓰기 가능 계층과 컨테이너 설정을 생성하지만 실행하지 않는다. `docker run`은 필요한 이미지가 없으면 기본적으로 pull하고, 생성한 뒤 메인 프로세스를 시작한다. create 자체가 백업을 수행하지는 않는다.

| 옵션 | 설명 |
|---|---|
| -i | 표준 입력 유지 |
| -t | 가상 터미널 할당 |
| -d | 백그라운드 실행 |
| --name | 컨테이너 이름 지정 |
| --rm | 종료된 컨테이너 자동 삭제 |
| --restart | 재시작 정책: no, on-failure[:N], always, unless-stopped |
| -p | 호스트 포트와 컨테이너 포트 연결 |

MySQL 같은 DB 이미지는 처음 시작할 때 데이터 디렉터리와 시스템 테이블을 초기화할 수 있다. 이미지별 초기화 정책을 확인해야 한다.

## 커널, PID 1과 Sandbox

Docker CLI는 일반적인 Linux 환경에서 Unix 소켓을 통해 Docker 데몬 API에 접근한다. 런타임과 컨테이너 프로세스는 시스템 콜 등 커널 인터페이스를 사용한다. 컨테이너는 호스트 커널을 공유하며 Namespace로 자원 가시성을 격리하고 cgroups로 자원을 제어한다. 네트워크 Sandbox는 컨테이너 네트워크 인터페이스와 라우팅 등의 격리된 설정 공간이다.

~~~bash
lsns
docker exec myos3 ps -ef
docker inspect -f '{{.State.Pid}}' myos3
~~~

`lsns`로 Namespace를 확인할 수 있고 `df`는 현재 마운트된 파일시스템의 용량 정보를 보여준다. 호스트와 컨테이너 내부 PID는 PID Namespace에 따라 다르게 보일 수 있다.

일반 자식 프로세스만 kill하면 PID 1이 살아 있는 동안 컨테이너는 유지될 수 있다. 반면 기본 `docker kill`은 메인 프로세스에 SIGKILL을 보내므로 컨테이너가 종료된다. 일반 Linux kill도 호스트에서 실제 메인 PID에 SIGKILL을 보내면 종료시킬 수 있다. 컨테이너 내부의 PID 1은 별도의 시그널 보호 규칙이 적용된다.

## 컨테이너 관리 명령

| 명령 | 용도 |
|---|---|
| docker diff myos3 | 컨테이너 파일시스템 변경 내역 (A/C/D) |
| docker exec | 실행 중인 컨테이너에 새 프로세스 실행 |
| docker attach | 기존 메인 프로세스의 표준 입출력에 연결 |
| docker logs -f | 수집된 표준 출력·오류 로그를 실시간 확인 |
| docker stop | 정상 종료 시그널 전달 후 필요시 강제 종료 |
| docker kill | 기본 SIGKILL로 메인 프로세스 강제 종료 |

attach는 단순 로그 조회와 달리 입력 및 시그널이 메인 프로세스에 영향을 줄 수 있다. 대화형 컨테이너에서는 기본 분리 키 Ctrl+P, Ctrl+Q를 사용한다.

## Node.js 실행 실습

~~~dockerfile
FROM node:20-alpine3.17
RUN apk add --no-cache tini curl
WORKDIR /app
COPY runapp.js .
EXPOSE 6060
ENTRYPOINT ["/sbin/tini", "--"]
CMD ["node", "runapp.js"]
~~~

실습 중 CMD의 닫는 대괄호가 누락되어 Exited (127)이 발생했다. 누락을 수정하고, 실행 로그로 원인을 확인하는 방식으로 접근했다. 이후 1.0과 1.1 컨테이너가 동시에 Up인 것을 확인했다.

~~~bash
docker ps -a
docker logs noderun
docker run -itd --name=runnode1-1 -p 6061:6060 noderun:1.1
docker logs -f runnode1-1
~~~

tini는 PID 1로 실행되어 자식 프로세스에 시그널을 전달하고 좀비 프로세스를 회수한다. 위 이미지는 수업 당시 태그이며 운영 환경에서는 지원 중인 베이스 이미지를 검토한다.

## Nginx 이미지 생성 및 서버 간 배포

HostOS01에서 웹 소스를 컨테이너에 복사하고 commit으로 새 이미지를 만든 뒤 Docker Hub에 업로드했다. HostOS02에서 동일한 이미지를 pull하고 별도 컨테이너를 실행했다.

- HostOS01: webserver8 (8008 → 80), webfront:1.0 및 namguk/myweb:3.0 생성
- HostOS02: webserver2 (8001 → 80), namguk/myweb:3.0 실행
- 기존 레이어 재사용과 이미지 식별자 일치 확인
- HTTP 요청 명령은 남아 있으나 응답 결과는 확인되지 않음

[서버별 전체 명령어 및 오류 해결 기록](/posts/docker-day-4/)

## Export / Import — 컨테이너 파일시스템 백업 및 복구

Nginx의 Registry 배포와 별도로 Node.js 컨테이너의 파일시스템을 TAR로 추출하고 원격 서버에서 이미지로 복구하는 실습을 진행했다.

| 구분 | HostOS01 | HostOS02 |
|---|---|---|
| 이미지 | noderun:1.1 | noderun:1.2 |
| 컨테이너 | runnode1-1 | runnode1-2 (복구 대상) |
| 포트 매핑 | 6061:6060 | 6002:6060 |

134 MB의 TAR 파일을 SCP로 전송하고 import에 성공했으나, CMD와 ENTRYPOINT가 없는 상태에서 실행하여 `no command specified` 오류가 발생했다.

`docker export`는 파일시스템만 추출한다. `docker import`로 생성한 이미지에는 기존 CMD, ENTRYPOINT, WORKDIR, EXPOSE 등의 설정과 레이어 이력이 자동 복원되지 않는다. 볼륨 데이터도 export 대상이 아니다.

~~~bash
cat runnode1-1.tar | docker import - noderun:1.2
~~~

파이프 뒤의 `-`는 STDIN에서 TAR 데이터를 읽으라는 인자다. 파일명을 직접 지정할 경우 생략한다.

복구 방법은 세 가지다.

- Import 시 `--change 'CMD ["node", "/app/runapp.js"]'`로 기본 실행 명령을 추가한다.
- Import한 이미지를 FROM으로 사용해 Dockerfile에서 실행 설정을 재구성한다.
- docker run의 이미지 이름 뒤에 실행 명령을 직접 지정한다. 이 경우 이미지의 기본 CMD는 변경되지 않는다.

CMD만 추가하면 Node.js를 실행할 수 있는 기본 명령은 복구되지만 기존 tini 진입점과 작업 경로는 자동 복구되지 않는다. 최종 실행 여부는 별도 로그 및 HTTP 응답 확인이 필요하다.

[서버별 백업·복구 명령어와 오류 해결](/posts/docker-day-4/)

## 참고 자료

- [Dockerfile reference](https://docs.docker.com/reference/dockerfile/)
- [Docker container commands](https://docs.docker.com/reference/cli/docker/container/)
- [Docker run](https://docs.docker.com/reference/cli/docker/container/run/)
- [docker export](https://docs.docker.com/reference/cli/docker/container/export/)
- [docker import](https://docs.docker.com/reference/cli/docker/image/import/)
- [PID namespaces — Linux manual](https://man7.org/linux/man-pages/man7/pid_namespaces.7.html)


## 강의 필기 원문

image history httpd:2.4  
→   
CMD = 이미지를 컨테이너화 할때  내부의 실행파일


 docker image inspect httpd:2.4  
→   "Config": \{  
"ExposedPorts": \{  
"80/tcp": \{\}  
이런내용을 확인이 가능하다  tcp 80번을 iptable을 이용해서 열어준다는 뜻  
workdir → exec로 들어가면 그파일 경로로 떨어진다는 뜻


---

Docker CI workflow  
  
사내 형상관리 서버 (보안)  
하버 → trivy → SonarQube → jenkis →  owasp ZAP → gitea → 문어



docker run   
1.PULL 을 할수 있다  
2. container snapshot  
3.process 화

docker create = 백업,공용컨테이너 쓸수 있다.



> 이전 공개 필기의 원문을 보존한 자료이다. 정확한 개념과 명령어는 위 정리 내용을 참고한다.
