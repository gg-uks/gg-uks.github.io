---
layout: page
title: "8장 파일시스템"
permalink: /library/notes/6c7a36097999828fa9e1015ff6e138d0/
render_with_liquid: false
toc: true
library_group: linux
library_order: 19
library_archive: false
library_empty: false
---

[← 기술 서재](/library/) · [과목 목차](/library/linux/)

> Notion 원본 학습 필기. 공개용으로 접속 정보·개인정보를 가렸으며 첨부 이미지와 파일은 이전하지 않았습니다. 실습 당시 기록이므로 운영 환경에 적용하기 전에 검토가 필요합니다.

# 8장 파일 시스템(FS) 관리 — 쉽게 정리


이 장의 큰 흐름은 딱 하나입니다.
<b>“새 디스크를 사서 꽂으면, 어떻게 해야 리눅스에서 폴더처럼 쓸 수 있나?”</b>

```txt
디스크 장착 → 파티션 나누기(fdisk) → 포맷(mkfs) → 연결(mount) → 자동 연결 등록(/etc/fstab) → 관리(df, du, fsck)
```

앞의 개념(파일 시스템 종류, ext4 구조, inode)은 “포맷하면 디스크 안에 뭐가 생기는지”를 설명하는 부분입니다.


---

## 0. 먼저 비유로 이해하기: 디스크 = 빈 창고

| 실제 | 비유 |
| --- | --- |
| 디스크 | 아무것도 없는 빈 창고 |
| 파티션 (fdisk) | 창고를 칸막이로 나누기 (A구역, B구역) |
| 파일 시스템 (mkfs, 포맷) | 각 구역에 <b>선반을 설치하고 번호표·관리대장을 만드는 것</b> |
| 마운트 (mount) | 그 구역으로 들어가는 <b>문을 집(디렉터리)에 연결</b>하는 것 |
| /etc/fstab | “집에 올 때마다 이 문들을 자동으로 연결해라”라는 <b>메모</b> |

포맷을 안 하면 선반이 없어서 물건(파일)을 둘 수 없고, 마운트를 안 하면 문이 없어서 들어갈 수 없습니다.

---

## 1. 파일 시스템이란?

<b>파일과 디렉터리를 디스크에 어떤 규칙으로 저장하고 찾을지 정한 “정리 방식”</b> 입니다. 정리 방식이 다르면 이름도 다릅니다 (ext4, xfs, ntfs …).

### 1-1. 리눅스 고유 파일 시스템 (ext 계열)

| 이름 | 발표 | 특징 | 한 줄 요약 |
| --- | --- | --- | --- |
| ext (ext1) | 1992 | 최대 2GB, 문제 많음 | 지금은 안 씀 |
| ext2 | 1993 | 최대 32TB, 오랫동안 표준 | 저널링 없음 |
| ext3 | 2001 | ext2 + <b>저널링</b> | 갑자기 꺼져도 복구가 빠름 |
| ext4 | 2008 | 1EB 볼륨, 16TB 파일 지원, ext2/3 호환 | 현재 많이 쓰는 기본형 |


💡 <b>저널링(journaling)이란?</b>
파일을 쓰기 전에 “지금부터 이런 작업을 할 거야”라고 <b>일기장(저널)에 먼저 적어두는 것</b>입니다.
쓰는 도중 전원이 나가도, 재부팅 때 일기장만 보고 “어디까지 했는지” 알 수 있어서 디스크 전체를 뒤질 필요가 없습니다.

참고: 실습 OS인 Rocky Linux 9의 기본 파일 시스템은 <b>xfs</b>입니다 (역시 저널링 지원). 교재는 ext4 위주로 설명합니다.


### 1-2. 다른 OS·장치용 파일 시스템

| 이름 | 용도 |
| --- | --- |
| msdos, vfat | 옛 DOS, 윈도우 95/98 (USB 메모리에서 자주 봄) |
| ntfs | 현재 윈도우 |
| iso9660 | CD/DVD (읽기 전용) |
| nfs | <b>네트워크로 다른 서버 디스크를 연결</b> (8장 마지막 실습) |
| hfs | 맥 |
| ufs, sysv | 유닉스 |

