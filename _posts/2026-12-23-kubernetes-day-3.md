---
title: "Kubernetes 3일차: TLS · RBAC · Scheduler · Calico IPAM"
date: 2026-12-23 00:00:00 +0900
categories: [Kubernetes]
tags: [kubernetes, tls, rbac, grpc, etcd, scheduler, service, endpointslice, kube-proxy, calico, calicoctl, ipam, cidr, bgp, bird, troubleshooting]
study_order: 30
permalink: /posts/kubernetes-day-3/
---

Kubernetes 2일차의 Pod 생성 및 스케줄링 학습에 이어 API 통신과 인가, Service 경로를 복습하고 실제 Calico IPAM의 IP Pool 및 할당 블록을 조회했다. 실제 실행 결과와 추가 검증 명령을 구분해 기록한다.

[일차별 Kubernetes 학습 기록](/study/kubernetes/) · [Kubernetes 핵심 키워드](/library/kubernetes/) · [이전 2일차](/posts/kubernetes-day-2/) · [CKA 실습 문제집](/posts/cka-practice/)

## 3일차 한눈에 보기

| 학습 주제 | 핵심 개념 |
| --- | --- |
| TLS · RBAC · gRPC | API 통신 암호화, API 권한 제어, RPC 방식의 통신 |
| Scheduler | Filter → Score → Bind |
| etcd | 클러스터 API 상태를 저장하는 분산 Key-Value 저장소 |
| Service · EndpointSlice · kube-proxy | 서비스 검색, 백엔드 목록 관리 및 트래픽 전달 |
| Calico CNI · IPAM | Pod 네트워크와 IP 주소 할당 |
| BIRD · BGP | BGP 사용 시 노드 간 경로 교환 및 라우팅 |
| calicoctl | Calico의 노드, IPPool, IPAM 블록 조회 |
| Node 확장 · 장애 대응 | VM 복제 후 Worker 가입, kube-proxy 및 Node IP 점검 |
| CoreDNS | 내부 DNS, kube-dns Service 및 EndpointSlice |

## 강의 필기

### 1. TLS, RBAC, gRPC

| 용어 | 의미 | Kubernetes에서의 역할 |
| --- | --- | --- |
| TLS (Transport Layer Security) | 전송 구간 암호화, 무결성 보호 및 상대 인증 | kubectl과 API Server의 HTTPS 통신 등 |
| RBAC (Role-Based Access Control) | 역할 기반 접근 제어 | 인증된 사용자·그룹·ServiceAccount의 API 요청 권한(인가) 판단 |
| gRPC (Remote Procedure Call) | 원격 함수를 호출하는 통신 프레임워크. 일반적으로 HTTP/2와 Protocol Buffers 사용 | kubelet ↔ containerd의 CRI 호출, etcd v3 클라이언트 API 등 |
| etcd | 분산형 Key-Value 저장소. Raft 합의 알고리즘 사용 | API Server가 Pod, Service, Secret 등 API 객체 상태를 저장·조회 |

TLS는 통신을 보호하는 기술이고, RBAC는 권한을 판정한다. 인증(Authentication)은 요청자가 누구인지, 인가(Authorization)는 무엇을 할 수 있는지, Admission은 허용된 변경 요청에 추가 정책을 적용하는 단계다. gRPC는 Google에서 시작한 오픈소스 RPC 프레임워크이며 TLS와는 역할이 다르다. API Server의 일반적인 Kubernetes API는 HTTPS 기반이며 모든 내부 통신이 gRPC인 것은 아니다.

### 2. kube-scheduler: Filter & Score

Scheduler는 API Server를 감시하여 아직 배치되지 않은 Pod를 발견한다.

1. **Filter**: CPU/메모리 요청량, 노드 제약 조건 등으로 실행할 수 없는 노드를 제외한다.
2. **Score**: 남은 노드를 설정된 스코어링 규칙에 따라 평가한다.
3. **Bind**: 선택한 노드로 Pod를 배치하도록 API Server에 요청한다.
4. API Server가 배치 정보를 저장하고, 해당 노드의 kubelet이 이를 감시하여 CRI 런타임에 실행을 요청한다.

```text
kubectl → API Server → etcd
              ↕
         Scheduler (Filter → Score → Bind)
              ↓ API Server를 통한 상태 전달
         해당 노드의 kubelet → CRI/containerd
                                  ↓
                           Calico CNI/IPAM
```

Scheduler는 Pod의 실행 위치를 선택하고 Calico IPAM은 Pod sandbox 네트워크 구성 과정에서 IP를 할당한다. Scheduler가 직접 IP를 할당하거나 컨테이너를 실행하는 것은 아니다.

## 3. Service와 Pod 포트 조회 복습

```bash
kubectl get pods -A -o wide
kubectl get svc -A -o wide
kubectl describe svc SERVICE_NAME -n NAMESPACE
kubectl describe pod POD_NAME -n NAMESPACE
kubectl get endpointslices -A
```

| 포트 | 역할 |
| --- | --- |
| nodePort | 외부에서 노드 IP와 함께 사용할 수 있는 Service 접근 포트 |
| port | Service 자체가 제공하는 포트 |
| targetPort | Service가 전달할 백엔드 Pod 목적지 포트 |
| containerPort | 컨테이너 포트 선언 정보. 실제 애플리케이션이 리스닝해야 하며 선언만으로 포트를 열지 않음 |

예를 들어 nginx Pod가 80번에서 리스닝한다면 숫자형 targetPort는 80으로 설정한다. Service의 port는 반드시 80일 필요는 없다. NodePort Service는 일반적으로 ClusterIP도 할당받는다.

EndpointSlice Controller는 selector가 있는 Service의 Label과 일치하는 Pod의 주소, 대상 포트, 준비 상태 등의 정보를 EndpointSlice에 동기화한다. kube-proxy는 Service와 EndpointSlice 변경을 API Server에서 감시하고 노드의 데이터플레인 규칙을 갱신한다. iptables 모드에서는 실제 패킷이 커널의 DNAT 및 백엔드 선택 규칙으로 전달되며, 매 요청을 kube-proxy 프로세스가 받아 중계하는 방식은 아니다.

```text
외부 클라이언트: Node IP:30080 ─┐
내부 클라이언트: ClusterIP:80   ├─ Service 처리 규칙 → Pod IP:80
                               ┘                       ↓
                                                 Calico 네트워크 경로
```

Service IP를 반드시 물리적으로 한 번 거치는 구조가 아니다. 직접 Pod IP로 통신할 때는 Service 변환 기능이 필요하지 않다. 반면 Calico는 Pod 간 통신 경로를 구성하고 NetworkPolicy를 집행한다.

## 실습 1. 조회 명령어 Alias 영구 등록

반복적으로 사용하는 전체 Pod 상세 조회 명령을 pall로 등록하면 새 Bash 세션에서도 사용할 수 있다.

```bash
echo "alias pall='kubectl get pods -A -o wide'" >> ~/.bashrc
source ~/.bashrc
pall
```

이미 등록했다면 중복 추가할 필요가 없다. 사용자별 ~/.bashrc에 저장되며 -A는 전체 Namespace, -o wide는 Pod IP·배치 노드 등을 추가 표시한다.

## 실습 2. Calico 및 BIRD 라우팅 정보 확인

Calico는 CNI 네트워크 플러그인이고 calicoctl은 Calico 관리 CLI다. BGP를 사용하는 Calico 구성에서는 BIRD가 BGP 경로 교환에 관여하며 Linux 커널 라우팅 테이블을 통해 다른 노드의 Pod 대역으로 패킷을 전달한다. VXLAN 등 BGP를 사용하지 않는 구성도 있으므로 실제 모드를 확인해야 한다.

실제 명령 및 결과:

```bash
ip route | grep bird
# 출력 없음
```

이는 해당 명령 실행 시 기본 라우팅 테이블에 bird 문자열이 포함된 경로가 없었다는 의미다. Calico 장애라고 단정할 수 없으며 전체 라우팅 테이블, BGP 활성화 여부와 IPPool의 캡슐화 설정을 함께 확인한다.

## 실습 3. calicoctl 설치 및 도구 구분

### 1. 호스트 바이너리 설치 (실제 실행)

