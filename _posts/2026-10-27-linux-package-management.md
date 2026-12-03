---
title: "08. RPM, DNF와 패키지 저장소"
date: 2026-10-27 00:00:00 +0900
categories: [Linux]
tags: [rpm, dnf]
study_order: 80
---

## 패키지 관리 흐름

~~~text
Repository → 메타데이터 → 의존성 확인 → 다운로드 → 설치
~~~

Rocky/RHEL은 RPM 패키지와 DNF/YUM을 사용한다. Debian/Ubuntu 계열은 APT와 dpkg를 사용한다. 폐쇄망에서는 설치 ISO 또는 로컬 저장소를 운영할 수 있다.

| 명령 | 역할 |
|---|---|
| rpm -qa | 설치 패키지 목록 |
| rpm -qi sysstat | 정보 확인 |
| rpm -ql sysstat | 설치된 파일 경로 |
| rpm -qf /usr/bin/sar | 파일을 제공한 패키지 |
| dnf repolist | 저장소 목록 |
| dnf search sysstat | 패키지 검색 |
| dnf info sysstat | 패키지 정보 |

~~~bash
sudo dnf install sysstat
sudo dnf check-update
rpm -qa | grep sysstat
ls /etc/yum.repos.d/
~~~

RPM 파일 직접 설치 시 의존성 문제가 생길 수 있어 dnf install ./package.rpm을 활용할 수 있다. --nodeps 삭제는 의존성 파손 위험이 있다.

## 버전 고정
업무 서비스는 호환성 검증을 거쳐 패키지 버전을 고정하기도 한다. 수업에서는 versionlock 플러그인 add/list/delete를 다뤘다. 지원 플러그인과 버전은 환경에 따라 확인해야 한다. 보안 패치 적용 여부도 함께 관리한다.

기록 출처: 패키지 필기.
