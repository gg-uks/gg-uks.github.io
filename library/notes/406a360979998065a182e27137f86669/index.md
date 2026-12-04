---
layout: page
title: "10/26 수업"
permalink: /library/notes/406a360979998065a182e27137f86669/
render_with_liquid: false
toc: true
library_group: linux
library_order: 14
library_archive: false
library_empty: false
---

[← 기술 서재](/library/) · [과목 목차](/library/linux/)

> Notion 원본 학습 필기. 공개용으로 접속 정보·개인정보를 가렸으며 첨부 이미지와 파일은 이전하지 않았습니다. 실습 당시 기록이므로 운영 환경에 적용하기 전에 검토가 필요합니다.

10/26(월)\~

- 사용자와 관련된 파일과 디렉토리

[공개 제외: 인증·접속 관련 내용]


[공개 제외: 인증·접속 관련 내용]



> 원본 이미지·첨부자료 위치 (파일 미이전)



→ 로그인 실패한거 조회하고 BACKUP/authn.failed.log에 저장하기


3. /etc/login.defs : 윈도우의 secpol.msc(보안 정책)과 비슷

UID와 GIU는 1000 이상부터 일반 ID, 0\~999는 관리자 계정으로 구분한다.200 이하는 리눅스가 직접적으로 만드는 계정(ex) bin, daemon 같은 것들)


4. /etc/group : 모든 리눅스 계정은 group에 소속된다.

부서는 여러 사원들이 존재 → 사원 : 부서 = 1 : N(다) 관계


5. /etc/default/useradd

[공개 제외: 인증·접속 관련 내용]

→ root 사용자(super user)는 업무에 사용 금지!

→ 그럼 관리 어떻게 해? A) 별도의 관리자 계정을 만들고, 권한을 부여해서 사용


[공개 제외: 인증·접속 관련 내용]

[공개 제외: 인증·접속 관련 내용]

[공개 제외: 인증·접속 관련 내용]

useradd -D = /etc/default/useradd에 들어가서 변경하는 것과 동일 : 기본 설정 값 확인


6. /etc/skel(디렉토리) : useradd할 때, 자동으로 사용자의 홈 디렉터리에 기본 파일과 설정을 복사해 줌

cat /etc/shells 했을 때 없는 shell들은 사용 불가!(보통 /bin/sh과 /bin/bash 사용)

useradd -e -f: f 뒤 숫자 일 뒤 만료

useradd와 usermod 옵션 같음

[공개 제외: 인증·접속 관련 내용]

→ -r: 홈 디렉토리와 mail file도 삭제, -f: 사용자가 로그인 중이어도 강제로 삭제

find / -user 1000 -exec ls -l; rm -r \{\} \\; > uid1000-rm.txt : 홈이 아닌 다른 곳에 위치한 사용자 계정 소유의 파일 검색하여 삭제하는 것이 좋다 → 문서화 작업(이건 kevin?root? 삭제 예시라 우리가 실습하지 말기!!!)

groupdel(그룹 삭제): 소속된 계정들 모두 삭제하고 실행하기!


> 원본 이미지·첨부자료 위치 (파일 미이전)



- oracle2라는 owner ID 설정하고 메인 그룹, 서브 그룹 만들고 grep으로 /bin/bash, /etc/group 확인하기


- 실습 예제(10/26 카톡 11:35)