### 1-3. 가상 파일 시스템 (디스크에 없는 것들)

실제 디스크가 아니라 <b>메모리나 커널 정보를 파일처럼 보여주는</b> 특수한 파일 시스템입니다.

| 이름 | 위치 | 설명 |
| --- | --- | --- |
| proc | /proc | 커널·프로세스의 현재 상태를 파일로 보여줌 (예: <code>/proc/mdstat</code>) |
| tmpfs | /tmp, /dev/shm, /run | 메모리에 저장 → 빠르지만 <b>재부팅하면 사라짐</b> |
| swap | — | 메모리가 부족할 때 디스크를 메모리 대신 쓰는 공간 |
| ramfs | — | 램디스크 |
| rootfs | / | 부팅 초기 루트 파일 시스템 |

```bash
# 현재 커널이 지원하는 파일 시스템 목록 보기
cat /proc/filesystems
# nodev   proc      ← nodev = 실제 디스크와 연결 안 됨 = 가상 파일 시스템
# nodev   tmpfs
#         ext4      ← 앞에 nodev 없음 = 디스크에 만드는 진짜 파일 시스템
#         xfs
```

---

## 2. 파일 시스템의 구조 (포맷하면 디스크 안에 생기는 것)

### 2-1. 리눅스 파일 시스템의 3가지 기본 원칙

1. <b>파일은 inode(번호)로 관리된다</b> → 리눅스는 파일을 이름이 아니라 번호로 기억함
2. <b>디렉터리는 “파일 이름 ↔︎ inode 번호” 목록을 적어둔 파일일 뿐이다</b>
3. <b>장치도 파일이다</b> → <code>/dev/sdb</code> 같은 특수 파일로 디스크에 접근

### 2-2. 블록과 블록 그룹

- 디스크를 <b>블록</b>이라는 작은 칸(보통 4KB)으로 나눠서 씀
- 블록이 너무 많으니 여러 개씩 묶어 <b>블록 그룹</b>으로 관리

```txt
디스크 전체
┌──────────────┬──────────────┬──────────────┬──────────────┐
│ 블록 그룹 0   │ 블록 그룹 1   │ 블록 그룹 2   │ 블록 그룹 3   │ ...
└──────────────┴──────────────┴──────────────┴──────────────┘
```

### 2-3. 블록 그룹 안에는 뭐가 있나? (도서관 비유)

```txt
블록 그룹 0
┌────────┬────────┬────────┬────────┬────────┬────────┬────────┬────────────┐
│그룹0   │슈퍼블록│그룹    │GDT     │데이터  │inode   │inode   │ 데이터 블록 │
│패딩    │        │디스크  │예약    │블록    │비트맵  │테이블  │            │
│(1KB)   │        │립터    │블록    │비트맵  │        │        │            │
└────────┴────────┴────────┴────────┴────────┴────────┴────────┴────────────┘
```

| 구성 요소 | 하는 일 | 도서관 비유 |
| --- | --- | --- |
| 그룹 0 패딩 | 맨 앞 1,024바이트. 부트 섹터 등 특수 용도 | 건물 현관 |
| <b>슈퍼블록</b> | 파일 시스템 전체 정보: 총 inode 수, 총 블록 수, 빈 블록 수, 블록 크기, 마운트 시간 등 | <b>도서관 전체 안내판</b> (“책장 몇 개, 빈자리 몇 개”) |
| 그룹 디스크립터 | 각 블록 그룹의 비트맵·inode 테이블 위치, 빈 공간 수 | 층별 안내판 |
| GDT 예약 블록 | 나중에 파일 시스템을 키울 때 쓸 여유 공간 | 증축용 예비 공간 |
| 데이터 블록 비트맵 | 데이터 블록마다 사용 중(1)/비어 있음(0) 표시 | <b>책장 빈자리 표시판</b> |
| inode 비트맵 | inode마다 사용 중/빈 것 표시 | <b>도서 카드 빈칸 표시판</b> |
| <b>inode 테이블</b> | 파일 정보(inode)들이 모여 있는 곳 | <b>도서 카드 보관함</b> |
| <b>데이터 블록</b> | 파일의 실제 내용 | <b>책장(실제 책)</b> |


