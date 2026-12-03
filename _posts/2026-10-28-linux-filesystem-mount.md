---
title: "09. 파일시스템, 파티션, 마운트와 fstab"
date: 2026-10-28 00:00:00 +0900
categories: [Linux]
tags: [ext4, xfs, storage]
study_order: 90
---

## 디스크에서 파일 사용까지

~~~text
Disk → Partition → Filesystem → Mount → /etc/fstab
~~~

| 개념 | 의미 |
|---|---|
| 블록 | 파일시스템의 데이터 관리 단위 |
| inode | 파일의 메타데이터 및 데이터 위치 정보 |
| 저널링 | 변경 기록을 활용해 장애 후 일관성 복구를 돕는 기능 |
| ext4 / XFS | Linux에서 사용하는 대표 파일시스템 |
| /proc / tmpfs | 가상 또는 메모리 기반 파일시스템 |

파일 이름은 디렉터리 엔트리에서 inode와 연결된다. ext4의 superblock, block group, bitmap, inode table 구조도 공부했다.

## 신규 디스크 실습
원본에는 별도 디스크를 파티션으로 분리하고 ext4를 생성해 마운트한 절차가 있다.

~~~bash
lsblk -f
sudo fdisk -l
# 새 빈 디스크임을 확인한 후에만 fdisk 및 mkfs 수행
sudo fdisk /dev/sdb
sudo mkfs.ext4 /dev/sdb1
sudo mkdir -p /mnt/hdd1
sudo mount /dev/sdb1 /mnt/hdd1
findmnt /mnt/hdd1
sudo blkid /dev/sdb1
~~~

포맷은 기존 데이터를 삭제하므로 장치 확인이 필수다. 실습용 장치 이름이며 그대로 복사해 운영 서버에 실행하지 않는다.

## 영구 마운트
fstab의 여섯 필드는 장치, 마운트포인트, 유형, 옵션, dump, fsck 순서다. 실제 UUID를 넣는다.

~~~fstab
UUID=REPLACE_WITH_UUID /mnt/hdd1 ext4 defaults 0 2
~~~

~~~bash
sudo findmnt --verify
sudo mount -a
df -hT
df -i
~~~

target is busy 오류는 현재 디렉터리나 프로세스가 파일을 열고 있을 때 생길 수 있다. fuser -vm 또는 lsof로 확인한다.

## 파일시스템 검사
ext4는 마운트 해제 후 e2fsck, XFS는 해당 파일시스템용 복구 도구를 사용한다. 읽기/쓰기 상태에서 복구 명령을 실행하지 않는다. badblocks의 쓰기 모드는 데이터 손실 위험이 있다.

기록 출처: 10/28, 8장_파일시스템_정리, 10/20 파일 관리.
