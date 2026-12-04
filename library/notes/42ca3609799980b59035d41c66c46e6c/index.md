---
layout: page
title: "Docker 4일차 · 이미지 설정과 CI 흐름"
permalink: /library/notes/42ca3609799980b59035d41c66c46e6c/
render_with_liquid: false
toc: true
library_group: docker
library_order: 5
library_archive: false
library_empty: false
library_summary: "history, inspect, CMD, WORKDIR, CI 도구"
---

[← 기술 서재](/library/) · [과목 목차](/library/docker/)

history, inspect, CMD, WORKDIR, CI 도구.

## 핵심 정리

- docker image history와 inspect로 이미지 레이어 및 설정을 확인한다.
- CMD는 기본 실행 명령, WORKDIR은 컨테이너 작업 디렉터리다. ExposedPorts는 포트 사용 정보를 나타내며 실제 외부 공개는 별도 설정이 필요하다.
- 강의에서는 Harbor, Trivy, SonarQube, Jenkins, OWASP ZAP, Gitea 등을 CI 관련 도구로 메모했다.
- docker create는 컨테이너를 생성하고 시작하지 않는다. docker run은 생성 및 시작을 수행한다.

## 세부 필기와 실습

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



> 강의 중 작성한 메모를 보존한 자료입니다. ExposedPorts, WORKDIR, docker create 등의 설명은 실습 환경에 맞춰 별도 검증이 필요합니다.