```javascript
[root@server1 ~]# groupadd -g 5001 Admin
[root@server1 ~]# groupadd -g 6001 Analysts
[root@server1 ~]# groupadd -g 7001 Payment
// 그룹 만들기
[root@server1 ~]# useradd -u 5001 -g Admin Zhang
[root@server1 ~]# useradd -u 5002 -g Admin Maria
[root@server1 ~]# useradd -u 6001 -g Analysts Richard
[root@server1 ~]# useradd -u 6002 -g Analysts Ana
[root@server1 ~]# useradd -u 6003 -g Analysts -G Payment Shirley
[root@server1 ~]# useradd -u 7001 -g Payment Michael
[root@server1 ~]# useradd -u 7002 -g Payment -G Admin Abel
// 사용자 추가하기

[root@server1 ~]# grep -E 'Admin|Analysts|Payment' /etc/group
Admin:x:5001:Abel
Analysts:x:6001:
Payment:x:7001:Shirley
[공개 제외: 인증·접속 관련 내용]
Zhang:x:5001:5001::/home/Zhang:/bin/bash
Maria:x:5002:5001::/home/Maria:/bin/bash
Richard:x:6001:6001::/home/Richard:/bin/bash
Ana:x:6002:6001::/home/Ana:/bin/bash
Shirley:x:6003:6001::/home/Shirley:/bin/bash
Michael:x:7001:7001::/home/Michael:/bin/bash
Abel:x:7002:7001::/home/Abel:/bin/bash
// 그룹, 사용자 올바르게 됐는지 확인하기

[root@server1 ~]# id Shirley
uid=6003(Shirley) gid=6001(Analysts) groups=6001(Analysts),7001(Payment)
[공개 제외: 인증·접속 관련 내용]
Zhang:x:5001:5001::/home/Zhang:/bin/bash
// 개별로 확인하기 ex)
```


- 실습 예제2 - 협업 프로젝트 디렉토리 관리) 카톡 12시 3분\~12시 6분 사진들

---

13:30\~14:20

<ul>
<li>
실습 예제3: 카톡 1:32, 1:48에 있는 사진 참고 
</li>
</ul>


수신: inbound, ingress / 송신: outbound, egress


- 실습 예제4(3-tier project 권한 설정) : 2시 3분, 2시 15분에 있는 사진 참고

---

14:30\~15:20

chgrp : 소속된 그룹 변경 / 보안 - 관리적 & 물리적 & 기술적


- 서버 담당자의 주기적 업무

[공개 제외: 인증·접속 관련 내용]

[공개 제외: 인증·접속 관련 내용]


> 원본 이미지·첨부자료 위치 (파일 미이전)



[공개 제외: 인증·접속 관련 내용]

[공개 제외: 인증·접속 관련 내용]

최소 개수인 것들은 음수 사용(위는 모두 최소 1개 이상이므로 -1 사용)


[공개 제외: 인증·접속 관련 내용]

[공개 제외: 인증·접속 관련 내용]

---

15:30\~16:20

who \| wc -l : 3 → 3명의 접속자

w: 사용자의 정보와 작업 정보 출력 → /var/run/utmp를 읽어서 화면에 표시

last(/var/log/wtmp): → 사용자 접속 성공!에 관한 정보 출력 , lastb(/var/log/btmp): 접속 실패에 관한 정보, lastlog(/var/log/lastlog): 접속 시도를 판단하는 정보 → never logged in과 접속하는 계정을 구분해야 함!

따라서 lastb(접속 실패)가 실무에서 더 중요하다!


- sudo: 관리자가 지정하는 특정 작업을 수행할 수 있는 권한 부여

→ /etc/sudoers(vi sudo) 파일에서 설정

PoLP: principles of least privelage: 업무적으로 필요한 권한만 부여하라! = 최소 권한의 원칙


> 원본 이미지·첨부자료 위치 (파일 미이전)


> 원본 이미지·첨부자료 위치 (파일 미이전)



→ 특정 사용자에게 특별 권한 및 전체 관리자 권한(sudo) 실습

중간에 vi 안되면 visudo로 하기!

---

16:30\~17:20

- 실습3 : 에러 로그 접근 권한 부여

[공개 제외: 인증·접속 관련 내용]

[공개 제외: 인증·접속 관련 내용]


4시 48분 사진 → 그룹 사용자 권한 관리하기


<p>
[공개 제외: 인증·접속 관련 내용]

[공개 제외: 인증·접속 관련 내용]
</p>


- chown: 소유권 변경
- SSH(22) vs Telnet(23)

<p>
[공개 제외: 인증·접속 관련 내용]
</p>

반드시 SSH 접근만 허용된다! → 22번 포트 사용 금지!(누구나 22번인걸 아니까..) → ssh를 이용한 root 접근 차단!

---

10/27 09:30\~10:20

- 실습: Linux 사용자 보안 관리 → SSH 원격 접근 제어 구성: 정보보안감사사(CISA)

---

[과목 목차로 돌아가기](/library/linux/)
