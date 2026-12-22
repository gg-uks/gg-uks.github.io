---
title: "Kubernetes 1일차: 클러스터 아키텍처와 노드 구축 준비"
date: 2026-12-21 00:00:00 +0900
categories: [Kubernetes]
tags: [kubernetes, control-plane, etcd, pod, virtualbox, ssh, swap, ntpsec, containerd, cri, cgroup, troubleshooting]
study_order: 10
permalink: /posts/kubernetes-day-1/
---

Docker와 Swarm 학습을 바탕으로 Kubernetes의 제어 구조를 이해하고, 첫 번째 Control Plane 노드의 운영체제와 네트워크를 준비했다. 실제 실습은 Ubuntu VM의 고정 IP 충돌 해결, SSH 접속, Swap 비활성화, 시간 동기화, containerd CRI 활성화와 systemd cgroup 설정 수정까지 진행했다. kubeadm·kubelet·kubectl 패키지는 v1.37.1로 통일 및 고정했다. Control Plane 초기화와 일반 사용자 kubeconfig 설정, Worker 1~3 등록을 확인했다. CNI 설치 및 Node Ready 전환은 아직 확인되지 않았다.

[일차별 Kubernetes 학습 기록](/study/kubernetes/) · [Kubernetes 핵심 키워드](/library/kubernetes/) · [Docker 학습 기록](/study/docker/)

## 1일차 학습 요약

**학습 범위:** Kubernetes 핵심 구조와 Pod 네트워크를 이해하고, Ubuntu VM의 설치 전 설정을 준비했다. Control Plane 초기화와 일반 사용자 kubeconfig 설정, Worker 1~3 등록을 확인했다. CNI 설치 및 Node Ready 전환은 아직 확인되지 않았다. 아래 명령은 실제 확인 명령과 추가 검증 명령을 구분한다.

| 구분 | 핵심 개념 | 왜 필요한가 |
| --- | --- | --- |
| Control Plane | API Server, Controller Manager, Scheduler, etcd | 클러스터의 선언된 목표 상태와 실행 위치를 관리 |
| Worker Node | kubelet, CRI 런타임, Pod | 배포된 애플리케이션 실행 및 상태 보고 |
| Pod / Sidecar | 배치 단위와 밀접한 컨테이너의 네트워크·볼륨 공유 | 함께 실행할 구성 요소와 독립 확장할 서비스를 분리 |
| CNI / Service / CoreDNS | Pod 네트워크, 안정적인 접근점, 이름 해석 | Pod IP가 변경되어도 서비스 간 접근을 유지 |
| etcd HA | Stacked / External etcd, 과반수 합의 | 제어 영역의 상태 저장과 장애 대응 |
| Self-healing / Bin-packing / Storage orchestration | 상태 복구, 자원과 제약을 고려한 노드 배치, 저장소 연결 | 선언적 운영, 자원 활용, 데이터 관리 |
| Label / Annotation | 리소스 선택용 메타데이터와 부가 정보 | 서비스 선택, 자동화 및 설정 전달 |

### 실습 순서 및 확인 상태

| 순서 | 설정·학습 내용 | 필요한 이유 | 확인 명령 및 결과 |
| --- | --- | --- | --- |
| 1 | Ubuntu VM 설치 | Control Plane을 실행할 OS 준비 | 부팅 및 로그인 성공 |
| 2 | NAT·Host-only, 고정 IP | 외부 다운로드와 노드 간 통신 분리 | `ip -br addr` · IPv4 할당 확인 |
| 3 | IP 충돌 해결 및 SSH | 중복 IP 제거, 원격 관리 | DHCP 서버 주소 변경 및 재시작, 임시 SSH 접속 성공; 직접 접속 재확인 |
| 4 | Hostname 및 방화벽 | 노드 식별, 필요한 통신 허용 | `hostnamectl`, `sudo ufw status` · 실습 방화벽 inactive 확인 |
| 5 | Swap 비활성화 | 이번 실습의 kubelet 기본 메모리 정책 충족 | `free -h`, `swapon --show` · Swap 0B, 서비스 활성화 확인 |
| 6 | NTPsec·시간대 | 인증 및 로그 시간 기준 유지 | `ntpwait -v` · OK 확인; 최종 timedatectl 재확인 |
| 7 | overlay, br_netfilter | 파일시스템 구성 및 브리지 필터링 연동 | `lsmod` · 로드 결과 확인 필요 |
| 8 | IP Forwarding 및 Bridge Netfilter | 패킷 전달과 필터링 | `sysctl net.ipv4.ip_forward` · 초기 0 확인; 설정값 3개 검증 필요 |
| 9 | 재부팅 후 설정 확인 | 영구 설정 검증 | IP·Swap·NTP·모듈·sysctl 재확인 예정 |
| 10 | containerd CRI 및 cgroup Driver | kubelet의 런타임 통신 및 자원 관리 방식 통일 | containerd 실행·자동 시작 및 CRI ok 확인; runc 옵션 true 수정 확인, 최종 재시작 검증 필요 |
| 11 | kubeadm·kubelet·kubectl 버전 통일 및 Hold | 수업 버전 통일 및 자동 패키지 변경 방지 | 세 도구 v1.37.1 확인, Hold 완료 |
| 12 | kubelet 재시작 | 노드 에이전트 서비스 점검 및 장애 대응 | restart 명령 실행 확인, 서비스 상태 및 Node Ready 추가 검증 |

## 1. Kubernetes와 Docker Swarm

| 구분 | Docker Swarm | Kubernetes |
|---|---|---|
| 제어 영역 | Manager | Control Plane |
| 실행 호스트 | Worker Node | Worker Node |
| 실행 단위 | Task/Container | Pod |
| 워크로드 관리 | Service | Deployment 등 |
| 접근 지점 | Service의 VIP 등 | Service의 ClusterIP 등 |
| 네트워크 | Overlay 등 | CNI 플러그인으로 Pod 네트워크 구성 |

역할 중심으로 비교한 표이며 두 도구의 리소스가 일대일 대응하는 것은 아니다.

~~~text
Cluster
  ├─ Control Plane
  └─ Worker Node (VM 또는 물리 서버)
      ├─ Pod A
      │   ├─ Container 1
      │   └─ Container 2
      └─ Pod B
          └─ Container 3
~~~

Worker Node는 컨테이너 하나가 아니라 여러 Pod를 실행할 수 있는 호스트다. Pod는 하나 이상의 컨테이너가 네트워크 네임스페이스 등을 공유하는 Kubernetes의 실행 단위다. 컨테이너 이미지는 Docker 등의 빌드 도구로 만들 수 있고 Kubernetes는 CRI 호환 런타임(예: containerd 또는 CRI-O)을 통해 실행을 관리한다.

### Pod를 사용하는 이유와 컨테이너 식별

Pod는 Kubernetes가 배치하는 가장 작은 실행 단위다. 기본적으로 컨테이너 하나를 하나의 Pod에 넣고, 서로 밀접하게 협력하는 컨테이너는 같은 Pod에 묶을 수 있다.

| 같은 Pod에 묶는 이유 | 설명 |
| --- | --- |
| 함께 배치 | 같은 Worker Node에서 실행되고 Pod 단위로 생성·삭제된다. |
| 네트워크 공유 | 같은 Pod IP와 포트 공간을 사용하고 localhost로 서로 통신한다. |
| 저장소 공유 | 동일한 볼륨을 각 컨테이너에 마운트하면 파일을 공유할 수 있다. |
| 보조 기능 분리 | Nginx와 로그 수집용 Sidecar처럼 주 애플리케이션을 보조한다. |

Frontend, Backend, DB처럼 각각 독립적으로 확장하거나 배포할 필요가 있는 서비스는 보통 별도 Pod로 분리한다. 동일 Pod의 컨테이너도 개별적으로 재시작될 수 있다.

~~~text
Worker Node
├─ web-pod (10.244.1.2)
│  ├─ nginx :80
│  └─ log-sidecar
└─ api-pod (10.244.1.3)
   └─ backend :8080
~~~

위 예시에서 nginx와 log-sidecar는 같은 IP를 공유하지만 컨테이너 이름과 런타임의 Container ID가 각각 다르다. 같은 포트와 주소를 동시에 바인딩할 수 없다는 점에 주의한다.

| 구분 | Docker | Kubernetes |
| --- | --- | --- |
| 관리 단위 | Container | Pod |
| 컨테이너 식별 | Container 이름 또는 ID | Namespace + Pod 이름 + Container 이름 |
| 기본 IP 할당 | 일반적인 bridge에서는 컨테이너별 IP | 일반적인 Pod 네트워크에서는 Pod별 IP |
| 컨테이너 접속 | docker exec | kubectl exec -c |

실습용 예시 (클러스터와 해당 Pod가 생성된 이후 실행):

~~~bash
kubectl get pods -o wide
kubectl describe pod web-pod
kubectl exec -it web-pod -c nginx -- sh
~~~

- `-o wide`: Pod IP와 배치 노드를 확인한다.
- `-c nginx`: Pod 안에서 접속할 컨테이너를 지정한다.
- 다른 Namespace에 있다면 `-n 네임스페이스명`을 추가한다.

### Pod 네트워크와 통신 유형

일반적인 Kubernetes 네트워크에서는 Pod마다 클러스터 내 고유한 IP를 가지며, CNI를 통해 같은 노드뿐만 아니라 다른 노드의 Pod에도 직접 통신할 수 있는 경로를 구성한다.

~~~text
Worker Node 1               Worker Node 2
┌──────────────────┐        ┌──────────────────┐
│ Pod A 10.244.1.2 │◄──────►│ Pod C 10.244.2.2 │
│       ↕          │        │                  │
│ Pod B 10.244.1.3 │        │                  │
└────────┬─────────┘        └────────┬─────────┘
         └──── CNI 기반 네트워크 ────┘
                  ↕
             외부 네트워크
~~~

예시 IP와 논리적 통신 경로를 나타낸 구성도이며 실제 구축 결과가 아니다.

| 통신 유형 | 접근 방식 | 핵심 |
| --- | --- | --- |
| Container to Container | localhost:80 | 같은 Pod 내부의 공유 네트워크 |
| Pod to Pod (같은 노드) | 상대 Pod IP:포트 | 노드 내부의 CNI 네트워크 |
| Pod to Pod (다른 노드) | 상대 Pod IP:포트 | CNI가 구성한 노드 간 전달 경로 |
| Pod to Node | Node IP:포트 | 노드의 서비스에 접근 (라우팅·방화벽 허용 필요) |
| Pod to External | 외부 IP 또는 DNS | 외부 경로 및 필요 시 SNAT/MASQUERADE |
| External to Pod | NodePort, LoadBalancer 또는 Ingress 등 | 외부에 노출된 서비스로 접근 |

기본 Pod 네트워크 모델은 같은 클러스터의 Pod 간 통신에 주소 변환(NAT)이 필요하지 않도록 구성한다. 외부 통신에는 환경에 따라 SNAT가 사용될 수 있다. 실제 통신 가능 여부는 CNI, 라우팅, 방화벽 및 NetworkPolicy에 따라 달라진다.

#### CNI와 IP Forwarding의 관계

| 구성 요소 | 기능 |
| --- | --- |
| CNI | Pod 네트워크 인터페이스, IP 할당 및 통신 경로 등을 구성하는 표준 인터페이스와 플러그인 생태계 |
| IP Forwarding | Linux 커널이 인터페이스 사이에서 IPv4 패킷을 전달할 수 있게 하는 설정 |
| Service | 변경될 수 있는 Pod IP를 대신하는 안정적인 접근 지점 |
| CoreDNS | Service 이름 등을 IP로 해석하는 클러스터 DNS |

Docker Swarm의 Overlay Network처럼 노드 간 워크로드 통신을 구성하지만 Kubernetes의 CNI는 반드시 오버레이를 사용하는 것은 아니다. Calico, Flannel, Cilium 등 플러그인과 설정에 따라 라우팅, 터널링 등의 구현 방식이 달라진다.

**통신 예시:** Pod A에서 Pod C로 요청하면 노드의 네트워크 경로를 통해 목적지 노드로 전달되고, 해당 노드에서 목적지 Pod로 도착한다. 일반적인 Linux 라우팅 기반 구성에서는 이 과정에서 IP Forwarding이 필요하다. 단, IP Forwarding을 1로 바꾸는 것만으로 Pod 네트워크가 완성되는 것은 아니다.

**정리:** Pod는 배포 단위, CNI는 Pod 네트워크 구성, IP Forwarding은 커널 패킷 전달, Service는 안정적인 접근 지점이다. Pod IP는 재생성 시 변경될 수 있으므로 애플리케이션 간 지속적인 접근에는 일반적으로 Service 이름을 사용한다.