```bash
curl -L "https://github.com/projectcalico/calico/releases/download/v3.33.1/calicoctl-linux-amd64" -o calicoctl
chmod +x ./calicoctl
sudo mv ./calicoctl /usr/local/bin/calicoctl
```

94.70M 파일을 다운로드했고 실행 권한을 부여하여 PATH에 포함되는 /usr/local/bin에 이동했다. 이후 같은 URL을 한 번 더 다운로드했지만 설치 목적의 중복 다운로드는 필요하지 않다.

### 2. Kubernetes 내 calicoctl Pod 배포 (실제 실행 기록)

**주의: 아래는 수업에서 사용한 과거 매니페스트 기록이다.** v3.33.1 바이너리 설치와 별개로 v3.17 아카이브의 Pod 매니페스트를 사용했다. 동일 버전인지 확인하지 않은 상태에서 그대로 재현하거나 운영 환경에 적용하는 것을 권장하지 않는다.

```bash
kubectl apply -f https://docs.projectcalico.org/archive/v3.17/manifests/calicoctl.yaml
```

| 생성 리소스 | 역할 |
| --- | --- |
| ServiceAccount/calicoctl | Pod가 Kubernetes API에 인증할 때 사용하는 계정 |
| Pod/calicoctl | 클러스터 내부에서 calicoctl 실행 |
| ClusterRole/calicoctl | API 접근 권한 규칙 |
| ClusterRoleBinding/calicoctl | 해당 역할을 계정 등 주체에 연결 |

실제 출력은 모두 created였다. 호스트에 설치한 calicoctl과 Pod 안의 calicoctl은 서로 다른 실행 파일이다. 이 실습에서는 이후 조회 명령을 Pod 내부에서 실행했다. 오래된 CLI/매니페스트는 호환성 및 RBAC 권한 범위를 검토해야 한다.

```bash
# 실제 버전·이미지 확인용 (추가 검증, 아직 미실행)
calicoctl version
kubectl -n kube-system exec calicoctl -- calicoctl version
kubectl -n kube-system get pod calicoctl -o jsonpath='{.spec.containers[*].image}'
kubectl -n kube-system get ds calico-node -o jsonpath='{.spec.template.spec.containers[*].image}'
kubectl describe clusterrole calicoctl
```

이후에는 클러스터 Calico 버전과 호환되는 공식 calicoctl을 사용하고 최소 권한 원칙에 따라 접근 권한을 구성한다.

### 3. Calico Pod 실제 상태 확인

```bash
pall | grep calico
```

| 구성 요소 | 개수 / 상태 | 배치 |
| --- | --- | --- |
| calico-node | 4개, 모두 1/1 Running | k8s-mastar, node1, node2, node3 |
| calico-kube-controllers | 1/1 Running | k8s-node1, Pod IP 10.111.156.70 |
| calicoctl | 1/1 Running, 재시작 0 | k8s-node2 |

calico-node의 IP가 노드 IP와 같다. Calico 시스템 에이전트 및 관리 Pod는 일반 워크로드 Pod와 주소 사용 방식이 다를 수 있으므로 hostNetwork 설정을 확인한다. 기존 Calico Pod의 RESTARTS에 1 (<invalid> ago)가 보였다. 이는 시간 표시를 확인할 필요가 있음을 의미하지만 이번 상태 출력만으로 시각 문제의 재발이나 네트워크 장애를 확정할 수 없다.

### 4. 도움말 및 Calico Node 조회

```bash
kubectl -n kube-system exec calicoctl -- calicoctl -h
kubectl -n kube-system exec calicoctl -- calicoctl get node
```

```text
NAME
k8s-mastar
k8s-node1
k8s-node2
k8s-node3
```

Calico에 4개의 Node 리소스가 존재함을 확인했다. 일반적인 클러스터 노드 상태는 kubectl get nodes -o wide로 별도 확인한다.

## 실습 4. Calico IPAM: IP Pool 및 IP 블록 조회

IPAM(IP Address Management)은 Pod 네트워크에 사용할 주소를 관리한다. Calico는 IPPool을 여러 블록으로 나누고 필요한 노드에 블록을 할당하는 방식으로 주소를 관리할 수 있다.

### 1. IP Pool 사용량 (실제 결과)

```bash
kubectl -n kube-system exec calicoctl -- calicoctl ipam show
```

| IP Pool | 전체 주소 | 사용 중 | 미사용 |
| --- | ---: | ---: | ---: |
| 10.96.0.0/12 | 1,048,576 | 17 | 1,048,559 |

실제 CLI는 전체/미사용 주소를 1.0486e+06으로 표시했다. 위 정확한 총량 및 미사용 수는 /12 CIDR와 사용량 17로 계산한 값이다. 반올림된 표시(0%, 100%)가 사용 중인 IP가 0개라는 의미는 아니다.

1일차 주소 계획은 Pod CIDR 10.96.0.0/12, Service CIDR 20.96.0.0/16이었다. IPAM 출력의 10.96.0.0/12는 Pod 주소 풀과 일치한다. Service ClusterIP는 별도의 주소 범위에서 관리된다. 20.96.0.0/16은 RFC 1918 사설 주소가 아니므로 신규 환경에서는 네트워크 충돌 가능성을 검토한다.

### 2. 블록별 주소 사용량 (실제 결과)

```bash
kubectl -n kube-system exec calicoctl -- calicoctl ipam show --show-blocks
```

| 할당 블록(CIDR) | 주소 범위 | 전체 | 사용 | 미사용 |
| --- | --- | ---: | ---: | ---: |
| 10.101.131.128/26 | 10.101.131.128–191 | 64 | 1 (2%) | 63 |
| 10.109.131.0/26 | 10.109.131.0–63 | 64 | 6 (9%) | 58 |
| 10.111.156.64/26 | 10.111.156.64–127 | 64 | 5 (8%) | 59 |
| 10.111.218.64/26 | 10.111.218.64–127 | 64 | 5 (8%) | 59 |
| 합계 | 4개 블록 | 256 | 17 | 239 |

- /12: 2^(32−12) = 1,048,576개 주소
- /26: 2^(32−26) = 64개 주소
- 블록 4개 중 총 17개 주소가 할당되었다. 17개가 모두 일반 Pod라는 뜻은 아니며 터널 등 다른 IP 할당도 포함될 수 있다.
- 노드 4개와 블록 4개가 관찰되었지만 이 출력만으로 각 블록의 정확한 소유 노드를 확정할 수 없다. 노드는 필요에 따라 여러 블록을 가질 수 있고 설정에 따라 다른 블록 주소를 빌릴 수 있다.
- 2일차에 확인한 node2의 myweb IP 10.109.131.9는 10.109.131.0/26에, 이번 node1의 컨트롤러 IP 10.111.156.70은 10.111.156.64/26에 포함된다. IP 범위 일치는 확인되지만 블록 소유자 확인은 별도다.

```text
IP Pool: 10.96.0.0/12
 ├─ 10.101.131.128/26  (1/64)
 ├─ 10.109.131.0/26    (6/64)
 ├─ 10.111.156.64/26   (5/64)
 └─ 10.111.218.64/26   (5/64)
 나머지: 아직 블록으로 할당되지 않은 주소 영역 등
```

## 실습 5. Pod 생성·삭제에 따른 IPAM 할당 및 반환 검증

IPAM 블록이 실제로 Pod의 IP 주소를 관리하는 데 활용되는지 ip-check Pod의 생명주기와 연결하여 확인했다. IPAM이 할당/회수를 수행하며, 블록(CIDR)은 주소를 관리하는 단위이다.

### 1. ip-check 생성 후 상태 확인 (실제 결과)

```text
NAME       READY   STATUS    RESTARTS   AGE   IP              NODE
ip-check   1/1     Running   0          34s   10.111.156.74    k8s-node1
```

Pod가 k8s-node1에 배치되어 10.111.156.74를 할당받았다. IP가 속한 범위는 10.111.156.64/26 (10.111.156.64–127)이다. Pod를 생성한 정확한 명령 및 이미지는 제공된 로그에 없어서 임의로 기록하지 않는다.

```bash
kubectl -n kube-system exec calicoctl -- calicoctl ipam show --show-blocks
```

