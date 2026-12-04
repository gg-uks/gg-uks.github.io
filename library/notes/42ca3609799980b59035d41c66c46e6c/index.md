---
layout: page
title: "Docker 4일차 강의 필기"
permalink: /library/notes/42ca3609799980b59035d41c66c46e6c/
render_with_liquid: false
toc: true
library_group: docker
library_order: 5
library_archive: false
library_empty: false
---

[← 기술 서재](/library/) · [과목 목차](/library/docker/)

> Notion 원본 학습 필기. 공개용 접속 정보와 첨부 이미지는 제외합니다.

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

> 원본 첨부 이미지: 공개 검토 전이라 미이전

docker run   
1.PULL 을 할수 있다  
2. container snapshot  
3.process 화

docker create = 백업,공용컨테이너 쓸수 있다.

> 원본 첨부 이미지: 공개 검토 전이라 미이전

> 강의 중 작성한 메모를 보존한 자료입니다. ExposedPorts, WORKDIR, docker create 등의 설명은 실습 환경에 맞춰 별도 검증이 필요합니다.
