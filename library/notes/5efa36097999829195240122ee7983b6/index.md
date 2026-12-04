---
layout: page
title: "RAID10 실습"
permalink: /library/notes/5efa36097999829195240122ee7983b6/
render_with_liquid: false
toc: true
library_group: linux
library_order: 18
library_archive: false
library_empty: false
---

[← 기술 서재](/library/) · [과목 목차](/library/linux/)

> Notion 원본 학습 필기. 공개용으로 접속 정보·개인정보를 가렸으며 첨부 이미지와 파일은 이전하지 않았습니다. 실습 당시 기록이므로 운영 환경에 적용하기 전에 검토가 필요합니다.

# 디스크 관리: RAID 구성 (Rocky Linux / mdadm)

## 1. RAID 개념

<b>RAID (Redundant Array of Independent Disks)</b>: 여러 물리 디스크를 묶어 <b>성능·신뢰성·가용성</b>을 높이는 기술.

| 구분 | 방식 | 장점 | 단점 |
| --- | --- | --- | --- |
| 하드웨어 RAID | RAID 컨트롤러 카드가 처리 | 성능 우수, CPU 부하 적음 | 카드 비용 발생, 카드 고장 시 같은 카드 필요 |
| 소프트웨어 RAID | OS 커널(md 드라이버)이 처리, <code>mdadm</code>으로 관리 | 무료, 유연함 | CPU 사용, 상대적으로 성능 낮음 |

- <b>DAS</b>: 서버에 직접 붙은 디스크 → RAID로 보호·성능 향상
- <b>NAS</b>: 파일 공유 스토리지 → 내부적으로 RAID로 안정성 확보
- <b>SAN</b>: 블록 스토리지 네트워크 → 대규모 환경에서 RAID로 고속·고신뢰 제공

---

## 2. RAID 레벨별 원리

### RAID 0 — 스트라이핑

- 데이터를 블록(chunk) 단위로 쪼개 디스크에 <b>번갈아</b> 저장 (Block1→Disk1, Block2→Disk2 …)
- 최소 2개, 용량 효율 100%, 여러 디스크가 동시에 읽고 써서 빠름
- <b>중복 없음</b> → 디스크 1개만 고장 나도 전체 데이터 손실

### RAID 1 — 미러링

- 같은 데이터를 2개 이상 디스크에 <b>똑같이 복사</b>
- 1개 고장 나도 나머지 디스크로 서비스 지속
- 읽기는 양쪽에서 나눠 읽어 빠름, 쓰기는 모든 디스크에 써야 해서 RAID 0보다 느림
- 용량 효율 50% (2개 기준)

### RAID 5 — 스트라이핑 + 분산 패리티

- 최소 3개. 데이터 블록들 + <b>패리티(XOR 값)</b> 를 디스크마다 돌아가며 저장
- 원리: <code>A1 XOR A2 XOR A3 = Ap</code> → 하나가 사라져도 나머지 XOR로 복원 가능
- 1개 고장까지 허용, 용량 효율 (N-1)/N
- 쓰기 시 패리티 계산 비용(write penalty) 있음

### RAID 01 (0+1) — 스트라이핑 후 미러링

- 먼저 RAID 0 세트 2개를 만들고, 그 <b>두 세트를 통째로 미러링</b>
- 한 세트 안의 디스크 1개만 고장 나도 <b>그 세트 전체가 죽음</b> → 남은 세트 하나에 의존
- 그 상태에서 반대편 세트의 디스크가 하나라도 더 고장 나면 데이터 손실
- 재구축 시 세트 전체를 다시 복사해야 해서 느림

### RAID 10 (1+0) — 미러링 후 스트라이핑

- 먼저 2개씩 RAID 1 미러 쌍을 만들고, 그 <b>미러 쌍들을 스트라이핑</b>
- 각 미러 쌍에서 1개씩은 고장 나도 OK (4개 중 최대 2개까지, 단 서로 다른 쌍일 때)
- <b>같은 미러 쌍의 2개가 동시에 고장 날 때만</b> 데이터 손실
- 재구축 시 고장 난 디스크의 짝만 복사하면 되므로 빠름
- 용량 효율 50%, 읽기·쓰기 모두 우수

