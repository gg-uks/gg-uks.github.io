---
title: "Kubernetes 3일차: TLS · RBAC · Scheduler · Calico IPAM"
date: 2026-12-23 00:00:00 +0900
categories: [Kubernetes]
tags: [kubernetes, tls, rbac, grpc, etcd, scheduler, service, endpointslice, kube-proxy, calico, calicoctl, ipam, cidr, bgp, bird, troubleshooting]
study_order: 30
permalink: /posts/kubernetes-day-3/
---

Kubernetes 2일차의 Pod 생성 및 스케줄링 학습에 이어 API 통신과 인가, Service 경로를 복습하고 실제 Calico IPAM의 IP Pool 및 할당 블록을 조회했다. 실제 실행 결과와 추가 검증 명령을 구분해 기록한다.

[일차별 Kubernetes 학습 기록](/study/kubernetes/) · [Kubernetes 핵심 키워드](/library/kubernetes/) · [이전 2일차](/posts/kubernetes-day-2/)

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
- [ ] BlockAffinity로 소유 노드 확인 및 IP borrowing 여부 확인
- [ ] BIRD/BGP 실제 활성 상태와 노드별 라우팅 검증
- [ ] Service/EndpointSlice/Pod IP·포트 비교 및 실제 통신 검증

**핵심 정리:** Scheduler는 Pod 배치 노드를 선택하고, Calico IPAM은 IP 주소를 할당하며, Calico 네트워크는 Pod 간 통신 경로를 구성한다. Service와 EndpointSlice는 접근점 및 백엔드 목록을 제공하고 kube-proxy는 설정된 모드에 따라 Service 트래픽 전달 규칙을 동기화한다.

## 참고 자료

- [Kubernetes Scheduler](https://kubernetes.io/docs/concepts/scheduling-eviction/kube-scheduler/)
- [Service](https://kubernetes.io/docs/concepts/services-networking/service/)
- [EndpointSlice](https://kubernetes.io/docs/concepts/services-networking/endpoint-slices/)
- [Virtual IPs and Service Proxies](https://kubernetes.io/docs/reference/networking/virtual-ips/)
- [Calico: Install calicoctl](https://docs.tigera.io/calico/latest/operations/calicoctl/install)
- [Calico: ipam show](https://docs.tigera.io/calico/latest/reference/calicoctl/ipam/show)
- [Calico: node status](https://docs.tigera.io/calico/latest/reference/calicoctl/node/status)
