---
layout: page
title: "패키지 관리 · RPM과 DNF"
permalink: /library/notes/406a3609799980bd82eef93d52006644/
render_with_liquid: false
toc: true
library_group: linux
library_order: 16
library_archive: false
library_empty: false
library_summary: "패키지 조회, 저장소, 의존성"
---

[← 기술 서재](/library/) · [과목 목차](/library/linux/)

패키지 조회, 저장소, 의존성.

## 핵심 정리

- RPM은 패키지 형식 및 관리 도구, DNF는 저장소와 의존성 관리에 활용한다.
- 설치 전 dnf search·info, 설치 후 rpm -q로 확인한다.
- 버전과 의존성은 서비스 호환성에 영향을 준다.

## 세부 필기와 실습

```javascript
online 자동 install ? RedHat(yum, dnf), Debian(apt)
 ㄴ패키지 저장소(Repository) -> Network 으로 접근 -> 해당패키지를 로컬에 download
   -> 설치
    ㄴ /etc/yum.repos.d 저장소 파일의 url
    
offline install?
ㄴ ISO file (CD)
ㄴ Local Repository
ㄴ 

Local Repo -> 폐쇄망
					 -> 
					 
					 
#RPM

1) 
rpm {옵션} 패키지명.rpm
1) 설치
			-Uvh  -> 설치안된 패키지 또는, 기존패키지 Update
			-ivh  ->  설치안된 패키지 설치 시 사용
			예) rpm -Uvh sysstat-12.7.6-4.el10.x86_64
			
2)  정보조회

			-qa -> 설치된패키지 조회
			예) rpm -qa | grep sysstat
			
			-ql -> 설치된 패키지 경로 조회
			
			-qi 설치된 패키지 정보 조회
			
3) 삭제
  -e 패키지 삭제
			  단, 의존성 문제 시 --nodeps 옵션추가
	 예) 패키지 삭제 
			 단 의존성 문제			
			 
			 
yum -u update -> update 가능한 패키지설치
주의사항) 기업에서 사용되는 서비스 패키지들은 대부분 버전 협의에 의해 사용됨
-> 고정(HOLD) yum -y install python3-dnf-plugin-versionlock


yum versionlock add httpd
yum versionlock list

yum versionlock delete httpd

			vi Rocky-Appstream.repo
			vi Rocky-BaseOS.repo
```

---

[과목 목차로 돌아가기](/library/linux/)