전체 IPPool 사용량은 17개에서 18개로, 해당 블록 사용량은 5개에서 6개로 증가했다. 나머지 3개 블록은 변하지 않았다.

### 2. ip-check 삭제 후 확인 (실제 수행)

```bash
kubectl delete po ip-check
kubectl -n kube-system exec calicoctl -- calicoctl ipam show --show-blocks
```

```text
pod "ip-check" deleted from default namespace
```

| 대상 | 생성 전 | 생성 후 | 삭제 후 |
| --- | ---: | ---: | ---: |
| IP Pool 10.96.0.0/12 사용량 | 17 | 18 | 17 |
| 10.101.131.128/26 사용량 | 1 | 1 | 1 |
| 10.109.131.0/26 사용량 | 6 | 6 | 6 |
| 10.111.156.64/26 사용량 | 5 (8%) | 6 (9%) | 5 (8%) |
| 10.111.218.64/26 사용량 | 5 | 5 | 5 |
| 10.111.156.64/26 미사용 주소 | 59 | 58 | 59 |

```text
Pod 생성 → Scheduler가 node1 배치 → Calico IPAM이 IP 할당
                                        ↓
                          10.111.156.64/26: 5 → 6
                                        ↓
Pod 삭제 → CNI 네트워크 정리 → Calico IPAM이 IP 반환
                          10.111.156.64/26: 6 → 5
```

**검증 결론:** ip-check 생성·삭제에 따라 해당 블록 및 IPPool의 사용량이 각각 1씩 증가했다가 원래 값으로 돌아왔다. 따라서 Pod IP의 동적 할당과 반환을 실습에서 확인했다. 블록 자체는 삭제되지 않았으며 반환받은 주소는 재할당할 수 있는 상태가 된다. 블록 소유 노드 확인은 BlockAffinity 조회, 특정 주소 할당 여부 확인은 calicoctl ipam show --ip=10.111.156.74로 별도 검증할 수 있다(아직 미실행).

## 강의 그림 해설: Calico veth · BIRD · 노드 간 라우팅

첨부한 수업 그림 두 장을 바탕으로 Pod가 노드에 연결되는 과정과 서로 다른 노드의 Pod 통신을 정리했다. 그림의 주소 10.111.218.76과 인터페이스 이름 calie2804730689는 수업 그림의 예시다. 앞서 직접 조회한 ip-check 주소는 10.111.156.74였으므로 동일 시점의 실제 결과로 혼동하지 않는다.

### 1. Pod 생성 시 가상 랜카드(veth pair)가 만들어지는 과정

```text
                 Node (VM)
 ┌───────────────────────────────────────────────────┐
 │ Pod: ip-check                                     │
 │ eth0 (그림: 10.111.218.76)                         │
 │   │                                               │
 │   │ veth pair                                     │
 │   ▼                                               │
 │ calie2804730689 (호스트 측 가상 인터페이스)        │
 │   │                                               │
 │ Linux 커널 L3 라우팅 / Calico 정책                 │
 │   ├── 같은 노드 Pod → 해당 Pod의 cali*            │
 │   ├── IP-in-IP → tunl0 → enp0s8 → 다른 Node       │
 │   └── 직접 라우팅 → enp0s8 → 다른 Node            │
 └───────────────────────────────────────────────────┘
```

| 그림의 구성 요소 | 정확한 역할 |
| --- | --- |
| ip-check Pod / eth0 | Pod의 네트워크 네임스페이스에 있는 가상 NIC. IPAM이 할당한 Pod IP 사용 |
| veth pair | 양 끝이 연결된 가상 이더넷 장치. 한쪽에서 들어간 프레임이 반대쪽으로 전달됨 |
| calie2804730689 | veth의 호스트 측 인터페이스 예시. 일반적인 Calico Linux 네트워크 구성에서 cali로 시작하는 이름을 사용 |
| vRouter (Calico) | 개념적으로 표시한 Linux 호스트의 L3 라우팅 및 네트워크 정책 처리. 별도 물리 라우터나 반드시 존재하는 독립 vRouter Pod가 아님 |
| tunl0 | IP-in-IP 캡슐화를 사용하는 경우의 IPv4 터널 인터페이스 |
| enp0s8 | 실습 VM의 노드 간 연결용 Host-only 네트워크 인터페이스 (실제 경로는 라우팅 테이블로 확인) |

Pod 생성 시 순서:

1. Scheduler가 Pod를 노드에 Bind하도록 API Server에 요청한다.
2. 해당 노드 kubelet이 Pod 배치를 확인하고 CRI 런타임(containerd)에 sandbox 생성을 요청한다.
3. 런타임이 Calico CNI를 호출하고 IPAM이 IPPool의 블록에서 IP를 할당한다.
4. 일반적인 Calico veth 기반 구성에서 CNI가 가상 인터페이스 한쪽을 Pod 네임스페이스의 eth0, 다른 쪽을 노드의 cali* 인터페이스로 연결한다.
5. Pod 인터페이스와 경로를 설정한다. Calico의 Felix 등 노드 에이전트는 호스트 라우팅 및 해당 구성의 네트워크 정책을 관리한다.
6. 컨테이너가 Pod 네트워크 네임스페이스를 공유하며 통신한다.

IPAM은 주소 할당 담당이고 veth는 실제 패킷을 옮기는 연결 장치다. 그림의 가로선은 연결을 설명하는 표시이지 Docker의 docker0 같은 공용 L2 브리지가 반드시 있다는 뜻은 아니다. 일반적인 Calico veth 기반 데이터 경로는 각 Pod를 호스트의 L3 라우팅에 연결한다. hostNetwork Pod는 별도의 일반 Pod 네트워크 구성과 다를 수 있다.

### 2. 노드 간 라우팅 정보 공유 (BIRD / BGP)

```text
                  Calico IPAM
                      │
     주소 할당·회수 / 노드별 IPAM 블록 관리
            ┌─────────┴─────────┐
          Node A              Node B
        IPAM Block A        IPAM Block B
            │                    │
        Linux routing        Linux routing
            ↕                    ↕
         BIRD ─── BGP ──────── BIRD
            │                    │
         cali*                 cali*
            │                    │
          Pod A                Pod B

  BGP: 도달 가능한 Pod 대역과 다음 홉 정보 교환
  실제 데이터 패킷: Linux 커널의 라우팅 경로를 사용
```

BGP가 활성화된 BIRD 기반 구성에서는 BIRD가 다른 노드로 도달 가능한 경로를 교환하고 경로 정보를 커널 라우팅과 연동한다. 기본적인 노드 간 BGP Full Mesh는 모든 피어가 연결되는 형태이며 대규모 환경에서는 Route Reflector도 사용할 수 있다. BIRD는 패킷마다 프록시하는 장비가 아니라 경로 교환을 담당하는 제어 영역 프로그램이다. VXLAN-only 구성 등에서는 BGP가 반드시 필요하지 않다.

### 3. 실제 데이터 패킷이 이동하는 방법

2일차의 myweb IP 10.109.131.9를 node2의 목적지 예시로, 3일차 ip-check IP 10.111.156.74를 node1의 출발지 예시로 사용해 설명한다. 두 Pod가 동시에 존재했고 연결에 성공했다는 기록은 아니며, ip-check는 앞선 실습에서 삭제했다.

| 통신 방식 | 패킷 이동 경로 | 캡슐화 |
| --- | --- | --- |
| 같은 노드 Pod 간 | eth0 → cali* → 호스트 L3 라우팅 → 대상 cali* → eth0 | 일반적으로 없음 |
| 다른 노드, Direct | eth0 → cali* → 출발 노드 L3 라우팅 → 노드 NIC → 목적 노드 L3 라우팅 → cali* → eth0 | 없음. 네트워크가 Pod 대역의 경로를 처리할 수 있어야 함 |
| 다른 노드, IP-in-IP | eth0 → cali* → L3 라우팅 → tunl0 → 노드 NIC → 상대 노드에서 역캡슐화 → cali* → eth0 | 원래 IP 패킷에 외부 IPv4 헤더 추가 |
| 다른 노드, VXLAN | eth0 → cali* → L3 라우팅 → VXLAN 인터페이스 → 노드 NIC → 상대 노드에서 역캡슐화 → cali* → eth0 | VXLAN/UDP/IP 캡슐화 |

