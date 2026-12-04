---
layout: page
title: "Rocky Linux 설치"
permalink: /library/notes/3f9a360979998045abd5f14dbf82e793/
render_with_liquid: false
toc: true
library_group: linux
library_order: 2
library_archive: false
library_empty: false
---

[← 기술 서재](/library/) · [과목 목차](/library/linux/)

> Notion 원본 학습 필기. 공개용으로 접속 정보·개인정보를 가렸으며 첨부 이미지와 파일은 이전하지 않았습니다. 실습 당시 기록이므로 운영 환경에 적용하기 전에 검토가 필요합니다.

1\.



> 원본 이미지·첨부자료 위치 (파일 미이전)



2\.



> 원본 이미지·첨부자료 위치 (파일 미이전)


> 원본 이미지·첨부자료 위치 (파일 미이전)


> 원본 이미지·첨부자료 위치 (파일 미이전)


> 원본 이미지·첨부자료 위치 (파일 미이전)


> 원본 이미지·첨부자료 위치 (파일 미이전)


> 원본 이미지·첨부자료 위치 (파일 미이전)


> 원본 이미지·첨부자료 위치 (파일 미이전)



영어로 설정후 next  
서버시간대  → NTP server  → 시간동기화 서버
 Asia / Seoul → GMT +09:00


> 원본 이미지·첨부자료 위치 (파일 미이전)


> 원본 이미지·첨부자료 위치 (파일 미이전)


Disk 구조 → 100GB \* Disk \* 1 →  /dev/sda1
/dev Device 영역
sd SCSI Device
a Disk# → a=1, b=2, c=3

1  Patition# 

/    rootFS (Linux OS)   - 60GB       파일시스템ext4
swap  가상메모리 (물리메모리\*2 설정한 메모리가 4기가니까 그 두배에 8기가)  - 8Gi  파일시스템 —swap
/DATA 데이터 영역       — 20Gi   파일시스템—xfs
/BACKUP 백업영역    — 10Gi ext4
biosboot — 1mb



> 원본 이미지·첨부자료 위치 (파일 미이전)



시스템에 installation Destination 클릭후 커스텀 100기가 누른후 Done 누르면 아래처럼 나온다



> 원본 이미지·첨부자료 위치 (파일 미이전)



<p>
스탠다드 파티션 으로 한다음 추가를 눌러 아까 정리한 파일 시스템 명이랑 순서대로 하면된다 
</p>



> 원본 이미지·첨부자료 위치 (파일 미이전)


> 원본 이미지·첨부자료 위치 (파일 미이전)



네트워크 설정클릭후



> 원본 이미지·첨부자료 위치 (파일 미이전)



IPV4클릭후 메뉴얼 로 바꾼뒤
Adress 192.0.2.101  ip주소할당
netmask : 255.255.255.0   c클래스
GATEWAY : 192.0.2.2  외부로 통신하기위한 게이트웨이
도메인 서버는  8.8.8.8


> 원본 이미지·첨부자료 위치 (파일 미이전)


> 원본 이미지·첨부자료 위치 (파일 미이전)

---

[과목 목차로 돌아가기](/library/linux/)
