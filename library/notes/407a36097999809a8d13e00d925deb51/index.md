---
layout: page
title: "10/28 파일시스템 및 SWAP"
permalink: /library/notes/407a36097999809a8d13e00d925deb51/
render_with_liquid: false
toc: true
library_group: linux
library_order: 17
library_archive: false
library_empty: false
---

[← 기술 서재](/library/) · [과목 목차](/library/linux/)

> Notion 원본 학습 필기. 공개용으로 접속 정보·개인정보를 가렸으며 첨부 이미지와 파일은 이전하지 않았습니다. 실습 당시 기록이므로 운영 환경에 적용하기 전에 검토가 필요합니다.

> 원본 이미지·첨부자료 위치 (파일 미이전)



```javascript
[root@server1 ~]# lsblk
NAME   MAJ:MIN RM  SIZE RO TYPE MOUNTPOINTS
sda      8:0    0  100G  0 disk
├─sda1   8:1    0    1M  0 part
├─sda2   8:2    0   60G  0 part /
├─sda3   8:3    0   20G  0 part /DATA
├─sda4   8:4    0   10G  0 part /BACKUP
└─sda5   8:5    0    8G  0 part [SWAP]
sdb      8:16   0   10G  0 disk
sr0     11:0    1  8.6G  0 rom

2.
[root@server1 ~]# fdisk -l
Disk /dev/sdb: 10 GiB, 10737418240 bytes, 20971520 sectors
Disk model: VBOX HARDDISK
Units: sectors of 1 * 512 = 512 bytes
Sector size (logical/physical): 512 bytes / 512 bytes
I/O size (minimum/optimal): 512 bytes / 512 bytes


Disk /dev/sda: 100 GiB, 107374182400 bytes, 209715200 sectors
Disk model: VBOX HARDDISK
Units: sectors of 1 * 512 = 512 bytes
Sector size (logical/physical): 512 bytes / 512 bytes
I/O size (minimum/optimal): 512 bytes / 512 bytes
Disklabel type: gpt
Disk identifier: F127CDC8-1F7E-4DCA-9801-DB10D8640559

Device         Start       End   Sectors Size Type
/dev/sda1       2048      4095      2048   1M BIOS boot
/dev/sda2       4096 125833215 125829120  60G Linux root (x86-64)
/dev/sda3  125833216 167776255  41943040  20G Linux filesystem
/dev/sda4  167776256 188747775  20971520  10G Linux filesystem
/dev/sda5  188747776 205524991  16777216   8G Linux swap
[root@server1 ~]#

3.  파티션 생성
[root@server1 ~]# fdisk /dev/sdb

4.
Command (m for help): n

5.
Partition number (1-4, default 1): 1

6.
Select (default p): p

7.
Partition number (1-4, default 1): 1
8.
엔터
9엔터

10.
First sector (2048-20971519, default 2048): w


[root@server1 ~]# fdisk -l
Disk /dev/sdb: 10 GiB, 10737418240 bytes, 20971520 sectors
Disk model: VBOX HARDDISK
Units: sectors of 1 * 512 = 512 bytes
Sector size (logical/physical): 512 bytes / 512 bytes
I/O size (minimum/optimal): 512 bytes / 512 bytes
Disklabel type: dos
Disk identifier: 0x9543a36c

Device     Boot Start      End  Sectors Size Id Type
/dev/sdb1        2048 20971519 20969472  10G 83 Linux


Disk /dev/sda: 100 GiB, 107374182400 bytes, 209715200 sectors
Disk model: VBOX HARDDISK
Units: sectors of 1 * 512 = 512 bytes
Sector size (logical/physical): 512 bytes / 512 bytes
I/O size (minimum/optimal): 512 bytes / 512 bytes
Disklabel type: gpt
Disk identifier: F127CDC8-1F7E-4DCA-9801-DB10D8640559

Device         Start       End   Sectors Size Type
/dev/sda1       2048      4095      2048   1M BIOS boot
/dev/sda2       4096 125833215 125829120  60G Linux root (x86-64)
/dev/sda3  125833216 167776255  41943040  20G Linux filesystem
/dev/sda4  167776256 188747775  20971520  10G Linux filesystem
/dev/sda5  188747776 205524991  16777216   8G Linux swap
[root@server1 ~]# ^C

--파티션을 ext4 형식으로 포맷--
[root@server1 ~]# mkfs.ext4 /dev/sdb1
mke2fs 1.47.1 (20-May-2024)
Creating filesystem with 2621184 4k blocks and 655360 inodes
Filesystem UUID: e40c36eb-f6db-48d0-b181-545b5f98c19a
Superblock backups stored on blocks:
        32768, 98304, 163840, 229376, 294912, 819200, 884736, 1605632

Allocating group tables: done
Writing inode tables: done
Creating journal (16384 blocks): done
Writing superblocks and filesystem accounting information: done

[root@server1 ~]# lsblk
NAME   MAJ:MIN RM  SIZE RO TYPE MOUNTPOINTS
sda      8:0    0  100G  0 disk
├─sda1   8:1    0    1M  0 part
├─sda2   8:2    0   60G  0 part /
├─sda3   8:3    0   20G  0 part /DATA
├─sda4   8:4    0   10G  0 part /BACKUP
└─sda5   8:5    0    8G  0 part [SWAP]
sdb      8:16   0   10G  0 disk
└─sdb1   8:17   0   10G  0 part
sr0     11:0    1  8.6G  0 rom

--파일시스템을 디렉터리에 연결--
[root@server1 ~]# mkdir /volume1
[root@server1 ~]# mount /dev/sdb1 /volume1
[root@server1 ~]# lsblk
NAME   MAJ:MIN RM  SIZE RO TYPE MOUNTPOINTS
sda      8:0    0  100G  0 disk
├─sda1   8:1    0    1M  0 part
├─sda2   8:2    0   60G  0 part /
├─sda3   8:3    0   20G  0 part /DATA
├─sda4   8:4    0   10G  0 part /BACKUP
└─sda5   8:5    0    8G  0 part [SWAP]
sdb      8:16   0   10G  0 disk
└─sdb1   8:17   0   10G  0 part /volume1
sr0     11:0    1  8.6G  0 rom

[root@server1 ~]# vi /etc/fstab
[root@server1 ~]# blkid
/dev/sda2: UUID="327caf77-1650-488d-a8f9-adade38d210b" BLOCK_SIZE="4096" TYPE="ext4" PARTUUID="d1e1f5e0-b629-4ff0-a736-63d89169efa8"
/dev/sdb1: UUID="e40c36eb-f6db-48d0-b181-545b5f98c19a" BLOCK_SIZE="4096" TYPE="ext4" PARTUUID="9543a36c-01"
/dev/sr0: BLOCK_SIZE="2048" UUID="2025-11-14-18-42-09-00" LABEL="Rocky-10-1-x86_64-dvd" TYPE="iso9660" PTTYPE="PMBR"
/dev/sda4: UUID="bc3cc852-a537-4251-ab9a-839ff6a64d72" BLOCK_SIZE="4096" TYPE="ext4" PARTUUID="c43d46a9-f878-4416-9762-8df93cf5296a"
/dev/sda5: UUID="e7df6c32-bc7d-4218-ae73-ad134a5a349a" TYPE="swap" PARTUUID="8d0d088c-ced9-42c3-b0fa-d48be50d113a"
/dev/sda3: UUID="41a36efb-eee2-44bc-abcb-8eba52082e1a" BLOCK_SIZE="512" TYPE="xfs" PARTUUID="5f588a0f-696e-4001-b8ac-ff127cd17a10"
/dev/sda1: PARTUUID="91c5700b-ce53-41f6-b5f6-93a3c79e1d9d"
[root@server1 ~]# vi /etc/fstab  
-> 해당되는 UUID         /volume1      ext4  defaults   0 0

```