```text
IP-in-IP 전송 예시 (개념)

[외부 IP 헤더]
 SRC Node IP: 192.168.56.101
 DST Node IP: 192.168.56.102
 └─ [원래 IP 패킷]
    SRC Pod IP: 10.111.156.74
    DST Pod IP: 10.109.131.9
```

물리/가상 노드 네트워크(Underlay)는 외부 노드 IP를 기준으로 패킷을 운반한다. 목적 노드에서 외부 헤더를 벗기면 내부 Pod IP 패킷이 전달된다. IP-in-IP 자체는 NAT가 아니며, 원래 Pod IP를 노드 IP로 바꾸는 것이 아니라 IP 헤더를 추가하여 감싸는 방식이다. CrossSubnet 설정에서는 노드의 서브넷이 다를 때만 캡슐화할 수 있다.

Direct 방식에서는 tunl0가 패킷 경로에 필요하지 않다. VXLAN 방식에서는 일반적으로 vxlan.calico 인터페이스를 사용한다. tunl0가 그림에 존재하거나 실제 노드에 존재하는 것만으로 현재 모든 통신에 IP-in-IP가 적용되었다고 판단하면 안 된다.

### 4. 그림과 실제 실습의 연결

| 단계 | 담당 요소 |
| --- | --- |
| Pod를 어느 노드에 실행할지 결정 | Scheduler |
| Pod IP 할당 및 반환 | Calico IPAM / IPAM Block |
| Pod를 노드 네트워크에 연결 | Calico CNI / veth pair |
| 로컬 라우팅 및 정책 설정 | Calico Felix 등의 노드 구성 요소 |
| BGP 경로 교환 (활성 구성) | BIRD |
| 실제 패킷 전달 | Linux 커널 |
| Service 목적지를 Pod IP:targetPort로 변환 | kube-proxy 등 Service 데이터플레인 |

Service가 아니라 Pod IP로 직접 접근하는 경우에는 일반적으로 kube-proxy의 Service DNAT가 필요하지 않다. Docker Swarm에서 공부한 overlay와 비교하면 둘 다 노드 간 컨테이너/Pod 통신을 해결하지만, Calico는 설정에 따라 캡슐화 없이도 L3 라우팅을 할 수 있다는 차이가 있다.

### 5. 실제 인터페이스 및 경로 확인 (추가 실습용, 미실행)

```bash
# 현재 Pod와 배치 노드 확인
pall

# 살아 있는 일반 Pod 내부 (ip 명령이 설치된 경우)
kubectl exec -n NAMESPACE POD_NAME -- ip -br addr
kubectl exec -n NAMESPACE POD_NAME -- ip route

# 해당 Pod가 실행되는 노드에 SSH 접속한 뒤
ip -br link | grep '^cali'
ip -d link show tunl0
ip -d link show vxlan.calico
ip route
ip route | grep bird
ip route get POD_IP

# 클러스터의 실제 캡슐화 모드 확인
kubectl get ippools.crd.projectcalico.org \
  -o custom-columns='NAME:.metadata.name,CIDR:.spec.cidr,IPIP:.spec.ipipMode,VXLAN:.spec.vxlanMode'

# 호스트에서 BGP 상태 확인 (BIRD 기반 구성)
sudo calicoctl node status
```

삭제한 ip-check 대신 현재 실행 중인 Pod 이름 및 IP를 사용한다. 노드에서 ip route get으로 로컬 Pod 목적지와 다른 노드 Pod 목적지의 경로를 비교한다. `ip route | grep bird` 출력이 없었던 원인은 아직 미확인이다. 캡슐화 모드, BGP 설정, 실제 호스트의 경로를 함께 확인해야 한다.

