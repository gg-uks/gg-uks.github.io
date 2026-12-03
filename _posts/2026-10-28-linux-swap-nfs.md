---
title: "10. SWAP 파티션과 NFS 공유 스토리지"
date: 2026-10-28 00:00:00 +0900
categories: [Linux]
tags: [swap, nfs]
study_order: 100
---

## Swap 구성
메모리 압박 시 일부 페이지를 저장할 수 있는 보조 공간이다. RAM보다 느리고, 충분한 물리 메모리를 대체하지 않는다.

~~~bash
lsblk -f
free -h
swapon --show
# 새로 만든 빈 swap 전용 파티션에 한해 초기화
sudo mkswap /dev/sdc1
sudo swapon /dev/sdc1
sudo blkid /dev/sdc1
~~~

~~~fstab
UUID=REPLACE_WITH_SWAP_UUID none swap defaults 0 0
~~~

~~~bash
sudo findmnt --verify
sudo swapon -a
swapon --show
~~~

기존 파티션을 swap으로 초기화하면 데이터가 손실될 수 있다.

## NFS 공유
NFS는 서버의 디렉터리를 다른 Linux 서버에 네트워크 파일시스템으로 마운트하는 방식이다.

~~~text
NFS server /DATA → Network → Client /mnt/shared
~~~

서버에서 nfs-utils를 설치하고 /etc/exports에 허용할 클라이언트 또는 네트워크를 지정한다. 공개용 예시는 읽기 전용, root_squash 적용으로 작성했다.

~~~text
/DATA 10.10.0.0/24(ro,sync,root_squash)
~~~

~~~bash
sudo exportfs -rav
sudo systemctl enable --now nfs-server
showmount -e nfs-server
sudo mkdir -p /mnt/shared
sudo mount -t nfs nfs-server:/DATA /mnt/shared
findmnt /mnt/shared
~~~

NFSv4 설정과 방화벽 정책은 실제 환경에 맞게 확인한다. 원본 강의의 익명 root 매핑은 운영 환경에서 권장되지 않아 공개 예시에서 제외했다.

기록 출처: 10/28, 8장_파일시스템_정리.