### RAID 10 vs RAID 01

| 구분 | RAID 10 (1+0) | RAID 01 (0+1) |
| --- | --- | --- |
| 구성 순서 | 미러 → 스트라이프 | 스트라이프 → 미러 |
| 디스크 2개 고장 시 | 서로 다른 미러 쌍이면 생존 | 서로 다른 세트에서 1개씩 고장 나면 손실 |
| 재구축 범위 | 고장 디스크 1개분 | 스트라이프 세트 전체 |
| 신뢰성 | 높음 | 상대적으로 낮음 |
| 사용 사례 | DB 서버, 금융권, 가상화, 파일·웹 서버 | 테스트·개발 서버, 영상 편집 등 성능 우선 저비용 환경 |

> 💡 같은 디스크 4개, 같은 용량 효율(50%)인데도 RAID 10이 더 안전하기 때문에 실무에서는 거의 RAID 10을 사용합니다.

---

## 3. 실습: mdadm으로 RAID 10 구성

### 3-1. 설치 및 디스크 확인

```bash
# mdadm: 리눅스 소프트웨어 RAID(md 드라이버)를 생성/관리하는 도구
dnf -y install mdadm

# 디스크와 파티션 정보 상세 출력 (크기, 섹터, 파티션 테이블 등)
fdisk -l

# 블록 장치를 트리 형태로 출력 → RAID에 쓸 빈 디스크 확인
lsblk
# sde  8:64   0  10G  0 disk   ← 아무것도 안 붙은 10GB 디스크 4개
# sdf  8:80   0  10G  0 disk
# sdg  8:96   0  10G  0 disk
# sdh  8:112  0  10G  0 disk
```

### 3-2. RAID 10 배열 생성

```bash
# --create          : 새 RAID 배열 생성
# --verbose         : 진행 내용 자세히 출력
# /dev/md0          : 만들어질 RAID 장치 이름 (md = multiple devices)
# --level=10        : RAID 10
# --raid-devices=4  : 디스크 4개 사용
mdadm --create --verbose /dev/md0 --level=10 --raid-devices=4 \
      /dev/sde /dev/sdf /dev/sdg /dev/sdh

# 출력 해석
# layout defaults to n2       → near=2: 각 블록을 인접한 2개 디스크에 복사 (미러 쌍: sde+sdf, sdg+sdh)
# chunk size defaults to 512K → 스트라이핑 단위가 512KB
# size set to 10476544K       → 디스크 1개당 사용 용량(약 10GB)
# Defaulting to version 1.2 metadata → 각 디스크에 RAID 정보(superblock) 기록
```

### 3-3. 상태 확인 (동기화 진행)

```bash
# 커널이 관리하는 md 장치 상태를 실시간으로 확인
cat /proc/mdstat
# md0 : active raid10 sdh[3] sdg[2] sdf[1] sde[0]   ← [숫자]는 RAID 내 슬롯 번호
#       20953088 blocks ... 2 near-copies [4/4] [UUUU]
#         └ 총 용량 약 20GB (40GB의 절반 = 미러링 때문)
#         └ [4/4] 필요 디스크 4개 중 4개 정상
#         └ [UUUU] U = Up(정상), _ = 고장/누락
#       resync = 21.9% ...   ← 생성 직후 미러 간 데이터 맞추는 초기 동기화
```

### 3-4. 파일시스템 생성 및 마운트

```bash
# RAID 장치(/dev/md0)를 하나의 디스크처럼 보고 ext4 파일시스템 생성
mkfs.ext4 /dev/md0

# 마운트 포인트 생성 (-p: 상위 디렉터리 없으면 같이 생성)
mkdir -p /mnt/raid

# RAID 장치를 디렉터리에 연결
mount /dev/md0 /mnt/raid

# 확인: 4개 디스크 아래에 모두 md0(20G, raid10)이 붙어 있음
lsblk
```

### 3-5. 재부팅 후에도 유지되도록 설정

