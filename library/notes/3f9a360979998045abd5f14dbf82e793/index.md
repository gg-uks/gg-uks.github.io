---
layout: page
title: "Rocky Linux 설치와 VM 구성"
permalink: /library/notes/3f9a360979998045abd5f14dbf82e793/
render_with_liquid: false
toc: true
library_group: linux
library_order: 2
library_archive: false
library_empty: false
library_summary: "VM 자원 할당, 파티션, 네트워크 설정"
---

[← 기술 서재](/library/) · [과목 목차](/library/linux/)

VM 자원 할당, 파티션, 네트워크 설정.

## 핵심 정리

- 설치 과정은 VM 생성 → OS 설치 → 디스크 분할 → 네트워크 설정 순서로 읽는다.
- 설치 후 lsblk, df -h, ip addr, ip route로 확인한다.
- 데이터·백업용 마운트와 OS 영역을 구분한다.

## 세부 필기와 실습

1\.


2\.


영어로 설정후 next  
서버시간대  → NTP server  → 시간동기화 서버
 Asia / Seoul → GMT +09:00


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


시스템에 installation Destination 클릭후 커스텀 100기가 누른후 Done 누르면 아래처럼 나온다


스탠다드 파티션 으로 한다음 추가를 눌러 아까 정리한 파일 시스템 명이랑 순서대로 하면된다 


네트워크 설정클릭후


IPV4클릭후 메뉴얼 로 바꾼뒤
Adress 192.0.2.101  ip주소할당
netmask : 255.255.255.0   c클래스
GATEWAY : 192.0.2.2  외부로 통신하기위한 게이트웨이
도메인 서버는  8.8.8.8


---

[과목 목차로 돌아가기](/library/linux/)
