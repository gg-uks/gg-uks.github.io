---
layout: page
title: "Troubleshooting · 오류와 면접 복습"
permalink: /library/notes/429a36097999812c9374f309d302cddb/
render_with_liquid: false
toc: true
library_group: troubleshooting
library_order: 90
library_archive: true
library_empty: false
library_summary: "실제 오류, 원인·검증, 기술 면접"
---

[← 기술 서재](/library/) · [과목 목차](/library/troubleshooting/)

실제 오류, 원인·검증, 기술 면접.

## 핵심 정리

- 재부팅 차단은 로그인 세션, Docker 명령 오류는 오타, 저장 경로 차이는 containerd 저장 방식부터 확인한다.
- VM과 컨테이너, Namespace와 cgroups, SNAT와 DNAT를 구분한다.
- 원본의 장애 해결 표와 면접 질문을 아래에 정리한다.

## 세부 필기와 실습

## 07. Troubleshooting & Interview

오류를 해결 과정 중심으로 기록하고 기술 면접을 대비한다.

## 장애 해결 기록

| 증상 | 원인 | 해결 및 검증 |
| --- | --- | --- |
| 재부팅 차단 | 다른 로그인 세션 존재 | 작업 저장 및 세션 종료 후 재부팅 |
| doker 명령어 미인식 | 명령어 오타 | docker version으로 확인 |
| 이미지 저장 위치 불일치 | Docker 29의 containerd 저장 방식 | 저장 디스크 확인, 경로 이전은 생략 |
| VM 콘솔 복사 불가 | 클립보드 제한 | MobaXterm SSH 접속 |

## 면접 복습

| 질문 | 답변 핵심 |
| --- | --- |
| VM과 컨테이너의 차이? | VM은 게스트 OS 및 커널을 실행하고 Linux 컨테이너는 호스트 커널을 공유한다. |
| Namespace와 cgroups 차이? | namespace는 자원의 가시성을 격리하고 cgroups는 사용량을 제한·측정한다. |
| SNAT와 DNAT 차이? | 출발지 주소 변환과 목적지 주소 변환의 차이. |

아래에 기존 면접 질문과 용어 정리를 그대로 보관한다.

---

## 상세 학습 자료

용어정리

[용어정리](/library/notes/401a360979998066b19ede83b6cf1b9f/)

스트림 데이터(Stream Data 예방): 흘러들어오는 데이터



cgroup : 자원할당 제어 커널기술

노트북에서 메모장을 켰을떄 cpu, mem, 디스크 측면에서 말하기

레이드에 관해 설명

프클과 퍼클 공통점

vm과 컨데이너 차이

서버에서 서버로 파일전송할때 고객이 너무 느리다고 하면 os측면에서 말고 확인해봐야 할 것

로그수집 전담했다고 했는데 여기에서의 트러블 슈팅 과정

오류상황을 전담해서 해결했던 경험

본인이 입사하게 된다면 팀 내에서 기여할 수 있는것

퍼클 설계할때 iam, nacl, sg, alb, nlb 어떻게 고려 했는지

플젝말고 본인이 지금 관신분야나 빠져있는것

하이브리드클라우드 멀티클라우드 왜 쓰는지

에러 목록 상황 해결한 것들

[에러 목록 상황 해결한 것들](/library/notes/3ffa3609799980e5a02be7ecad4a9a87/)

Cloud & DevOps Portfolio | 더비즈온 8기