```bash
# /etc/fstab : 부팅 시 자동 마운트 목록
vi /etc/fstab
# 장치       마운트포인트  파일시스템  옵션      dump  fsck순서
/dev/md0    /mnt/raid    ext4        defaults  0     0

# 현재 RAID 구성 정보를 /etc/mdadm.conf에 추가(-a: append)
# → 부팅 시 이 정보로 배열을 같은 이름(md0)으로 재조립
# (root라면 sudo는 없어도 됨)
mdadm --detail --scan | tee -a /etc/mdadm.conf
# ARRAY /dev/md0 metadata=1.2 UUID=1a065814:...
```


⚠️ 실무 팁

- fstab에는 <code>/dev/md0</code> 대신 <code>blkid</code>로 확인한 <b>UUID</b> 사용을 권장 (장치 이름이 md127 등으로 바뀌는 경우 대비)
- RAID가 조립 안 될 때 부팅이 멈추지 않도록 <code>defaults,nofail</code> 옵션 고려
- 루트/부팅 관련 RAID라면 <code>dracut -f</code>로 initramfs에도 mdadm.conf 반영


### 3-6. 상세 정보 확인

```bash
mdadm --detail /dev/md0
# Raid Level : raid10
# Array Size : 20953088 (19.98 GiB)   ← 실제 사용 가능 용량
# Used Dev Size : 10476544 (9.99 GiB) ← 디스크 1개당 사용 용량
# State : clean                       ← 정상, 동기화 완료
# Active / Working / Failed / Spare   ← 디스크 상태 개수
# Layout : near=2                     ← 2벌 복사
#
#  Number  RaidDevice  State                 Device
#    0         0       active sync set-A     /dev/sde
#    1         1       active sync set-B     /dev/sdf
#    2         2       active sync set-A     /dev/sdg
#    3         3       active sync set-B     /dev/sdh
#
# set-A(sde, sdg)와 set-B(sdf, sdh)는 각각 "데이터 전체 한 벌"을 가짐
# 미러 쌍은 sde↔sdf, sdg↔sdh
# → sde+sdg처럼 같은 set끼리 고장나면 반대 set이 살아있어 OK
# → sde+sdf처럼 같은 미러 쌍이 둘 다 고장나면 데이터 손실
```

---

## 4. 장애 테스트 (디스크 고장 → 교체 → 재구축)

```bash
# 1) 테스트 파일 생성
echo "RAID10 Mirroring Test!" | tee /mnt/raid/raid1-testfile.txt
cat /mnt/raid/raid1-testfile.txt

# 2) sde를 고장 난 것으로 강제 표시 (실제 디스크 고장 시뮬레이션)
mdadm --fail /dev/md0 /dev/sde
# mdadm: set /dev/sde faulty in /dev/md0

# 3) 고장 디스크를 배열에서 제거 (실제로는 이후 물리 교체)
mdadm --remove /dev/md0 /dev/sde
# mdadm: hot removed /dev/sde   ← hot: 서비스 중단 없이 제거

# 4) 상태 확인: 슬롯 0이 removed, 나머지 3개는 정상
mdadm --detail /dev/md0

# 5) 디스크가 빠져도 파일은 그대로 → 짝꿍(sdf)에 복사본이 있으므로
ls -l /mnt/raid/raid1-testfile.txt

# 6) 새 디스크(여기선 같은 sde) 추가 → 자동으로 재구축 시작
mdadm --add /dev/md0 /dev/sde

# 7) 재구축 진행 확인
cat /proc/mdstat
# [4/3] [_UUU]   ← 4개 중 3개만 정상, 첫 슬롯 복구 중
# recovery = 11.7% ...  ← 짝꿍 sdf의 데이터를 sde로 복사 중 (약 10GB만 복사)

mdadm --detail /dev/md0
# 4  ... 0  spare rebuilding  /dev/sde  ← 완료되면 active sync로 바뀜
```

<b>원리 정리</b>: RAID 10은 각 블록이 미러 쌍에 2벌씩 존재하므로, 한 디스크가 빠져도 짝꿍에서 읽어 서비스가 계속됩니다. 새 디스크를 넣으면 <b>짝꿍 디스크만 복사</b>해서 복구하므로 재구축이 빠릅니다.

---