참고: [Pod 공식 문서](https://kubernetes.io/docs/concepts/workloads/pods/) · [Kubernetes 네트워크 모델](https://kubernetes.io/docs/concepts/services-networking/) · [kubectl exec](https://kubernetes.io/docs/reference/kubectl/generated/kubectl_exec/)

## 2. Control Plane의 역할

| 구성 요소 | 담당 역할 |
|---|---|
| kube-apiserver | Kubernetes API 요청의 중앙 진입점 |
| etcd | 클러스터 리소스 상태 저장 |
| kube-controller-manager | 제어 루프를 실행하여 목표 상태를 유지 |
| kube-scheduler | 배정되지 않은 Pod가 실행될 노드 선택 |
| kubelet | 각 노드에서 Pod 생성·상태 보고 및 런타임 관리 |
| kube-proxy | 일반적인 구성에서 Service 접근을 위한 네트워크 규칙 관리 |

### 제어 영역과 실행 흐름

![Kubernetes API Server, Controller Manager, Scheduler, etcd와 Worker Node 실행 흐름](/assets/images/kubernetes/day1-architecture.svg)

[Mermaid 원본 코드](/assets/images/kubernetes/day1-architecture.mmd)

제어 흐름을 나타낸 학습용 예시이며 실제 애플리케이션 트래픽 경로와 구분한다.

### API Server와 Controller의 차이

Spring MVC의 Controller는 요청을 받아 처리하는 웹 애플리케이션의 진입부에 가깝다. Kubernetes Controller는 API 요청을 직접 받는 앞단이 아니라 리소스의 목표 상태와 실제 상태를 맞추는 자동 제어 루프다. 웹 요청 진입점과 비교하면 Kubernetes에서는 API Server가 더 가까운 역할이다.

~~~text
kubectl → API Server ↔ etcd
             ↑   ↕  List/Watch 및 API 요청
             ├─ Controller
             ├─ Scheduler
             └─ Kubelet (각 노드)
~~~

Deployment 등의 리소스에서 복제본 3개를 요청했는데 실제 Pod가 2개이면, 관련 컨트롤러가 API Server를 통해 차이를 확인하고 필요한 리소스 생성을 요청한다. Scheduler는 새 Pod를 노드에 배정하고 kubelet이 런타임을 통해 실제 실행한다.

Controller는 보통 List/Watch를 이용해 현재 리소스 목록과 변경 이벤트를 받아 관찰한다. 바뀐 상태를 지속적으로 반영하지만 모든 구성 요소가 직접 서로 통신하거나 매순간 API를 다시 호출하는 것은 아니다. Hub-Spoke 관점에서는 API Server가 중앙 API 연결점에 가깝다.

### Static Pod

kubeadm 기반 클러스터에서는 API Server, Scheduler, Controller Manager가 Control Plane 노드의 Static Pod로 실행된다. 내부 etcd 구성인 경우 etcd도 포함된다. kubelet이 로컬 매니페스트 디렉터리를 감시하여 이를 시작한다.

~~~text
/etc/kubernetes/manifests/
  kube-apiserver.yaml
  kube-controller-manager.yaml
  kube-scheduler.yaml
  etcd.yaml  # 내부 etcd 구성일 때
~~~

이번 실습의 kubeadm init 로그에서 위 경로에 Static Pod 매니페스트가 생성된 것을 확인했다.

### Annotation과 Label

Spring의 @Annotation은 코드에 메타데이터를 선언하고 프레임워크가 읽어 동작에 활용할 수 있다. Kubernetes Annotation은 리소스의 metadata.annotations에 문자열 키와 값을 넣는 방식이다. 이를 읽는 별도의 컨트롤러나 도구가 의미를 구현했을 때 기능으로 동작할 수 있으며, 임의의 Annotation이 자체적으로 실행되는 것은 아니다.

~~~yaml
apiVersion: v1
kind: Pod
metadata:
  name: example
  labels:
    app: web
  annotations:
    example.com/description: "학습용 메타데이터"
spec:
  containers:
    - name: web
      image: nginx
~~~

Label은 Service selector 등의 리소스 선택에 활용하고, Annotation은 설명이나 도구별 설정 등 부가 정보를 기록한다. 위 YAML은 이해를 위한 예시로 실제 배포하지 않았다.

### gVisor와 kube-proxy

gVisor는 일반적인 컨테이너 실행보다 격리를 강화하려는 샌드박스 기술이다. runsc는 OCI 실행 인터페이스, Sentry는 애플리케이션의 시스템 호출을 처리하는 사용자 공간 커널, Gofer는 파일시스템 접근을 중개하는 역할을 맡는다. 호환성과 성능을 검토해야 하며 이번에는 개념만 학습했다.

kube-proxy 모드는 Service에 대한 트래픽 전달 규칙을 어떤 방식으로 구현하는지에 관한 설정이다. Linux에서는 Kubernetes 버전에 따라 iptables, IPVS, nftables 등이 제공되므로 실제 설치 버전의 지원 상태를 확인한다. 일반적인 구성에서 kube-proxy는 HTTP 요청을 처리하는 Spring Controller나 Ingress Controller와 다르다.

### 헷갈리기 쉬운 개념 정리

| 질문 | 정확한 의미 |
| --- | --- |
| Controller가 Spring Controller와 같은가? | 아니다. Kubernetes Controller는 목표 상태와 현재 상태의 차이를 조정하는 제어 루프이고, API Server가 API 요청 진입점이다. |
| API Server를 통해 상태를 감시한다는 뜻은? | 일반적으로 List/Watch 및 API 요청으로 변경 사항을 관찰한 뒤 조정한다. |
| API Server가 Pod인가? | kubeadm 기반 설치에서 API Server 등 제어 구성 요소는 Static Pod로 실행된다. |
| kubectl run과 docker run은 동일한가? | kubectl run은 Pod 리소스를 만들고, docker run은 Docker 컨테이너를 실행한다. |
| Annotation은 Java의 @Annotation과 같은가? | 둘 다 메타데이터 개념이지만, Kubernetes는 metadata.annotations에 문자열 값을 저장하며 이를 해석하는 도구가 있을 때 해당 기능이 작동한다. |
| Secret의 Base64는 암호화인가? | Base64는 인코딩일 뿐이다. 민감 정보는 RBAC, 저장 시 암호화 등의 정책으로 보호해야 한다. |
| gVisor와 kube-proxy는 무엇인가? | gVisor는 런타임 격리를 강화하는 기술이며 kube-proxy는 일반적으로 Service 트래픽 전달 규칙을 구성한다. |

참고: [Kubernetes 구성 요소](https://kubernetes.io/docs/concepts/overview/components/) · [Controller](https://kubernetes.io/docs/concepts/architecture/controller/) · [Annotation](https://kubernetes.io/docs/concepts/overview/working-with-objects/annotations/) · [Secret](https://kubernetes.io/docs/concepts/configuration/secret/)

## 컨테이너 런타임 한눈에 정리: CRI · OCI · containerd

강의의 Container Runtime 개념을 실제 1일차 containerd 설정과 연결하여 정리한다. 먼저 Kubernetes는 컨테이너를 직접 만드는 엔진이 아니라, 어떤 Pod를 어디서 어떤 상태로 실행할지 관리하는 오케스트레이션 도구라는 점을 이해해야 한다.

![CRI와 OCI를 구분한 Kubernetes 컨테이너 런타임 실행 흐름](/assets/images/kubernetes/kubernetes-container-runtime-flow.svg)

[Mermaid 편집용 원본](/assets/images/kubernetes/kubernetes-container-runtime-flow.mmd)

**우리 실습의 실행 경로:** kubectl → kube-apiserver → kubelet → CRI → containerd → runc → Linux 커널. 실제로는 스케줄러가 Pod의 노드를 먼저 배정하고, containerd가 shim 등을 통해 OCI 런타임에 생명주기 작업을 위임한다. 아래 흐름은 역할 이해를 위해 단순화한 것이다.

### 1. Pod 생성 요청부터 컨테이너 실행까지

| 단계 | 구성 요소 | 하는 일 |
| --- | --- | --- |
| 1 | kubectl · kube-apiserver | Pod 매니페스트를 API에 제출하고 원하는 상태를 기록 |
| 2 | kube-scheduler | 조건과 자원을 고려해 실행할 Node를 선정 |
| 3 | kubelet | 배정된 Pod의 명세를 감시하고 런타임에 실행 요청 |
| 4 | CRI (gRPC) | Pod sandbox, 이미지, 컨테이너 생성/시작/정지 등을 요청하는 공통 API |
| 5 | containerd (상위 런타임) | 이미지 가져오기·해제, 스냅샷, 컨테이너 및 sandbox 생명주기 관리 |
| 6 | runc (하위 OCI 런타임 예시) | OCI 설정에 맞춰 Linux 프로세스의 격리·자원 제한을 구성하고 실행 |
| 7 | Linux Kernel | namespace(격리), cgroups(자원 제어), mount/rootfs(파일시스템 격리) 제공 |

### 2. CRI는 왜 만들어졌을까?

초기 Kubernetes에서는 Docker와 rkt 등 런타임별 구현을 kubelet에 직접 통합해야 했다. 런타임을 추가하거나 변경할 때마다 kubelet 코드가 달라지는 결합 문제가 있었다. CRI를 도입하면서 kubelet은 표준 gRPC 요청만 보내고, 각 런타임이 그 인터페이스를 구현하도록 분리할 수 있게 되었다.

| 시점 | 변화 | 의미 |
| --- | --- | --- |
| 초기 | Docker/rkt 등의 런타임별 통합 | kubelet이 런타임에 강하게 의존 |
| Kubernetes v1.5 (2016) | CRI 도입 | 런타임별 통합 코드를 공통 인터페이스로 분리 |
| CRI 도입 과도기 | dockershim, CRI-containerd, rktshim | Docker 및 다른 런타임과 CRI를 연결하는 구현들. 현재 권장 구성과 구분 |
| v1.20 | 내장 dockershim 사용 중단(deprecation) 예고 | Docker Engine 연동 방식 전환 시작 |
| v1.23 | CRI v1 안정화 | 표준 CRI API 안정 버전 |
| v1.24 | 내장 dockershim 제거 | Docker Engine을 직접 연동하려면 외부 cri-dockerd 필요 |
| v1.26 이후 | CRI v1 API 지원 필수 | 지원하지 않는 런타임으로는 kubelet 노드 등록 불가 |

**Docker가 사라진 것은 아니다.** 제거된 것은 kubelet에 포함되었던 dockershim이다. Docker로 빌드한 호환 이미지는 containerd나 CRI-O에서도 실행할 수 있다. Kubernetes가 특정 런타임만 강제하는 것도 아니며, 이번 실습에서는 containerd를 선택했다.

### 3. CRI와 OCI는 무엇이 다를까?

| 구분 | CRI (Container Runtime Interface) | OCI (Open Container Initiative) |
| --- | --- | --- |
| 표준화 대상 | kubelet과 컨테이너 런타임 사이의 호출 API | 컨테이너 이미지, 배포 및 실행 규격 |
| 핵심 질문 | Kubernetes가 런타임을 어떻게 호출하지? | 이미지 형식과 컨테이너 실행을 어떻게 호환시키지? |
| 연동 예시 | kubelet → containerd의 CRI 플러그인 | containerd → runc 등의 OCI 런타임 |
| 비유 | 주문서·호출 인터페이스 | 제품 및 조립 규격 |

OCI에는 Image, Runtime, Distribution Specification이 있다. runc는 OCI Runtime Specification을 구현하는 대표적인 저수준 런타임이며, OCI 자체는 런타임 프로그램이 아니라 표준을 정의하는 프로젝트다.

### 4. Docker Engine과 Kubernetes의 차이

| 실행 방식 | 실행 흐름 |
| --- | --- |
| Docker CLI | docker CLI → dockerd(Docker Engine) → containerd → runc → Linux |
| 현재 Kubernetes 실습 | kubelet → CRI → containerd → runc → Linux |
| Kubernetes에서 Docker Engine 사용 | kubelet → CRI → cri-dockerd → dockerd → containerd → runc → Linux |
| 다른 CRI 구현 | kubelet → CRI-O → OCI 호환 런타임 → Linux |

Docker Engine은 빌드·이미지·네트워크·볼륨 등을 관리하는 기능을 제공하고 내부에서 containerd 등을 사용한다. containerd 자체도 독립적으로 설치할 수 있기 때문에 Kubernetes에서 반드시 Docker Engine을 설치할 필요는 없다. runc는 일반적으로 컨테이너 실행의 저수준 작업을 수행하며, 상위 런타임이 컨테이너 생명주기를 관리한다.

### 5. 그래서 우리가 containerd에서 바꾼 설정은?

| 설정 | 이유 |
| --- | --- |
| /etc/containerd/config.toml의 disabled_plugins에서 cri 제거 | kubelet이 CRI API를 사용할 수 있도록 활성화 |
| runc.options의 SystemdCgroup = true | kubelet과 런타임의 cgroup 관리 방식이 systemd와 일치하도록 구성 |
| overlay · br_netfilter 및 sysctl 설정 | 실습의 이미지 파일시스템 및 Pod 네트워크 동작에 필요한 커널 기능 준비 |

cgroups는 CPU·메모리 등의 자원 관리를 제공하는 커널 기능이고, systemd는 그 cgroups 계층을 관리하는 방식이다. cgroups 자체를 systemd로 교체하는 것이 아니다. 두 가지 containerd 설정은 같은 파일에 있어도 서로 다른 TOML 위치에 작성한다. 구체적인 버전별 설정 경로와 오류 해결 명령은 이 일차의 containerd 설정 실습을 참고한다.

~~~bash
# 각 노드에서 런타임 확인
containerd --version
sudo systemctl is-active containerd
sudo ctr plugins ls | grep cri
sudo containerd config dump | grep SystemdCgroup

# crictl 설치 및 endpoint 설정 확인 전제
sudo crictl --runtime-endpoint unix:///run/containerd/containerd.sock info

# 클러스터 초기화 이후, 관리용 kubeconfig가 있는 곳에서
kubectl get nodes -o wide
kubectl get nodes -o custom-columns='NAME:.metadata.name,RUNTIME:.status.nodeInfo.containerRuntimeVersion'
~~~

**CKA 핵심:** kubelet은 실행을 지시하고 CRI는 인터페이스, containerd는 런타임, runc는 OCI 실행기, cgroups와 namespaces는 Linux 커널 기능이다. 서비스가 active라도 CRI 상태와 올바른 cgroup 옵션까지 확인해야 한다.

참고: [CRI 도입 (Kubernetes)](https://kubernetes.io/blog/2016/12/container-runtime-interface-cri-in-kubernetes/) · [CRI API](https://kubernetes.io/docs/concepts/containers/cri/) · [Dockershim 제거 FAQ](https://kubernetes.io/blog/2022/02/17/dockershim-faq/) · [Container Runtimes](https://kubernetes.io/docs/setup/production-environment/container-runtimes/) · [OCI 표준](https://opencontainers.org/about/overview/)


## 3. etcd 고가용성 구성

etcd는 API Server가 리소스 설정 및 상태를 기록하는 분산 키-값 저장소다. Control Plane 및 데이터 저장소의 가용성을 높이기 위한 두 가지 구성을 비교했다.

~~~text
[Stacked etcd]
Worker nodes / kubectl
        ↓
API Load Balancer :6443
        ↓
CP1 + etcd1 | CP2 + etcd2 | CP3 + etcd3
               etcd peer 통신

[External etcd]
Worker nodes / kubectl
        ↓
API Load Balancer :6443
        ↓
CP1          | CP2          | CP3
        ↓ etcd client 연결
etcd1        | etcd2        | etcd3
~~~

| 항목 | Stacked etcd | External etcd |
|---|---|---|
| 배치 | Control Plane과 etcd 멤버 동일 노드 | 별도 etcd 전용 노드 |
| 3멤버 예시 | 제어 노드 3대 | 제어 노드 3대 + etcd 3대 |
| 운영 | 비교적 단순 | 관리 대상 및 비용 증가 |
| 장애 영향 | 한 노드 장애로 API 구성 요소와 etcd 멤버 동시 영향 | 저장소와 제어 노드 장애 영역 분리 |

| 멤버 수 | 필요한 과반수 | 허용 가능한 멤버 장애 |
|---:|---:|---:|
| 1 | 1 | 0 |
| 2 | 2 | 0 |
| 3 | 2 | 1 |
| 5 | 3 | 2 |

| 기본 포트 | 의미 |
|---|---|
| TCP 6443 | API Server |
| TCP 2379 | etcd 클라이언트 |
| TCP 2380 | etcd peer |

API Load Balancer는 애플리케이션용 LoadBalancer Service가 아니라 Control Plane 접근을 위한 진입점이다. etcd 고가용성은 이론 학습이며 실제 HA 설치는 수행하지 않았다.

## 4. 설치 준비: VM 및 네트워크

![Ubuntu VM 설치부터 커널 설정과 재부팅 검증까지 진행 순서](/assets/images/kubernetes/day1-setup.svg)

[Mermaid 원본 코드](/assets/images/kubernetes/day1-setup.mmd)

초록색: 결과 확인 · 주황색: 검증 필요 · 회색: 다음 실습.

Windows VirtualBox에서 Ubuntu Desktop VM을 설치했다. GPT 디스크에서 BIOS 방식 GRUB 설치가 실패하는 문제가 발생했고, 새 실습 VM의 UEFI 부팅 설정을 맞춰 운영체제 설치를 진행했다. 기존 데이터가 있는 디스크를 삭제하거나 이미 정상 부팅되는 VM의 펌웨어 모드를 무작정 변경하면 안 된다.

| 인터페이스 역할 | 설정 |
|---|---|
| NAT | 외부 인터넷 및 패키지 저장소 접근 |
| Host-only | 동일 호스트 내 VM 및 호스트와의 내부 통신 |
| Control Plane 주소 | Host-only의 고정 IP |
| Worker 주소 | 추후 중복되지 않는 고유 IP 할당 |

공개 기록의 VM 이름, 사용자 이름, 네트워크 대역, 접속 주소는 예시로 바꾸었다. 예시 주소를 적용하려면 실제 Host-only 서브넷과 DHCP 할당 범위를 먼저 확인하고 주소를 자신의 환경에 맞춰 지정한다.

### 4-1. 고정 IPv4 주소 등록

노드 간 통신에 사용할 IP가 재부팅 후에도 유지되어야 한다. NAT 쪽 기본 라우트를 유지하도록 Host-only 연결에 기본 게이트웨이와 DNS를 설정하지 않는다.

~~~bash
nmcli connection show
ip -br addr

# 예시: Host-only 연결 프로필과 서브넷에 맞게 변수 수정
HOSTONLY_PROFILE="Wired connection 1"
LAB_IP="192.168.57.100/24"

sudo nmcli con mod "$HOSTONLY_PROFILE" \
  ipv4.method manual \
  ipv4.addresses "$LAB_IP" \
  ipv4.gateway "" \
  ipv4.dns "" \
  ipv4.never-default yes \
  connection.autoconnect yes
sudo nmcli con up "$HOSTONLY_PROFILE"
ip -br addr
~~~

| 옵션 | 역할 |
|---|---|
| ipv4.method manual | IPv4 수동 설정 |
| ipv4.addresses | 주소 및 서브넷 |
| ipv4.never-default yes | 이 연결에 기본 경로가 생기지 않도록 지정 |
| connection.autoconnect yes | 자동 연결 |

### 4-2. IP 충돌 트러블슈팅

호스트 전용 인터페이스는 UP이었으나 IPv4가 없었고, 연결 활성화에서 IP configuration could not be reserved 오류가 발생했다. NetworkManager 로그로 확인한 결과 IP 주소를 다른 장치가 사용 중이었다.

~~~bash
sudo journalctl -u NetworkManager -b --no-pager | grep enp0s8 | tail -30
~~~

VirtualBox 내장 DHCP 서버 주소가 사용하려는 고정 IP와 겹치는 경우, DHCP 서버 주소를 충돌하지 않는 주소로 바꾸고 서비스를 재시작한다. DHCP 서비스 변경은 공유 Host-only 망의 다른 VM에도 영향을 줄 수 있다.

~~~powershell
$vbox = "C:\Program Files\Oracle\VirtualBox\VBoxManage.exe"
& $vbox list hostonlyifs
& $vbox list dhcpservers

# 확인한 네트워크 이름과 사용 가능한 예시 IP로 수정
$network = "HostInterfaceNetworking-VirtualBox Host-Only Ethernet Adapter"
& $vbox dhcpserver modify --network=$network --server-ip=192.168.57.99
& $vbox dhcpserver restart --network=$network
& $vbox list dhcpservers
~~~

Ubuntu에서 고정 IP 연결을 다시 활성화한다.

~~~bash
sudo nmcli con up "$HOSTONLY_PROFILE"
ip -br addr
~~~

실습에서 DHCP 서버 주소 변경 후에도 충돌이 발생했으나 DHCP 재시작 후 정상 IPv4 할당을 확인했다. 충돌 감지 기능을 끄지 않고 주소 충돌 원인을 제거했다. Worker 고정 IP는 DHCP 동적 주소 범위와 겹치지 않도록 계획한다.

## 5. SSH 원격 관리

Ubuntu 콘솔에서 서버를 준비하고 Windows PowerShell로 접속한다.

~~~bash
sudo apt install -y openssh-server
sudo systemctl enable --now ssh
systemctl is-active ssh
~~~

~~~powershell
# 예시 계정과 IP
ssh labuser@192.168.57.100
~~~

실습 중 Host-only 접속에 실패하여 정상 동작 중인 NAT를 통해 임시 SSH 경로를 만들었다. VM이 실행 중일 때 다음 예시처럼 Windows loopback에만 연결되도록 한다.

~~~powershell
$vbox = "C:\Program Files\Oracle\VirtualBox\VBoxManage.exe"
& $vbox controlvm "lab-k8s-master" natpf1 "ssh-temp,tcp,127.0.0.1,2222,,22"
ssh -p 2222 labuser@127.0.0.1
~~~

SSH 접속 이후에는 Bash 환경이므로 Windows의 VBoxManage 명령을 그대로 실행할 수 없다. 별도 PowerShell 창에서 호스트 설정을 수행한다. 직접 SSH 접속이 확인되고 임시 경로가 불필요하면 삭제할 수 있다.

~~~powershell
& $vbox controlvm "lab-k8s-master" natpf1 delete ssh-temp
~~~

### Hostname 및 방화벽

고유한 노드 이름과 이름 해석 설정을 확인한다. 노드별 /etc/hosts 매핑은 실제 구축 주소에 맞게 관리한다.

~~~bash
hostnamectl
cat /etc/hosts
sudoedit /etc/hosts
sudo ufw status
~~~

격리된 교육 환경에서는 방화벽 비활성화 후 inactive 상태를 확인했다. 운영 환경에서는 방화벽 전체를 내리지 않고 공식 포트 목록과 CNI의 요구 포트에 따라 필요한 출발지 및 통신만 허용하도록 설정해야 한다.

## 6. Swap 비활성화

kubelet의 기본 동작은 노드에 Swap이 활성화되어 있을 때 시작을 거부하는 것이다. 최신 Kubernetes는 명시적으로 구성된 Linux Swap 사용을 지원하지만 이번 kubeadm 실습에서는 비활성화하는 방식을 선택했다.

~~~bash
free -h
swapon --show
# 사용량과 가용 RAM을 확인한 후
sudo swapoff -a
sudoedit /etc/fstab
~~~

/etc/fstab에 Swap 파일이 등록된 경우 해당 행만 주석 처리한다. 루트 및 EFI 파일시스템 항목은 변경하지 않는다.

~~~text
#/swap.img none swap sw 0 0
~~~

실습에서는 부팅 시 swapoff를 실행하는 systemd 서비스도 등록했다. 아래는 실습에서 사용한 유닛이며 /etc/fstab 등 Swap 활성화 원천을 비활성화하면 일반적으로 별도 서비스는 불필요하다.

~~~bash
sudo tee /etc/systemd/system/swapoff.service >/dev/null <<'EOF'
[Unit]
Description=Turn off all swap
DefaultDependencies=no
After=local-fs.target swap.target

[Service]
Type=oneshot
ExecStart=/sbin/swapoff -a
RemainAfterExit=yes

[Install]
WantedBy=multi-user.target
WantedBy=graphical.target
EOF
sudo systemctl daemon-reload
sudo systemctl enable --now swapoff.service
~~~

~~~bash
systemctl status swapoff.service --no-pager
systemctl is-enabled swapoff.service
free -h
swapon --show
~~~

실제 확인한 결과:

~~~text
Loaded: enabled
Active: active (exited)
ExecStart: status=0/SUCCESS
Swap: 0B 0B 0B
~~~

oneshot 서비스는 명령이 정상 종료되어도 RemainAfterExit=yes이면 active (exited)로 표시된다. 재부팅 후에도 Swap이 0B인지 최종 확인해야 한다.

## 7. NTPsec 시간 동기화

여러 노드의 시스템 시계 오차를 줄여 TLS 인증서 및 시간 기반 인증, 로그 분석, 메트릭을 일관된 시간 기준으로 관리한다. Timezone은 표시할 지역 시간대를 정하는 것이고 NTP는 실제 시스템 시계를 보정하는 것이다.

~~~bash
sudo apt update
sudo apt install -y ntpsec
sudo timedatectl set-timezone Asia/Seoul
sudo systemctl enable --now ntpsec
~~~

서비스를 설치할 때 여러 명령이 한 줄로 붙으면 apt가 다음 명령까지 패키지 이름으로 해석할 수 있다. 각각 별도로 실행한다. 일반적으로 Chrony와 NTPsec 등 시간 동기화 데몬은 중복 실행하지 않는다.

~~~bash
systemctl is-enabled ntpsec
systemctl is-active ntpsec
ntpq -p
ntpwait -v
timedatectl
~~~

| 확인 항목 | 의미 |
|---|---|
| enable --now | 부팅 시 자동 실행 및 즉시 시작 |
| ntpq -p의 별표(*) | 선택된 동기화 서버 |
| reach | 최근 응답 기록을 나타내는 8진수 비트마스크 |
| offset | 서버와의 시간 차이(ms) |
| ntpwait -v | NTP 데몬의 안정적 동기화 상태 확인 |
| timedatectl | 시간대와 시스템 시계 동기화 상태 확인 |

실제로 NTP 서버가 선택됐고 ntpwait -v에서 다음 결과가 확인되었다.

~~~text
Waiting for ntpd to synchronize... OK! (0.0 seconds)
~~~

초기에는 timedatectl에 System clock synchronized: no가 나타났지만, 이후 NTP 데몬 동기화 확인에 성공했다. timedatectl의 최종 yes 출력은 별도로 확인한다.

## 8. 커널 모듈 및 네트워크 사전 설정

### 커널 설정 동작 구성도

![OverlayFS의 이미지 레이어 결합, br_netfilter의 브리지 필터링, IP Forwarding의 노드 간 패킷 전달](/assets/images/kubernetes/kernel-prerequisites.svg)

**설정하는 이유:** containerd가 컨테이너 이미지를 실행할 파일시스템으로 구성하려면 OverlayFS를 사용할 수 있어야 한다. 다른 노드의 Pod 또는 외부 네트워크로 패킷을 보내는 일반적인 Linux 라우팅 기반 CNI는 IPv4 포워딩을 이용하며, 브리지 기반 구성에서 iptables/ip6tables 정책을 브리지 트래픽에도 적용하려면 Bridge Netfilter를 사용한다. 비활성화되어 있으면 사용하는 구현에 따라 이미지 마운트 오류, 노드 간 통신 실패 또는 브리지 통과 패킷에 대한 필터링 누락이 발생할 수 있다. 이 설정은 CNI 자체를 설치하거나 통신을 허용하는 방화벽 규칙을 만드는 작업은 아니다.

### 8-1. containerd 및 CNI 커널 모듈 설정

containerd의 기본 OverlayFS 저장소와 브리지 기반 CNI 네트워크를 사용할 수 있도록 Linux 커널 모듈을 준비한다.

| 모듈 | 필요한 이유 |
| --- | --- |
| overlay | 이미지의 읽기 전용 레이어와 컨테이너의 쓰기 가능 레이어를 하나의 파일시스템으로 보여준다. |
| br_netfilter | 브리지를 통과하는 IPv4/IPv6 패킷을 iptables/ip6tables의 필터링 규칙에 연결한다. |

overlay는 Overlay File System(OverlayFS)으로, Docker Swarm의 Overlay Network와는 다르다.

~~~bash
sudo vi /etc/modules-load.d/containerd.conf
~~~

파일 내용:

~~~text
overlay
br_netfilter
~~~

저장하면 부팅 시 모듈을 자동 로드하도록 등록된다. 현재 시스템에도 즉시 적용하고 확인한다.

~~~bash
sudo modprobe overlay
sudo modprobe br_netfilter
lsmod | grep -E 'overlay|br_netfilter'
~~~

두 모듈의 이름이 출력되는지 확인한다. 커널에 내장되어 있는 모듈은 lsmod에 표시되지 않을 수 있다.

### 8-2. IP Forwarding 및 Bridge Netfilter 설정

Pod 간·외부 통신에서 필요한 IPv4 패킷 전달과 브리지 패킷 필터링을 준비한다. 앞서 확인한 net.ipv4.ip_forward의 초기값은 0이었다.

~~~bash
cat /proc/sys/net/ipv4/ip_forward
sudo vi /etc/sysctl.d/99-kubernetes-cri.conf
~~~

파일 내용:

~~~ini
net.bridge.bridge-nf-call-iptables  = 1
net.ipv4.ip_forward                 = 1
net.bridge.bridge-nf-call-ip6tables = 1
~~~

| 설정값 | 역할 |
| --- | --- |
| net.bridge.bridge-nf-call-iptables | 브리지 IPv4 트래픽을 iptables 규칙으로 처리할 수 있도록 설정 |
| net.ipv4.ip_forward | Linux 커널이 인터페이스 간 IPv4 패킷을 전달하도록 허용 |
| net.bridge.bridge-nf-call-ip6tables | 브리지 IPv6 트래픽을 ip6tables 규칙으로 처리할 수 있도록 설정 |

앞서 만든 /etc/sysctl.d/99-kubernetes.conf가 있다면 기존 설정을 확인하여 ip_forward 값의 중복과 충돌을 정리한다. 다른 설정이 포함되어 있다면 파일 전체를 삭제하지 않는다.

~~~bash
grep -Rns 'net.ipv4.ip_forward' /etc/sysctl.d/ /etc/sysctl.conf
sudo sysctl --system
sysctl net.bridge.bridge-nf-call-iptables
sysctl net.ipv4.ip_forward
sysctl net.bridge.bridge-nf-call-ip6tables
~~~

기대 결과:

~~~text
net.bridge.bridge-nf-call-iptables = 1
net.ipv4.ip_forward = 1
net.bridge.bridge-nf-call-ip6tables = 1
~~~

Bridge Netfilter는 필터링, IP Forwarding은 전달을 위한 설정이다. ip6tables 설정은 IPv6 패킷 전달 자체를 켜는 옵션은 아니다. 실제 브리지 관련 모듈과 설정의 필요 여부는 사용하려는 CNI 및 런타임에 따라 다르다. 설정만으로 CNI 네트워크가 완성되는 것은 아니다.

| 설정 파일 | 역할 |
| --- | --- |
| /etc/modules-load.d/containerd.conf | 부팅 시 커널 모듈 로드 |
| /etc/sysctl.d/99-kubernetes-cri.conf | 부팅 시 커널 파라미터 적용 |
| /etc/containerd/config.toml | containerd 설치 후 런타임 자체 설정 |

이번 실습은 Control Plane과 Worker에 같은 사전 설정을 적용하는 방향이다. 커널 모듈과 sysctl의 실제 적용 결과는 아직 제공되지 않았으므로 위 출력은 기대 결과이며 검증이 필요하다.

참고: [containerd Snapshotters](https://containerd.io/docs/main/snapshotters/readme/) · [Linux Bridge Netfilter](https://docs.kernel.org/networking/bridge.html#netfilter) · [Linux IP Sysctl](https://docs.kernel.org/networking/ip-sysctl.html) · [Kubernetes 컨테이너 런타임 사전 설정](https://kubernetes.io/docs/setup/production-environment/container-runtimes/)

### 8-3. containerd CRI 활성화 및 systemd cgroup Driver 설정

#### 왜 필요한가?

| 구분 | 역할 | 설정하는 이유 |
| --- | --- | --- |
| CRI (Container Runtime Interface) | kubelet과 컨테이너 런타임 사이의 표준 gRPC 인터페이스 | kubelet이 Pod sandbox 및 컨테이너 생성·삭제, 상태 확인 등을 요청할 수 있도록 함 |
| cgroups (Control Groups) | Linux 커널의 CPU·메모리·I/O 등 자원 계층 및 제어 기능 | 컨테이너가 사용할 수 있는 자원을 제한·관리 |
| cgroupfs | cgroup 파일시스템을 직접 관리하는 드라이버 | systemd와 별도의 관리 방식이 됨 |
| systemd | systemd를 통해 cgroup을 관리하는 드라이버 | Ubuntu의 시스템 자원 관리 방식과 kubelet·런타임의 방식을 일치시켜 자원 압박 시 관리 불일치와 불안정성을 줄임 |

cgroups라는 커널 기술 자체를 systemd로 바꾸는 것이 아니라, 이를 관리하는 드라이버를 바꾸는 것이다. CRI 활성화와 cgroup 드라이버 설정은 서로 다른 목적의 작업이다.

![kubelet과 containerd CRI 통신 및 systemd가 관리하는 Linux cgroups 구조](/assets/images/kubernetes/containerd-cri-cgroup.svg?v=2)

[Mermaid 편집용 원본](/assets/images/kubernetes/containerd-cri-cgroup.mmd)

kubelet은 CRI를 통해 containerd에 컨테이너 생성 등을 요청한다. kubelet의 Pod cgroup 관리 방식과 containerd가 사용하는 runc의 cgroup 관리 방식을 systemd로 통일한다. 그림은 이 관계를 단순화한 개념도이며 실제 실행 결과가 아니다.

#### 설정 파일과 변경값

| 설정 파일 | 위치 | 변경 전 | 변경 후 |
| --- | --- | --- | --- |
| /etc/containerd/config.toml | 최상위 | `disabled_plugins = ["cri"]` | `disabled_plugins = []` |
| /etc/containerd/config.toml | runc.options 테이블 내부 | `SystemdCgroup = false` | `SystemdCgroup = true` |

두 설정 모두 같은 파일에 있지만 TOML 계층이 다르다. 기존에 비활성화해야 하는 다른 플러그인이 있다면 유지하고, disabled_plugins 목록에서 cri만 제외한다.

#### 실습에서 발생한 오류와 원인

초기 패키지 설정에서 CRI가 비활성화되어 있었다. CRI를 활성화한 후에는 containerd가 정상 실행되고 CRI 플러그인 상태도 ok로 확인되었다. 그러나 SystemdCgroup = true를 설정 파일 최상위에 작성해 실제 runc 옵션으로 인식되지 않았다.

~~~text
WARN Ignoring unknown key in TOML ... key=SystemdCgroup
WARN Configuration migrated from version 0 ...
SystemdCgroup = false
~~~

서비스가 active라고 해서 모든 설정이 반영된 것은 아니다. systemctl status의 CGroup: /system.slice/containerd.service는 containerd 데몬 자체의 systemd 서비스 cgroup 경로이며, runc가 사용할 cgroup 드라이버의 검증 결과는 아니다.

#### 1단계: 버전 확인 및 기본 설정 생성

~~~bash
containerd --version
sudo cp -a /etc/containerd/config.toml "/etc/containerd/config.toml.bak.$(date +%Y%m%d-%H%M%S)"
containerd config default | sudo tee /etc/containerd/config.toml > /dev/null
~~~

이번처럼 클러스터 초기화 전인 새 실습 VM에서 기존 설정을 백업한 후 기본 설정을 재생성하는 방법이다. containerd config default만 실행하면 터미널에 출력될 뿐 파일에 저장되지 않는다. 기존 운영 환경에서는 레지스트리, 스냅샷터 등 사용자 설정을 보존하면서 필요한 항목만 변경해야 한다.

#### 2단계: CRI 활성화 및 정확한 runc 옵션 변경

~~~bash
sudo vi /etc/containerd/config.toml
~~~

최상위 설정에서 cri가 disabled_plugins에 포함되지 않도록 한다.

~~~toml
disabled_plugins = []
~~~

vi에서 `/SystemdCgroup`으로 검색한 뒤, 기존 runc.options 테이블 내부의 값을 true로 변경한다. 버전과 설정 스키마에 맞는 기존 테이블을 수정하고 동일한 테이블을 중복 생성하지 않는다.

containerd 1.x (v2 설정):

~~~toml
[plugins."io.containerd.grpc.v1.cri".containerd.runtimes.runc.options]
  SystemdCgroup = true
~~~

containerd 2.x (기본 v3 설정):

~~~toml
[plugins."io.containerd.cri.v1.runtime".containerd.runtimes.runc.options]
  SystemdCgroup = true
~~~

이번 실습 화면에서는 2.x 계열의 io.containerd.cri.v1.runtime 설정 구조와 SystemdCgroup = true가 확인되었다. 정확한 설치 버전은 containerd --version으로 확인한다. vi에서 Esc → :wq로 저장한다.

#### 3단계: 재시작 및 검증

~~~bash
sudo systemctl restart containerd
sudo systemctl enable containerd
sudo systemctl status containerd --no-pager
sudo containerd config dump | grep SystemdCgroup
sudo ctr plugins ls | grep cri
~~~

| 검증 항목 | 실제 확인 결과 / 다음 확인 |
| --- | --- |
| containerd 서비스 | active (running), enabled 확인 |
| CRI 플러그인 | images, runtime, grpc cri의 상태 ok 확인 |
| 오류 발생 시 cgroup | SystemdCgroup = false 및 unknown key 경고 확인 |
| 수정한 설정 파일 | 올바른 runc 옵션에서 SystemdCgroup = true 확인 |
| 최종 적용 확인 | 재시작 후 config dump에서 true, CRI ok 및 경고 소실 재확인 필요 |

kubelet도 systemd 드라이버를 사용하도록 맞춘다. Kubernetes 및 컨테이너 런타임 버전에 따라 자동 감지하거나 KubeletConfiguration의 cgroupDriver: systemd를 확인한다. 이미 클러스터에 등록된 운영 노드에서 드라이버를 임의로 변경하면 기존 Pod sandbox 재생성에 문제가 발생할 수 있다.

참고: [Kubernetes 공식 컨테이너 런타임 및 cgroup Driver 설정](https://kubernetes.io/docs/setup/production-environment/container-runtimes/#containerd)


### 8-4. kubeadm · kubelet · kubectl 역할과 동작 흐름

Kubernetes 설치 및 운영에 사용되는 세 도구를 목적에 따라 구분한다.

| 구성 요소 | 역할 | 실행 위치 및 시점 |
| --- | --- | --- |
| kubeadm | 클러스터 부트스트랩(초기 설치) 및 노드 등록을 수행하는 CLI | 초기 Control Plane 및 추가 노드에서 필요한 시점에 실행 |
| kubelet | 노드의 에이전트로, API Server로부터 할당된 Pod의 목표 상태를 관측하고 CRI 런타임을 통해 실행·상태를 관리 | Control Plane과 Worker 등 각 Kubernetes 노드에서 서비스로 지속 실행 |
| kubectl | Kubernetes API를 통해 리소스를 생성·조회·수정·삭제하는 CLI | kubeconfig와 접속 권한이 있는 관리 노드 또는 관리자 PC |

kubeadm은 설치를 돕는 도구이지 상시 실행되는 스케줄러나 컨트롤러가 아니다. kubectl은 컨테이너를 직접 실행하지 않는다. kubelet이 containerd와 CRI로 통신하여 컨테이너 실행을 관리한다.

![kubeadm 구축과 kubectl·kubelet 운영 흐름](/assets/images/kubernetes/kubernetes-bootstrap-tools.svg)

[Mermaid 편집용 원본](/assets/images/kubernetes/kubernetes-bootstrap-tools.mmd)

#### 명령어와 단계

| 단계 | 대표 명령어 | 의미 |
| --- | --- | --- |
| Control Plane 초기화 | `sudo kubeadm init` | Control Plane 구성 요소, 인증서 및 기본 클러스터 구성 등을 준비 |
| Worker 연결 | `sudo kubeadm join ...` | 초기화 또는 토큰 생성 시 발급된 실제 join 명령을 실행해 노드를 추가 |
| kubelet 상태 확인 | `systemctl status kubelet` | 각 노드의 kubelet 서비스 상태 확인 |
| 노드 조회 | `kubectl get nodes -o wide` | 등록 노드와 Ready 상태, IP 확인 |
| Pod 조회 | `kubectl get pods -A` | 모든 Namespace의 Pod 상태 확인 |
| 리소스 배포 | `kubectl apply -f app.yaml` | YAML에 선언한 리소스를 API Server에 제출 |

위 명령은 개념 설명을 위한 예시다. 실제 초기화 전에는 런타임과 cgroup, 네트워크, Kubernetes 버전을 확인한다. kubeadm은 kubelet과 kubectl을 대신 설치하지 않으므로 호환되는 버전의 패키지를 준비해야 한다. init 이후 관리자 kubeconfig를 설정하고 CNI 플러그인을 설치하며, Worker에서 발급된 join 명령을 실행한다. 이중 NIC 환경에서는 Control Plane API 광고 주소와 노드 IP를 점검한다. 토큰이나 인증서 키는 공개하지 않는다. Control Plane 초기화와 Worker 1~3의 등록 성공 이후 검증 결과는 아래 클러스터 구축 절에서 정리한다.

#### Docker Swarm과 비교

| Docker Swarm | Kubernetes | 공통 목적 |
| --- | --- | --- |
| docker swarm init | kubeadm init | 관리 영역 초기화 |
| docker swarm join | kubeadm join | 노드 참여 |
| docker node ls | kubectl get nodes | 노드 목록 확인 |
| docker stack deploy | kubectl apply -f | 선언적 서비스·워크로드 배포 |

명령의 목적을 비교한 것으로 두 시스템의 리소스 모델, 파일 형식과 동작이 동일하다는 뜻은 아니다.

**핵심:** kubeadm으로 구축하고, kubectl로 API Server에 명령하며, 각 노드의 kubelet이 containerd를 통해 Pod 실행을 관리한다. 이전에 설정한 CRI와 systemd cgroup은 이 실행 과정에 필요하다.

참고: [kubeadm 설치 가이드](https://kubernetes.io/docs/setup/production-environment/tools/kubeadm/install-kubeadm/) · [kubeadm 명령어](https://kubernetes.io/docs/reference/setup-tools/kubeadm/) · [kubelet 통합](https://kubernetes.io/docs/setup/production-environment/tools/kubeadm/kubelet-integration/) · [kubectl](https://kubernetes.io/docs/reference/kubectl/)


### 8-5. Kubernetes v1.37.1 버전 통일 및 패키지 Hold

#### 왜 필요한가?

수업 환경을 동일하게 유지하고, 일반적인 OS 패키지 업그레이드 때문에 Kubernetes 구성 요소가 의도하지 않게 변경되는 일을 방지한다. 서로 다른 패치 버전 자체가 항상 호환성 문제를 일으키는 것은 아니지만, 이번 실습에서는 강의와 동일한 v1.37.1로 통일한다. 운영 환경에서는 보안 패치와 버전 호환 정책을 고려해 계획적으로 업그레이드한다.

| 명령어 / 옵션 | 역할 |
| --- | --- |
| apt-cache madison | 저장소에서 설치 가능한 패키지 버전 확인 |
| apt-mark hold | APT가 패키지를 자동으로 변경하지 않도록 고정 |
| apt-mark unhold | 고정 해제 (해제 자체가 업그레이드는 아님) |
| apt-mark showhold | 고정된 패키지 목록 조회 |
| apt install 패키지=버전 | 특정 패키지 버전 지정 |
| --allow-downgrades | 설치된 버전보다 낮은 버전으로 변경할 수 있도록 허용 |

#### 1단계: 설치 가능 버전 및 초기 문제 확인

~~~bash
apt-cache madison kubeadm kubelet kubectl
kubectl version --client
~~~

실제 설치 결과에서 kubeadm과 kubelet은 이미 v1.37.1이었지만, kubectl은 v1.37.4로 설치되어 있었다. 초기 `sudo kubectl version`에서 localhost:8080 연결 거부도 확인했다. 이는 일반적으로 클러스터 API Server가 아직 실행되지 않았거나 유효한 kubeconfig가 설정되지 않은 경우에 발생하며, kubectl 패치 버전 문제라고 단정할 수 없다. 클러스터 초기화 전에는 `kubectl version --client`로 클라이언트 버전을 확인한다.

#### 2단계: Hold 해제 및 지정 버전 설치

~~~bash
sudo apt-mark unhold kubeadm kubelet kubectl
sudo apt install --allow-downgrades \
  kubeadm=1.37.1-1.1 \
  kubelet=1.37.1-1.1 \
  kubectl=1.37.1-1.1
~~~

이번에는 클러스터 초기화 전의 실습 노드로, 설치 가능한 패키지 버전 1.37.1-1.1을 지정했다. 실제 APT 출력:

~~~text
kubeadm is already the newest version (1.37.1-1.1).
kubelet is already the newest version (1.37.1-1.1).

DOWNGRADING:
  kubectl

dpkg: warning: downgrading kubectl (1.37.4-1.1) to (1.37.1-1.1)
Setting up kubectl (1.37.1-1.1)…
~~~

다운그레이드 경고는 실제로 요청한 변경을 알리는 메시지이며, 설치가 성공했다. 이미 운영 중인 클러스터에서 패키지만 임의로 다운그레이드하지 않는다.

#### 3단계: 버전 재고정 및 검증

~~~bash
sudo apt-mark hold kubeadm kubelet kubectl
kubeadm version
kubelet --version
kubectl version --client
~~~

| 패키지 | 변경 전 | 변경 후 | 확인 |
| --- | --- | --- | --- |
| kubeadm | v1.37.1 | v1.37.1 | 유지 |
| kubelet | v1.37.1 | v1.37.1 | 유지 |
| kubectl | v1.37.4 | v1.37.1 | 다운그레이드 성공 |

실제 출력에서 세 패키지 모두 `set on hold` 및 v1.37.1 확인 완료. 추가 확인 명령: `apt-mark showhold` (별도 조회 결과는 아직 제공되지 않음).

Kubernetes 업그레이드 시에는 공식 절차에 따라 목표 버전 및 저장소를 확인하고, kubeadm과 Control Plane을 먼저 변경한 다음 노드별 워크로드 이동 및 kubelet·kubectl 업그레이드를 진행한다. 무작정 전체 Hold를 해제한 뒤 일반 apt upgrade를 실행하지 않는다.

참고: [kubeadm 설치 및 패키지 고정](https://kubernetes.io/docs/setup/production-environment/tools/kubeadm/install-kubeadm/) · [kubeadm 클러스터 업그레이드](https://kubernetes.io/docs/tasks/administer-cluster/kubeadm/kubeadm-upgrade/)

### 8-6. kubelet 서비스 재시작 및 상태 점검 (CKA 장애 대응)

kubelet은 각 Kubernetes 노드에서 Pod의 실행 상태와 목표 상태를 관리하는 에이전트다. 서비스가 비정상적이면 노드 상태 보고나 Pod 관리에 문제가 생길 수 있으므로 CKA 실습에서 서비스와 로그를 확인하는 방법이 중요하다.

실제 수행:

~~~bash
sudo systemctl restart kubelet
~~~

명령이 오류 없이 종료된 것까지 확인했다. 이것만으로 kubelet이 계속 active 상태인지 또는 Node가 Ready인지 확정할 수 없다. 클러스터 초기화 전에는 kubelet이 필요한 설정을 기다리며 재시작을 반복할 수도 있다.

장애 대응 순서 (원인과 상태를 확인한 뒤 필요 시 재시작):

~~~bash
sudo systemctl status kubelet --no-pager -l
sudo journalctl -u kubelet -n 50 --no-pager
sudo systemctl status containerd --no-pager
sudo systemctl restart kubelet
sudo systemctl status kubelet --no-pager
~~~

클러스터 초기화 및 kubeconfig 설정 이후 관리 환경에서 확인:

~~~bash
kubectl get nodes -o wide
kubectl get pods -A -o wide
~~~

| 증상 | 점검 대상 |
| --- | --- |
| kubelet 서비스가 failed 또는 반복 재시작 | journalctl로 설정 파일, 인증서, Swap, cgroup, CRI 소켓 등의 오류 확인 |
| containerd가 비정상 | containerd 서비스 및 CRI 연결 점검 |
| Node NotReady | kubelet 로그와 Node Conditions, CNI, API Server 연결 등 확인 |
| 단순 서비스 이상 | 원인 확인 후 kubelet 재시작 및 상태 재검증 |

재시작은 일시적 서비스 이상 또는 정상적인 설정 변경을 적용하는 방법이지 모든 장애를 해결하는 명령은 아니다. 로그에 나오는 실제 원인을 해결하고 재시작 후 검증한다.

참고: [Kubernetes 클러스터 디버깅](https://kubernetes.io/docs/tasks/debug/debug-cluster/)


## 9. 클러스터 초기화 및 검증

### 9-1. Worker Node 복제 및 노드 식별 (구성 계획과 등록 결과)

Control Plane 1대와 Worker 4대 구성을 준비한다. 아래는 설계한 노드 목록이다. Worker 1~3의 클러스터 등록은 확인되었으며 Worker 4는 아직 조회 목록에 없다.

| 역할 | Hostname | Host-only IP |
| --- | --- | --- |
| Control Plane | lab-k8s-master | 192.168.57.100 |
| Worker 1 | k8s-node1 | 192.168.57.101 |
| Worker 2 | k8s-node2 | 192.168.57.102 |
| Worker 3 | k8s-node3 | 192.168.57.103 |
| Worker 4 | k8s-node4 | 192.168.57.104 |

VM을 복제할 때 MAC 주소, machine-id, SSH 호스트 키가 중복되지 않도록 한다. 클러스터 초기화 이전의 준비 VM을 템플릿으로 사용한다. 이미 초기화된 Control Plane을 그대로 복제해 Worker로 사용하면 인증서, kubelet 설정, etcd 상태 등이 복제될 수 있으므로 피한다.

Worker 1 예시 (다른 노드는 이름과 IP만 변경):

```bash
sudo hostnamectl set-hostname k8s-node1
nmcli connection show
sudo nmcli con mod "Wired connection 1" \
  ipv4.method manual \
  ipv4.addresses 192.168.57.101/24 \
  ipv4.gateway "" ipv4.dns "" ipv4.never-default yes
sudo nmcli con up "Wired connection 1"
ip -br addr
```

프로필 이름은 실제 환경에 맞춘다. 복제된 IP를 수정하기 전에는 원본과 동시에 같은 Host-only 네트워크에 연결하지 않는다. DHCP 할당 범위가 .101부터 시작하므로 Worker 고정 IP .101~.104를 제외하도록 조정하거나 예약한다.

모든 노드에서 /etc/hosts를 수정해 이름과 IP를 대응시킨다. 기존 localhost 및 IPv6 설정을 보존하고 중복된 호스트명 항목을 정리한다.

```bash
sudo vi /etc/hosts
```

```text
127.0.0.1       localhost
192.168.57.100  lab-k8s-master
192.168.57.101  k8s-node1
192.168.57.102  k8s-node2
192.168.57.103  k8s-node3
192.168.57.104  k8s-node4
```

#### 네트워크 계획: Node IP, Pod CIDR, Service CIDR

| 구분 | 실습 입력값 또는 계획 | 관리 및 역할 |
| --- | --- | --- |
| Node IP | 192.168.57.0/24 | VM의 Host-only 인터페이스; 노드 및 API Server 통신 |
| Pod CIDR | 10.96.0.0/12 | Pod 주소 풀; CNI와 IPAM이 주소 배정 및 네트워크 경로를 구성 |
| Service CIDR | 20.96.0.0/16 | Control Plane이 Service ClusterIP를 할당하는 가상 IP 대역 |
| API Server | 192.168.57.100:6443 | kubelet·kubectl 등의 API 요청 연결점 |

![Kubernetes Node, Pod, Service CIDR 관계](/assets/images/kubernetes/kubernetes-node-pod-service-cidr.svg)

#### 네트워크 한 방 정리: 직접 통신 / Service / 외부 접속

Pod CIDR은 실제 Pod IP 할당 범위, Service CIDR은 안정적인 가상 접속 주소 범위다. 서로 다른 노드의 Pod도 CNI가 구성한 경로로 직접 통신할 수 있다. 외부 클라이언트는 NodePort, LoadBalancer, Ingress 등의 별도 노출 방식을 사용한다.

![Kubernetes 네트워크 한 방 정리](/assets/images/kubernetes/kubernetes-network-one-page.svg)

CIDR은 IP 주소 범위를 나타낸다. Calico IPAM을 예시로 보면 기본 IPv4 할당 블록은 /26(64개 주소)이며, 전체 Pod CIDR은 /12다. 노드에 필요에 따라 여러 블록이 할당될 수 있고 실제 IPAM 방식은 CNI 선택에 따라 다르다. 아직 Calico 또는 다른 CNI가 설치됐다는 결과는 확인되지 않았다.

Service는 오브젝트이며 그 자체가 NAT 장비인 것은 아니다. Control Plane이 Service CIDR에서 고유한 ClusterIP를 할당하고, 일반적인 kube-proxy iptables 구현은 Service IP:Port로 향하는 트래픽을 백엔드 Pod의 IP:targetPort로 DNAT한다. 예를 들어 20.96.0.20:80 → 10.96.0.2:8080은 개념 설명용 주소다. Headless Service와 ExternalName 등은 같은 방식으로 ClusterIP를 할당하지 않는다.

**주소 설계 주의:** 이번 실습에 입력한 20.96.0.0/16은 RFC 1918 사설 주소 대역이 아니어서 실제 외부 네트워크와 충돌할 수 있다. 실습 설정을 그대로 기록하되 새로운 프로덕션 클러스터에서는 기존 노드·Pod·외부 경로와 겹치지 않는 사설 Service CIDR을 선택한다. CNI의 IP pool도 지정한 Pod CIDR과 일치하도록 구성해야 한다. 이미 초기화된 클러스터의 CIDR을 임의 변경하거나 reset하지 않는다.

참고: [Calico IPAM 블록](https://docs.tigera.io/calico/latest/networking/ipam/get-started-ip-addresses) · [Service ClusterIP 할당](https://kubernetes.io/docs/concepts/services-networking/cluster-ip-allocation/) · [Virtual IPs와 Service Proxy](https://kubernetes.io/docs/reference/networking/virtual-ips/) · [IANA IPv4 사설 주소](https://www.iana.org/assignments/iana-ipv4-special-registry)

### 9-2. Control Plane 초기화 (성공)

2026-12-21 16:43 KST, 환경 구성 이후 kubeadm init을 실행하여 첫 Control Plane을 구축했다. 공개 글의 Host-only 주소와 Control Plane 이름은 재현용 예시로 바꿨고, Pod·Service CIDR 및 실행 결과는 실습에서 확인한 값이다.

```bash
sudo kubeadm init \
  --pod-network-cidr=10.96.0.0/12 \
  --apiserver-advertise-address=192.168.57.100 \
  --service-cidr=20.96.0.0/16
```

| 옵션 | 의미 |
| --- | --- |
| --pod-network-cidr | 전체 Pod 네트워크 주소 범위 |
| --apiserver-advertise-address | API Server가 다른 노드에 알려줄 Host-only IP; NAT 인터페이스가 아니라 노드 간 통신용 IP 지정 |
| --service-cidr | Service의 가상 IP 범위 |
| --kubernetes-version | Control Plane 버전을 명시적으로 지정하는 옵션 (이번 실행에서는 미지정) |

#### 실제 실행 결과

```text
remote version is much newer: v1.38.0; falling back to: stable-1.37
[init] Using Kubernetes version: v1.37.4
Your Kubernetes control-plane has initialized successfully!
```

설치한 kubeadm·kubelet·kubectl 패키지의 버전은 v1.37.1이었으나, 초기화 명령의 --kubernetes-version을 지정하지 않았기 때문에 kubeadm은 stable-1.37의 패치 릴리스 v1.37.4를 Control Plane 이미지로 선택했다. 패키지 Hold는 APT 패키지의 자동 변경을 막는 설정이며 Control Plane 이미지 버전을 고정하지 않는다. 같은 마이너 버전의 패치 차이는 자동 실패를 뜻하지 않는다. 강의가 정확히 v1.37.1 Control Plane을 요구하는지는 확인이 필요하다. 새 클러스터 초기화 시 --kubernetes-version=v1.37.1을 추가하면 명시적으로 버전을 선택할 수 있다. 이미 성공한 클러스터에서 이 명령을 다시 실행하거나 무조건 reset하지 않는다.

| 로그 단계 | 역할 및 실제 확인 |
| --- | --- |
| preflight | 시스템 사전 점검 및 필요한 이미지 다운로드 |
| certs | /etc/kubernetes/pki에 CA와 API Server·etcd 등의 TLS 인증서·키 생성 |
| kubeconfig | /etc/kubernetes에 admin.conf, kubelet.conf, scheduler.conf 등 구성 생성 |
| etcd / control-plane | /etc/kubernetes/manifests에 etcd, API Server, Controller Manager, Scheduler Static Pod 매니페스트 생성 |
| kubelet-start | kubelet 환경/구성 파일 작성 및 시작 |
| health checks | kubelet, API Server, Controller Manager, Scheduler healthy 확인 |
| upload-config | kubeadm-config·kubelet-config ConfigMap 기록 |
| mark-control-plane | Control Plane Label 및 NoSchedule Taint 설정 |
| bootstrap-token | Worker의 TLS bootstrap 및 인증서 발급을 위한 등록 설정 (등록 토큰 비공개) |
| addons | CoreDNS와 kube-proxy 리소스 적용 |
| initialized successfully | 첫 Control Plane 초기화 성공 |

NoSchedule Taint는 일반 워크로드가 기본적으로 Control Plane에 배치되지 않도록 한다. 필수 애드온이 적용되었다는 로그는 CNI 동작 또는 CoreDNS Ready를 증명하지 않는다.

#### kubeconfig 설정: 일반 사용자와 root

kubeadm이 만든 admin.conf에는 API Server 주소와 클러스터 관리자 자격 증명이 포함되어 있다. 일반 사용자가 kubectl을 실행할 때 사용할 kubeconfig를 준비한다. 실습에서 일반 사용자 kubeconfig를 생성하고 소유권을 변경한 뒤 kubectl get nodes가 성공했다. chmod 600은 권장 보안 설정이다.

```bash
mkdir -p "$HOME/.kube"
sudo cp -i /etc/kubernetes/admin.conf "$HOME/.kube/config"
sudo chown "$(id -u):$(id -g)" "$HOME/.kube/config"
chmod 600 "$HOME/.kube/config"
```

root 셸에서 사용할 경우에는 다음처럼 설정한다.

```bash
export KUBECONFIG=/etc/kubernetes/admin.conf
```

export 설정은 현재 셸에 적용된다. sudo kubectl은 root의 kubeconfig를 찾을 수 있으므로 일반 사용자로 기본 설정을 마친 뒤 sudo 없이 사용한다. admin.conf, super-admin.conf, 인증서 개인 키와 등록 토큰은 공유하거나 공개 저장소에 업로드하지 않는다.

#### Worker 등록 및 NotReady 확인

```bash
kubectl version
kubectl get nodes -o wide
kubectl get pods -n kube-system -o wide
kubectl get svc -A
```

실제 결과 (노드 등록 직후):

| 노드 | STATUS | ROLES | VERSION |
| --- | --- | --- | --- |
| lab-k8s-master | NotReady | control-plane | v1.37.1 |
| k8s-node1 | NotReady | `<none>` | v1.37.1 |
| k8s-node2 | NotReady | `<none>` | v1.37.1 |
| k8s-node3 | NotReady | `<none>` | v1.37.1 |
| k8s-node4 | 조회되지 않음 | - | - |

등록됐다는 것은 kubelet이 API Server에 접속해 Node 리소스를 생성했다는 뜻이다. Ready는 노드가 정상 작동하고 워크로드를 실행할 준비가 됐다는 뜻이다. kubectl get nodes의 VERSION은 kubelet 버전이며, API Server 버전과는 구분한다. 실제 서버 버전은 kubectl version으로 확인한다. `<none>`은 Worker 역할 라벨이 따로 없다는 의미이지 장애가 아니다.

CNI 설치 전에는 Node NotReady와 CoreDNS Pending이 나타날 수 있다. 다른 원인도 가능하므로 Node Conditions, 이벤트를 확인한다.

```bash
kubectl describe node lab-k8s-master
kubectl get pods -A -o wide
kubectl get events -A --sort-by=.lastTimestamp
```

Ready 조건에 NetworkPluginNotReady 또는 cni plugin not initialized가 확인되면 Pod CIDR 10.96.0.0/12와 일치하는 CNI의 공식 설치 방법으로 구성한다. CNI를 클러스터에 한 번 적용하면 일반적으로 DaemonSet 등이 필요한 노드에 네트워크 구성 요소를 배포한다. 두 CNI를 중복 설치하지 않는다. 설치 후 kubectl get nodes -w로 모든 참여 노드가 Ready가 되는지 확인하고 CoreDNS와 CNI Pod가 Running/Ready인지 확인한다.

kubectl은 반드시 물리적으로 Control Plane에서만 실행하는 도구는 아니다. 유효한 kubeconfig와 API 접근 권한을 가진 관리 환경에서 실행할 수 있다. 이번 실습에서는 Control Plane에서 kubectl로 관리하고, kubeadm join은 각 Worker에서 실행한다. systemctl 등 OS 명령은 해당 노드에서 실행한다.

Worker 등록용 bootstrap token은 비밀이다. 이미 채팅 또는 노트에 노출된 등록 토큰은 삭제하고 신규 토큰을 발급하는 것을 권장한다. 토큰 목록에서 기존 토큰 ID를 확인해 아래 TOKEN_ID를 실제 값으로 바꿔 사용한다.

```bash
sudo kubeadm token list
sudo kubeadm token delete TOKEN_ID
sudo kubeadm token create --ttl 2h --print-join-command
```

Control Plane에서 출력된 새로운 join 명령 전체를 각 준비된 Worker에서 sudo로 실행한다. 이 로그의 실제 토큰 및 해시는 기록하지 않는다. 기존 Worker 1~3의 등록은 확인됐으나 신규 토큰 발급과 Worker 4 등록은 미확인이다. 등록된 노드의 인증서는 bootstrap token과 별개이므로 기존 등록 토큰 삭제로 일반적으로 등록된 노드가 해제되지 않는다.

참고: [kubeadm 클러스터 초기화·CNI 설치](https://kubernetes.io/docs/setup/production-environment/tools/kubeadm/create-cluster-kubeadm/) · [kubeadm init 옵션](https://kubernetes.io/docs/reference/setup-tools/kubeadm/kubeadm-init/) · [Worker 등록 및 토큰 재발급](https://kubernetes.io/docs/tasks/administer-cluster/kubeadm/adding-linux-nodes/)


### 9-3. Control Plane 초기화 검증 (포트 및 시스템 Pod)

초기화 성공 메시지만으로 전체 클러스터가 준비되었다고 판단하지 않는다. API Server 리스닝, Node 등록 상태, kube-system 구성 요소를 순서대로 검증한다.

```bash
sudo netstat -nltp | grep LISTEN
sudo ss -lntp | grep ':6443'
kubectl get nodes -o wide
kubectl get po -A
```

netstat의 -n은 숫자 주소/포트, -l은 리스닝 소켓, -t는 TCP, -p는 프로세스 표시 옵션이다. ss는 소켓 조회를 위한 최신 도구다.

| 실제 리스닝 주소 | 구성 요소 | 역할 |
| --- | --- | --- |
| :::6443 | kube-apiserver | Kubernetes API 통신 |
| 192.168.57.100:2379, 127.0.0.1:2379 | etcd | 클라이언트 요청 및 클러스터 데이터 저장 |
| 192.168.57.100:2380 | etcd | 멤버 간 통신 |
| 127.0.0.1:2381 | etcd | 로컬 메트릭 |
| 127.0.0.1:10257 | kube-controller-manager | HTTPS 상태/메트릭 |
| 127.0.0.1:10259 | kube-scheduler | HTTPS 상태/메트릭 |
| :::10250 | kubelet | 노드 에이전트의 API |
| 127.0.0.1:10248 | kubelet | 헬스 체크 |
| 127.0.0.1:10249 | kube-proxy | 메트릭 |
| :::10256 | kube-proxy | 헬스 체크 |

tcp6의 :::6443은 IPv6 와일드카드 주소에서 수신 대기하는 소켓이며, 시스템의 소켓 설정에 따라 IPv4 연결도 수신한다. 이번 실습에서는 Worker 1~3 등록과 kubectl 조회 성공으로 실제 API 통신까지 확인했다. LISTEN 자체가 외부 연결이나 서비스 정상 동작을 보장하지는 않는다. 127.0.0.1은 로컬 전용이다. 모든 포트를 외부에 개방할 필요는 없다.

```bash
kubectl get --raw='/readyz'
kubectl get pods -n kube-system -o wide
```

readyz는 API Server 준비 상태 확인용이다. 정상 결과는 ok이며, 이번 실습에서 직접 실행한 출력은 아직 확인하지 않았다.

**실제 kubectl get po -A 결과 요약 (초기화 약 8분 후):**

| kube-system 구성 요소 | READY / STATUS | 확인 의미 |
| --- | --- | --- |
| etcd | 1/1 Running | 상태 데이터 저장소 실행 |
| kube-apiserver | 1/1 Running | API Server 실행 |
| kube-controller-manager | 1/1 Running | 클러스터 상태 조정 컴포넌트 실행 |
| kube-scheduler | 1/1 Running | 워크로드 배치 컴포넌트 실행 |
| kube-proxy | 4개 모두 1/1 Running | 등록된 네 노드의 Service 트래픽 처리 구성 요소 실행 |
| CoreDNS | 2개 모두 0/1 Pending | DNS Pod가 아직 실행되지 않음; CNI 및 스케줄링 상태 확인 필요 |

조회 대상 Pod의 RESTARTS는 모두 0이었다. kubectl get po -A는 모든 네임스페이스의 Pod를 조회한다. 보통 kubeadm이 구성하는 etcd, API Server, Controller Manager, Scheduler는 kubelet이 Static Pod로 실행하며, 일반 워크로드의 Pod 네트워크가 준비되지 않아도 hostNetwork로 실행할 수 있다. kube-proxy도 호스트 네트워크를 사용한다. 따라서 핵심 컴포넌트가 Running이어도 노드 CNI가 아직 준비되지 않았다면 NotReady 및 CoreDNS Pending이 가능하다. kube-proxy 실행은 실제 Service 통신 검증을 대체하지 않는다.

```bash
kubectl describe node lab-k8s-master
kubectl describe pods -n kube-system -l k8s-app=kube-dns
kubectl get nodes -w
```

CoreDNS의 Events에서 Pending 원인(예: 노드 NotReady로 인한 스케줄링 실패)을 확인한다. 필요 시 해당 노드에서 journalctl -u kubelet -n 100 --no-pager로 로그를 확인한다. CNI 설치 후 노드 Ready, CoreDNS Running/Ready, 실제 Pod 간 통신 및 Service DNS까지 검증해야 클러스터 사용 준비를 판단할 수 있다.

참고: [Kubernetes 포트와 프로토콜](https://kubernetes.io/ko/docs/reference/networking/ports-and-protocols/) · [API Server 헬스 체크](https://kubernetes.io/docs/reference/using-api/health-checks/) · [클러스터 문제 해결](https://kubernetes.io/docs/tasks/debug/debug-cluster/)


### 9-4. Calico CNI 설치 (v3.33.1)

Control Plane 초기화 후 Worker 1~3은 등록됐지만 Node가 NotReady이고 CoreDNS가 Pending인 상태였다. CNI 설치로 Pod 주소 할당과 노드 간 Pod 네트워크를 구성한다. 아래는 수업에서 안내받은 절차이며 실제 설치 완료 및 Ready 전환 결과는 아직 확인하지 않았다.

| 구분 | 실습 설정 | 의미 |
| --- | --- | --- |
| Pod CIDR | 10.96.0.0/12 | Pod가 사용하는 IP 주소 범위 |
| Service CIDR | 20.96.0.0/16 | Service ClusterIP의 가상 주소 범위 |
| CNI | Calico v3.33.1 | Pod 네트워크·IPAM·NetworkPolicy 구현 |

Service CIDR은 다른 노드의 Pod에 연결하기 위한 대역이 아니라 안정적인 가상 서비스 주소를 할당하는 대역이다. 노드 간 Pod 직접 통신은 CNI가 구축하는 네트워크 경로를 사용한다.

#### 1. 설치 파일 다운로드 (Control Plane)

```bash
curl -O https://raw.githubusercontent.com/projectcalico/calico/v3.33.1/manifests/calico.yaml
```

curl의 -O는 URL의 파일명(calico.yaml)을 그대로 저장한다. HTTP 오류를 실패로 처리하고 리다이렉션을 따르려면 curl -fLO로 실행해도 된다.

#### 2. Pod CIDR 확인 및 명시적 설정

```bash
vi calico.yaml
```

vi에서 /CALICO_IPV4POOL_CIDR로 검색한다. DaemonSet calico-node의 컨테이너 env 항목에 있는 다음 주석을 찾는다.

변경 전:

```yaml
# - name: CALICO_IPV4POOL_CIDR
#   value: "192.168.0.0/16"
```

변경 후:

```yaml
- name: CALICO_IPV4POOL_CIDR
  value: "10.96.0.0/12"
```

기존 env 목록의 들여쓰기를 유지하고 두 줄 모두 주석을 해제한다. Esc → :wq로 저장한다. kubeadm에서 지정한 Pod CIDR과 Calico의 초기 IPPool을 맞추기 위함이다. kubeadm 환경에서는 Calico의 자동 감지가 가능하므로 명시적 지정은 수업의 주소 계획을 확실하게 적용하기 위한 방법이다. IPPool이 이미 생성된 클러스터에서는 이 환경 변수를 수정해도 기존 풀은 변경되지 않는다. Service CIDR을 이 값에 넣으면 안 된다.

```bash
grep -A 2 'name: CALICO_IPV4POOL_CIDR' calico.yaml
```

**VirtualBox 이중 NIC 주의:** NAT 주소가 여러 VM에서 동일할 수 있으므로 각 노드의 ip -br addr 및 Control Plane의 kubectl get nodes -o wide로 노드 간 통신용 Host-only 주소를 확인한다. Calico가 잘못된 NAT 인터페이스를 선택할 우려가 있다면, IP=autodetect 설정 바로 아래에 다음 환경 변수를 같은 들여쓰기로 추가해 Host-only 대역에서 주소를 선택하게 할 수 있다. 공개 글의 Host-only 대역은 재현용 예시이며 실제 사용하는 대역을 넣는다. 해당 대역의 주소가 모든 노드에 있어야 한다. Kubernetes Node INTERNAL-IP 자체가 잘못됐다면 kubelet의 node-ip도 별도로 점검한다.

```yaml
- name: IP_AUTODETECTION_METHOD
  value: "cidr=192.168.57.0/24"
```

이 설정은 이중 NIC 환경에 대한 예방/문제 해결 옵션으로, 실제 변경 여부는 미확인이다.

#### 3. 클러스터에 적용 (Control Plane에서 한 번만 실행)

```bash
kubectl apply -f calico.yaml
```

API Server에 매니페스트를 제출한다. calico-node DaemonSet이 각 노드에 Calico CNI 바이너리·설정과 네트워크 에이전트를 배포하고, calico-kube-controllers Deployment가 필요한 컨트롤러를 실행한다. 별도로 Worker마다 kubectl apply를 반복하지 않는다. 이번 매니페스트의 기본 IPv4 네트워크 방식은 IP-in-IP와 BGP를 사용한다. 다른 CNI가 이미 설치된 경우에는 중복 설치하지 않는다.

#### 4. 설치 및 Ready 전환 검증

```bash
kubectl get nodes -w
# Ctrl+C로 watch 종료 후 아래 명령 실행
kubectl get pods -n kube-system -o wide
kubectl get ds calico-node -n kube-system
kubectl get deployment calico-kube-controllers -n kube-system
kubectl get ippools.crd.projectcalico.org -o wide
```

| 검증 항목 | 기대 결과 (실제 결과는 아직 미확인) |
| --- | --- |
| Node | 모든 참여 노드 Ready |
| calico-node | 각 노드에 Pod 1개, DaemonSet DESIRED / READY 일치 |
| calico-kube-controllers | Running 및 Ready |
| CoreDNS | 두 Pod 모두 Running 및 Ready |
| IPPool | 10.96.0.0/12 범위와 계획 일치 |

Ready 상태만으로 실제 Pod 간 통신이 보장되는 것은 아니다. 이후 서로 다른 노드에 테스트 Pod를 배치하여 통신, Service 접속 및 DNS 조회를 검증한다. NotReady가 유지되면 kubectl describe node, kubectl describe pod, kubectl logs -n kube-system -l k8s-app=calico-node -c calico-node --tail=100 등으로 실패 원인을 점검한다.

참고: [Calico v3.33.1 매니페스트](https://raw.githubusercontent.com/projectcalico/calico/v3.33.1/manifests/calico.yaml) · [Calico 매니페스트 설정](https://docs.tigera.io/calico/latest/getting-started/kubernetes/self-managed-onprem/config-options) · [Calico IP 자동 감지 설정](https://docs.tigera.io/calico/latest/networking/ipam/ip-autodetection)


### 9-5. SSH 공개키 인증 및 Kubernetes 환경 구성 자동화 (Bash)

두 스크립트는 수업에서 제공된 환경 구성 자동화 예시다. 현재 클러스터에서 실제 실행한 결과는 미확인이다. 아래 코드는 원본의 기능을 유지하면서 실습 주소·Kubernetes v1.37.1 버전에 맞추고 위험한 덮어쓰기를 피하도록 수정한 학습용 개선본이다.

| 스크립트 | 목적 | 실행 위치 | 실행 시점 |
| --- | --- | --- | --- |
| ssh-key-setup.sh | 키 생성 → 공개키 배포 → 접속 검증 | 관리 노드 1대 | SSH 원격 관리 준비 |
| k8s-infra-setup.sh | OS·네트워크·containerd·Kubernetes 패키지 준비 | 신규 Control Plane / Worker 각각 | kubeadm init 또는 join 이전 |

#### SSH 공개키 인증 자동화: ssh-key-setup.sh

사전에 대상 노드에 openssh-server가 실행 중이어야 하며 호스트명이 올바른 노드 IP로 해석되어야 한다. 관리 노드에서 다음 파일을 작성한다.

```bash
#!/usr/bin/env bash
set -euo pipefail

# Control Plane에서 관리할 노드 목록
NODES=("lab-k8s-master" "k8s-node1" "k8s-node2" "k8s-node3")
REMOTE_USER="${REMOTE_USER:-labuser}"
KEY_PATH="$HOME/.ssh/id_ed25519_k8s"
failed=0

# 1. SSH 인증 키 생성: 기존 키는 덮어쓰지 않음
mkdir -p "$HOME/.ssh"
chmod 700 "$HOME/.ssh"
if [[ ! -f "$KEY_PATH" ]]; then
    [[ ! -e "$KEY_PATH.pub" ]] || { echo "공개키만 존재합니다."; exit 1; }
    ssh-keygen -t ed25519 -C "$REMOTE_USER@kubernetes" -f "$KEY_PATH"
fi
if [[ ! -f "$KEY_PATH.pub" ]]; then
    ssh-keygen -y -f "$KEY_PATH" > "$KEY_PATH.pub"
fi
chmod 600 "$KEY_PATH"
# 암호가 설정된 키는 미리 시작한 ssh-agent에 등록
if [[ -n "${SSH_AUTH_SOCK:-}" ]]; then
    ssh-add "$KEY_PATH"
fi

# 2. 각 노드에 공개키 배포
for NODE in "${NODES[@]}"; do
    if ssh-copy-id -i "$KEY_PATH.pub" "$REMOTE_USER@$NODE"; then
        echo "$NODE: 공개키 배포 성공"
    else
        echo "$NODE: 배포 실패" >&2
        failed=1
    fi
done

# 3. SSH 접속 검증
for NODE in "${NODES[@]}"; do
    if ssh -o BatchMode=yes -o ConnectTimeout=5 -o IdentitiesOnly=yes \
        -i "$KEY_PATH" "$REMOTE_USER@$NODE" hostname; then
        echo "$NODE: SSH 접속 성공"
    else
        echo "$NODE: 접속 실패" >&2
        failed=1
    fi
done
(( failed == 0 )) || exit 1
echo "모든 노드의 SSH 공개키 인증 검증 완료"
```

```bash
eval "$(ssh-agent -s)"
chmod +x ssh-key-setup.sh
./ssh-key-setup.sh
```

| 명령 및 구문 | 역할 |
| --- | --- |
| ssh-keygen -t ed25519 | 공개키·개인키 생성 |
| ssh-copy-id -i | 공개키를 원격 계정의 authorized_keys에 등록 |
| for NODE in 배열 | 모든 대상 노드에 동일한 작업 반복 |
| BatchMode=yes | 대화형 비밀번호 요청 없이 접속 검증 |
| IdentitiesOnly=yes, -i | 지정한 개인키로 검증 |
| failed / exit 1 | 배포 또는 접속 실패 시 종료 코드로 알림 |

첫 공개키 등록 시 원격 계정의 비밀번호를 입력할 수 있다. SSH 서버 호스트키 지문을 확인한 후 접속한다. 원본의 -N ""는 개인키에 암호를 설정하지 않는 옵션이다. 개선본은 개인키 암호를 설정할 수 있게 하며 ssh-agent로 편리하게 인증한다. 개인키는 관리 노드에만 보관하고 공개키만 배포한다. 이 실습에서 master의 자기 자신에 대한 SSH는 필수가 아니며 node4는 실제 구성 후 목록에 추가한다. SSH 연결은 Ansible 등 자동화의 기반이 된다.

#### Kubernetes 사전 환경 구성 자동화: k8s-infra-setup.sh

이미 만들어진 Kubernetes 클러스터의 노드에서 실행하지 않는다. 신규 VM의 기존 설정을 점검하고 스냅샷을 확보한 후 실행한다. 먼저 각 VM의 고유 Hostname과 Host-only 주소를 설정하고 DHCP 중복을 방지한다.

```bash
sudoedit /etc/hosts
```

기존 localhost 및 IPv6 항목을 보존하고 다음과 같이 노드별 이름/주소를 정리한다. 공개 글 주소는 재현용 예시다.

```text
192.168.57.100  lab-k8s-master
192.168.57.101  k8s-node1
192.168.57.102  k8s-node2
192.168.57.103  k8s-node3
192.168.57.104  k8s-node4
```

```bash
#!/usr/bin/env bash
set -euo pipefail

# 신규 Ubuntu 실습 노드에서만 실행
sudo -v
if sudo test -f /etc/kubernetes/kubelet.conf || \
   sudo test -f /etc/kubernetes/manifests/kube-apiserver.yaml || \
   sudo test -f /etc/kubernetes/pki/ca.crt; then
    echo "이미 초기화 또는 가입된 노드입니다. 중단합니다." >&2
    exit 1
fi

K8S_MINOR="v1.37"
K8S_PKG_VERSION="1.37.1-1.1"
STAMP="$(date +%Y%m%d-%H%M%S)"
echo "Kubernetes 사전 환경 구성 시작: $(date)"

# 1. 서버 관리 도구 / SSH
sudo apt-get update
sudo apt-get install -y net-tools vim openssh-server tree htop \
    ca-certificates curl gnupg python3 python3-pip git ansible
sudo systemctl enable --now ssh
if command -v ufw >/dev/null; then sudo ufw status; fi

# 2. Swap 비활성화 (fstab 백업 + 재부팅 후 적용)
sudo swapoff -a
sudo cp -a /etc/fstab "/etc/fstab.bak.$STAMP"
sudo sed -Ei '/^[[:space:]]*[^#[:space:]]+[[:space:]]+[^[:space:]]+[[:space:]]+swap([[:space:]]|$)/s/^/# /' /etc/fstab
sudo tee /etc/systemd/system/swapoff.service >/dev/null <<'EOF'
[Unit]
Description=Turn off all swap
After=swap.target local-fs.target

[Service]
Type=oneshot
ExecStart=/sbin/swapoff -a
RemainAfterExit=yes

[Install]
WantedBy=multi-user.target
EOF
sudo systemctl daemon-reload
sudo systemctl enable --now swapoff.service
free -h
swapon --show

# 3. 시간 동기화
sudo apt-get install -y ntpsec
sudo timedatectl set-timezone Asia/Seoul
sudo systemctl enable --now ntpsec.service
ntpq -p
timedatectl

# 4. 커널 모듈 / IP forwarding
sudo tee /etc/modules-load.d/containerd.conf >/dev/null <<'EOF'
overlay
br_netfilter
EOF
sudo modprobe overlay
sudo modprobe br_netfilter
sudo tee /etc/sysctl.d/99-kubernetes-cri.conf >/dev/null <<'EOF'
net.bridge.bridge-nf-call-iptables = 1
net.ipv4.ip_forward = 1
net.bridge.bridge-nf-call-ip6tables = 1
EOF
sudo sysctl --system
sysctl net.ipv4.ip_forward net.bridge.bridge-nf-call-iptables net.bridge.bridge-nf-call-ip6tables

# 5. containerd 설치 / CRI 및 systemd cgroup 설정
if ! command -v containerd >/dev/null 2>&1; then
    sudo apt-get install -y containerd
fi
sudo install -d -m 0755 /etc/containerd
if sudo test -f /etc/containerd/config.toml; then
    sudo cp -a /etc/containerd/config.toml "/etc/containerd/config.toml.bak.$STAMP"
fi
sudo containerd config default | sudo tee /etc/containerd/config.toml >/dev/null
sudo sed -i 's/SystemdCgroup = false/SystemdCgroup = true/g' /etc/containerd/config.toml
sudo grep 'SystemdCgroup = true' /etc/containerd/config.toml
sudo systemctl enable containerd
sudo systemctl restart containerd
sudo systemctl is-active containerd
sudo containerd config dump | grep 'SystemdCgroup = true'
sudo ctr plugins ls | grep cri

# 6. 호스트명 및 IP 확인 (hosts 수정은 별도 수행)
hostnamectl --static
ip -br addr
cat /etc/hosts

# 7. Kubernetes APT 저장소 등록 / 버전 지정
sudo install -d -m 0755 /etc/apt/keyrings
curl -fsSL "https://pkgs.k8s.io/core:/stable:/$K8S_MINOR/deb/Release.key" |
    sudo gpg --batch --yes --dearmor -o /etc/apt/keyrings/kubernetes-apt-keyring.gpg
sudo chmod 644 /etc/apt/keyrings/kubernetes-apt-keyring.gpg
echo "deb [signed-by=/etc/apt/keyrings/kubernetes-apt-keyring.gpg] https://pkgs.k8s.io/core:/stable:/$K8S_MINOR/deb/ /" |
    sudo tee /etc/apt/sources.list.d/kubernetes.list >/dev/null
sudo apt-get update
apt-cache madison kubeadm
sudo apt-get install -y "kubeadm=$K8S_PKG_VERSION" \
    "kubelet=$K8S_PKG_VERSION" "kubectl=$K8S_PKG_VERSION"
sudo apt-mark hold kubeadm kubelet kubectl
kubeadm version
kubelet --version
kubectl version --client
apt-mark showhold

# 8. kubelet 켜기
sudo systemctl enable kubelet
sudo systemctl start kubelet || true
sudo systemctl is-enabled kubelet
# init/join 전에는 kubelet이 설정을 기다리며 재시작할 수 있다.
sudo systemctl status kubelet --no-pager || true
echo "사전 환경 구성 종료: $(date)"
echo "다음 단계: kubeadm init/join 및 CNI 설치"
```

```bash
chmod +x k8s-infra-setup.sh
./k8s-infra-setup.sh
```

| 단계 | 목적 | 검증 |
| --- | --- | --- |
| 관리 도구 / SSH | 노드 원격 관리 | systemctl status ssh |
| Swap 비활성화 | kubelet 기본 실행 조건, 재부팅 후 적용 | free -h, swapon --show |
| NTPsec | 인증서와 시스템 로그 시간 일치 | ntpq -p, timedatectl, ntpwait -v |
| overlay, br_netfilter, sysctl | 컨테이너 파일시스템 및 Pod 통신 지원 | lsmod, sysctl 값 1 |
| containerd / CRI / SystemdCgroup | 컨테이너 런타임 및 cgroup 관리 일치 | systemctl is-active containerd, ctr plugins ls에서 CRI ok |
| 호스트명/hosts | 노드 이름과 주소 매핑 | hostnamectl --static, getent hosts |
| APT 저장소 및 v1.37.1 | kubeadm·kubelet·kubectl 같은 버전 설치 | 각 버전 조회 |
| apt-mark hold | 의도치 않은 자동 버전 변경 방지 | apt-mark showhold |
| kubelet enable | 재부팅 시 노드 에이전트 시작 | systemctl is-enabled kubelet |

원본과 개선본의 차이 및 주의:

- 원본은 k8s-master와 .200~.202, Kubernetes v1.36 저장소를 사용했다. 이번 실습은 관리 노드 이름/Host-only 주소를 확인하고 v1.37.1-1.1로 명시한다. APT hold는 Control Plane 이미지 버전까지 고정하지 않는다.
- ufw disable은 전체 방화벽 비활성화이므로 자동 실행에서 제거했다. 실제 환경과 선택한 CNI에 맞는 필요한 포트만 신뢰된 네트워크에 허용한다.
- 원본은 /etc/hosts 전체를 덮어썼다. 개선본은 수동 확인으로 분리하여 기존 localhost, IPv6 및 필요한 매핑을 보존한다.
- 원본의 Docker CE, CLI, Buildx, Compose 설치는 Docker 실습 목적이라면 별도로 실행할 수 있다. Kubernetes가 containerd CRI를 사용하는 경우 Docker Engine 자체나 docker 그룹 등록은 필수가 아니다. Docker 그룹에는 사실상 높은 시스템 권한이 있으므로 신중히 부여한다. Docker의 daemon.json과 containerd config.toml은 서로 다른 설정이다.
- 원본의 containerd config default와 설정 파일 생성은 기존 구성에 영향을 줄 수 있어 신규 노드에 한정하고 백업한다. 기존 운영 노드에서는 해당 버전에 맞는 CRI와 runc 옵션만 수정한다. 실제 패키지 설치 및 버전 존재 여부, CRI 상태, 시간 동기화는 실행 환경에서 검증한다.
- Bash 문법 검사(bash -n)는 두 개선본 모두 통과했지만 실제 VM에서 실행하지 않았으므로 동작 성공을 보장하지 않는다. init/join 이전에 kubelet이 반복 재시작하는 경우 설정을 아직 받지 못했을 수 있다.

참고: [kubeadm 설치](https://kubernetes.io/docs/setup/production-environment/tools/kubeadm/install-kubeadm/) · [containerd 런타임과 systemd cgroup](https://kubernetes.io/docs/setup/production-environment/container-runtimes/) · [Docker 그룹 권한 주의](https://docs.docker.com/engine/install/linux-postinstall/)


## 10. 진행 상태 및 다음 실습

| 항목 | 상태 |
|---|---|
| Ubuntu VM 설치 | 완료 |
| NAT를 이용한 임시 SSH 접속 | 성공 |
| Host-only 고정 IPv4 할당 | 성공 |
| Swap 비활성화 및 서비스 자동 시작 등록 | 완료 |
| NTPsec 설치·동기화·자동 시작 등록 | 완료 |
| 고정 IP 직접 SSH 접속, 재부팅 후 유지 검증 | 추가 확인 |
| IP Forwarding / Bridge Netfilter | 초기 IP Forwarding 0 확인, 3개 설정값 적용 결과 확인 필요 |
| 커널 모듈 | overlay·br_netfilter 설정 방법 학습, 로드 결과 확인 필요 |
| containerd CRI 및 systemd cgroup | 서비스 enabled·running, CRI ok, 설정 파일 true 확인; 최종 적용 검증 필요 |
| kubeadm/kubelet/kubectl | v1.37.1 설치·버전 통일 및 Hold 확인 완료 |
| kubelet 서비스 재시작 | 명령 실행 확인, 서비스 상태 재검증 필요 |
| Control Plane 초기화 및 kubeconfig | 성공 |
| Worker 1~3 등록 | 성공, node4 미확인 |
| 리스닝 포트 및 kube-system Pod 확인 | API Server·핵심 Pod·kube-proxy Running; CoreDNS Pending |
| Calico v3.33.1 설치 절차 | 다운로드·CIDR 설정·적용 절차 학습 |
| CNI 설치 및 Node Ready 전환 | 실습 결과 미확인 |
| Bash 자동화 스크립트 | 코드 및 역할 학습, 문법 검사 완료; VM 실행 미확인 |

## 참고 자료

- [Kubernetes 구성 요소](https://kubernetes.io/docs/concepts/overview/components/)
- [Controller](https://kubernetes.io/docs/concepts/architecture/controller/)
- [Annotation](https://kubernetes.io/docs/concepts/overview/working-with-objects/annotations/)
- [kubeadm 구현 상세와 Static Pod](https://kubernetes.io/docs/reference/setup-tools/kubeadm/implementation-details/)
- [고가용성 토폴로지](https://kubernetes.io/docs/setup/production-environment/tools/kubeadm/ha-topology/)
- [kubeadm 설치 및 Swap 설정](https://kubernetes.io/docs/setup/production-environment/tools/kubeadm/install-kubeadm/)
- [컨테이너 런타임 사전 요구사항 및 IP Forwarding](https://kubernetes.io/docs/setup/production-environment/container-runtimes/)
- [Kubernetes 통신 포트](https://kubernetes.io/docs/reference/networking/ports-and-protocols/)
- [gVisor 구조](https://gvisor.dev/docs/)
- [VirtualBox VBoxManage 명령어](https://docs.oracle.com/en/virtualization/virtualbox/7.2/user/vboxmanage.html)
- [NetworkManager 설정 문서](https://networkmanager.dev/docs/api/latest/nm-settings-nmcli.html)
- [NTPsec ntpwait](https://docs.ntpsec.org/latest/ntpwait.html)

수업 필기와 실습 결과를 재현 가능한 순서로 정리하고, 공식 문서로 보완한 개념과 향후 작업을 구분했다.