⚠️ <b>슈퍼블록이 왜 중요한가?</b>
안내판이 망가지면 도서관 전체를 못 씁니다. 그래서 슈퍼블록은 <b>다른 블록 그룹에도 복사본</b>이 저장됩니다.

- 블록 그룹 0: 원본 슈퍼블록
- 블록 그룹 a: 슈퍼블록 <b>복사본</b> 있음
- 블록 그룹 b: 복사본 없음, 바로 비트맵부터 시작

원본이 깨지면 <code>fsck -b 복사본위치</code>로 복사본을 써서 복구합니다.
복사본 위치는 <code>mkfs</code> 실행 결과의 <code>Superblock backups stored on blocks: 32768, 98304 ...</code>에 나옵니다.


### 2-4. inode = 파일의 신분증

inode에는 <b>파일 이름을 뺀 모든 정보</b>가 들어 있습니다.

```txt
inode 번호 1234
├─ 파일 종류 (일반 파일? 디렉터리? 링크?)
├─ 접근 권한 (rwxr-xr-x)
├─ 파일 크기
├─ 소유자 / 소유 그룹
├─ 접근 시간 / 수정 시간
├─ 링크 수 (이 inode를 가리키는 이름이 몇 개인지)
└─ 데이터 블록 주소들 ──→ 실제 내용이 있는 곳
     ├─ 직접 블록        : 블록 주소를 바로 적음 (작은 파일)
     ├─ 간접 블록        : "주소 목록이 있는 블록"의 주소 (큰 파일)
     └─ 이중 간접 블록    : 주소 목록의 목록 (아주 큰 파일)
```

> 💡 직접/간접 블록은 <b>주소록</b>으로 생각하면 쉽습니다.
작은 파일은 inode에 주소를 바로 적고, 큰 파일은 “주소록이 있는 곳”의 주소를 적고, 더 큰 파일은 “주소록들의 목록”의 주소를 적습니다.
(ext4는 실제로는 이 방식 대신 “몇 번부터 몇 개 연속”으로 적는 <b>extent</b> 방식을 주로 씁니다.)

<b>파일을 열 때 실제로 일어나는 일</b> (<code>cat /home/user1/a.txt</code>)

```txt
1) 디렉터리 /home/user1 안의 목록에서 "a.txt → inode 1234" 확인
2) inode 테이블에서 1234번 inode를 찾아 권한 확인
3) inode에 적힌 데이터 블록 주소로 가서 실제 내용을 읽음
```

```bash
# inode 번호 직접 확인하기
ls -i /etc/hosts        # 앞에 나오는 숫자가 inode 번호
stat /etc/hosts         # inode, 크기, 권한, 시간, 링크 수 등 inode 정보 전체
df -i                   # 파일 시스템별 inode 사용량 (inode가 다 차면 공간이 남아도 파일 생성 불가!)
```

> 3장의 <b>하드 링크</b>가 바로 이 원리입니다. 하드 링크 = 같은 inode 번호에 이름을 하나 더 붙이는 것.
그래서 원본 이름을 지워도 다른 이름이 남아 있으면 내용이 살아 있습니다 (링크 수가 0이 되어야 삭제됨).

### 2-5. 파일 시스템과 디렉터리 계층 구조

- 리눅스는 모든 것이 <code>/</code> 하나에서 시작하는 <b>나무 구조</b>
- 디스크(파일 시스템)는 이 나무의 <b>어느 가지에 붙여야(마운트)</b> 사용 가능

```txt
한 파일 시스템으로 구성            여러 파일 시스템으로 구성 (실무 권장)
/  ← 디스크 1개 전체               /        ← sda1
├── home                          ├── home  ← sdb1 (별도 디스크)
├── var                           ├── var   ← sda2
└── tmp                           └── tmp
```

여러 개로 나누면 <b>한 파일 시스템이 꽉 차거나 망가져도 다른 곳은 안전</b>합니다.
(예: 로그가 폭주해서 /var가 가득 차도 / 는 멀쩡함)