```javascript
RAID 개념
  ㄴ0  스트라이핑 -> (펼친다) 분산 <> HotSpot(한곳에 집중)
  ㄴ1  미러 -> 이중화 
  ㄴ0+1,  1+0
  
  RAID 10 (1+0)
  ㄴ높은데이터 안정성과 빠른처리 속도
  RAID 10 (1+0)
  ㄴ
```


RAID10\_정리 (원본 하위 자료)


fstab = filesystem table

<p>
UUID=719312e7-33fa-4aec-8476-6a9fe8c9cbc0 /                       ext4    defaults        1 1 
</p>

| 칸 | 항목 | 값 | 의미 |
| --- | --- | --- | --- |
| 1 | 장치명 | <code>UUID=719312e7-33fa-4aec-8476-6a9fe8c9cbc0</code> | 마운트할 장치를 고유번호(UUID)로 지정. <code>/dev/sda1</code> 같은 이름은 부팅 때 바뀔 수 있어서 UUID를 쓰는 게 안전함 (<code>blkid</code>로 확인) |
| 2 | 마운트 포인트 | <code>/</code> | 연결할 디렉터리. <code>/</code>는 루트(최상위) 파일시스템 |
| 3 | 파일 시스템 종류 | <code>ext4</code> | 포맷 형식 (ext4, xfs, swap 등) |
| 4 | 옵션 | <code>defaults</code> | 기본 옵션 묶음: rw(읽기·쓰기), suid, dev, exec, auto(부팅 시 자동 마운트), nouser, async |
| 5 | dump | <code>1</code> | <code>dump</code> 백업 프로그램의 백업 대상 여부. 1 = 대상, 0 = 제외 (요즘은 거의 안 써서 보통 0) |
| 6 | 파일 점검 순서 (fsck) | <code>1</code> | 부팅 시 <code>fsck</code> 검사 순서. 0 = 검사 안 함, 1 = 가장 먼저(루트 <code>/</code>용), 2 = 그다음(나머지 파티션) |