## 5. GUI 관리 도구

### 5-1. Cockpit (웹 기반 서버 관리, 포트 9090)

```bash
dnf -y install cockpit

# cockpit.socket을 부팅 시 자동 시작 + 지금 바로 시작
# (소켓 활성화 방식: 9090 접속이 오면 그때 cockpit 서비스가 실행됨)
systemctl enable --now cockpit.socket

systemctl start cockpit     # 수동 시작 (소켓 활성화라 사실상 생략 가능)
systemctl status cockpit    # 상태 확인

# 브라우저 접속: https://<서버IP>:9090  → 리눅스 계정으로 로그인
# 저장소 메뉴 → md0 선택 → RAID 레벨, 디스크별 슬롯/동기화 상태, 마운트 정보 확인
```

### 5-2. Webmin (웹 기반 관리, 포트 10000)

```bash
# Webmin 공식 저장소 설정 스크립트 다운로드 (-o: 파일로 저장)
curl -o setup-repos.sh https://raw.githubusercontent.com/webmin/webmin/master/setup-repos.sh

# 실행 권한 부여 (744: 소유자 rwx, 그룹/기타 r)
chmod 744 setup-repos.sh

# 스크립트 실행 → dnf 저장소에 Webmin 저장소 등록
./setup-repos.sh      # "Setup Webmin releases repository?" → y

dnf install webmin -y

systemctl enable webmin       # 부팅 시 자동 시작
systemctl is-enabled webmin   # 자동 시작 등록 여부 확인
systemctl restart webmin
systemctl status webmin

# 방화벽 열기
systemctl start firewalld.service
firewall-cmd --add-port=10000/tcp --permanent  # 영구 규칙으로 10000번 포트 허용
firewall-cmd --reload                          # 영구 규칙을 현재 런타임에 반영
firewall-cmd --list-all                        # ports: ... 10000/tcp 확인

# 브라우저 접속: https://<서버IP>:10000
# Hardware → Linux RAID → md0: 레벨, 레이아웃(near=2), 청크, 구성 디스크 확인/추가/제거
```

<b>Webmin 웹 터미널 사용 설정</b>

```bash
# CRB(CodeReady Builder) 저장소 활성화 → 추가 개발용 패키지 제공
dnf config-manager --set-enabled crb

# Webmin Terminal(xterm) 모듈이 필요로 하는 Perl 가상 터미널 라이브러리
dnf install perl-IO-Tty -y
# 이후 Tools → Terminal 메뉴에서 웹 터미널 사용 가능
```

### 5-3. GParted (GUI 파티션 편집기)

```bash
dnf install gparted -y
gparted      # GUI 환경(데스크톱/X11)에서 실행
```

- 파티션 생성: 빈 공간(unallocated) 우클릭 → 새로 만들기 → 크기·파일시스템 지정
- 삭제 / 크기 조정·이동 / 포맷: 해당 파티션 우클릭
- 작업은 예약 상태로 쌓이고 ✔(Apply)를 눌러야 실제 적용

### 5-4. GNOME Disks

```bash
dnf install gnome-disk-utility
gnome-disks   # 디스크 모델, SMART, 파티션 레이아웃, UUID, 마운트 위치를 GUI로 확인
```

---

## 6. 핵심 명령어 요약

| 명령어 | 용도 |
| --- | --- |
| <code>mdadm --create /dev/md0 --level=10 --raid-devices=4 ...</code> | RAID 생성 |
| <code>cat /proc/mdstat</code> | 동기화/재구축 진행 상태 |
| <code>mdadm --detail /dev/md0</code> | 배열 상세 정보 |
| <code>mdadm --fail /dev/md0 /dev/sdX</code> | 디스크 고장 표시 |
| <code>mdadm --remove /dev/md0 /dev/sdX</code> | 디스크 제거 |
| <code>mdadm --add /dev/md0 /dev/sdX</code> | 디스크 추가(재구축) |
| <code>mdadm --detail --scan >> /etc/mdadm.conf</code> | 부팅 시 재조립 정보 저장 |

[공개 제외: 인증·접속 관련 내용]

---

[과목 목차로 돌아가기](/library/linux/)