참고: [Calico networking architecture](https://docs.tigera.io/calico/latest/networking/determine-best-networking) · [Calico data path](https://docs.tigera.io/calico/latest/reference/architecture/data-path) · [Overlay networking](https://docs.tigera.io/calico/latest/networking/configuring/vxlan-ipip) · [BGP peering](https://docs.tigera.io/calico/latest/networking/configuring/bgp)

## 실습 6. Node.js 이미지 → Pod → Service → EndpointSlice

### 1. Node.js 애플리케이션 및 Docker 이미지 확인

실습 앱은 8000번에서 HTTP 요청을 받아 문자열을 반환하는 Node.js 웹 서버다. Bash에 JavaScript 코드를 직접 입력하면 syntax error가 발생하므로 Node.js REPL 또는 JavaScript 파일로 실행해야 한다.

```javascript
const http = require('http');

http.createServer((req, res) => {
    res.setHeader('Content-Type', 'text/plain');
    res.end("Welcome to MY Kubernetes~! by namguk.\n");
}).listen(8000, '0.0.0.0');
```

Docker에서 node:21-slim 기반 컨테이너 runapp-nodejs의 포트가 8000:8000으로 매핑된 것을 확인했지만 처음에는 curl 연결에 실패했다. 경량 이미지 내부에서 ps가 설치되어 있지 않아 호스트에서 docker top으로 확인했다.

```bash
docker top runapp-nodejs
docker logs runapp-nodejs
```

docker top의 CMD는 node였으며, REPL에 서버 코드를 입력한 뒤 종료하자 컨테이너가 중지된 상태로 확인됐다. 포트를 publish하는 것만으로 HTTP 서버가 실행되지는 않으며, REPL 대신 앱 파일을 컨테이너의 주 프로세스로 실행하는 방식이 재현성과 지속 실행에 적합하다. Docker 컨테이너가 최종적으로 HTTP 응답에 성공했다는 출력은 별도로 제공되지 않았다.

실제 이미지 목록:

| 이미지 | 이미지 ID | 디스크 사용량 | 콘텐츠 크기 |
| --- | --- | ---: | ---: |
| namguk/mynode:1.0 | 4019fc714ac7 | 295MB | 73.1MB |
| node:21-slim | dfc05dee209a | 295MB | 73.1MB |

마스터에서 docker images로 이미지를 확인했다. Docker 로컬 이미지 저장소와 Worker의 Kubernetes CRI 런타임 이미지 저장소는 자동으로 공유된다고 가정하지 않는다. Pod가 배치될 노드의 런타임에 이미지가 있거나 해당 노드가 접근 가능한 레지스트리에서 내려받을 수 있어야 한다. 실제 이미지 빌드·push·pull 명령과 imageID는 제공되지 않아 별도 검증 대상으로 둔다.

### 2. Pod 매니페스트 작성 및 생성

파일: mynode-pod.yaml

제공된 필기에서 kind의 소문자 표기와 주석 처리된 본문을 수정하여 실행 가능한 형태로 정리했다. 아래는 수정된 매니페스트 예시이며 새 실습에서는 lab-ns Namespace와 이미지 접근 가능 여부를 먼저 확인한다.

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: mynode-pod
  namespace: lab-ns
  labels:
    app: run
spec:
  containers:
    - name: mynode-container
      image: namguk/mynode:1.0
      ports:
        - containerPort: 8000
```

| 작성 항목 | 역할 |
| --- | --- |
| apiVersion: v1 | Core API 그룹의 버전 |
| kind: Pod | 생성할 리소스 종류. 대소문자를 정확히 구분 |
| metadata.name | Pod 리소스 이름 |
| metadata.namespace | 리소스가 속하는 Namespace |
| labels: app: run | Service selector 등이 Pod를 찾을 때 사용하는 Label |
| containers.name | Pod 내부 컨테이너 이름 |
| containers.image | 실행할 컨테이너 이미지 |
| containerPort: 8000 | 앱의 컨테이너 내부 포트 선언. 실제 리스닝/외부 공개와 별개 |

실제 최초 실행 오류:

```text
Error from server (BadRequest): error when creating "mynode-pod.yaml": pod in version "v1" cannot be handled as a Pod: no kind "pod" is registered for version "v1" in scheme "pkg/api/legacyscheme/scheme.go:30"
```

원인: kind: pod로 작성하여 Kubernetes API가 해당 종류를 인식하지 못했다. 정식 리소스 종류는 Pod(P 대문자)다. YAML의 #으로 시작하는 행은 주석이므로 실제 매니페스트의 apiVersion, metadata, spec도 주석이 아니어야 한다.

```bash
vi mynode-pod.yaml
kubectl apply -f mynode-pod.yaml
```

```text
pod/mynode-pod created
```

실제 조회:

```bash
pall | grep lab-ns
kubectl -n lab-ns get po -o wide
```

| Pod | READY | STATUS | IP | NODE |
| --- | --- | --- | --- | --- |
| mynode-pod | 1/1 | Running | 10.111.156.75 | k8s-node1 |
| myweb | 1/1 | Running | 10.109.131.11 | k8s-node2 |

pall wide 명령은 오류가 났다. pall 자체가 kubectl get pods -A -o wide이므로 뒤의 wide가 포드 리소스 이름으로 해석되고, 전체 Namespace에서 이름으로 리소스를 조회할 수 없어 실패했다. pall 또는 kubectl -n lab-ns get po -o wide를 사용한다.

### 3. Pod IP 직접 접속 검증 (실제 성공)

마스터에서 다음 명령을 실행했다.

```bash
curl 10.111.156.75:8000
```

```text
Welcome to MY Kubernetes~! by namguk.
```

실제 mynode-pod가 node1에서 실행되고 해당 IP:8000으로 HTTP 요청에 응답했다. 마스터에서 Worker node1의 Pod로 직접 접근할 수 있는 경로와 애플리케이션의 8000번 포트 리스닝을 확인한 결과다. Service나 kube-proxy의 Service 주소 변환을 거치지 않는 Pod IP 직접 통신이며, 이 결과만으로 BGP/IP-in-IP/VXLAN 중 어느 방식인지 확정하지 않는다.

### 4. ClusterIP Service 작성 및 생성

파일: mynode-svc.yaml (제공된 실습 원본)

```yaml
kind: Service
apiVersion: v1
metadata:
  name: mynode-svc
  namespace: lab-ns
spec:
  selector:
    app: run
  ports:
    - protocol: TCP
      port: 9000
      targetPort: 8000
  externalIPs:
    - 192.168.56.101
```

| 작성 항목 | 역할 |
| --- | --- |
| kind: Service | 안정적인 접속점 제공 |
| namespace: lab-ns | Service와 selector로 선택할 Pod가 속한 Namespace |
| selector.app: run | Label app=run인 Pod 선택 |
| protocol: TCP | 서비스 전송 프로토콜 |
| port: 9000 | Service로 들어오는 목적지 포트 |
| targetPort: 8000 | 실제 Node.js 앱이 리스닝하는 백엔드 목적지 포트 |
| externalIPs | 실습에서 지정한 추가 외부 접속 주소 |
| type 생략 | 기본값 ClusterIP |

```bash
kubectl apply -f mynode-svc.yaml
```

```text
Warning: spec.externalIPs is deprecated and may no longer be implemented in some clusters
service/mynode-svc created
```

Service 객체는 정상 생성됐다. 단, externalIPs는 Kubernetes가 IP를 자동 할당하거나 외부 라우팅을 설정해 주는 기능은 아니다. 해당 주소로 트래픽이 실제 노드에 도착해야 하고 데이터플레인이 이 기능을 지원해야 한다. Kubernetes 1.36에서 공식 deprecated 되었고 지원이 제거되는 방향이므로 신규 외부 노출 설계는 NodePort, LoadBalancer 등 적합한 방식을 검토한다. 이번 실습은 경고가 나온 원본을 기록한다.

### 5. Service 및 EndpointSlice 연결 확인 (실제 결과)

```bash
kubectl -n lab-ns get po,svc -o wide
kubectl -n lab-ns get endpointslice -o wide
```

| 항목 | 실제 값 |
| --- | --- |
| Service | mynode-svc |
| TYPE | ClusterIP |
| CLUSTER-IP | 20.96.22.225 |
| EXTERNAL-IP | 192.168.56.101 |
| PORT(S) | 9000/TCP |
| SELECTOR | app=run |
| EndpointSlice | mynode-svc-z5z88 |
| ADDRESSTYPE | IPv4 |
| ENDPOINTS | 10.111.156.75 |
| EndpointSlice PORTS | 8000 |
| 실제 백엔드 Pod | mynode-pod (node1) |

```text
Service mynode-svc (lab-ns)
 │ selector: app=run
 │
 ├─ ClusterIP:20.96.22.225:9000
 └─ externalIPs:192.168.56.101:9000 (지원 및 도달 조건 필요)
                  │
         Service 및 EndpointSlice 감시
         kube-proxy → 데이터플레인 규칙 동기화
                  │
          EndpointSlice: mynode-svc-z5z88
          10.111.156.75:8000
                  │
          mynode-pod (Label app=run)
          Node.js HTTP 서버 TCP 8000
```

이는 Service selector와 targetPort에 대응하는 백엔드 주소 정보가 EndpointSlice에 정상 반영됐다는 것을 보여 준다. EndpointSlice Controller가 Service와 Pod를 감시하고 목적지 IP/포트/조건을 동기화하며, kube-proxy가 이를 바탕으로 Service 트래픽을 처리하는 노드 규칙을 설정한다. 실제 패킷이 EndpointSlice 객체를 지나가는 것은 아니다.

이 실습에서는 직접 Pod 접속은 성공했고 Service 객체와 EndpointSlice의 연결 정보를 확인했다. ClusterIP:9000 또는 externalIP:9000에 실제 curl 성공한 결과는 제공되지 않았으므로 서비스 통신 성공으로 단정하지 않는다.

### 6. Pod 삭제 후 EndpointSlice 변화 확인

마지막에 다음 삭제 명령을 입력했다.

```bash
kubectl delete -f mynode-pod.yaml
```

사용자가 제시한 로그는 위 명령에서 끝나므로 삭제 성공 출력 및 삭제 후 EndpointSlice의 실제 상태는 아직 미확인이다. 일반적으로 해당 Pod가 삭제되면 컨트롤러가 EndpointSlice에서 해당 백엔드를 제거하거나 종료 상태를 반영한다. 동일 Label의 다른 Pod가 없다면 준비된 백엔드는 0개가 된다. Service 자체는 별도 객체이므로 Pod YAML만 삭제하면 Service는 유지된다. 직접 만든 단일 Pod는 Deployment 등의 상위 컨트롤러가 관리하지 않는 한 자동 재생성되지 않는다.

추가 검증 명령:

```bash
kubectl -n lab-ns get pod,svc -o wide
kubectl -n lab-ns get endpointslices -l kubernetes.io/service-name=mynode-svc -o wide
kubectl -n lab-ns describe svc mynode-svc

# Pod를 다시 생성한 다음 확인할 명령 (실제 미실행)
kubectl apply -f mynode-pod.yaml
kubectl -n lab-ns get pod -o wide
kubectl -n lab-ns get endpointslices -l kubernetes.io/service-name=mynode-svc -o wide
curl --connect-timeout 3 http://20.96.22.225:9000
# externalIPs 기능이 지원되고 해당 노드 IP로 도달할 경우에만
curl --connect-timeout 3 http://192.168.56.101:9000
```

### 7. 핵심 결과

- [x] Pod kind 대소문자 오류를 수정하여 생성
- [x] mynode-pod 1/1 Running 및 node1 배치 확인
- [x] Pod IP 10.111.156.75:8000 HTTP 응답 확인
- [x] ClusterIP Service 생성 및 외부 IP 설정 경고 확인
- [x] Service 9000 → EndpointSlice 10.111.156.75:8000 매핑 확인
- [ ] Service 실제 HTTP 응답 검증
- [ ] Pod 삭제·재생성 시 EndpointSlice 주소 변화 확인

참고: [Kubernetes Service](https://kubernetes.io/docs/concepts/services-networking/service/) · [EndpointSlice](https://kubernetes.io/docs/concepts/services-networking/endpoint-slices/) · [Container images](https://kubernetes.io/docs/concepts/containers/images/) · [externalIPs deprecation](https://kubernetes.io/blog/2026/05/14/kubernetes-v1-36-deprecation-and-removal-of-service-externalips/)

## 실습 7. Worker Node4 추가 및 IPAM 블록 확장

### 1. VM 복제 후 클러스터 재가입

기존 k8s-node3 VM을 복제하여 k8s-node4를 추가했다. 복제된 VM은 호스트 이름과 IP 주소뿐 아니라 기존 kubelet 설정, 인증서 등이 남을 수 있으므로 독립 노드로 가입하기 전에 확인해야 한다.

| 발생한 문제 | 원인 및 조치 |
| --- | --- |
| systemctl set hostname 오류 | 호스트 이름 변경 명령은 hostnamectl set-hostname |
| node4에서 kubeadm token create 실패 | 관리용 kubeconfig가 없는 Worker에서 실행함. 토큰 생성은 Control Plane에서 실행 |
| IsPrivilegedUser | kubeadm join에 root 권한 필요 |
| kubelet.conf 및 ca.crt가 이미 존재, 10250 포트 사용 중 | 복제된 기존 노드의 kubeadm/kubelet 구성이 남아 있음 |

재현 절차 (기존 클러스터에서 사용 중인 원본 노드는 초기화하지 않는다):

```bash
# 새로 복제한 VM(k8s-node4)에서만
sudo hostnamectl set-hostname k8s-node4
hostname
ip -br addr
# IP, 호스트 이름, MAC 주소 및 기존 클러스터 참여 여부 확인 후
sudo systemctl stop kubelet
sudo kubeadm reset -f

# Control Plane(k8s-mastar)에서 새 가입 명령 생성
sudo kubeadm token create --print-join-command

# 새 Worker에서 출력된 join 명령을 sudo로 실행
# sudo kubeadm join 192.168.56.100:6443 --token <TOKEN> --discovery-token-ca-cert-hash sha256:<HASH>
```

실제 가입 토큰은 인증 정보이므로 기록에서 제외한다. 노출된 토큰은 폐기하고 필요할 때 새로 발급한다. kubeadm reset은 로컬 kubeadm 구성의 초기화를 위한 명령이며 CNI 설정 및 네트워크 규칙 등 모든 흔적을 정리하는 것은 아니다. 이미 정상 가입된 노드의 단일 Pod 장애에 무조건 사용하는 명령이 아니다.

### 2. 가입 및 Calico 확장 확인 (실제 결과)

```bash
kubectl get nodes -o wide
pall | grep k8s-node4
kubectl get blockaffinities.crd.projectcalico.org \
  -o custom-columns='NODE:.spec.node,CIDR:.spec.cidr'
```

| 노드 | Internal IP | Node 상태 | Calico IPAM Block |
| --- | --- | --- | --- |
| k8s-mastar | 192.168.56.100 | Ready | 10.101.131.128/26 |
| k8s-node1 | 192.168.56.101 | Ready | 10.111.156.64/26 |
| k8s-node2 | 192.168.56.102 | Ready | 10.109.131.0/26 |
| k8s-node3 | 192.168.56.103 | Ready | 10.111.218.64/26 |
| k8s-node4 | 192.168.56.104 | Ready | 10.98.122.64/26 |

Node4의 calico-node 및 kube-proxy Pod는 1/1 Running 상태였다. node-exporter Pod도 생성됐으며 IP는 10.111.218.75로 표시됐다. 이 주소는 Node3 소유 블록 범위에 있으므로 IP borrowing 가능성이 있으나 실제 할당 원인은 별도 확인한다. /26은 64개 주소를 가진 블록 크기이고, 노드가 필요에 따라 추가 블록을 할당받을 수도 있다.

## 실습 8. 장애 대응 — kube-proxy CrashLoopBackOff 및 Node IP 고정

### 1. 장애 발견

Node4 가입 후 전체 구성 요소를 조회하는 과정에서 Node3의 kube-proxy만 비정상인 것을 발견했다.

```bash
# Control Plane
pall | grep kube-proxy
```

| 노드 | kube-proxy IP | READY | STATUS |
| --- | --- | --- | --- |
| k8s-mastar | 192.168.56.100 | 1/1 | Running |
| k8s-node1 | 192.168.56.101 | 1/1 | Running |
| k8s-node2 | 192.168.56.102 | 1/1 | Running |
| k8s-node3 | 10.0.2.15 | 0/1 | CrashLoopBackOff (재시작 4회) |
| k8s-node4 | 192.168.56.104 | 1/1 | Running |

CrashLoopBackOff는 컨테이너가 반복 종료되어 Kubernetes가 재시작 대기 시간을 늘리고 있다는 상태 표시다. 모든 노드가 Ready여도 개별 시스템 Pod에 장애가 발생할 수 있다. kube-proxy는 일반적으로 hostNetwork를 사용하며 각 노드에서 Service와 EndpointSlice를 감시하고 서비스 전달 규칙을 동기화한다.

### 2. Node3의 네트워크 확인 (실제 결과)

```bash
# k8s-node3
ip -br addr
ip route
```

| 인터페이스 | IP 또는 연결 대상 | 역할 |
| --- | --- | --- |
| enp0s3 | 10.0.2.15/24 | VirtualBox NAT, 인터넷 연결 |
| enp0s8 | 192.168.56.103/24 | Host-only, 노드 간 통신 |
| tunl0 | 10.111.218.64/32 | Calico IP-in-IP 터널 |
| calia62e99824c0 | 10.111.218.74로 향하는 호스트 경로 | Pod 연결용 veth |
| docker0 | 172.17.0.1/16 (DOWN) | Docker 브리지 |

실제 라우팅 테이블 중 주요 경로:

```text
default via 10.0.2.2 dev enp0s3
10.98.122.64/26 via 192.168.56.104 dev tunl0 proto 80 onlink mtu 1480
10.101.131.128/26 via 192.168.56.100 dev tunl0 proto 80 onlink mtu 1480
10.109.131.0/26 via 192.168.56.102 dev tunl0 proto 80 onlink mtu 1480
10.111.156.64/26 via 192.168.56.101 dev tunl0 proto 80 onlink mtu 1480
blackhole 10.111.218.64/26 proto 80
10.111.218.74 dev calia62e99824c0 scope link metric 1024
192.168.56.0/24 dev enp0s8
```

Node4의 새로운 IPAM 블록(10.98.122.64/26)도 Node3 라우팅 테이블에 반영되었다. blackhole 블록 경로가 존재해도 실제 Pod의 더 구체적인 경로가 우선한다. 전체 Calico 데이터플레인 정상 여부나 BGP 피어 연결은 별도의 통신·BGP 조회로 검증한다.

### 3. 이전 로그 분석 (실제 확인)

```bash
# Control Plane
kubectl get node k8s-node3 -o wide
kubectl logs -n kube-system kube-proxy-tgthl --previous
```

Node3는 Ready, INTERNAL-IP는 192.168.56.103으로 조회되었다. 이전 kube-proxy 로그의 핵심 부분:

```text
"Successfully retrieved NodeIPs" NodeIPs=["192.168.56.103"]
"Using iptables Proxier"
"NodeIPs changed for the node" node="k8s-node3"
newNodeIPs=["10.0.2.15"] oldNodeIPs=["192.168.56.103"]
```

- 확인된 사실: kube-proxy가 Node IP의 192.168.56.103 → 10.0.2.15 변경을 감지했다. 현재 조회 시점에는 주소가 다시 192.168.56.103으로 표시됐다.
- 원인 추정: 두 NIC를 가진 VM에서 kubelet의 Node IP 자동 선택 결과가 달라졌을 가능성이 높다. 기본 경로는 NAT 인터페이스에 있다.
- VM 복제, 재부팅, DHCP 및 NIC 초기화 타이밍은 영향을 줄 수 있는 요인이지만 이번 장애를 직접 유발했다는 증거는 없다.
- nodePortAddresses is unset 경고는 NodePort의 허용 주소 범위 관련 설정 경고이며 단독 종료 원인으로 단정하지 않는다.
- 정확한 종료 원인 및 exit code는 Pod의 lastState.terminated와 이벤트를 추가 확인해야 한다.

```text
VM k8s-node3
 ├─ enp0s3: 10.0.2.15      (NAT / 기본 경로)
 └─ enp0s8: 192.168.56.103 (노드 간 통신)
            ↓
       kubelet: Node IP 자동 선택
            ↓
       API Server: Node 주소 변경
            ↓
       kube-proxy: Node IP 변경 감지
            ↓
       반복 재시작과 관련 가능성 (종료 원인 추가 검증)
```

### 4. 왜 이번에는 Node IP를 직접 지정했는가?

기존에는 자동 선택이 의도한 주소로 동작했기 때문에 직접 지정할 필요가 없었다. 이번에는 Node IP 변경 로그가 확인되었고 실제 kubelet 프로세스에 --node-ip 옵션이 없었다.

```bash
# k8s-node3 (실제 실행)
ps -ef | grep '[k]ubelet'
sudo cat /etc/default/kubelet
```

자동 선택을 사용해도 정상 동작할 수 있으므로 모든 Kubernetes 환경에서 --node-ip가 반드시 필요한 것은 아니다. 다만 NAT와 Host-only를 같이 사용하는 이 실습에서는 노드 간 통신에 사용할 주소를 고정해 자동 선택으로 인한 주소 변경 가능성을 줄이기로 했다. VM NIC의 기존 IP나 기본 게이트웨이는 수정하지 않는다.

### 5. 조치 — kubelet의 Node IP 지정 (사용자 적용 보고)

```bash
# k8s-node3에서만
sudo vi /etc/default/kubelet
```

```bash
KUBELET_EXTRA_ARGS="--node-ip=192.168.56.103"
```

기존 KUBELET_EXTRA_ARGS 옵션이 있다면 유지하면서 --node-ip만 추가하거나 수정한다. kubeadm의 DEB 패키지 기본 systemd 구성은 /etc/default/kubelet의 KUBELET_EXTRA_ARGS를 마지막 인자로 전달한다.

```bash
sudo systemctl daemon-reload
sudo systemctl restart kubelet
ps -ef | grep '[k]ubelet'
```

Node IP 고정 적용을 완료했다고 보고했으나 변경 후 실제 프로세스 출력 및 kube-proxy 상태는 아직 제공되지 않았다.

### 6. 복구 확인 및 후속 대응 (추가 검증)

```bash
# Control Plane
kubectl get node k8s-node3 -o wide
pall | grep kube-proxy

# 기존 Pod가 아직 CrashLoopBackOff라면 삭제 전에 추가 원인 확인
kubectl -n kube-system describe pod kube-proxy-tgthl
kubectl -n kube-system get pod kube-proxy-tgthl \
  -o jsonpath='{.status.containerStatuses[0].lastState.terminated}{"\n"}'

# Node3 IP가 정상인데도 기존 Pod가 계속 실패할 때만 해당 Pod 재생성
kubectl -n kube-system delete pod kube-proxy-tgthl
kubectl -n kube-system get pods -o wide -w
```

kube-proxy는 DaemonSet이 관리하므로 기존 Pod를 삭제하면 새 Pod가 생성된다. 정상 복구 기준은 Node3 Ready, INTERNAL-IP 192.168.56.103, 해당 kube-proxy 1/1 Running이며 실제 Service 접근 테스트로 기능을 추가 검증한다. 이 조치의 핵심은 전체 클러스터 재초기화가 아니라 장애가 있는 노드의 설정과 구성 요소만 점검하고 복구하는 것이다.

참고: [kubelet --node-ip 옵션](https://kubernetes.io/docs/reference/command-line-tools-reference/kubelet/) · [kubeadm과 kubelet 설정 연동](https://kubernetes.io/docs/setup/production-environment/tools/kubeadm/kubelet-integration/) · [kubeadm 클러스터 구성](https://kubernetes.io/docs/setup/production-environment/tools/kubeadm/create-cluster-kubeadm/)

## 실습 9. CoreDNS — Kubernetes 내부 DNS와 Service 이름 해석

### 1. CoreDNS의 역할

CoreDNS는 Kubernetes 내부의 DNS 서버다. Pod가 상대 서비스의 IP를 직접 기억하지 않고 Service 이름으로 접속할 수 있게 DNS 레코드를 제공한다. 일반 ClusterIP Service 이름의 A/AAAA 조회는 Service의 ClusterIP를 반환하며, Headless Service(clusterIP: None)는 준비 상태와 설정에 따른 백엔드 주소를 반환할 수 있다. CoreDNS는 Kubernetes API의 리소스 정보를 감시하고 클러스터 내부 이름을 해석한다. 외부 도메인은 Corefile의 forward 등 설정에 따라 외부 DNS로 전달할 수 있다.

| 비교 대상 | 역할 |
| --- | --- |
| CoreDNS | Service 이름 → IP 주소 해석 (Service Discovery) |
| Service | 안정적인 가상 접속 주소와 포트 제공 |
| EndpointSlice | Service에 연결된 실제 백엔드 주소, 포트, 준비 상태 제공 |
| kube-proxy | Service/EndpointSlice를 감시해 서비스 트래픽을 백엔드로 전달하는 규칙 구성 |
| Calico | Pod IP 할당, 노드 간 Pod 통신 경로 및 네트워크 정책 구성 |

CoreDNS는 DNS 질의에 응답하지 애플리케이션의 HTTP 트래픽을 직접 중계하거나 IPAM처럼 Pod IP를 할당하지 않는다.

### 2. CoreDNS 실제 조회 결과

```bash
kubectl -n kube-system get po,svc,ep -l k8s-app=kube-dns -o wide
```

| 리소스 | IP | 상태 및 역할 |
| --- | --- | --- |
| coredns-559f6c778d-bsfqs | 10.109.131.15 | 1/1 Running, k8s-node2 |
| coredns-559f6c778d-pzd52 | 10.109.131.12 | 1/1 Running, k8s-node2 |
| Service/kube-dns | 20.96.0.10 | ClusterIP, selector: k8s-app=kube-dns |

kube-dns라는 Service 이름은 기존 DNS 구현과의 호환성을 위해 CoreDNS를 사용하는 클러스터에서도 유지된다. 20.96.0.10은 Service CIDR(20.96.0.0/16)의 주소이며, 두 DNS Pod의 IP는 Calico가 관리하는 Pod CIDR(10.96.0.0/12)과 Node2의 10.109.131.0/26 블록에 속한다.

| Service 포트 | 용도 |
| --- | --- |
| 53/UDP | 일반적인 DNS 질의 |
| 53/TCP | TCP DNS 질의 및 UDP에서 처리하기 어려운 응답 등 |
| 9153/TCP | CoreDNS Prometheus 메트릭 수집 (/metrics) |

Endpoints 출력에서 10.109.131.12:9153, 10.109.131.15:9153, 10.109.131.12:53 및 추가 항목이 표시되었다. 두 DNS Pod와 Service의 연결 정보가 등록되어 있음을 확인했다. 포트와 프로토콜의 상세 매핑은 EndpointSlice를 조회하여 확인한다.

### 3. Endpoints API deprecation 대응

실제 경고:

```text
Warning: v1 Endpoints is deprecated in v1.33+; use discovery.k8s.io/v1 EndpointSlice
```

기존 ep(Endpoints)는 조회가 가능했지만 Kubernetes 1.33부터 deprecated API로 안내된다. 앞으로는 EndpointSlice를 사용한다. EndpointSlice에는 Service 이름을 나타내는 kubernetes.io/service-name Label이 사용되므로 별도로 조회한다.

```bash
# 권장 조회 (추가 실습)
kubectl -n kube-system get po,svc -l k8s-app=kube-dns -o wide
kubectl -n kube-system get endpointslices \
  -l kubernetes.io/service-name=kube-dns -o wide
kubectl -n kube-system get endpointslices \
  -l kubernetes.io/service-name=kube-dns -o yaml
```

### 4. DNS 질의 흐름 (현재 실습 주소를 이용한 개념도)

일반 Pod의 dnsPolicy가 ClusterFirst인 경우 kubelet은 설정된 클러스터 DNS 주소와 검색 도메인 정보를 컨테이너에 제공한다. 이 환경에서는 kube-dns Service(20.96.0.10)가 DNS 접속점이다. 실제 Pod의 /etc/resolv.conf를 확인해 DNS 서버 주소와 도메인을 검증한다.

```text
[애플리케이션 Pod]
     │ DNS 질의: mynode-svc.lab-ns
     ▼
[kube-dns Service 20.96.0.10:53]
     │ EndpointSlice 기반 kube-proxy의 서비스 전달 규칙
     ├──► CoreDNS Pod 10.109.131.15:53
     └──► CoreDNS Pod 10.109.131.12:53
     │
     ▼ DNS 응답: 20.96.22.225 (기존 mynode-svc ClusterIP 기준)

[애플리케이션 Pod]
     │ 별도의 HTTP 연결: 20.96.22.225:9000
     ▼
[mynode-svc Service]
     │ kube-proxy의 서비스 전달 규칙
     ▼
[mynode-pod 10.111.156.75:8000] (실습 6의 기존 주소 예시)
```

DNS 질의와 애플리케이션 통신은 별개다. 일반 ClusterIP Service의 DNS 레코드는 Pod IP가 변경되어도 Service가 유지되는 한 같은 Service IP를 제공할 수 있다. DNS가 성공해도 준비된 백엔드가 없거나 앱이 포트에 리스닝하지 않으면 실제 연결은 실패할 수 있다. 위 예시는 앞선 실습의 Service와 Pod 주소를 사용했으며 DNS 및 HTTP 실측 결과가 아니다.

### 5. Service 이름 규칙 및 DNS 확인 (추가 실습, 아직 미실행)

클러스터 도메인이 기본값 cluster.local이라고 가정하면 FQDN(정규화된 도메인 이름)은 Service명.Namespace명.svc.cluster.local 형태다.

| 호출하는 Pod 위치 | Service 이름 사용 예시 |
| --- | --- |
| 같은 Namespace(lab-ns) | mynode-svc |
| 다른 Namespace | mynode-svc.lab-ns |
| FQDN | mynode-svc.lab-ns.svc.cluster.local |

```bash
# DNS 테스트용 임시 Pod 생성 (default Namespace)
kubectl run dns-check --image=busybox:1.36 \
  --restart=Never --command -- sleep 3600
kubectl wait --for=condition=Ready pod/dns-check --timeout=90s

# Pod에 설정된 DNS 정보 확인
kubectl exec dns-check -- cat /etc/resolv.conf

# 기본 Kubernetes Service 및 이전 실습의 Service 이름 조회
kubectl exec dns-check -- nslookup kubernetes.default
kubectl exec dns-check -- nslookup mynode-svc.lab-ns

# 실제 CoreDNS 설정과 kube-dns Service 조회
kubectl -n kube-system get configmap coredns -o yaml
kubectl -n kube-system get svc kube-dns -o wide

# 테스트 종료
kubectl delete pod dns-check
```

예상: /etc/resolv.conf의 nameserver가 20.96.0.10으로 표시되고, 이전 실습의 mynode-svc Service가 기존 ClusterIP로 남아 있으면 해당 이름 조회 시 20.96.22.225가 반환된다. search 도메인은 실제 설정을 확인한다. Service의 현재 상태와 DNS 질의 성공 여부는 추가 검증한다.

### 6. 운영 관점

DNS Pod가 2개 모두 Ready 상태였지만 동일한 k8s-node2에 배치된 점에 유의한다. 해당 노드 장애 시 DNS 서비스 중단 위험이 있으므로 운영 환경에서는 스케줄링 분산(예: topologySpreadConstraints 또는 Pod anti-affinity)과 충분한 노드 자원을 확인하는 것이 좋다. 또한 kube-dns Service 동작에는 노드의 Service 전달 규칙이 필요하므로 kube-proxy 장애 실습과 연결하여 DNS 및 일반 Service 통신을 구분해 점검한다.

참고: [Kubernetes DNS for Services and Pods](https://kubernetes.io/docs/concepts/services-networking/dns-pod-service/) · [DNS 장애 진단](https://kubernetes.io/docs/tasks/administer-cluster/dns-debugging-resolution/) · [CoreDNS 설정](https://kubernetes.io/docs/tasks/administer-cluster/dns-custom-nameservers/) · [CoreDNS Prometheus plugin](https://coredns.io/plugins/metrics/)

## 추가 확인 명령어 (아직 미실행)

### 노드별 블록 소유권과 IPAM 조회

```bash
kubectl get blockaffinities.crd.projectcalico.org \
  -o custom-columns='NODE:.spec.node,CIDR:.spec.cidr,STATE:.spec.state'
kubectl -n kube-system exec calicoctl -- calicoctl ipam show --show-borrowed
kubectl -n kube-system exec calicoctl -- calicoctl ipam show --show-configuration
kubectl get ippools.crd.projectcalico.org -o yaml
```

### 라우팅과 BGP 확인

```bash
ip route
ip route show table all
ip route get 10.109.131.9
sudo calicoctl node status
kubectl get bgpconfigurations.crd.projectcalico.org -o yaml
kubectl get bgppeers.crd.projectcalico.org -o yaml
```

각 명령은 실제 환경에서 해당 리소스와 기능이 제공되는 경우 사용한다. calicoctl node status는 호스트에서 로컬 Calico 및 BGP 피어 상태를 확인하는 명령이다. IPPool의 ipipMode, vxlanMode, natOutgoing과 Calico 설정을 확인하고 실제 라우팅 결과와 대조한다. BGP가 비활성화된 경우 BIRD 경로가 없을 수 있다.

## 복습 및 검증 체크리스트

- [x] TLS, RBAC, gRPC, etcd와 Scheduler Filter/Score 개념 정리
- [x] Calico 4개 노드 리소스 및 시스템 Pod 상태 조회
- [x] pall 명령으로 전체 Pod 상세 조회
- [x] 호스트 calicoctl 설치 및 별도 calicoctl Pod 배포
- [x] IP Pool 10.96.0.0/12에서 17개 주소 사용 확인
- [x] /26 블록 4개와 각 IP 사용량 조회
- [x] ip-check Pod 생성·삭제로 IPAM 할당 및 반환 검증 (17 → 18 → 17)
- [ ] 호스트 CLI, Pod CLI와 Calico 클러스터 버전 일치 여부 확인
- [x] BlockAffinity로 5개 노드의 소유 IPAM 블록 확인
- [ ] Node4의 Pod IP borrowing 여부 확인
- [x] Node3 라우팅 테이블에서 Node4 IPAM 블록 경로 확인
- [ ] BIRD/BGP 실제 활성 상태와 노드별 통신 추가 검증
- [x] Node4 확장 후 5개 Node Ready 확인
- [x] Node3 kube-proxy의 IP 변경 로그 확인 및 kubelet Node IP 고정 적용 보고
- [ ] Node IP 고정 후 kube-proxy Running 및 Service 통신 최종 검증
- [ ] Service/EndpointSlice/Pod IP·포트 비교 및 실제 통신 검증
- [x] CoreDNS 2개 Pod, kube-dns Service IP·포트 및 기존 Endpoints 확인
- [ ] CoreDNS EndpointSlice 및 테스트 Pod 내부 DNS 조회 확인

**핵심 정리:** Scheduler는 Pod 배치 노드를 선택하고, Calico IPAM은 IP 주소를 할당하며, Calico 네트워크는 Pod 간 통신 경로를 구성한다. Service와 EndpointSlice는 접근점 및 백엔드 목록을 제공하고 kube-proxy는 설정된 모드에 따라 Service 트래픽 전달 규칙을 동기화한다.

## 참고 자료

- [Kubernetes Scheduler](https://kubernetes.io/docs/concepts/scheduling-eviction/kube-scheduler/)
- [Service](https://kubernetes.io/docs/concepts/services-networking/service/)
- [EndpointSlice](https://kubernetes.io/docs/concepts/services-networking/endpoint-slices/)
- [Virtual IPs and Service Proxies](https://kubernetes.io/docs/reference/networking/virtual-ips/)
- [Calico: Install calicoctl](https://docs.tigera.io/calico/latest/operations/calicoctl/install)
- [Calico: ipam show](https://docs.tigera.io/calico/latest/reference/calicoctl/ipam/show)
- [Calico: node status](https://docs.tigera.io/calico/latest/reference/calicoctl/node/status)
