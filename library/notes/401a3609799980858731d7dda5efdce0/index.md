---
layout: page
title: "시스템 Booting & Shutdown"
permalink: /library/notes/401a3609799980858731d7dda5efdce0/
render_with_liquid: false
toc: true
library_group: linux
library_order: 12
library_archive: false
library_empty: false
---

[← 기술 서재](/library/) · [과목 목차](/library/linux/)

> Notion 원본 학습 필기. 공개용으로 접속 정보·개인정보를 가렸으며 첨부 이미지와 파일은 이전하지 않았습니다. 실습 당시 기록이므로 운영 환경에 적용하기 전에 검토가 필요합니다.

전원 버튼누르면 바이오스가 켜진다 운영체제를 부른다(부트로더) 로더가 커널을 부른다 부르면 커널에 초기화 단계가 시작한다   systemd PID=1 이 올라오면서 그 하위 프로세스들이 올라온다 그게 부팅 과정이다



<details markdown="1">
<summary>부팅순서</summary>


## 1. 리눅스 부팅 절차 전체 정리

| 순서 | 실행 단계 | 관련 파일 및 프로그램 | 주요 역할 |
| --- | --- | --- | --- |
| 1 | Power On | 전원 버튼 | 컴퓨터 전원을 켜고 부팅 시작 |
| 2 | BIOS 작동 | BIOS, POST, MBR | 하드웨어 검사 및 부팅 장치 탐색 |
| 3 | Boot Loader | LILO 등 | 운영체제의 커널을 메모리에 로드 |
| 4 | Kernel 작동 | Linux Kernel | 하드웨어 초기화 및 루트 파일시스템 마운트 |
| 5 | init 실행 | <code>/sbin/init</code> | 시스템 초기화 및 서비스 실행 관리 |
| 6 | 시스템 초기화 | <code>/etc/rc.d/rc.sysinit</code> | 디스크 검사, 네트워크 초기화, 파일시스템 마운트 |
| 7 | Run Level 설정 | <code>/etc/inittab</code> | 기본 실행 레벨 확인 |
| 8 | 서비스 실행 | <code>/etc/rc.d/rc</code> | 실행 레벨에 맞는 서비스 시작 |
| 9 | 로그인 화면 | <code>/sbin/mingetty</code> | 사용자 ID 입력 화면 출력 |
[공개 제외: 인증·접속 관련 내용]
| 11 | Shell 실행 | <code>/bin/bash</code> | 사용자 명령어 입력 환경 제공 |
| 12 | 시스템 종료 | Power Off | 시스템 종료 및 전원 차단 |

## 2. 단계별 상세 설명

| 단계 | 실행 과정 | 상세 설명 | 관련 파일 |
| --- | --- | --- | --- |
| 1 | 전원 켜기 | 사용자가 전원을 켜면 컴퓨터가 부팅을 시작함 | - |
| 2 | BIOS | POST를 통해 하드웨어 상태를 검사하고 부팅 장치를 찾음 | BIOS, MBR |
| 3 | MBR | 디스크의 파티션 정보와 부팅 코드를 이용해 다음 부팅 단계 진행 | MBR, Partition Table |
| 4 | Boot Loader | 커널을 메모리에 불러와 실행하고 제어권을 전달 | Boot Loader, Kernel Image |
| 5 | Kernel | 장치 및 내부 자료구조 초기화, 루트 파일시스템 탐색 및 마운트 | Kernel, Root FS |
| 6 | init | 시스템 초기화 프로그램 실행 | <code>/sbin/init</code> |
| 7 | sysinit | 디스크 검사(fsck), 커널 모듈 로드, 스왑 및 네트워크 초기화 | <code>/etc/rc.d/rc.sysinit</code>, <code>/etc/fstab</code> |
| 8 | Run Level | 기본 런레벨을 확인하고 필요한 스크립트 실행 | <code>/etc/inittab</code>, <code>/etc/rc.d/rc</code> |
| 9 | mingetty | 로그인 프롬프트를 표시하여 사용자 ID 입력받음 | <code>/sbin/mingetty</code>, <code>/etc/issue</code> |
[공개 제외: 인증·접속 관련 내용]
| 11 | bash | 사용자 로그인 후 셸을 실행하고 환경설정 적용 | <code>/etc/profile</code>, <code>/etc/bashrc</code>, <code>$HOME</code> 설정 파일 |
| 12 | 작업 가능 | 사용자가 명령어를 입력하여 리눅스 시스템 사용 | <code>/bin/bash</code> |

## 3. 부팅 관련 주요 파일 정리

