---
layout: page
title: "리눅스 설치 방법"
permalink: /library/linux-network/install/
toc: true
render_with_liquid: false
---

[← Linux & Network 목차](/library/linux-network/) · [기술 서재](/library/)

> Notion 원본 필기. LAB-IP는 실제 실습 주소를 가린 표기입니다. 인증정보 및 첨부 이미지 일부를 제외했습니다. 원문 실습 명령은 실행 전 환경을 확인하세요.

1\.



> [원본 첨부 이미지 — 공개 검토 전]



2\.



> [원본 첨부 이미지 — 공개 검토 전]







> [원본 첨부 이미지 — 공개 검토 전]







> [원본 첨부 이미지 — 공개 검토 전]







> [원본 첨부 이미지 — 공개 검토 전]







> [원본 첨부 이미지 — 공개 검토 전]







> [원본 첨부 이미지 — 공개 검토 전]







> [원본 첨부 이미지 — 공개 검토 전]



영어로 설정후 next    
서버시간대  → NTP server  → 시간동기화 서버  
 Asia / Seoul → GMT +09:00  






> [원본 첨부 이미지 — 공개 검토 전]





> [원본 첨부 이미지 — 공개 검토 전]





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



> [원본 첨부 이미지 — 공개 검토 전]



시스템에 installation Destination 클릭후 커스텀 100기가 누른후 Done 누르면 아래처럼 나온다



> [원본 첨부 이미지 — 공개 검토 전]




스탠다드 파티션 으로 한다음 추가를 눌러 아까 정리한 파일 시스템 명이랑 순서대로 하면된다 




> [원본 첨부 이미지 — 공개 검토 전]





> [원본 첨부 이미지 — 공개 검토 전]



네트워크 설정클릭후



> [원본 첨부 이미지 — 공개 검토 전]



IPV4클릭후 메뉴얼 로 바꾼뒤  
Adress LAB-IP-56-101  ip주소할당  
netmask : 255.255.255.0   c클래스  
GATEWAY : LAB-IP-56-2  외부로 통신하기위한 게이트웨이  
도메인 서버는  8.8.8.8





> [원본 첨부 이미지 — 공개 검토 전]





> [원본 첨부 이미지 — 공개 검토 전]
