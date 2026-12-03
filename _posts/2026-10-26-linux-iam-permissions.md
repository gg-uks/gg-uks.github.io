---
title: "07. 사용자·그룹·파일 권한과 IAM"
date: 2026-10-26 00:00:00 +0900
categories: [Linux]
tags: [iam, acl, permissions]
study_order: 70
---

## 인증과 인가
인증(AuthN)은 누구인지 확인하는 과정, 인가(AuthZ)는 무엇을 할 수 있는지 결정하는 과정이다. 최소 권한 원칙에 따라 필요한 작업만 허용한다.

| 파일 | 내용 |
|---|---|
| /etc/passwd | 계정, UID/GID, 홈, 셸 |
| /etc/shadow | 비밀번호 해시 및 정책 |
| /etc/group | 그룹 및 소속 |
| /etc/login.defs | 계정 기본 정책 |
| /etc/default/useradd | 계정 생성 기본값 |

~~~bash
getent passwd
id
groups
sudo groupadd developers
sudo useradd -m -G developers labuser
sudo passwd labuser
~~~

UID 0은 root다. 일반 계정 UID 시작 범위는 배포판 설정에 따라 달라진다.

## 권한 실습
r=4, w=2, x=1. 파일과 디렉터리에서 x의 의미가 다르다. 디렉터리는 탐색에 실행 권한이 필요하다.

| 대상 | 권한 |
|---|---|
| 웹 루트 | 755 |
| index.html | 644 |
| 관리자 배포 스크립트 | 700 |

~~~bash
chmod 755 webroot
chmod 644 webroot/index.html
chmod 700 deploy.sh
chown labuser:developers deploy.sh
~~~

## ACL과 공유 디렉터리

~~~bash
getfacl shared.txt
setfacl -m u:labuser:rw shared.txt
setfacl -x u:labuser shared.txt
~~~

ACL은 기본 소유자/그룹/기타 권한으로 표현하기 어려운 사용자별 권한을 추가한다. mask가 실제 유효 권한에 영향을 줄 수 있다. setgid 디렉터리는 그룹 상속, sticky bit는 공유 디렉터리의 파일 삭제 제한에 쓰인다.

## 계정 정책과 감사

~~~bash
sudo passwd -S labuser
sudo chage -l labuser
sudo usermod -L labuser
sudo usermod -U labuser
sudo visudo -c
sudo ausearch -m USER_LOGIN
~~~

비밀번호 잠금만으로 SSH 키 로그인까지 차단된다고 가정하면 안 된다. 계정 만료·인증 경로·권한을 함께 검토한다. sudo로 필요한 관리 권한을 위임하고 audit 기록으로 변경을 추적한다.

기록 출처: 보안, 6장 Security [IAM], 10/26 수업.