---

## 3. 마운트 (문 연결하기)

- <b>마운트</b>: 파일 시스템을 디렉터리에 연결하는 것
- <b>마운트 포인트</b>: 연결되는 디렉터리 (문이 달리는 자리)

### 3-1. mount / umount 명령

```bash
# 형식: mount [옵션] 장치명 마운트포인트
# 옵션
#   -t 종류   : 파일 시스템 종류 지정 (보통 자동 인식이라 생략 가능)
#   -o 옵션   : 마운트 옵션 지정 (ro, rw, noexec, remount 등)
#   -r        : 읽기 전용 (-o ro 와 같음)

mount                                   # 인자 없이 → 현재 마운트된 목록 출력
mount /dev/sdb1 /mnt/hdd1               # sdb1을 /mnt/hdd1에 연결
mount -t iso9660 /dev/cdrom /mnt/cdrom  # CD를 종류 지정해서 연결

umount /dev/sdb1     # 장치명으로 해제
umount /mnt/hdd1     # 마운트포인트로 해제 (둘 다 가능)
```

<code>mount</code> 출력 한 줄 읽는 법:

```txt
/dev/sdb1 on /mnt/hdd1 type ext4 (rw,relatime,seclabel)
└ 장치      └ 마운트포인트  └ 종류   └ 옵션 (rw = 읽기쓰기)
```

### 3-2. “target is busy” 오류

```bash
[root@server1 mnt]# umount /mnt
umount: /mnt: target is busy.    # ← 누군가 그 안을 쓰고 있어서 못 뺌
                                 #   (여기서는 내가 /mnt 안에 서 있는 게 원인)
[root@server1 mnt]# cd /         # 밖으로 나온 뒤
[root@server1 /]# umount /mnt    # 다시 하면 정상 해제

# 누가 쓰고 있는지 모를 때
fuser -v /mnt     # 그 디렉터리를 쓰는 프로세스 확인
lsof /mnt         # 열려 있는 파일 확인
```

> USB를 그냥 뽑으면 아직 디스크에 다 안 써진 데이터가 날아갈 수 있습니다. <b>항상 umount 후 제거.</b>

### 3-3. /etc/fstab — 부팅할 때 자동 마운트

<code>mount</code> 명령은 <b>재부팅하면 사라집니다.</b> 계속 연결되게 하려면 <code>/etc/fstab</code>에 적어야 합니다.

```bash
# 장치명                                     마운트포인트  종류  옵션              dump fsck
UUID=c1fa70e2-66ce-4945-9baf-a5671e216859    /            ext4  defaults          1    1
UUID=460de3c6-5cbc-4f30-8d91-f13d0fd4c89f    /boot        ext4  defaults          1    2
/dev/mapper/KDN-swap                         swap         swap  defaults          0    0
/dev/sdb1                                    /BACKUP      ext4  defaults,noexec   1    2
```

| 칸 | 이름 | 설명 |
| --- | --- | --- |
| 1 | 장치명 | <code>/dev/sdb1</code> 또는 <code>UUID=...</code> (UUID 권장) |
| 2 | 마운트 포인트 | 연결할 디렉터리. swap은 <code>swap</code> |
| 3 | 파일 시스템 종류 | ext4, xfs, swap, nfs … |
| 4 | 옵션 | <code>defaults</code> = rw, suid, dev, exec, auto, nouser, async 묶음 |
| 5 | dump | 0 = 백업 안 함, 1 = 백업 대상 (요즘은 거의 0) |
| 6 | fsck 순서 | 0 = 검사 안 함, <b>1 = 루트(/)</b>, <b>2 = 나머지</b> |

<b>자주 쓰는 옵션</b>

| 옵션 | 의미 |
| --- | --- |
| <code>defaults</code> | 기본값 묶음 |
| <code>ro</code> / <code>rw</code> | 읽기 전용 / 읽기·쓰기 |
| <code>noexec</code> | 이 안의 프로그램은 실행 금지 (보안: 백업·업로드 폴더에 많이 씀) |
| <code>nofail</code> | 장치가 없어도 부팅은 계속 진행 |