| 파일 경로 | 역할 | 언제 사용되는가? |
| --- | --- | --- |
| <code>/etc/inittab</code> | 기본 런레벨 및 초기화 설정 | 구형 init 실행 시 |
| <code>/etc/rc.d/rc.sysinit</code> | 시스템 기본 초기화 | 구형 SysV 부팅 중 |
| <code>/etc/rc.d/rc</code> | 런레벨별 스크립트 실행 | 서비스 시작 시 |
| <code>/etc/fstab</code> | 파일시스템 마운트 정보 | 부팅 중 파일시스템 마운트 |
| <code>/etc/issue</code> | 로컬 로그인 전 안내 메시지 | 로그인 화면 출력 시 |
| <code>/etc/issue.net</code> | 원격 로그인용 안내 메시지 | 지원하는 원격 로그인 서비스에서 |
[공개 제외: 인증·접속 관련 내용]
[공개 제외: 인증·접속 관련 내용]
| <code>/etc/motd</code> | 로그인 후 안내 메시지 | 로그인 시 |
| <code>/etc/profile</code> | 시스템 전체 로그인 셸 환경설정 | 로그인 셸 시작 시 |
| <code>/etc/profile.d/*</code> | 개별 환경설정 스크립트 | 로그인 셸 초기화 시 |
| <code>/etc/bashrc</code> | 시스템 전체 Bash 환경설정 | Bash 설정 로드 시 |
| <code>~/.bash_profile</code> | 개인 로그인 셸 환경설정 | 사용자 로그인 시 |
| <code>~/.bashrc</code> | 개인 Bash 설정 및 별칭 | Bash 설정 로드 시 |

```bash
[Power On]
    ↓
[BIOS]
    │
    ├── POST 하드웨어 검사
    └── MBR 부팅 정보 확인
    ↓
[Boot Loader]
    │
    └── Kernel 메모리에 로드
    ↓
[Linux Kernel]
    │
    ├── 장치 초기화
    ├── Root Filesystem 마운트
    └── init 실행
    ↓
[/sbin/init]
    │
    ├── /etc/inittab 확인
    ├── /etc/rc.d/rc.sysinit 실행
    └── /etc/rc.d/rc 실행
    ↓
[Run Level 진입]
    │
    └── 서비스 시작
    ↓
[/sbin/mingetty]
    │
    └── 사용자 ID 입력
    ↓
[/bin/login]
    │
[공개 제외: 인증·접속 관련 내용]
[공개 제외: 인증·접속 관련 내용]
    ↓
[/bin/bash]
    │
    ├── /etc/profile
    ├── ~/.bash_profile
    └── ~/.bashrc
    ↓
[사용자 명령어 실행 가능]

```

## 5. Rocky Linux에서 실제 사용하는 부팅 절차

현재 공부하는 Rocky Linux에서는 구형 <code>init</code> 방식 대신 <code>systemd</code>를 사용하기 때문에 아래 표도 함께 노션에 저장하면 좋아.

| 순서 | 구형 리눅스 | Rocky Linux (현대 방식) |
| --- | --- | --- |
| 1 | BIOS | BIOS / UEFI |
| 2 | MBR | MBR / GPT 등 |
| 3 | LILO 등 | GRUB2 |
| 4 | Linux Kernel | Linux Kernel + initramfs |
| 5 | <code>/sbin/init</code> | systemd (PID 1) |
| 6 | <code>/etc/rc.d/rc.sysinit</code> | systemd 초기화 유닛 |
| 7 | <code>/etc/inittab</code> | systemd target |
| 8 | <code>/etc/rc.d/rc</code> | systemd service unit |
| 9 | mingetty | agetty 또는 Display Manager |
| 10 | login | login / PAM 등 |
| 11 | Bash | Bash 또는 설정된 사용자 셸 |

핵심적으로 기억할 것: 부팅은 단순히 전원을 켜는 과정이 아니라, 하드웨어 초기화 → 커널 실행 → 시스템 서비스 실행 → 사용자 로그인 환경 준비까지 이어지는 과정


> 원본 이미지·첨부자료 위치 (파일 미이전)


</details>



## KVM (Kernel-based Virtual Machine)

KVM은 리눅스 커널 기반 가상 머신이라는 뜻으로, 리눅스 서버 한 대에서 여러 개의 가상 머신(VM)을 실행할 수 있게 해주는 가상화 기술이야.

### 1. KVM 핵심 개념

1. KVM: 리눅스 커널을 하이퍼바이저로 활용해 여러 가상 머신을 실행하도록 지원하는 기술.
2. CPU 가상화: Intel VT-x, AMD-V 기술을 활용해 가상 머신이 물리 CPU를 효율적으로 사용하도록 지원.
3. 독립적인 VM: 하나의 물리 서버에서 Linux, Windows 등 여러 운영체제를 독립적으로 실행할 수 있음.

부트로더단계 : /boot디렉터리 아래에 GRUB (GRand Unified Bootload) 와 LILO

<p>
커널 초기화 단계 
</p>



> 원본 이미지·첨부자료 위치 (파일 미이전)



- 리눅스 커널은 프로세스, 메모리, 파일시스템, 네트워크, 입출력 장치 등을 관리하며 소프트웨어와 하드웨어를 연결하는 핵심 역할을 합니다.
- 동작 원리는 사용자 프로그램의 요청을 시스템 콜(System Call)로 전달받아 커널 내부의 각 기능과 장치 드라이버를 통해 CPU, RAM, 디스크 등 하드웨어를 제어하는 구조입니다

cgroup : 자원할당 제어 커널기술

<p>
프로세스들은 커널에 못들어온다 호출에 의해서만 호출이 된다 프로세스들은 커널의 펑션으로 
</p>


yum / dnf / apt → online(network) package

<p> </p>

```javascript

systemctl set-default multi-user.target

```

```javascript
[공개 제외: 인증·접속 관련 내용]
booting 할때 e를 눌러서 single mode로 진입
4번째 라인 rhgb quiet 지우고 거기에 
rw init=/bin/baxh selinux=0 입력후 컨트롤 x

[공개 제외: 인증·접속 관련 내용]
sync
exec /sbin/init
```

```javascript
247365-online seevice 유지(무중단서비스)  24시간 7일 365시간
전원을 끈다 -> 최우의수단! 예) 정기 유지보수 작업 시 사용(계획된 정비)

Planed M = 계획된 정비 
Unplaned = 계획되지 않은 정비
```

---

[과목 목차로 돌아가기](/library/linux/)
