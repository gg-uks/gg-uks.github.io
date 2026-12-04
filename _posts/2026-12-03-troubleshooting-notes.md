---
title: "실습 중 만난 오류와 확인 순서"
date: 2026-12-03 00:00:00 +0900
categories: [Troubleshooting]
tags: [linux, docker, python, mongodb]
study_order: 20
---

실습하면서 발생한 오류를 다시 만났을 때 바로 확인할 수 있도록 정리했다. 명령어를 무작정 다시 실행하기보다 현재 상태와 설정을 먼저 확인한다.

## Permission denied

백업 경로에 디렉터리를 만들 때 일반 사용자 권한으로 생성되지 않는 문제가 있었다.

~~~bash
ls -ld /BACKUP
id
sudo mkdir -p /BACKUP/image-backup
~~~

필요한 사용자에게만 소유권 또는 쓰기 권한을 부여한다. 전체 경로에 777 권한을 주는 방식은 피한다.

## MongoDB 접속 실패

Python 크롤러에 입력한 인증 정보와 MongoDB 컨테이너 초기 설정이 서로 달랐다. 접속 URI에 특수문자가 들어가면 URL 인코딩도 필요하다.

~~~bash
docker ps -a
docker logs mongodb_host
docker network inspect crawler_network
~~~

비밀번호는 코드에 직접 적지 않고 환경 변수나 별도의 비밀 관리 방식으로 전달하는 편이 좋다. 기존 데이터 디렉터리가 초기화된 이후에는 초기 관리자 환경 변수만 바꿔도 기존 계정의 비밀번호가 자동으로 변경되지는 않는다.

## 컨테이너가 바로 종료되는 경우

~~~bash
docker ps -a
docker logs <container>
docker inspect --format '{% raw %}{{.State.ExitCode}}{% endraw %}' <container>
~~~

주 프로세스가 정상 종료된 것인지, 설정 오류로 종료된 것인지 구분한다. bash를 실행한 DB 컨테이너에서는 셸 종료와 함께 컨테이너가 종료될 수 있다.

## Python ModuleNotFoundError

~~~bash
python -c "import sys; print(sys.executable)"
python -m pip show matplotlib
~~~

IDE의 인터프리터와 pip가 가리키는 환경이 동일한지 확인한다.

## 점검 순서

| 순서 | 확인 |
|---|---|
| 1 | 실행 중인 프로세스 및 서비스 |
| 2 | 로그와 종료 코드 |
| 3 | 포트, 네트워크, 권한 |
| 4 | 설정 및 환경 변수 |
| 5 | 변경 후 실제 요청으로 검증 |

오류 메시지는 원인 그 자체가 아닐 때도 있으므로, 어떤 상태에서 발생했는지 함께 기록한다.