```bash
# 장치의 UUID 확인
blkid
# /dev/sdb1: UUID="c1fa70e2-..." TYPE="ext4"

# fstab 옵션을 바꾼 뒤, 언마운트 없이 새 옵션으로 다시 연결
mount /BACKUP -o remount

# ★ fstab 수정 후 반드시 실행: 적힌 걸 전부 마운트해 봄 → 오류 있으면 지금 알 수 있음
mount -a
```


💡 <b>왜 UUID를 쓰나?</b><code>/dev/sdb</code> 같은 이름은 디스크를 꽂는 순서에 따라 바뀔 수 있습니다(오늘 sdb가 내일 sdc).
UUID는 포맷할 때 만들어지는 <b>128비트 고유번호</b>라서 절대 안 바뀝니다. <code>/dev/disk/by-uuid/</code>에서도 확인 가능.

⚠️ fstab에 오타가 있으면 <b>부팅이 멈춥니다.</b> 수정 후 꼭 <code>mount -a</code>로 확인하세요.


---

## 4. 실습: 새 디스크 추가하기 (전체 흐름)

```txt
① 새 디스크 장착 → ② 파티션 나누기 → ③ 포맷(파일 시스템 생성) → ④ 마운트
     (VirtualBox)         (fdisk)              (mkfs)                   (mount)
```

### ① 디스크 장착 & 확인

VirtualBox 설정에서 1GB 디스크를 추가한 뒤:

```bash
lsblk        # 새 디스크(sdb, sdc …)가 보이는지 트리로 확인
fdisk -l     # 모든 디스크와 파티션 상세 정보
# Disk /dev/sdb: 1073 MB ...   ← 새 디스크, 아직 파티션 없음
```

### ② 파티션 나누기 — fdisk

fdisk는 <b>대화형</b> 프로그램입니다. 한 글자 명령을 입력하면서 진행합니다.

| 키 | 기능 | 키 | 기능 |
| --- | --- | --- | --- |
| <b>n</b> | 새 파티션 만들기 | <b>p</b> | 파티션 목록 보기 |
| <b>d</b> | 파티션 삭제 | <b>t</b> | 파티션 종류(ID) 변경 |
| <b>w</b> | <b>저장하고 종료</b> | <b>q</b> | 저장 안 하고 종료 |
| m | 도움말 | l | 파티션 종류 목록 |

```bash
fdisk /dev/sdb                      # 작업할 디스크 지정 (sdb1 아님! 디스크 전체)

Command (m for help): n             # 새 파티션
Select (default p): p               # p = primary(주 파티션, 최대 4개) / e = extended(확장)
Partition number (1-4, default 1): 1
First sector (default 2048): [Enter]          # 시작 위치: 기본값
Last sector, +sectors or +size{K,M,G}: +500M  # 크기: 500MB

Command (m for help): n             # 두 번째 파티션도 같은 방법으로
Select (default p): p
Partition number (2-4, default 2): 2
First sector: [Enter]
Last sector: +500M

Command (m for help): p             # 확인
# /dev/sdb1   2048  1026047  512000  83 Linux    ← 83 = 일반 리눅스 파티션
# /dev/sdb2   1026048 2050047 512000 83 Linux

Command (m for help): w             # ★ 여기서 실제로 디스크에 기록됨 (그 전엔 메모리에만 있음)
```

> 💡 w를 누르기 전까지는 아무것도 바뀌지 않습니다. 실수했으면 <b>q</b>로 그냥 나가면 됩니다.
결과: <code>/dev/sdb</code> 디스크 안에 <code>/dev/sdb1</code>, <code>/dev/sdb2</code> 두 칸이 생김

### ③ 포맷 — mkfs / mke2fs

파티션은 칸막이만 친 상태입니다. <b>포맷</b>해야 선반(블록·inode·슈퍼블록)이 생깁니다.

