---
layout: page
title: "6장 Security IAM"
permalink: /library/notes/402a3609799980838fe2e17eb02ba2bf/
render_with_liquid: false
toc: true
library_group: linux
library_order: 13
library_archive: false
library_empty: false
---

[← 기술 서재](/library/) · [과목 목차](/library/linux/)

> Notion 원본 학습 필기. 공개용으로 접속 정보·개인정보를 가렸으며 첨부 이미지와 파일은 이전하지 않았습니다. 실습 당시 기록이므로 운영 환경에 적용하기 전에 검토가 필요합니다.

system(server) → firewall(iptables, firewall-cmd)
IAM → 계정보안  = 인증(ID/Pass) + 인가(chmod,setfacl)
[공개 제외: 인증·접속 관련 내용]
컨테이너 보안 (쿠버 + 도커)
————————————————————
클라우드 보안(전역 보안)

[공개 제외: 인증·접속 관련 내용]



> 원본 이미지·첨부자료 위치 (파일 미이전)



ㄴ

## 1. 사용자 계정 관리 개념

| 구분 | 설명 |
| --- | --- |
| 사용자 관리 | Linux는 다중 사용자 시스템으로 여러 사용자를 구분하고 관리 |
| 사용자 계정 | 사용자가 Linux 시스템에 접근할 수 있는 식별 수단 |
| 접근 권한 | 사용자마다 파일, 디렉터리, 시스템 자원에 대한 접근 권한을 설정 |
| 사용자 관리 목적 | 보안 강화, 자원 관리, 사용자별 권한 통제 |
[공개 제외: 인증·접속 관련 내용]
[공개 제외: 인증·접속 관련 내용]

## 

[공개 제외: 인증·접속 관련 내용]

사용자 계정 정보는 콜론(<code>:</code>)으로 구분되며, 총 7개 필드로 구성됩니다.

예시: <code>root:x:0:0:root:/root:/bin/bash</code>

| 번호 | ① | ② | ③ | ④ | ⑤ | ⑥ | ⑦ |
| --- | --- | --- | --- | --- | --- | --- | --- |
[공개 제외: 인증·접속 관련 내용]
| 값 | <code>root</code> | <code>x</code> | <code>0</code> | <code>0</code> | <code>root</code> | <code>/root</code> | <code>/bin/bash</code> |
[공개 제외: 인증·접속 관련 내용]

### 핵심 정리

| 항목 | 설명 |
| --- | --- |
[공개 제외: 인증·접속 관련 내용]
[공개 제외: 인증·접속 관련 내용]
| UID | 사용자 식별 번호, root는 <code>0</code> |
| GID | 사용자가 속한 기본 그룹의 번호 |
| <code>/root</code> | root 계정의 홈 디렉터리 |
| <code>/bin/bash</code> | 로그인 시 실행되는 Bash 셸 |

## 3. UID 번호 구분

| UID 범위 | 사용자 유형 | 설명 |
| --- | --- | --- |
| <code>0</code> | root | 시스템 최고 관리자 |
| <code>1~999</code> | 시스템 계정 | 서비스 및 데몬 실행에 주로 사용 |
| <code>1000~</code> | 일반 사용자 | 일반 사용자 계정에 주로 할당 |

## 4. 실습 명령어

| 명령어 | 설명 |
| --- | --- |
[공개 제외: 인증·접속 관련 내용]
[공개 제외: 인증·접속 관련 내용]
[공개 제외: 인증·접속 관련 내용]
| <code>id user1</code> | user1의 UID, GID, 그룹 확인 |
| <code>whoami</code> | 현재 사용자 이름 확인 |
| <code>useradd user1</code> | 새로운 사용자 생성 |
[공개 제외: 인증·접속 관련 내용]
[공개 제외: 인증·접속 관련 내용]

## 5. 핵심 암기 포인트

| 질문 | 핵심 정답 |
| --- | --- |
[공개 제외: 인증·접속 관련 내용]
[공개 제외: 인증·접속 관련 내용]
| UID란? | 사용자를 구분하는 번호 |
| GID란? | 기본 그룹을 구분하는 번호 |
| root의 UID는? | <code>0</code> |
| 일반 사용자 UID는? | 보통 <code>1000</code>부터 |
| <code>/bin/bash</code>란? | 사용자 명령어를 해석하고 실행하는 셸 |
[공개 제외: 인증·접속 관련 내용]

기본권한인 파일들을 수정하면 권한문제가 생길수도 있어서 
systemctl status audit → 누가 접근했는지 볼수 있다.

# Linux Audit란?

- \*Audit(감사)\*\*는 리눅스 시스템에서 누가, 언제, 어떤 파일이나 시스템 자원에 접근하고 어떤 작업을 했는지 기록하는 보안 기능이야



> 원본 이미지·첨부자료 위치 (파일 미이전)



## 2. Audit 관련 명령어

| 명령어 | 역할 |
| --- | --- |
| <code>auditd</code> | 감사 이벤트를 로그 파일에 저장하는 데몬 |
| <code>auditctl</code> | 커널 감사 규칙 등록, 삭제 및 조회 |
| <code>ausearch</code> | 감사 로그에서 특정 사건 검색 |
| <code>aureport</code> | 감사 로그 통계 및 보고서 출력 |
| <code>augenrules</code> | 영구 규칙 파일들을 합쳐 커널에 적용 |

사용자와 관련된 파일과 디렉터리

[공개 제외: 인증·접속 관련 내용]
[공개 제외: 인증·접속 관련 내용]
3. /etc/login.defs
4. /etc/group
5. etc/default/useradd

---

<p>
  6\) /etc/skel
</p>

실제는 루트로 작업 안한다 사용자계정으로 생성후 권한을 준다 sudo를 쓰려면 또 그에맞는 권한을 줘야 한다

---

[과목 목차로 돌아가기](/library/linux/)
