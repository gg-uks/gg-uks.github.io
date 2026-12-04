---
layout: page
title: "Docker 1일차 원본"
permalink: /library/notes/429a3609799980838e42e79d0f74e352/
render_with_liquid: false
toc: true
library_group: docker
library_order: 1
library_archive: false
library_empty: false
---

[← 기술 서재](/library/) · [과목 목차](/library/docker/)

> Notion 원본 학습 필기. 공개용으로 접속 정보·개인정보를 가렸으며 첨부 이미지와 파일은 이전하지 않았습니다. 실습 당시 기록이므로 운영 환경에 적용하기 전에 검토가 필요합니다.

<p>
Docker . docks  \<- 참조해서 
</p>

이미지 : <b>애플리케이션을 실행하기 위한 패키지</b>

컨테이너: 이미지를 기반으로 생성된 격리된 실행 환경.
한마디로 = 프로세스다

쿠버네티스란 : 분산시스템 일환으로 한 장점을 가지고 있는 오케스트 레이션 도구입니다.


Docker → Kubernetes
     ㄴ orchestration tools

pod : <b>파드(Pod)</b>는 [<b>쿠버네티스(Kubernetes)</b>](https://kubernetes.io/ko/docs/concepts/workloads/pods/)에서 생성하고 관리하는 <b>가장 작은 배포·실행 단위</b>로, <b>1개 이상의 컨테이너를 감싸는 논리적 그룹</b>

규격화  (표준) Layout 을 제공

이미지 → 수정불가(불변성)

이미지 → 고정된 환경

<p>
컨테이너의 실체 
</p>

실체는 image 복제본을 Host Os 에 생성

| 용어 | 의미 |
| --- | --- |
| 규격화(표준) | 애플리케이션 실행 환경을 표준화 |
| Layout | 이미지의 파일 시스템 구성 |
| 복제 | 이미지를 기반으로 컨테이너 파일 시스템 구성 |
| Directory | 컨테이너가 사용하는 파일 시스템 공간 |
| Process | 실제 실행되는 프로그램 |
| Host OS | Docker가 동작하는 운영체제 |
| PID | 프로세스를 식별하는 고유 번호 |
| nohup | 터미널 종료 후에도 프로세스를 유지하는 명령어 |

<p>
독립성 = 독립된 프로세스
격리성 =  iptables 
</p>

- <b>독립성(Independence)</b> : 각 컨테이너가 독립된 프로세스로 실행되는 특성.
- <b>격리성(Isolation)</b> : Namespace와 iptables 등의 기술을 통해 컨테이너 간 프로세스, 파일 시스템, 네트워크 접근을 분리하는 특성.

컨테이너는 게이트웨이가 있다.

커널이 없다  → 근데 어떻게 돌아? → 우분투때문에 가능

statefull : 비휘발성

stataless : 휘발성

init = PID1  ←올드버전
systemd = PID1

<p>
컨테이너는 PID1번은 애플리케이션 이다 
</p>

<p>
컨테이너는 여러개 생성 가능 근데 호스트 OS에 제약에 맞춰서 생성이 가능하다 
</p>

컨테이너는 크게 3가지 종류있다

시스템 컨테이너 = OS들이 있는

커널있는 우분투 → docker(도커 데몬이 자원을 넘겨줌)→ 컨테이너

<p>
컨테이너화 
</p>

롤링업데이트 = 점진적 업데이트
블루웨어 업데이트 = 한번에 끄고 한번에 키고 교환하는 업데이트


Automatic-Bin-packing = 리소스 양만큼 제한으로 할당해준다 
리소스 활용 최적화 CPU,RAM

CPU = 타임스케쥴링 기법

<b>Cluster > Node > Pod > Container</b>

- <b>Container:</b> 애플리케이션의 실행 환경
- <b>Pod:</b> 하나 이상의 컨테이너를 묶는 최소 배포 단위
- <b>Node:</b> 여러 Pod를 실행하는 서버
- <b>Cluster:</b> Node들을 통합하여 관리하는 환경


MSA - > 그물망 서비스
→ istio 같은 관리 도구 사용 (관측  대시보드)

CI/CD 지속적 통합 지속적 배포


RH 계열 : redhat, centos → rocky
Debian 계열 : debian, ubuntu

/var/lib/docker 도커 전용 disk

자원을 제안하는 그룹 = C그룹

퓨즈 : 파일시스템 유저 스페이스

<p>
name space = 네트워크와 관련된것들  iptables 만들어준것등등 
</p>

HARBOR → 이미지 저장소


버츄얼 박스는 하이퍼 바이져 를 가지고 있다.
LXC 기술을 이용하여 도커를 만들었다.



> 원본 이미지·첨부자료 위치 (파일 미이전)



CHROOT : 독립된 컨테이너 환경
cgroups: 생성된 컨테이너에 자원 할당
network namespaces :  container에 IP등을 배치하여 독립된 가상 환경을 제공한다.



> 원본 이미지·첨부자료 위치 (파일 미이전)


---

# 12/01 Docker 핵심 용어 및 실습 정리


기존 강의 필기는 위에 그대로 보존하였다. 아래는 기존 필기의 핵심 단어를 복습하기 쉽게 정리하고, 실제 터미널에서 확인한 실습을 추가한 내용이다. 일부 개념은 정확한 이해를 위해 보충 설명을 덧붙였다.


## 1. Docker와 컨테이너 핵심 용어

| 핵심 용어 | 개념 (한 줄) | 역할 및 특징 (한 줄) |
| --- | --- | --- |
| Docker | 애플리케이션을 컨테이너로 패키징하고 실행하는 플랫폼. | 실행 환경을 표준화하여 배포와 관리를 쉽게 한다. |
| Image | 애플리케이션과 실행에 필요한 파일을 포함하는 읽기 전용 템플릿. | 동일한 이미지로 여러 컨테이너를 생성할 수 있다. |
| Container | 이미지를 기반으로 생성하는 격리된 실행 환경. | 호스트 커널을 공유하며 실행 중에는 하나 이상의 프로세스를 가진다. |
| 불변성 (Immutability) | 생성된 이미지 레이어는 읽기 전용이다. | 변경 사항은 새 이미지로 빌드하거나 컨테이너 쓰기 레이어에 기록한다. |
| 표준화 (Standardization) | 실행 환경과 배포 방식을 일정한 규격으로 통일하는 것. | 개발 환경과 운영 환경의 차이를 줄인다. |
| Layout | 이미지 내부 파일시스템의 구성과 배치. | 애플리케이션 실행에 필요한 디렉터리와 파일을 포함한다. |
| Process | 실행 중인 프로그램의 인스턴스. | 컨테이너 내부의 애플리케이션도 호스트에서 프로세스로 실행된다. |
| Thread | 프로세스 내부의 실행 흐름. | 같은 프로세스의 메모리 등 자원을 공유한다. |
| PID | 프로세스를 식별하는 번호. | PID namespace에 따라 컨테이너 안팎에서 다른 번호로 보일 수 있다. |
| PID 1 | 각 PID namespace에서 첫 번째 프로세스. | 호스트에서는 보통 systemd, 컨테이너에서는 주 애플리케이션 또는 init이다. |
| nohup | 터미널 종료 시 SIGHUP 영향을 피하기 위한 명령어. | 보통 백그라운드 실행(&)과 함께 사용한다. |
| Host OS | 컨테이너를 실행하는 호스트의 운영체제. | 컨테이너에 커널과 CPU·메모리 등의 자원을 제공한다. |
| Kernel | 운영체제의 핵심으로 하드웨어와 프로세스를 관리한다. | Linux 컨테이너는 별도의 게스트 커널 대신 호스트 커널을 공유한다. |
| Docker Daemon (dockerd) | Docker API 요청을 처리하는 백그라운드 서비스. | 컨테이너, 이미지, 네트워크 및 볼륨을 관리한다. |
| Docker CLI | 사용자가 Docker에 명령을 전달하는 인터페이스. | docker run, docker ps 등의 명령을 실행한다. |
| containerd | 컨테이너 수명 주기와 이미지 등을 관리하는 런타임. | Docker Engine과 저수준 런타임 사이에서 동작한다. |
| runc | OCI 규격에 따라 컨테이너 프로세스를 실행하는 저수준 런타임. | namespace와 cgroups 등의 커널 기능을 사용한다. |
| Docker Compose | 여러 컨테이너 서비스를 YAML 파일로 정의하는 도구. | 관련 서비스들을 함께 생성·실행·중지할 수 있다. |

## 2. 가상화와 격리

| 핵심 용어 | 개념 (한 줄) | 역할 및 특징 (한 줄) |
| --- | --- | --- |
| 독립성 | 각 컨테이너가 독립적인 실행 환경을 갖는 특성. | 같은 호스트에서 여러 애플리케이션을 각각 실행한다. |
| 격리성 | 프로세스, 파일시스템, 네트워크 등을 논리적으로 분리하는 특성. | namespace 등으로 다른 컨테이너에 대한 접근을 제한한다. |
| Namespace | 프로세스가 볼 수 있는 시스템 자원의 범위를 분리하는 커널 기능. | PID, 네트워크, 마운트, 호스트네임 등을 격리한다. |
| Network Namespace | 네트워크 인터페이스와 라우팅 등을 독립시키는 namespace. | 컨테이너별 IP 및 네트워크 환경을 구성할 수 있다. |
| cgroups | 프로세스 그룹의 자원 사용량을 관리하는 커널 기능. | CPU·메모리 등의 사용량을 제한하고 측정한다. |
| chroot | 프로세스가 바라보는 루트 디렉터리를 변경하는 기능. | 파일 경로를 분리하지만 그 자체만으로 완전한 컨테이너 격리를 제공하지 않는다. |
| iptables | Linux 패킷 필터링과 NAT 설정을 관리하는 도구. | Docker의 네트워크 연결 및 포트 포워딩 등에 활용될 수 있다. |
| Gateway | 다른 네트워크로 패킷을 전달하는 경로. | 기본 bridge 네트워크에서는 호스트의 브리지 주소가 게이트웨이가 될 수 있다. |
| FUSE | 사용자 공간에서 파일시스템을 구현하는 방식. | 커널 내부에 파일시스템 코드를 직접 구현하지 않고도 사용 가능하다. |
| Hypervisor | 물리 호스트에서 가상 머신을 실행·관리하는 기술. | 각 VM은 자체 게스트 운영체제와 커널을 실행할 수 있다. |
| VirtualBox | VM을 생성하고 실행하는 가상화 소프트웨어. | 이번과 같은 별도 Linux 실습 환경을 구성하는 데 활용된다. |
| LXC | Linux 커널 기능을 활용한 컨테이너 기술. | Docker 초기 구현에서 활용된 기술이며 현재 Docker는 OCI 런타임 기반이다. |
| 시스템 컨테이너 | 여러 시스템 서비스를 실행하는 OS와 유사한 컨테이너. | 애플리케이션 중심 컨테이너와 운영 목적이 다르다. |

## 3. Kubernetes와 DevOps

| 핵심 용어 | 개념 (한 줄) | 역할 및 특징 (한 줄) |
| --- | --- | --- |
| Orchestration | 다수의 컨테이너 배포와 운영을 자동화하는 방식. | 스케줄링, 복구, 확장, 업데이트 등을 관리한다. |
| Kubernetes (K8s) | 컨테이너화된 워크로드를 관리하는 오케스트레이션 플랫폼. | 여러 서버에서 애플리케이션의 원하는 실행 상태를 유지한다. |
| Cluster | 여러 노드와 제어 구성 요소로 이루어진 관리 단위. | 전체 컨테이너 워크로드를 통합 운영한다. |
| Node | Kubernetes 워크로드를 실행하는 머신. | 물리 서버 또는 VM으로 구성할 수 있다. |
| Pod | 하나 이상의 컨테이너를 포함하는 최소 배포 단위. | 같은 Pod의 컨테이너는 네트워크 등 일부 자원을 공유한다. |
| Stateful | 애플리케이션이 요청 간 상태를 유지해야 하는 특성. | 데이터베이스 등은 영구 저장소와 안정적인 식별자가 필요할 수 있다. |
| Stateless | 개별 실행 인스턴스가 요청 간 상태를 보존할 필요가 없는 특성. | 인스턴스를 교체하거나 수평 확장하기 상대적으로 쉽다. |
| Rolling Update | 실행 인스턴스를 점진적으로 새 버전으로 교체하는 전략. | 가용성을 유지하며 업데이트하도록 구성할 수 있다. |
| Blue-Green Deployment | 기존 환경과 신규 환경을 각각 준비하는 배포 전략. | 검증한 신규 환경으로 트래픽을 전환하고 필요 시 되돌린다. |
| Automatic Bin Packing | 자원 요구량에 맞춰 워크로드를 노드에 배치하는 방식. | CPU·메모리 활용도를 높인다. |
| CPU Scheduling | 실행 가능한 작업에 CPU 실행 시간을 배정하는 방식. | 여러 프로세스가 CPU 자원을 공유하도록 관리한다. |
| MSA | 애플리케이션을 여러 독립적인 서비스로 분리하는 아키텍처. | 서비스별 배포와 확장이 가능하지만 운영 복잡도가 높아진다. |
| Istio | 마이크로서비스 간 통신을 관리하는 서비스 메시. | 트래픽 제어, 보안, 관측 기능 등을 제공한다. |
| CI/CD | 지속적 통합과 지속적 전달 또는 배포를 자동화하는 방식. | 코드 변경부터 빌드·테스트·배포까지 일관되게 수행한다. |
| Registry | 컨테이너 이미지를 저장하고 배포하는 서비스. | Docker Hub, Harbor 등에서 이미지를 push/pull할 수 있다. |
| Harbor | 자체 운영할 수 있는 컨테이너 이미지 레지스트리. | 이미지 접근 제어 및 취약점 검사 등의 기능을 제공한다. |
| RHEL 계열 | Red Hat Enterprise Linux와 관련된 Linux 배포판 계열. | Rocky Linux 등에서 RPM/DNF 기반 패키지 관리를 사용한다. |
| Debian 계열 | Debian 기반 Linux 배포판 계열. | Ubuntu 등에서 DEB/APT 기반 패키지 관리를 사용한다. |

<b>구조 암기:</b> Cluster → Node → Pod → Container

## 4. 오늘 실습 관련 핵심 용어

| 핵심 용어 | 개념 (한 줄) | 역할 및 특징 (한 줄) |
| --- | --- | --- |
| Disk / Partition | 저장 장치와 그 장치를 논리적으로 나눈 영역. | 이번 실습은 /dev/sdb에 /dev/sdb1을 생성했다. |
| EXT4 | Linux에서 널리 쓰이는 저널링 파일시스템. | mkfs.ext4로 신규 파티션에 파일시스템을 생성했다. |
| Mount | 파일시스템을 특정 디렉터리에 연결하는 작업. | /dev/sdb1을 /var/lib/docker에 연결했다. |
| UUID | 파일시스템의 고유 식별자. | 장치 이름이 바뀌더라도 동일한 파일시스템을 찾는 데 활용한다. |
| /etc/fstab | 파일시스템 마운트 설정 파일. | 부팅 시 Docker 전용 디스크가 자동 마운트되도록 등록한다. |
| APT | Debian·Ubuntu 계열 패키지 관리 도구. | 저장소에서 패키지를 설치하고 의존성을 관리한다. |
| GPG | 공개키 기반 서명 검증 등에 활용하는 기술. | Docker 저장소 메타데이터의 서명을 확인하는 데 사용한다. |
| systemd / systemctl | Linux 시스템 및 서비스 관리자와 제어 명령어. | Docker 시작·중지·부팅 자동 시작 설정에 사용한다. |
| /var/lib/docker | 기본 Docker 데이터 디렉터리. | 이번 실습에서 100GB 전용 디스크를 마운트했다. |
| /var/lib/containerd | containerd 기본 영구 데이터 저장 경로. | 현재 환경에서 이미지 및 스냅샷은 OS 디스크에 저장된다. |
| overlayfs | 여러 파일시스템 레이어를 하나로 보여주는 방식. | 현재 Docker의 containerd snapshotter에서 사용한다. |
| docker 그룹 | Docker 소켓에 접근할 수 있는 사용자 그룹. | sudo 없는 실행이 가능하지만 사실상 root 수준의 권한을 갖는다. |
| Hostname | 네트워크 및 시스템에서 호스트를 식별하는 이름. | hostnamectl로 설정하고 필요 시 /etc/hosts도 수정한다. |
[공개 제외: 인증·접속 관련 내용]

---

# 5. 실습 — Docker 전용 디스크 구성 및 공식 설치

실습일: 

| 항목 | 실습 환경 |
| --- | --- |
| OS | Ubuntu 26.04 (resolute) |
| 호스트네임 | hostos01 |
| 사용자 | kevin |
| 원격 접속 | MobaXterm SSH |
| OS 디스크 | /dev/sda (100GB) |
| Docker 전용 디스크 | /dev/sdb (100GB) |
| Docker Engine | 29.10.1 |
| containerd | v2.4.2 |
| runc | 1.5.3 |

## 5-1. 디스크 확인 및 파티션 생성

```bash
sudo -i
lsblk
wipefs -n /dev/sdb
fdisk /dev/sdb
```

fdisk 입력 순서 (DOS 파티션 테이블 기준): n → p → 1 → Enter → Enter → w.

```bash
lsblk
mkfs.ext4 /dev/sdb1
mkdir -p /var/lib/docker
mount /dev/sdb1 /var/lib/docker
df -h /var/lib/docker
```


포맷은 기존 데이터를 삭제한다. 신규 디스크임을 확인하고 실행하며 이미 구성한 디스크에는 다시 실행하지 않는다.


## 5-2. UUID 기반 영구 마운트

```bash
blkid /dev/sdb1
grep /var/lib/docker /etc/fstab
```

등록 내용이 없을 때만 root 셸에서 한 번 실행한다.

```bash
echo "UUID=$(blkid -s UUID -o value /dev/sdb1) /var/lib/docker ext4 defaults 0 2" >> /etc/fstab
systemctl daemon-reload
findmnt --verify
mount -a
```

실제 등록 결과:

```txt
UUID=a79824fa-cae2-4108-9e2f-d58230e27fa4 /var/lib/docker ext4 defaults 0 2
Success, no errors or warnings detected
```

| fstab 항목 | 의미 |
| --- | --- |
| UUID | 마운트할 파일시스템 식별자 |
| /var/lib/docker | 마운트 위치 |
| ext4 | 파일시스템 종류 |
| defaults | 기본 마운트 옵션 |
| 0 | dump 백업 비활성화 |
| 2 | 루트 파일시스템 이후 검사 |

## 5-3. 재부팅 후 검증

```bash
reboot
```

다른 로그인 세션 때문에 재부팅이 차단되면 작업 저장 및 로그아웃을 먼저 진행한다. 본인 전용 VM이고 작업을 모두 저장했다면 systemctl reboot -i로 재부팅할 수 있다.

재접속 후:

```bash
df -h /var/lib/docker
```

실제 결과:

```txt
Filesystem      Size  Used Avail Use% Mounted on
/dev/sdb1        98G  2.1M   93G   1% /var/lib/docker
```

재부팅 후 자동 마운트 정상 확인.

## 5-4. Docker 공식 APT 저장소 등록

```bash
sudo apt update
sudo apt install ca-certificates curl
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc
```

```bash
sudo tee /etc/apt/sources.list.d/docker.sources <<EOF
Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: $(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}")
Components: stable
Architectures: $(dpkg --print-architecture)
Signed-By: /etc/apt/keyrings/docker.asc
EOF
sudo apt update
```

실제 저장소: resolute/stable amd64. APT 업데이트 성공 확인.

## 5-5. Docker Engine 설치 및 검증

```bash
sudo apt install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
docker version
```

| 패키지 | 역할 |
| --- | --- |
| docker-ce | Docker Engine |
| docker-ce-cli | Docker 명령어 인터페이스 |
| [containerd.io](http://containerd.io) | 컨테이너 런타임 |
| docker-buildx-plugin | 이미지 빌드 도구 |
| docker-compose-plugin | 다중 컨테이너 서비스 관리 |

실제 결과: Client와 Server 모두 29.10.1, containerd v2.4.2. 엔진 실행 및 sudo 없는 접근 확인.

추가 확인 명령어 (결과 미확인):

```bash
sudo systemctl enable --now docker
docker compose version
docker run --rm hello-world
```

## 5-6. Docker 29 저장 위치 확인

```bash
docker info | grep -E "Storage Driver|driver-type|Docker Root Dir"
df -h /var/lib/docker /var/lib/containerd
sudo containerd config dump | head -20
sudo cat /etc/containerd/config.toml
sudo systemctl cat docker | grep ExecStart
```

실제 확인 결과:

```txt
Storage Driver: overlayfs
 driver-type: io.containerd.snapshotter.v1
Docker Root Dir: /var/lib/docker
root = '/var/lib/containerd'
state = '/run/containerd'
ExecStart=/usr/bin/dockerd -H fd:// --containerd=/run/containerd/containerd.sock
```

| 경로 | 실제 사용 디스크 | 데이터 |
| --- | --- | --- |
| /var/lib/docker | /dev/sdb1 | Docker 볼륨 및 관리 데이터 |
| /var/lib/containerd | /dev/sda1 | 이미지 및 컨테이너 스냅샷 |

이번 실습에서는 /var/lib/docker 전용 마운트까지만 유지하기로 했다. containerd 저장 경로 이전은 생략하였다. 모든 이미지까지 전용 디스크에 보관하려면 별도 설정이 필요하다.

## 5-7. 호스트네임 및 사용자 권한 (설정 방법)

호스트네임 docker01은 예시이며 실제 변경 여부는 아직 확인되지 않았다.

```bash
hostnamectl
sudo hostnamectl set-hostname docker01
sudo vi /etc/hosts
```

기존 127.0.1.1 hostos01 항목이 있다면 127.0.1.1 docker01로 변경한다. 다른 항목은 유지한다.

```bash
groups
sudo usermod -aG docker kevin
newgrp docker
docker ps
```

이미 docker version이 sudo 없이 Server 정보까지 출력되므로 현재 접근 권한은 정상이다. 그룹 추가는 필요할 때만 수행하고 docker 그룹 등록 여부는 groups로 확인한다.

## 6. 트러블슈팅

| 문제 | 원인 | 해결 방법 |
| --- | --- | --- |
| /dev/sub1 마운트 실패 | 디스크 이름 오타 | /dev/sdb1로 수정 |
| VM 콘솔 복사 불가 | 콘솔 클립보드 제한 | MobaXterm SSH 접속 |
| UUID 직접 입력 불편 | 긴 문자열 | blkid -s UUID -o value 사용 |
| 재부팅 차단 | 다른 로그인 세션 존재 | 저장 및 로그아웃 후 재부팅 |
| docker 명령어 없음 | 엔진 미설치 | 공식 APT 패키지 설치 |
| doker version 실패 | 명령어 오타 | docker version |
| 이미지가 OS 디스크 사용 | containerd 이미지 저장소 | 필요 시 containerd root 이전; 이번에는 생략 |

## 7. 최종 체크리스트

- [x] 100GB 전용 디스크 구성 및 EXT4 포맷
- [x] /var/lib/docker 마운트 및 UUID 영구 등록
- [x] 재부팅 후 자동 마운트 검증
- [x] Docker 공식 저장소 등록 및 설치
- [x] Docker Client 및 Server 확인
- [x] Docker와 containerd 저장 경로 확인
- [x] sudo 없는 docker version 실행 확인
- [ ] Docker Compose 버전 확인
- [ ] 호스트네임 변경 결과 및 그룹 등록 확인
- [ ] hello-world 컨테이너 실행 테스트

## 참고 자료

- [Docker 공식 Ubuntu 설치 문서](https://docs.docker.com/engine/install/ubuntu/)
- [Docker 데몬 데이터 디렉터리](https://docs.docker.com/engine/daemon/)
- [Kubernetes Pod 공식 문서](https://kubernetes.io/ko/docs/concepts/workloads/pods/)

---

[과목 목차로 돌아가기](/library/docker/)