| 장치명 | 마운트 포인트 | 종류 | 옵션 | dump | fsck |
| --- | --- | --- | --- | --- | --- |
| <code>/dev/md0</code> | <code>/mnt/raid</code> | <code>ext4</code> | <code>defaults</code> | <code>0</code> | <code>0</code> |

# NFS

### 왜 하는가: 여러 서버가 같은 폴더를 함께 쓰기 위해

회사에 서버가 3대(Server1\~3) 있고, 각 서버에서 만든 파일을 <b>모두가 똑같이 봐야</b> 하는 상황입니다. 예를 들어 웹서버 3대가 같은 업로드 이미지를 보여줘야 하는 경우입니다.

서버마다 파일을 따로 저장하면 Server1에 올린 파일이 Server2에는 없습니다. 그래서 <b>저장 전용 서버(S4-storage)를 하나 두고, 나머지 서버들은 네트워크로 그 폴더를 빌려 쓰는</b> 구조를 만듭니다. 이게 NFS(Network File System)입니다.

Server1 /mnt/nfs ─┐
Server2 /mnt/nfs ─┼── 네트워크 ──→ S4-storage /srv/nfs   (실제 파일은 여기에만 있음)
Server3 /mnt/nfs ─┘


# SWAP

OOM ⇒ Swap 공간이 모두 가득차서 더이상 새로운 프로세스에 메모리를 할당하거나 기존 프로세스를 유지할 수 없는 상태를 말한다  ⇒ OOM Killer 라는 매커니즘을 작동시킨다.


# Linux 디스크 관리 — SWAP 파티션 생성 및 설정

실습 환경: Rocky Linux 10.2 / VirtualBox / server1

## 1. SWAP이란?

SWAP은 물리 메모리(RAM)가 부족하거나 메모리 관리가 필요할 때 디스크 일부를 가상 메모리 공간으로 사용하는 기능이다.

RAM (물리 메모리)

프로세스가 사용하는 빠른 메모리

SWAP (디스크 공간)

일부 메모리 페이지를 임시로 보관

SWAP은 메모리 부족으로 인한 프로세스 종료 가능성을 줄이는 데 도움이 되지만, 디스크는 RAM보다 느리므로 SWAP 사용량이 많아지면 시스템 성능이 저하될 수 있다.

## 2. 현재 실습 환경 확인

실행한 명령어:

```txt
lsblk
```

주요 결과:

```txt
NAME    SIZE TYPE MOUNTPOINTS
sda     100G disk
├─sda2   60G part /
├─sda3   20G part /DATA
├─sda4   10G part /BACKUP
└─sda5    8G part [SWAP]

sdb      10G disk
└─sdb1   10G part /volume1

sdc       8G disk
```

| 디스크 | 크기 | 용도 |
| --- | --- | --- |
| <code>/dev/sda</code> | 100GB | 운영체제 및 기존 파티션 |
| <code>/dev/sda5</code> | 8GB | 기존 SWAP |
| <code>/dev/sdb1</code> | 10GB | 일반 저장공간 |
| <code>/dev/sdc</code> | 8GB | 새로 추가한 SWAP 실습 디스크 |

이번 목표는 <code>/dev/sdc</code> 전체를 하나의 SWAP 파티션으로 구성하는 것이야.

## 3. SWAP 파티션 생성 — fdisk

### ① 파티션 관리 도구 실행

```txt
# /dev/sdc 디스크의 파티션 편집
fdisk /dev/sdc
```

<code>fdisk</code>는 디스크 파티션을 생성·삭제하고 파티션 유형을 변경하는 도구다.

### ② 새로운 파티션 생성

```txt
Command (m for help): n

Partition type
   p   primary
   e   extended

Select (default p): p
Partition number (1-4, default 1): 1
First sector (2048-16777215, default 2048):
Last sector (2048-16777215, default 16777215):
```