```bash
# mkfs [옵션] 장치명
mkfs /dev/sdb1                # 종류 미지정 → 기본값 ext2
mkfs -t ext4 /dev/sdb1        # ext4로
mkfs.ext4 /dev/sdb1           # 위와 똑같음 (더 많이 씀)
mkfs.xfs /dev/sdb1            # xfs로 (Rocky 기본)

# mke2fs: ext2/3/4 전용, 세부 옵션이 많음
mke2fs -t ext4 -b 4096 /dev/sdc2
#   -t ext4   : 종류
#   -b 4096   : 블록 크기 4KB
#   -c        : 배드 블록 검사하며 포맷
#   -i 바이트 : 몇 바이트마다 inode 하나 만들지 (작게 → inode 많아짐 → 작은 파일 많을 때 유리)
#   -m 퍼센트 : root 전용 예약 공간 (기본 5%)
```

<b>포맷 결과 읽는 법</b> (2장 구조가 여기서 실제로 나옴)

```txt
Block size=4096                     ← 블록 크기 4KB
128000 inodes, 128000 blocks        ← 만들 수 있는 파일 최대 128,000개 / 블록 128,000개
6400 blocks (5.00%) reserved for the super user
                                    ← 5%는 root 전용 (디스크가 꽉 차도 root는 복구 작업 가능하도록)
4 block groups                      ← 블록 그룹 4개
32768 blocks per group              ← 그룹당 블록 수
Superblock backups stored on blocks: 32768, 98304
                                    ← 슈퍼블록 복사본 위치 (복구할 때 필요!)
Creating journal (4096 blocks): done
                                    ← 저널 생성 (ext3/ext4만. ext2는 이 줄이 없음)
```

> ⚠️ 포맷하면 그 파티션의 기존 데이터는 <b>전부 사라집니다.</b> 장치명을 꼭 두 번 확인하세요.

### ④ 마운트 & 사용

```bash
mkdir /mnt/hdd1 /mnt/hdd2           # 마운트 포인트(빈 디렉터리) 만들기
mount /dev/sdb1 /mnt/hdd1           # 연결
mount -t ext3 /dev/sdb2 /mnt/hdd2   # 종류 지정해서 연결
mount | grep hdd                    # 확인

cp /etc/hosts /mnt/hdd1             # 파일 복사 → 실제로는 sdb1에 저장됨
ls /mnt/hdd1
# hosts  lost+found                 ← lost+found: fsck가 복구한 조각 파일을 넣어두는 곳 (포맷 시 자동 생성)

umount /mnt/hdd1                    # 연결 해제
ls /mnt/hdd1                        # 텅 빔!
```

> 💡 <b>파일이 사라진 게 아닙니다.</b> hosts는 sdb1 안에 그대로 있고, <b>문만 떼어냈기 때문에</b> /mnt/hdd1은 그냥 빈 폴더로 보입니다. 다시 mount하면 또 보입니다.

---

## 5. 디스크 관리

### 5-1. df — 파일 시스템별 남은 공간 (disk free)

```bash
df        # KB 단위
df -h     # 읽기 쉬운 단위 (G, M)   ← 가장 많이 씀
df -Th    # 파일 시스템 종류까지
df -i     # inode 사용량

# Filesystem             Type   Size  Used Avail Use% Mounted on
# /dev/mapper/rl-root    xfs     18G  4.6G   12G  28% /
# /dev/sdb1              ext4   477M  2.3M  445M   1% /mnt/hdd1
```

### 5-2. du — 디렉터리별 사용량 (disk usage)

```bash
du              # 현재 디렉터리 아래 모든 하위 폴더 사용량
du -s           # 합계만
du -s /etc      # /etc 합계
du -sh ~user1   # user1 홈 합계를 읽기 쉽게

# 실무 활용: "디스크 꽉 찼다! 뭐가 큰지 찾기"
du -sh /var/* | sort -h     # /var 아래 폴더를 크기순으로
```


💡 <b>df vs du</b>

- <code>df</code> = 건물 전체로 보면 몇 % 찼나 (<b>파일 시스템 단위</b>)
- <code>du</code> = 방마다 짐이 얼마나 있나 (<b>디렉터리 단위</b>)
보통 <code>df -h</code>로 꽉 찬 곳을 찾고 → <code>du -sh</code>로 범인 폴더를 찾습니다.