각 항목의 의미는 다음과 같아.

| 입력값 | 의미 |
| --- | --- |
| <code>n</code> | 새로운 파티션 생성 |
| <code>p</code> | Primary(주 파티션) 선택 |
| <code>1</code> | 첫 번째 파티션 번호 |
| First sector → Enter | 시작 위치 기본값 |
| Last sector → Enter | 남은 공간 전체 사용 |

결과:

```txt
Created a new partition 1 of type 'Linux'
and of size 8 GiB.
```

여기까지는 일반 Linux 파티션을 생성한 상태야.

### ③ 파티션 유형 변경

```txt
Command (m for help): t
Selected partition 1

Hex code or alias (type L to list all): 82

Changed type of partition 'Linux'
to 'Linux swap / Solaris'.
```

여기서 중요한 명령어는 <code>t</code>와 <code>82</code>야.

- <code>t</code>: 파티션 유형 변경
- <code>82</code>: MBR 파티션 테이블에서 Linux SWAP을 나타내는 유형 코드

참고로 네가 처음에 <code>82</code>를 바로 입력했을 때 오류가 발생한 이유는 <code>82</code>가 fdisk의 독립 명령어가 아니기 때문이야. 먼저 <code>t</code>를 입력한 뒤 유형 코드 <code>82</code>를 지정해야 해.

### ④ 파티션 확인 및 저장

```txt
Command (m for help): p
```

결과:

```txt
Device      Start       End     Size Id Type
/dev/sdc1    2048  16777215      8G 82 Linux swap / Solaris
```

이후:

```txt
Command (m for help): w
```

<code>w</code>를 입력하면 파티션 테이블 변경 내용을 디스크에 저장해.

참고: 위 과정은 MBR(DOS) 파티션 테이블 기준이야. GPT 디스크에서는 SWAP 파티션 유형 지정 방식이 다르다.

## 4. SWAP 공간 초기화 — mkswap

여기부터는 네가 올린 로그 이후에 추가로 진행해야 하는 작업이야.

파티션 유형을 SWAP으로 변경했다고 해서 바로 SWAP 공간으로 사용할 수 있는 건 아니야.

먼저 SWAP 영역을 초기화해야 해.

```txt
# SWAP 영역 초기화
mkswap /dev/sdc1
```

<code>mkswap</code>은 해당 파티션에 SWAP 시그니처와 메타데이터를 생성한다.

주의: 대상 파티션의 기존 데이터가 손상될 수 있으니 <code>/dev/sdc1</code>이 맞는지 반드시 확인해야 한다.

## 5. SWAP 활성화 — swapon

```txt
# 생성한 SWAP 활성화
swapon /dev/sdc1

# 현재 SWAP 공간 확인
swapon --show

# 시스템 메모리 및 SWAP 사용량 확인
free -h
```

기존에 <code>/dev/sda5</code> 8GB SWAP이 활성화된 상태라면 새 8GB SWAP까지 합쳐서 총 약 16GB의 SWAP 공간이 표시될 수 있어.

### 명령어 차이

| 명령어 | 역할 |
| --- | --- |
| <code>fdisk</code> | 파티션 생성 및 유형 지정 |
| <code>mkswap</code> | SWAP 공간 초기화 |
| <code>swapon</code> | SWAP 활성화 |
| <code>swapoff</code> | SWAP 비활성화 |
| <code>swapon --show</code> | 활성화된 SWAP 목록 확인 |
| <code>free -h</code> | RAM과 SWAP 사용량 확인 |

## 6. 재부팅 후에도 SWAP 자동 활성화하기

<code>swapon /dev/sdc1</code>만 실행하면 재부팅 후 자동 활성화가 보장되지 않아.

그래서 <code>/etc/fstab</code>에 등록하는 거야.

### ① UUID 확인

```txt
blkid /dev/sdc1
```

출력 예시:

```txt
/dev/sdc1: UUID="xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx" TYPE="swap"
```

### ② fstab 설정

```txt
vi /etc/fstab
```

아래 형식으로 추가해.

```txt
# SWAP 자동 활성화
UUID=실제-SWAP-UUID none swap defaults 0 0
```

UUID는 <code>blkid /dev/sdc1</code>에서 확인한 실제 값으로 바꿔야 해.

| 항목 | 의미 |
| --- | --- |
| UUID | SWAP 파티션 고유 식별자 |
| <code>none</code> | 일반 디렉터리에 마운트하지 않음 |
| <code>swap</code> | SWAP 영역 지정 |
| <code>defaults</code> | 기본 옵션 |
| <code>0 0</code> | dump 및 fsck 검사 대상 제외 |

### ③ 설정 검증

```txt
# fstab 설정 검증
findmnt --verify --verbose

# fstab에 등록된 SWAP 활성화
swapon -a

# 활성화 상태 확인
swapon --show
```

## 7. SWAP 전체 실습 명령어 모음

아래 코드는 노션에 별도로 저장해 두면 복습할 때 편해.

```txt

# ==========================================
# Linux SWAP 디스크 구성
# 서버: server1
# 대상 디스크: /dev/sdc (8GB)
# ==========================================

# 1. 디스크 및 기존 SWAP 확인
lsblk
swapon --show

# 2. 새 디스크 파티션 생성 (대화형)
fdisk /dev/sdc

# fdisk 내부에서 입력할 순서
# n     : 새로운 파티션 생성
# p     : Primary 파티션 선택
# 1     : 파티션 번호 지정
# Enter : 시작 섹터 기본값
# Enter : 종료 섹터 기본값
# t     : 파티션 유형 변경
# 82    : Linux SWAP 유형
# p     : 파티션 구성 확인
# w     : 변경 내용 저장

# 3. 파티션 생성 결과 확인
lsblk /dev/sdc

# 4. SWAP 공간 초기화
mkswap /dev/sdc1

# 5. SWAP 활성화
swapon /dev/sdc1

# 6. SWAP 상태 확인
swapon --show
free -h

# 7. SWAP UUID 확인
blkid /dev/sdc1

# 8. 부팅 시 자동 활성화 설정
vi /etc/fstab

# fstab에 UUID=... none swap defaults 0 0 등록

# 9. fstab 검증
findmnt --verify --verbose
swapon -a

# 10. 최종 확인
swapon --show
```

## 8. 일반 파일시스템과 SWAP의 차이

| 구분 | 일반 파일시스템 | SWAP |
| --- | --- | --- |
| 초기화 | <code>mkfs.ext4</code> | <code>mkswap</code> |
| 활성화 | <code>mount</code> | <code>swapon</code> |
| 해제 | <code>umount</code> | <code>swapoff</code> |
| 용도 | 사용자 파일 저장 | 메모리 페이지 저장 |
| 마운트 경로 | <code>/DATA</code>, <code>/mnt/raid</code> 등 | 없음 |
| fstab 유형 | <code>ext4</code> | <code>swap</code> |

핵심은 SWAP은 일반적인 파일 저장 공간이 아니기 때문에 <code>mkfs.ext4</code>나 <code>mount</code>를 사용하지 않는다는 점이야.

## 9. 최종 요약

물리 디스크 <code>/dev/sdc</code> 준비

fdisk → <code>/dev/sdc1</code> 생성 (유형 82)

mkswap → SWAP 공간 초기화

swapon → SWAP 활성화

/etc/fstab → 재부팅 후 자동 활성화

현재 네 실습 진행 상태: <code>/dev/sdc1</code>을 8GB Linux SWAP 유형으로 만드는 데까지 성공했어.

이제 다음 세 명령어를 실행하면 실제 SWAP으로 사용할 수 있어.

```txt
mkswap /dev/sdc1
swapon /dev/sdc1
swapon --show
```

그리고 <code>/etc/fstab</code>까지 등록하면 재부팅 후에도 자동으로 활성화할 수 있어.


```javascript

# ========================================
# Linux SWAP 파일 생성 실습
# 기존 디스크를 활용하여 4GiB SWAP 확장
# ========================================

# 1. 기존 SWAP 확인
swapon --show
free -h

# 2. 4GiB 크기의 SWAP 파일 생성
# if = 입력 데이터
# of = 출력 파일
# bs = 블록 크기
# count = 블록 개수
dd if=/dev/zero of=/swapfile bs=1G count=4

# 3. 파일 권한 설정
# 소유자만 읽기/쓰기 가능
chmod 600 /swapfile

# 4. SWAP 파일 초기화
# SWAP 헤더 및 메타데이터 생성
mkswap /swapfile

# 5. SWAP 활성화
swapon /swapfile

# 6. SWAP 상태 확인
swapon --show
free -mt

# 7. 재부팅 후 자동 활성화 설정
vi /etc/fstab

# 아래 내용 추가
# /swapfile none swap defaults 0 0

# 8. 설정 검증
findmnt --verify --verbose
swapon -a

```


8장\_파일시스템\_정리 (원본 하위 자료)

---

[과목 목차로 돌아가기](/library/linux/)