### 5-3. fsck / e2fsck — 파일 시스템 검사·복구

갑작스런 전원 차단, 오류 등으로 inode·블록 정보가 꼬일 수 있습니다. 이걸 검사하고 고칩니다.

```bash
# ★ 반드시 umount 한 상태에서 실행 (마운트 중에 하면 파일 시스템이 더 망가질 수 있음)
umount /dev/sdd1

fsck /dev/sdd1           # 일반 검사 (깨끗하면 바로 끝남)
# /dev/sdd1: clean, 12/76912 files, 11779/307200 blocks
#            └정상   └ inode 사용/전체   └ 블록 사용/전체

fsck -f /dev/sdd1        # 강제 정밀 검사 (clean이어도 끝까지)
# Pass 1: inode, 블록, 크기 검사
# Pass 2: 디렉터리 구조 검사
# Pass 3: 디렉터리 연결 검사 (끊어진 파일 → lost+found로)
# Pass 4: 링크 수 검사
# Pass 5: 그룹 요약 정보(비트맵) 검사

fsck.ext4 /dev/sdd1      # 종류 지정
e2fsck /dev/sdd1         # ext 전용 (fsck가 내부적으로 이걸 부름)
e2fsck -f /dev/sdd1

# 기타 옵션
fsck -y /dev/sdd1              # 모든 질문에 자동 yes
fsck -b 32768 /dev/sdd1        # 원본 슈퍼블록이 깨졌을 때 복사본으로 복구
```

> xfs는 fsck 대신 <code>xfs_repair</code>를 사용합니다.

### 5-4. badblocks — 디스크 불량 섹터 검사

새 서버나 새 디스크를 설치한 뒤 한 번 돌려보는 용도입니다.

```bash
badblocks -v /dev/sdd1              # -v: 진행 상황 표시, 기본은 읽기 전용 검사 (안전)
# Pass completed, 0 bad blocks found.

badblocks -v -o bad.out /dev/sdd1   # -o: 결과를 파일로 저장
```

---

## 6. NFS — 다른 서버의 디스크를 내 폴더처럼 (네트워크 마운트)

지금까지는 <b>내 서버에 꽂힌 디스크</b>를 마운트했습니다. NFS는 <b>다른 서버의 디렉터리를 네트워크로 마운트</b>합니다.

```txt
server1 (공유해주는 쪽, NFS 서버)          server2 (가져다 쓰는 쪽, 클라이언트)
  /DATA  ───────── 네트워크(2049/tcp) ─────────→  /DATA
```

```bash
### [server1] 공유 설정
vi /etc/exports
/DATA  *(rw,sync,all_squash,anonuid=0,anongid=0)
#  │    │  │   │     │          └ 익명 사용자를 UID 0(root)으로 매핑
#  │    │  │   │     └ 접속하는 모든 사용자를 익명 사용자로 취급
#  │    │  │   └ 쓰기를 디스크에 바로 반영 (안전)
#  │    │  └ 읽기·쓰기 허용
#  │    └ * = 모든 클라이언트 허용
#  └ 공유할 디렉터리

systemctl restart nfs-server     # (교재의 'nfs'는 예전 이름, Rocky 9은 nfs-server)
exportfs -v                      # 공유 중인 목록과 옵션 확인

### [server2] 클라이언트에서 마운트
vi /etc/fstab
server1:/DATA   /DATA   nfs   defaults   0 0
#  └ 장치명 자리에 "서버이름:공유경로"     └ 종류 nfs, 네트워크라서 fsck 0

umount /DATA          # 기존 로컬 /DATA 연결 해제
mount /DATA           # fstab에 적힌 대로 마운트 (= mount server1:/DATA /DATA)
df -h
# server1:/DATA  9.8G  36M  9.2G  1% /DATA    ← 장치명이 server1:/DATA로 보이면 성공

touch /DATA/nfs-test1.txt     # server2에서 만든 파일이 server1의 /DATA에도 보이면 공유 확인 완료
```


⚠️ 방화벽에서 NFS(2049/tcp)를 열어야 합니다: <code>firewall-cmd --add-service=nfs --permanent && firewall-cmd --reload</code>
⚠️ <code>*</code> + <code>anonuid=0</code>은 <b>누구나 root 권한으로 쓸 수 있는</b> 설정이라 실습용입니다. 실무에서는 <code>192.0.2.0/24</code>처럼 접속 대역을 제한하세요.

💡 앞에서 만든 <b>RAID 10 + NFS</b>를 합치면 바로 “튼튼한 파일서버”가 됩니다.


---

## 7. 한눈에 보는 명령어 요약

| 단계 | 명령어 | 한 줄 설명 |
| --- | --- | --- |
| 확인 | <code>lsblk</code>, <code>fdisk -l</code>, <code>blkid</code> | 디스크/파티션/UUID 확인 |
| 파티션 | <code>fdisk /dev/sdb</code> → n, p, w | 칸막이 나누기 |
| 포맷 | <code>mkfs.ext4 /dev/sdb1</code>, <code>mke2fs -t ext4</code> | 선반·관리대장 만들기 |
| 연결 | <code>mkdir /mnt/x</code> → <code>mount /dev/sdb1 /mnt/x</code> | 문 달기 |
| 해제 | <code>umount /mnt/x</code> | 문 떼기 (busy면 밖으로 나와서) |
| 자동 연결 | <code>/etc/fstab</code> 편집 → <code>mount -a</code> | 부팅 때마다 자동 연결 |
| 사용량 | <code>df -h</code>, <code>du -sh 경로</code> | 전체 여유 / 폴더별 크기 |
| inode | <code>ls -i</code>, <code>stat</code>, <code>df -i</code> | 파일 번호·정보 확인 |
| 검사 | <code>umount</code> → <code>fsck -f</code>, <code>e2fsck -f</code> | 파일 시스템 고장 검사·복구 |
| 불량 | <code>badblocks -v</code> | 디스크 물리 불량 검사 |
| 네트워크 | <code>/etc/exports</code>, <code>exportfs -v</code>, <code>mount 서버:/경로</code> | NFS 공유 |

---

## 8. 헷갈리기 쉬운 포인트 Q&A

<b>Q. 파티션과 파일 시스템의 차이?</b>
파티션 = 공간을 나눈 것(칸막이), 파일 시스템 = 그 칸 안을 정리하는 방식(선반). 파티션만 있고 포맷 안 하면 못 씀.

<b>Q. </b><b><code>fdisk /dev/sdb</code></b><b>와 </b><b><code>mkfs /dev/sdb1</code></b><b>, 왜 하나는 숫자가 없지?</b>
fdisk는 <b>디스크 전체(sdb)</b> 를 나누는 작업이고, mkfs는 <b>나뉜 칸 하나(sdb1)</b> 를 포맷하는 작업이라서.

<b>Q. mount했는데 원래 그 폴더에 있던 파일이 안 보여요.</b>
지워진 게 아니라 <b>가려진 것</b>입니다. 새 디스크가 그 위에 덮여서 안 보이고, umount하면 다시 보입니다. 그래서 마운트 포인트는 빈 디렉터리를 쓰는 게 원칙.

<b>Q. 디스크 공간은 남았는데 “No space left on device”가 떠요.inode가 다 찬 것</b>일 수 있습니다 (작은 파일이 엄청 많을 때). <code>df -i</code>로 확인.

<b>Q. 파일을 지웠는데 df 용량이 안 줄어요.</b>
어떤 프로세스가 그 파일을 아직 열고 있으면 inode가 해제되지 않습니다. <code>lsof | grep deleted</code>로 확인 후 해당 프로세스를 재시작.

<b>Q. 교재 273쪽 제목은 mkfs.ext3인데 명령은 mkfs.ext4예요.</b>
교재 오타입니다. 출력에 <code>Creating journal</code>이 있으니 저널링 파일 시스템(ext3/ext4)이 만들어진 건 맞고, ext3로 만들려면 <code>mkfs.ext3 /dev/sdb2</code>를 쓰면 됩니다.

---

[과목 목차로 돌아가기](/library/linux/)
