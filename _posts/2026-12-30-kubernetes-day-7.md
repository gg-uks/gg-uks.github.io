---
title: "Kubernetes 7일차: kube-proxy · NodePort · iptables NAT"
date: 2026-12-30 00:00:00 +0900
categories: [Kubernetes]
tags: [kubernetes, service, kube-proxy, iptables, nodeport, clusterip, endpointslice, dnat, masquerade]
study_order: 70
permalink: /posts/kubernetes-day-7/
---

[일차별 Kubernetes 학습 기록](/study/kubernetes/) · [Kubernetes 핵심 키워드](/library/kubernetes/) · [이전 6일차](/posts/kubernetes-day-6/)

## 학습 목표

Service 및 EndpointSlice가 API Server에 등록된 뒤 kube-proxy가 각 Node의 Linux netfilter(iptables) 규칙을 구성하는 과정을 실제 NAT 테이블에서 확인한다. 6일차에 학습한 Service의 논리적인 접근점이 실제 트래픽 전달 규칙으로 이어지는 구조를 이해한다.

## 1. kube-proxy iptables NAT 체인 추적 실습

### 실습 환경 및 포트 매핑

2026-12-30, Control Plane(k8s-mastar)에서 명령을 실행했다. 제공된 NAT 규칙에서 확인한 값이다. 공개 기록에서는 실제 ClusterIP, Pod IP 및 Pod CIDR을 기호로 치환했다.

| 항목 | 실제 확인 값 |
| --- | --- |
| Namespace / Service | lab-ns/mynode-svc |
| 프로토콜 | TCP |
| NodePort | 30010 |
| ClusterIP | 실제 주소 생략 |
| Service Port | 9000 |
| Endpoint IP | 실제 주소 생략 |
| Endpoint Port (targetPort에 대응) | 8000 |
| Pod 네트워크 CIDR 조건 | 실제 CIDR 생략 |

Service와 EndpointSlice 자체를 직접 조회하지는 않았으며, 이번 기록은 NAT 규칙으로 관찰한 정보이다.

### 1-1. NodePort 규칙 확인 (실제 실행)

```bash
# NodePort 30010 -> KUBE-EXT 체인 분기 확인
sudo iptables -t nat --list KUBE-NODEPORTS -n | column -t | grep mynode
```

실제 출력 (핵심 열을 정리):

```text
KUBE-EXT-BUJNQL7S5W24NLIG tcp -- 0.0.0.0/0 127.0.0.0/8 /* lab-ns/mynode-svc */ tcp dpt:30010 nfacct-name localhost_nps_accepted_pkts
KUBE-EXT-BUJNQL7S5W24NLIG tcp -- 0.0.0.0/0 0.0.0.0/0   /* lab-ns/mynode-svc */ tcp dpt:30010
```

TCP 목적지 포트 30010에 해당하는 트래픽이 KUBE-EXT-BUJNQL7S5W24NLIG 체인으로 분기된다. 첫 번째 규칙은 목적지가 127.0.0.0/8인 루프백 트래픽을 별도로 매칭하고 nfacct 카운터를 사용한다. 실제 접근 가능 주소 및 방화벽 설정은 별도 확인이 필요하다.

### 1-2. KUBE-EXT 체인과 잘못된 체인 이름 오류

```bash
# 오류 재현: 현재 존재하지 않는 체인 이름 조회
sudo iptables -t nat --list KUBE-EXT-VENBE3DPT3RRD5AR -n | column -t | grep mynode
```

```text
iptables: No chain/target/match by that name.
```

현재 NAT 테이블에 존재하지 않는 체인 이름을 조회하여 발생한 오류다. 이전 예시의 해시 이름을 그대로 사용하지 말고 현재 조회한 KUBE-NODEPORTS 결과의 정확한 타겟 이름으로 확인한다.

```bash
# 현재 NodePort 규칙에서 확인한 KUBE-EXT 체인 조회
# 외부 진입 트래픽에 필요한 SNAT 마킹 규칙 확인
sudo iptables -t nat --list KUBE-EXT-BUJNQL7S5W24NLIG -n | column -t | grep mynode
```

실제 출력:

```text
KUBE-MARK-MASQ all -- 0.0.0.0/0 0.0.0.0/0 /* masquerade traffic for lab-ns/mynode-svc external destinations */
```

외부 목적지용 트래픽에 MASQUERADE 처리를 위한 마킹 규칙이 존재한다. KUBE-MARK-MASQ는 패킷에 마크를 설정하는 역할이며, 실제 SNAT/MASQUERADE는 일반적으로 NAT POSTROUTING 경로에서 수행된다. 이번 grep 출력에는 KUBE-EXT의 전체 규칙과 다음 체인으로의 점프가 나오지 않았으므로 외부 경로를 완전히 입증한 것은 아니다.

### 1-3. ClusterIP 규칙 확인 (실제 실행)

```bash
# ClusterIP:9000 -> Service별 KUBE-SVC 체인 분기 확인
sudo iptables -t nat --list KUBE-SERVICES -n | column -t | grep mynode
```

```text
KUBE-SVC-BUJNQL7S5W24NLIG tcp -- 0.0.0.0/0 <CLUSTER_IP> /* lab-ns/mynode-svc cluster IP */ tcp dpt:9000
```

목적지가 Service ClusterIP의 9000번 포트인 TCP 트래픽을 해당 Service 전용 체인 KUBE-SVC-BUJNQL7S5W24NLIG로 전달한다. NodePort 접근과 ClusterIP 접근은 유입 조건이 다르지만 일반적인 구성에서 같은 백엔드로 연결될 수 있다.

### 1-4. Service 체인의 Endpoint 선택 및 SNAT 마킹

```bash
# Service에서 백엔드 Endpoint를 선택하는 규칙 확인
# KUBE-SVC -> KUBE-SEP; 필요한 트래픽은 SNAT 마킹
sudo iptables -t nat --list KUBE-SVC-BUJNQL7S5W24NLIG -n | column -t | grep mynode
```

```text
KUBE-MARK-MASQ tcp -- !<POD_CIDR> <CLUSTER_IP> /* lab-ns/mynode-svc cluster IP */ tcp dpt:9000
KUBE-SEP-CRM2OSQEUTIJ6SH6 all -- 0.0.0.0/0 0.0.0.0/0 /* lab-ns/mynode-svc -> <ENDPOINT_IP>:8000 */
```

- 출발지가 Pod CIDR에 속하지 않고 Service IP:port로 향하는 패킷은 MASQUERADE 처리를 위해 마킹된다.
- 조회 결과에는 백엔드 Endpoint 체인 1개가 보인다. Endpoint가 여러 개인 일반적인 iptables 모드에서는 Service 체인이 확률 기반 규칙 등으로 백엔드를 선택할 수 있다. 이번 실습으로 여러 Pod 간 로드밸런싱을 확인한 것은 아니다.

### 1-5. Endpoint 체인 및 실제 DNAT 확인

```bash
# 실제 Endpoint별 DNAT 확인: 목적지 주소와 포트를 Pod IP:8000으로 변환
# 자기 자신에게 접근하는 hairpin 트래픽의 SNAT 마킹 확인
sudo iptables -t nat --list KUBE-SEP-CRM2OSQEUTIJ6SH6 -n | column -t | grep mynode
```

```text
KUBE-MARK-MASQ all -- <ENDPOINT_IP> 0.0.0.0/0 /* lab-ns/mynode-svc */
DNAT tcp -- 0.0.0.0/0 0.0.0.0/0 /* lab-ns/mynode-svc */ tcp to:<ENDPOINT_IP>:8000
```

- 백엔드 Pod 자체가 이 Service를 거쳐 자신에게 접근하는 hairpin 상황에 대비한 SNAT 마킹 규칙이다.
- DNAT 규칙은 패킷 목적지 주소와 포트를 실제 Endpoint의 8000번 포트로 바꾼다.
- 연결 추적(conntrack)이 NAT 변환을 연결 단위로 유지한다. 이후 실제 Pod까지의 전달은 노드의 라우팅 및 CNI 네트워크가 담당한다.

## 2. NAT 처리 구조와 컴포넌트 역할

```text
API Server (Service / EndpointSlice)
                  │ Watch
                  ▼
              kube-proxy
                  │ Linux netfilter 규칙 설정
                  ▼
NodePort:30010                  ClusterIP:9000
    │                                  │
    ▼                                  ▼
KUBE-NODEPORTS                   KUBE-SERVICES
    │                                  │
KUBE-EXT                         KUBE-SVC
    └──── 일반적인 구성에서 ────────────┤
          (EXT 전체 규칙 미확인)       ▼
                                     KUBE-SEP
                                        │ DNAT
                                        ▼
                              Pod IP:8000
```

| 구성 | 역할 |
| --- | --- |
| kube-apiserver / etcd | API 객체 및 설정 상태 관리 |
| EndpointSlice Controller | Service의 백엔드 주소, 포트와 Ready 상태 관리 |
| kube-proxy | Node의 트래픽 처리 규칙을 갱신 |
| KUBE-NODEPORTS | NodePort 트래픽 분류 |
| KUBE-EXT | 외부 진입 방식에 따른 처리와 정책 분기 |
| KUBE-SERVICES | ClusterIP 및 Service Port 매칭 |
| KUBE-SVC | Service별 Endpoint 선택 |
| KUBE-SEP | Endpoint별 목적지 NAT |
| KUBE-MARK-MASQ | SNAT이 필요한 트래픽에 마킹 |
| KUBE-POSTROUTING | 마킹 등을 기준으로 MASQUERADE (실제 체인 미조회) |
| CNI / 라우팅 | 변환된 목적지 Pod로 패킷 전달 |

kube-proxy는 일반적인 iptables 모드에서 패킷을 사용자 공간에서 직접 중계하지 않는다. 커널이 netfilter, conntrack, 라우팅 규칙을 통해 실제 패킷을 처리하게 구성한다. NodePort와 ClusterIP가 연결되는 세부 경로는 externalTrafficPolicy, internalTrafficPolicy, proxy 모드 및 구성에 따라 달라진다.

## 3. 정확한 추가 검증 방법 (아직 실행하지 않음)

grep은 Service 이름이 없는 점프 규칙을 숨길 수 있다. 아래처럼 현재 체인 전체를 확인한다.

```bash
kubectl -n lab-ns get svc mynode-svc -o yaml
kubectl -n lab-ns get endpointslice \
  -l kubernetes.io/service-name=mynode-svc -o wide

# 현재 체인 전체 규칙 확인 (grep으로 누락된 분기 포함)
sudo iptables -t nat -S KUBE-NODEPORTS
sudo iptables -t nat -S KUBE-EXT-BUJNQL7S5W24NLIG
sudo iptables -t nat -S KUBE-SVC-BUJNQL7S5W24NLIG
sudo iptables -t nat -S KUBE-SEP-CRM2OSQEUTIJ6SH6

# 패킷 마킹 및 실제 MASQUERADE 규칙 확인
sudo iptables -t nat -S KUBE-MARK-MASQ
sudo iptables -t nat -S KUBE-POSTROUTING

# 규칙별 패킷/바이트 카운터 확인
sudo iptables -t nat -L KUBE-SEP-CRM2OSQEUTIJ6SH6 -n -v -x
```

체인 이름은 현재 실습 조회 결과이며 Service를 변경하거나 삭제하면 달라지거나 사라질 수 있다. 읽기 명령으로 검증하고 kube-proxy가 관리하는 체인을 임의 변경하지 않는다.

## 4. Calico IPAM · ServiceCIDR · iptables 주소 범위 비교

### 4-1. Calico Pod 네트워크 IP Pool 및 Block 조회 (실제 실행)

```bash
# 전체 IP Pool과 현재 할당된 Block별 사용/미사용 주소 확인
kubectl -n kube-system exec calicoctl -- calicoctl ipam show --show-blocks
```

실제 조회 결과 (공개 기록에서 주소 범위 생략):

| Grouping | CIDR | IPs Total | IPs In Use | IPs Free |
| --- | --- | ---: | ---: | ---: |
| IP Pool | Pod Pool (/12) | 1,048,576 | 29 (0%) | 1.0485e+06 (100%) |
| Block | Block 1 (/26) | 64 | 1 (2%) | 63 (98%) |
| Block | Block 2 (/26) | 64 | 8 (12%) | 56 (88%) |
| Block | Block 3 (/26) | 64 | 7 (11%) | 57 (89%) |
| Block | Block 4 (/26) | 64 | 6 (9%) | 58 (91%) |
| Block | Block 5 (/26) | 64 | 7 (11%) | 57 (89%) |

- 전체 /12 IPv4 주소 수: 2^(32-12) = 1,048,576. CLI는 과학적 표기와 정수 백분율을 사용한다.
- /26 Block 하나의 주소 수는 2^(32-26) = 64개이다.
- 조회 시점에 5개 Block의 주소 총량은 320개였으며 사용 29개, Block 내부 미할당 291개이다.
- Pool 전체 통계는 아직 Block으로 할당되지 않은 주소도 포함한다. 0%는 표시 반올림 때문에 나온 값이지 사용량이 없다는 뜻은 아니다.
- IPs In Use는 Pod 개수와 동의어가 아니다. 실제 Calico 구성에 따라 터널 주소 등도 포함될 수 있다.
- Calico IPAM은 IP Pool을 Block 단위로 관리하고 보통 Node와 연관시켜 라우팅 집계를 효율화한다. Node 하나가 여러 Block을 가질 수 있고 경우에 따라 다른 Node의 Block에서 주소를 할당받을 수도 있다. 이 출력만으로 현재 Block별 소유 Node를 단정하지 않는다.

### 4-2. Kubernetes ServiceCIDR 조회 (실제 실행)

```bash
# Kubernetes Control Plane이 Service ClusterIP를 할당하는 주소 범위 조회
kubectl get servicecidr -o wide
```

```text
NAME         CIDRS          AGE
kubernetes   [실제 CIDR 생략] (/16)   8d
```

ServiceCIDR는 Service ClusterIP 할당 범위를 나타내는 클러스터 범위 API 오브젝트이다. 기본 kubernetes ServiceCIDR는 클러스터 초기화 시 kube-apiserver의 service-cluster-ip-range 설정을 기준으로 생성된다.

| 구분 | Calico IP Pool | Kubernetes ServiceCIDR |
| --- | --- | --- |
| 주소 범위 (실습) | Pod Pool (/12) | Service CIDR (/16) |
| 전체 IPv4 주소 수 | 1,048,576 | 65,536 |
| 관리 주체 | Calico IPAM | Kubernetes Control Plane의 Service IP allocator |
| 용도 | Pod 등 Calico가 관리하는 IP 할당 | ClusterIP Service의 가상 접근 주소 할당 |
| 데이터 플레인 | CNI/라우팅 | kube-proxy 등의 Service 구현 |
| 확인 | calicoctl ipam show --show-blocks | kubectl get servicecidr |

주소 총수는 CIDR의 이론상 개수이며, 할당 가능한 Service 수와 동일하지 않다. 예약 주소 및 실제 할당 상태가 영향을 준다. ServiceCIDR는 Pod IP Pool과 별개이며 서로 겹치지 않도록 설계한다. 실습 Service CIDR는 RFC1918 사설 주소가 아닌 범위이므로 운영 환경에서는 외부 연결 및 라우팅 충돌을 고려하여 네트워크 설계를 검토한다.

### 4-3. iptables에서 Service 목적지 주소 추출 (실제 실행)

처음 실행한 명령:

```bash
# 오류 재현: iptables와 -t 사이에 공백이 없음
sudo iptables-t nat -S KUBE-SERVICES | awk '{print $4}' | cut -d/ -f1 | sort -u | head -n 30
```

```text
sudo: 'iptables-t': command not found
```

올바른 명령:

```bash
# NAT KUBE-SERVICES 체인 규칙 출력
# 네 번째 필드 추출 -> CIDR 접미사 제거 -> 중복 제거 -> 처음 30줄 출력
sudo iptables -t nat -S KUBE-SERVICES | awk '{print $4}' | cut -d/ -f1 | sort -u | head -n 30
```

실제 출력 (처음 빈 줄 이후):

```text
[ServiceCIDR에 속하는 실제 IP 14개 생략]
comment
```

14개 IP 문자열이 실제 ServiceCIDR 범위 안에 있다. 문자열 정렬 결과이므로 IP 수치 순서와 다를 수 있다. 빈 줄과 comment는 네 번째 필드를 고정 추출하여 발생한 부산물이다. 이 결과만으로 현재 Service 개수 또는 특정 Service와 IP 대응 관계를 단정하지 않는다.

추가 개선 예제 (미실행):

```bash
# 고정 필드 번호 대신 -d / --destination의 바로 다음 필드만 추출
sudo iptables -t nat -S KUBE-SERVICES \
  | awk '{for(i=1;i<NF;i++) if($i=="-d" || $i=="--destination") print $(i+1)}' \
  | cut -d/ -f1 | sort -u

# 실제 Kubernetes API의 Service 목록과 ClusterIP 확인
kubectl get svc -A -o wide

# IPAddress API 객체로 ClusterIP 할당 정보 추가 조회
kubectl get ipaddresses
```

iptables는 현재 노드에 구성된 Service 트래픽 규칙을 관찰하는 데이터 플레인 관점이다. 외부 IP 규칙 등이 섞일 수 있으므로 Service 할당 상태의 기준은 API 오브젝트이다. IPAddress API의 실제 조회 결과는 아직 제공되지 않았다.

### 4-4. 앞선 NAT 실습과 연결

```text
ServiceCIDR → Kubernetes Service IP allocator
                    ↓
              Service ClusterIP:port
                    ↓
           kube-proxy / iptables DNAT
                    ↓
              Endpoint Pod IP:port
                    ↑
                 Calico IPAM
                    ↑
              Calico IP Pool / Block
```

앞선 실습에서 관찰한 Service IP의 9000번 포트 및 Pod IP의 8000번 포트은 각각 ServiceCIDR와 Calico IP Pool의 범위에 속한다. 이번 iptables 목록에는 앞선 Service IP가 나오지 않았으므로 동일한 시점의 상태로 간주하지 않으며 서비스 변경 여부는 추가 조회가 필요하다.

### 검증 결과

- [x] Calico IP Pool과 5개 /26 Block 및 사용량 조회
- [x] ServiceCIDR 조회로 별도의 ClusterIP 주소 범위 확인
- [x] iptables 명령 공백 오타 수정
- [x] KUBE-SERVICES 내 주소 문자열과 ServiceCIDR 범위 비교
- [ ] 개선된 목적지 추출 명령 실행
- [ ] Service / IPAddress / EndpointSlice의 실제 주소 대응 검증

참고: [Calico IPAM show](https://docs.tigera.io/calico/latest/reference/calicoctl/ipam/show) · [Calico IPAM 개념](https://docs.tigera.io/calico/latest/networking/ipam/get-started-ip-addresses) · [Service CIDR 확장](https://kubernetes.io/docs/tasks/network/extend-service-ip-ranges/) · [Virtual IPs and Service Proxies](https://kubernetes.io/docs/reference/networking/virtual-ips/)


## 5. Service Traffic Policy — External / Internal, Cluster / Local

2026-12-30 강의 이미지 내용을 정리한다. 아래 정책 조합별 동작은 이론 및 복습용 예제이며, 실제 실습에서 설정을 변경하거나 정책별 통신 결과를 검증한 로그는 아직 없다.

### 5-1. 두 가지 정책의 역할

| 필드 | 적용 대상 | 기본값 | Local의 의미 |
| --- | --- | --- | --- |
| externalTrafficPolicy | 외부 진입 주소(NodePort, LoadBalancer, externalIPs)로 들어오는 트래픽 | Cluster | 외부 트래픽이 최초 도달한 Node의 로컬 Endpoint만 사용 |
| internalTrafficPolicy | 내부 Client가 Service ClusterIP로 요청하는 트래픽 | Cluster | Client Pod와 같은 Node의 로컬 Endpoint만 사용 |

Cluster는 일반적으로 클러스터 전체의 사용 가능한 Ready Endpoint를 대상으로 하고, Local은 해당 Node의 사용 가능한 로컬 Endpoint로 제한한다. iptables 모드의 기본 Endpoint 선택은 랜덤 기반이지만, sessionAffinity 및 topology 등 설정에 따라 달라질 수 있어 정확히 동일한 비율을 보장하지 않는다. 이미 연결된 흐름과 새 연결도 구분한다.

internalTrafficPolicy는 Service의 ClusterIP에 대한 설정이며 IP를 직접 지정한 Pod-to-Pod 통신 자체에 적용되는 것은 아니다. externalTrafficPolicy도 클러스터 내부에서 외부 주소에 접속하는 경우 등 세부 동작이 다를 수 있다.

### 5-2. 4가지 조합

| External | Internal | 외부 진입 트래픽 | 내부 ClusterIP 트래픽 | 특징 |
| --- | --- | --- | --- | --- |
| Cluster | Cluster | 전체 Node의 대상 Endpoint | 전체 Node의 대상 Endpoint | 기본값. 대상 Endpoint가 다른 Node에 있어도 전달 가능 |
| Cluster | Local | 전체 Node의 대상 Endpoint | Client와 동일 Node의 Endpoint만 | 내부 트래픽 Node 간 홉 감소, 로컬 Endpoint 없으면 실패 |
| Local | Cluster | 수신 Node의 Endpoint만 | 전체 Node의 대상 Endpoint | 외부 Client 원본 IP 보존에 유리, 외부 수신 Node에 대상 Endpoint 없으면 드롭 |
| Local | Local | 수신 Node의 Endpoint만 | Client와 동일 Node의 Endpoint만 | Service 전달 시 불필요한 Node 간 이동 감소, Node별 부하 불균형 및 Endpoint 없는 Node의 실패 가능 |

외부 Local 설정은 kube-proxy의 해당 경로에서 일반적으로 Client 원본 IP를 보존하지만, 상위 프록시와 로드밸런서가 주소를 변환하는 경우 원본 IP 보존을 무조건 보장하지 않는다. Local 설정이 모든 네트워크 오버헤드를 제거한다는 의미도 아니다.

### 5-3. 예제로 보는 Node 선택

다음은 개념 이해를 위한 가상 구성이다. Node 1과 Node 3에 해당 Service의 백엔드 Pod가 있고 Node 2에는 해당 Endpoint가 없다고 가정한다.

```text
Node 1: Client Pod + Server Pod A
Node 2: Server Pod 없음 (외부 NodePort 진입)
Node 3: Server Pod B

외부 요청이 Node 2의 NodePort로 들어올 때
  externalTrafficPolicy: Cluster → Node 1 또는 Node 3로 전달
  externalTrafficPolicy: Local   → 로컬 Endpoint 없음 → 실패

Node 1의 Client Pod가 ClusterIP에 요청할 때
  internalTrafficPolicy: Cluster → Node 1 또는 Node 3로 전달
  internalTrafficPolicy: Local   → Node 1의 Server Pod A만 전달
```

Node 2에 다른 애플리케이션 Pod가 있어도 현재 Service selector에 일치하는 사용 가능한 Endpoint가 없다면 Local의 대상이 되지 않는다.

### 5-4. NetworkPolicy와 Traffic Policy의 차이

앞선 질문: NetworkPolicy를 적용하기 전에도 접근이 차단될 수 있는가?

| 구분 | Traffic Policy | NetworkPolicy |
| --- | --- | --- |
| 목적 | Service의 Endpoint 선택 범위 제어 | Pod 네트워크 트래픽의 접근 제어 |
| 설정 위치 | Service spec | networking.k8s.io/v1 NetworkPolicy |
| 주요 판단 조건 | 수신/Client Node 및 사용 가능한 Endpoint의 위치 | ingress/egress, podSelector, namespaceSelector, ipBlock, port |
| 실패 사례 | Local이지만 해당 Node에 대상 Endpoint 없음 | 선택된 Pod에 대해 요청이 허용 규칙과 불일치 |

일반적인 Kubernetes NetworkPolicy는 대상 Pod에 적용되는 해당 방향의 격리 정책이 없으면 기본적으로 허용된다. 그러나 기존 NetworkPolicy 또는 Calico GlobalNetworkPolicy, Service/EndpointSlice 미생성, DNS·포트 오류, 노드 방화벽, Traffic Policy Local 등으로 인해 새 정책 적용 전에도 통신이 실패할 수 있다.

강의 화면의 `curl -m 3 -s ... || echo "BLOCKED"`에서 BLOCKED는 명령 실패에 의해 출력하는 메시지이지 NetworkPolicy 차단을 입증하는 로그가 아니다. `curl -v`를 사용해 실제 오류를 확인하고, 정책 적용 전 통신 성공 결과를 먼저 확보한 후 동일 조건으로 비교해야 한다.

또한 Node 자체에서 실행하는 curl과 실제 클러스터 외부 Client에서의 curl은 NAT 및 정책 처리 방식이 다를 수 있다. 외부 NodePort 검증은 가능한 클러스터 외부 호스트에서 수행한다. NetworkPolicy와 NAT의 처리 순서에 따라 정책이 관찰하는 소스 IP가 달라질 수 있다.

### 5-5. 조회 및 복습용 YAML (미실행)

```bash
# Service의 트래픽 정책과 NodePort/ClusterIP 설정 확인
kubectl -n nodeport-np-lab get svc nodeport-svc -o yaml

# 실제 대상 Endpoint와 위치 확인: Local이면 대상 Node에 Endpoint가 있어야 함
kubectl -n nodeport-np-lab get endpointslice \
  -l kubernetes.io/service-name=nodeport-svc -o wide

# 각 Pod의 배치 Node와 Label 확인
kubectl -n nodeport-np-lab get pod -o wide --show-labels

# 이미 적용된 NetworkPolicy 확인
kubectl -n nodeport-np-lab get networkpolicy
```

Service spec 일부 예제 (실제 적용하지 않음):

```yaml
spec:
  type: NodePort
  externalTrafficPolicy: Local   # 외부 트래픽은 수신 Node의 Endpoint만
  internalTrafficPolicy: Cluster # 내부 ClusterIP 트래픽은 전체 Endpoint
  # 기존 Service의 selector 및 ports 설정은 함께 유지
```

설정 변경 전에 Service 및 EndpointSlice의 정상 상태를 먼저 확인한다. 운영 환경에서 Local 적용 시 필요한 노드에 Endpoint가 존재하는지, 로드밸런서 헬스체크가 적절히 구현되었는지 등을 함께 검토해야 한다.

참고: [Service Internal Traffic Policy](https://kubernetes.io/docs/concepts/services-networking/service-traffic-policy/) · [Virtual IPs and Service Proxies](https://kubernetes.io/docs/reference/networking/virtual-ips/) · [Service API](https://kubernetes.io/docs/reference/kubernetes-api/service-resources/service-v1/) · [Network Policies](https://kubernetes.io/docs/concepts/services-networking/network-policies/)


### 5-6. External / Internal 정책 조합별 요청 흐름과 헷갈리는 부분

**기억할 기준: External은 외부 요청을 받은 Node, Internal은 ClusterIP에 요청하는 Client Pod의 Node이다.** Cluster와 Local은 각각 전체 클러스터/동일 노드의 백엔드 선택 범위를 뜻한다.

- External = Cluster: 외부에서 NodePort가 열려 있고 접근 가능한 어느 Node로 요청해도, 전체 클러스터의 사용 가능한 Service Endpoint로 전달할 수 있다.
- External = Local: 외부 요청이 들어간 Node에 해당 Service의 사용 가능한 백엔드가 필요하다. 없으면 다른 Node로 우회하지 않고 실패한다. 한 대만 지정하는 설정은 아니다.
- Internal = Cluster: Client Pod가 Service ClusterIP로 요청할 때 전체 Node의 사용 가능한 Endpoint가 부하 분산 대상이다.
- Internal = Local: Client Pod와 같은 Node의 사용 가능한 Endpoint들만 부하 분산 대상이다. 동일 Node에 Endpoint가 없으면 다른 Node에 정상 Pod가 있어도 실패한다.

#### 4가지 조합을 동일한 환경에서 비교 (개념 예제)

앞선 예제와 같은 Node 배치를 사용하며, 내부 Client가 Node 2에 있다고 추가 가정한다. 실제 Pod 배치 및 curl 실행 결과는 아니다.

```text
Node 1 : Backend Pod A (Ready)
Node 2 : Client Pod만 존재, 해당 Service의 백엔드 없음
Node 3 : Backend Pod B (Ready)

외부 요청 : 외부 Client → Node 2의 NodePort
내부 요청 : Node 2의 Client Pod → Service ClusterIP
```

| externalTrafficPolicy | internalTrafficPolicy | 외부: Node 2에 진입 | 내부: Node 2에서 출발 |
| --- | --- | --- | --- |
| Cluster | Cluster | 성공 — Node 1의 A 또는 Node 3의 B | 성공 — A 또는 B |
| Cluster | Local | 성공 — A 또는 B | 실패 — 로컬 백엔드 없음 |
| Local | Cluster | 실패 — 로컬 백엔드 없음 | 성공 — A 또는 B |
| Local | Local | 실패 — 로컬 백엔드 없음 | 실패 — 로컬 백엔드 없음 |

```text
① Cluster / Cluster (기본값)
   외부 Client → Node 2:NodePort → Node 1:A 또는 Node 3:B
   내부 Client → ClusterIP      → Node 1:A 또는 Node 3:B

② Cluster / Local
   외부 Client → Node 2:NodePort → Node 1:A 또는 Node 3:B
   내부 Client → ClusterIP      → Node 2 로컬 백엔드 없음 ✕ 

③ Local / Cluster
   외부 Client → Node 2:NodePort → Node 2 로컬 백엔드 없음 ✕
   내부 Client → ClusterIP      → Node 1:A 또는 Node 3:B

④ Local / Local
   외부 Client → Node 2:NodePort → Node 2 로컬 백엔드 없음 ✕
   내부 Client → ClusterIP      → Node 2 로컬 백엔드 없음 ✕
```

Node 1 또는 Node 3으로 외부 요청을 보내면 External Local에서도 해당 노드의 백엔드로 전달된다. Node 1 또는 Node 3의 Client Pod가 ClusterIP를 호출하면 Internal Local에서도 같은 노드의 백엔드로 전달된다. 네트워크 및 서비스 상태가 정상이고 별도 접근 제한이 없다는 가정이다.

#### 자주 헷갈리는 질문

- **External이 부모이고 Internal이 자식인가?** 아니다. 두 필드는 동일한 Service spec에 속한 독립적인 정책이다. 외부 요청이 Node에 도달했다고 해서 Internal 정책이 뒤이어 적용되는 것이 아니다.
- **External Local / Internal Cluster와 Cluster / Cluster가 같은가?** 내부 ClusterIP 경로는 같지만 외부 경로는 다르다. 외부 Local은 수신 노드에 백엔드가 없어도 다른 노드로 넘겨주지 않는다.
- **Local은 배치되는 Pod를 한 개만 선택하는가?** 아니다. 예를 들어 Node 1에 해당 Service의 Ready Pod 2개, Node 3에 3개가 있다면 Node 1의 Client Pod가 ClusterIP에 요청할 때 Internal Cluster는 5개 모두, Internal Local은 Node 1의 2개만 선택 후보로 사용한다. 외부 Local도 수신 노드의 여러 백엔드를 대상으로 분산할 수 있다.
- **Local이 Pod를 생성하거나 배치해 주는가?** 아니다. Local은 Service의 트래픽 전달 정책이다. 운영에서는 필요에 따라 DaemonSet, Pod Anti-Affinity, Topology Spread Constraints 또는 외부 LoadBalancer의 노드 헬스체크를 함께 설계한다.
- **Local은 보안상 접근을 막는 정책인가?** 아니다. Service의 Endpoint 선택 범위를 제한할 뿐이며 Pod IP 직접 통신을 막는 NetworkPolicy를 대체하지 않는다.

#### 현업에서 선택할 때

Cluster는 연결 가능한 백엔드의 범위가 넓어 운영하기 쉽지만 다른 Node로 추가 전달될 수 있다. External Local은 외부 Client 원본 IP 보존 및 노드 간 홉 감소에 유리하나, 외부 트래픽이 유효한 로컬 Endpoint를 가진 노드에 들어오도록 구성해야 한다. Internal Local은 같은 노드에 백엔드가 보장되는 서비스에서 노드 간 이동을 줄이는 데 유용하다. Local/Local은 노드별 백엔드 배치와 요청량 차이로 부하 불균형이나 실패가 발생할 수 있다.

유의: Cluster의 '전체'는 해당 Service와 연결된 사용 가능한 Endpoint 전체이지 모든 Pod가 아니다. 실제 분산 비율은 kube-proxy 모드, sessionAffinity 등의 설정에 영향을 받는다. 위 그림은 클러스터 외부에서 NodePort로 접근하는 트래픽과 내부 Pod가 ClusterIP로 접근하는 대표 사례이다. 클러스터 내부 출발 트래픽이 ExternalIP/LoadBalancer IP로 향하는 경우 Cluster 의미가 적용되며, 내부에서 NodePort로 접속할 때는 별도 경로 및 정책을 고려한다.

참고: [Service API](https://kubernetes.io/docs/reference/kubernetes-api/service-resources/service-v1/) · [Service Internal Traffic Policy](https://kubernetes.io/docs/concepts/services-networking/service-traffic-policy/) · [Virtual IPs and Service Proxies](https://kubernetes.io/docs/reference/networking/virtual-ips/)

## 6. GKE 실습 — LoadBalancer Service 외부 접속 및 Pod Hostname 확인

2026-12-30 Windows CMD에서 GKE 클러스터를 대상으로 수행한 학습 기록이다. 앞선 로컬 Kubernetes 실습과 구분한다. 목표는 Deployment가 관리하는 Pod들을 Service로 노출하고 클라우드 외부 주소에서 HTTP 요청을 보내는 것이다.

### 6-1. GKE 노드 풀 조회 및 확장 명령

콘솔에서 클러스터 이름(공개 기록에서 생략), 위치 `asia-northeast3-a`를 확인했다. 노드 풀 이름은 아직 조회 결과를 제공받지 못했다.

```cmd
REM 실제 오류: Bash 줄바꿈 기호를 Windows CMD 명령에 사용
gcloud container node-pools list \  --cluster=CLUSTER_NAME \  --location=asia-northeast3-a
```

```text
ERROR: (gcloud.container.node-pools.list) unrecognized arguments: \
```

Windows CMD에서는 Bash의 역슬래시(\) 줄바꿈 문법을 사용할 수 없다. CMD에서는 한 줄로 입력하거나 줄 끝에 ^를 사용한다. PowerShell은 백틱을 사용한다.

```cmd
REM 노드 풀 이름 확인 (수정 명령, 조회 결과 미제공)
gcloud container node-pools list --cluster=CLUSTER_NAME --location=asia-northeast3-a

REM 실제 노드 풀 이름을 대입하여 3개 노드로 확장 (실행 결과 미확인)
gcloud container clusters resize CLUSTER_NAME --node-pool=NODE_POOL_NAME --num-nodes=3 --location=asia-northeast3-a

REM 현재 연결된 컨텍스트와 Ready Node 수 확인
kubectl config current-context
kubectl get nodes -o wide
```

수동 resize는 GKE Standard 노드 풀을 대상으로 한다. 오토스케일링 설정과 노드 풀의 영역 수를 먼저 확인한다. 여러 영역에 걸친 노드 풀인 경우 --num-nodes는 영역당 노드 수이다. 노드 3개 확장 성공 여부는 아직 확인되지 않았다. 노드 수 증가에 따라 VM 비용이 발생할 수 있다.

### 6-2. 단일 Nginx Pod를 LoadBalancer로 노출 (실제 실행)

```cmd
REM lab-ns에 nginx Pod 생성
kubectl -n lab-ns run myweb-lb --image=nginx --port=80

REM 외부 LoadBalancer Service 생성: Service port 8181 → Pod port 80
kubectl -n lab-ns expose po myweb-lb --name=myweb-lb-sbc --port=8181 --target-port=80 --type=LoadBalancer

REM 테스트용 LoadBalancer Service 삭제 (Pod 자체는 삭제하지 않음)
kubectl -n lab-ns delete svc myweb-lb-sbc
```

```text
pod/myweb-lb created
service/myweb-lb-sbc exposed
service "myweb-lb-sbc" deleted from lab-ns namespace
```

Service 객체 생성 및 삭제를 확인했다. 이 첫 번째 Service의 외부 IP 할당이나 HTTP 접속 성공은 확인하지 않았다.

### 6-3. Deployment 생성 및 CLI 오타 해결 (실제 실행)

```cmd
REM 오타 1: --imgae
kubectl create deploy myweb-deploy --imgae=dbgurum/k8s-lab:v1.0 --port=80 --replicas=3
REM 오타 2: --imgge
kubectl create deploy myweb-deploy --imgge=dbgurum/k8s-lab:v1.0 --port=80 --replicas=3
```

```text
Error: unknown flag: --imgae
Error: unknown flag: --imgge
```

```cmd
REM --image로 수정하여 Deployment와 원하는 복제본 수 3을 선언
kubectl create deploy myweb-deploy --image=dbgurum/k8s-lab:v1.0 --port=80 --replicas=3
```

```text
deployment.apps/myweb-deploy created
```

Deployment가 생성되었고 원하는 replicas는 3이다. 다만 실제 3개 Pod의 Ready 상태 및 노드별 배치 결과는 아직 제공받지 못했다. Deployment 생성 명령에 -n 옵션을 생략했으므로 실제 네임스페이스는 현재 컨텍스트에서 확인해야 한다.

### 6-4. LoadBalancer Service 노출 및 외부 접속

첫 명령은 kubectl을 누락하여 CMD에 expose라는 프로그램이 없다는 오류가 발생했다.

```cmd
REM 실제 실패: kubectl 누락
expose deploy myweb-deploy --name=myweb-deploy-svc --port=9191 --target-port=8080 --type=LoadBalancer
```

수정 명령 (안내한 명령이며 성공 메시지는 미제공):

```cmd
REM Deployment를 선택하는 Service 생성: 외부 9191 → 실제 애플리케이션 8080
kubectl expose deploy myweb-deploy --name=myweb-deploy-svc --port=9191 --target-port=8080 --type=LoadBalancer
```

| 설정 | 의미 |
| --- | --- |
| Deployment replicas | 원하는 Pod 수 3개 |
| containerPort 80 | Deployment의 컨테이너 포트 선언 (실제로 앱이 듣는 포트를 변경하지 않음) |
| Service port 9191 | LoadBalancer/Service에 접속할 때 사용하는 포트 |
| targetPort 8080 | 앱이 실행되는 백엔드 Pod의 목적지 포트 |
| type: LoadBalancer | 클라우드 제공자의 LoadBalancer 연동 |

실제 외부 접속 결과 (공개 기록에서 외부 IP 생략):

```cmd
REM 외부 IP의 9191 포트에서 /hostname 호출
curl EXTERNAL_IP:9191/hostname
```

```text
Hostname : myweb-deploy-<replicaset-hash>-<pod-suffix>
```

외부 IP의 HTTP 요청에 Deployment Pod 이름이 응답하였다. 외부 접근 성공과 특정 백엔드 응답을 확인했으며, 이는 모든 복제본의 Ready 상태나 균등한 분산을 입증하지 않는다. Service 및 EndpointSlice 조회를 추가한다.

### 6-5. 요청 전달 구조

```text
Windows 외부 Client
        │ HTTP /hostname
        ▼
GKE 외부 LoadBalancer :9191
        │
        ▼
GKE Node의 Service 트래픽 전달 처리
        │ Endpoint 선택 (Traffic Policy에 따름)
        ▼
Deployment의 사용 가능한 Pod :8080
        │
        └── Hostname 응답
```

LoadBalancer Service는 클라우드 LoadBalancer와 Kubernetes Service 데이터 플레인을 연동한다. 위 도식은 논리적인 경로이며 실제 생성된 GCP 전달 규칙, 백엔드 종류, 트래픽 정책, NodePort 번호를 직접 조회한 것은 아니다. 5번 단원의 externalTrafficPolicy와 internalTrafficPolicy는 Service의 경로 및 백엔드 선택 범위를 결정하고, GKE LoadBalancer의 노드 선택과 Kubernetes의 Pod 선택은 구분한다.

### 6-6. 여러 백엔드 부하 분산 확인 (추가 실습, 아직 미실행)

```cmd
REM 현재 네임스페이스에서 Deployment, Pod, Service 상태 확인
kubectl get deploy,po,svc -o wide

REM Service에 실제 연결된 Endpoint와 상태 확인
kubectl get endpointslice -l kubernetes.io/service-name=myweb-deploy-svc -o wide

REM LoadBalancer EXTERNAL-IP 및 포트 확인
kubectl get svc myweb-deploy-svc -o wide

REM Windows CMD에서 새로운 curl 요청을 10회 반복
for /L %i in (1,1,10) do @curl -s http://EXTERNAL_IP:9191/hostname
```

CMD 직접 입력은 %i, .bat 파일에서는 %%i를 사용한다. 서로 다른 Pod 이름이 출력되는지 확인하고 실제 출력과 Ready 복제본 수를 비교한다. 정확히 1:1:1 비율의 분산이 보장되지는 않는다. 테스트 완료 후 필요하지 않은 외부 LoadBalancer Service 및 실습 리소스는 정리하고 GCP 리소스와 과금 상태를 확인한다. 실제 삭제 전에는 대상 클러스터와 네임스페이스를 확인한다.

검증 현황:
- [x] nginx Pod와 첫 LoadBalancer Service 생성 및 Service 삭제
- [x] CLI 옵션 오타를 해결하여 replicas=3 Deployment 생성
- [x] 외부 IP로 /hostname 요청 및 백엔드 이름 응답 확인
- [ ] GKE 노드 풀 이름 및 노드 확장 성공 여부 확인
- [ ] 전체 Deployment replica의 Ready 상태 및 EndpointSlice 확인
- [ ] 반복 curl 결과로 여러 백엔드에 대한 분산 확인

참고: [GKE Standard 클러스터 크기 조정](https://cloud.google.com/kubernetes-engine/docs/how-to/resizing-a-cluster) · [GKE LoadBalancer Service](https://cloud.google.com/kubernetes-engine/docs/concepts/service-load-balancer) · [Kubernetes 외부 LoadBalancer 생성](https://kubernetes.io/docs/tasks/access-application-cluster/create-external-load-balancer/)

### 6-7. GKE 실습 리소스 정리 및 삭제 결과 확인 (실제 조회)

외부 접속 직후 추가 화면에서 myweb-deploy-svc가 LoadBalancer 타입이고 외부 IP 및 포트 9191:32205/TCP가 할당된 것을 확인했다. 9191은 Service port, 32205는 할당된 NodePort이다.

- 루트 경로 / 요청의 응답은 `No defined Path.`였다. 애플리케이션의 경로가 정의되지 않았다는 응답이며, 이것만으로 네트워크 연결 실패라고 판단하지 않는다.
- /hostname 요청에서는 백엔드 Pod 이름이 반환되었다. 여러 백엔드에 대한 반복 요청 결과는 아직 없다.

실습 리소스 삭제 안내 (개별 삭제 성공 메시지는 제공되지 않음):

```cmd
REM 대상 클러스터 확인
kubectl config current-context

REM default에 생성된 실습용 LoadBalancer Service 정리
kubectl -n default delete svc myweb-deploy-svc
REM 기존 hi-devphp-svc도 더 이상 필요하지 않을 때만 삭제
kubectl -n default delete svc hi-devphp-svc

REM Deployment 삭제 (관리되는 ReplicaSet과 Pod도 연쇄 삭제)
kubectl -n default delete deploy myweb-deploy

REM 앞서 lab-ns에 생성한 단일 nginx Pod 정리
kubectl -n lab-ns delete pod myweb-lb --ignore-not-found
```

실제 삭제 후 조회:

```cmd
REM 전체 네임스페이스의 Deployment, ReplicaSet, Pod, Service를 조회
kubectl get deploy,rs,po,svc -A
```

| 리소스 | 조회 결과 |
| --- | --- |
| default/myweb-deploy | Deployment 목록에 없음 |
| 소속 ReplicaSet | 목록에 없음 |
| default/myweb-deploy 소속 Pod 3개 | 1/1, Terminating |
| myweb-deploy-svc, hi-devphp-svc | Service 목록에 없음 |
| lab-ns/myweb-lb | Pod 목록에 없음 |
| default/kubernetes | 기본 ClusterIP Service 유지 |
| kube-system, gmp-system, gke-managed-cim | GKE 관리용 시스템 리소스 유지 |

조회에서 실제 네임스페이스가 default이며, 해당 Deployment 소속 Pod 3개가 만들어졌음을 확인했다. 삭제 중인 Pod의 READY 열은 모두 1/1이었다. 이는 종료 과정에서의 관찰 결과이며 삭제 이전 3개 Pod의 정상 서비스 분산까지 입증하지 않는다. 또한 kube-proxy Pod 3개가 Running으로 조회되었고 노드 이름에 노드 풀 표기가 나타났으나 Node의 실제 Ready 상태 및 resize 명령 결과는 별도의 kubectl get nodes / gcloud 조회로 검증해야 한다.

```cmd
REM 삭제 중인 Pod가 모두 사라지는지 추가 확인 (아직 실행 결과 미제공)
kubectl get pods -n default -w

REM GKE 노드 수 및 상태 확인 (아직 실행 결과 미제공)
kubectl get nodes -o wide
```

Terminating은 정상적인 종료 처리 단계이므로 즉시 강제 삭제할 필요는 없다. kube-system 등의 GKE 시스템 컴포넌트와 default의 kubernetes Service는 실습 종료를 이유로 임의 삭제하지 않는다. Kubernetes LoadBalancer Service 삭제 이후에도 GCP에서 관련 전달 규칙과 외부 IP 정리 여부를 확인하고, 클러스터 및 노드 VM이 남아 있으면 비용이 계속 발생할 수 있음에 유의한다. 이번 기록은 실습용 객체의 삭제 조회 결과이며 GKE 클러스터 삭제나 전체 과금 리소스 정리를 확인한 것은 아니다.

## 핵심 정리

- [x] NodePort 30010의 분기 체인 확인
- [x] ClusterIP 및 Service Port 9000 매칭 규칙 확인
- [x] Service 체인에서 Endpoint 1개 및 targetPort 8000 확인
- [x] Endpoint 체인의 DNAT 및 MASQUERADE 마킹 확인
- [x] 존재하지 않는 체인 이름 오류 해결
- [ ] KUBE-EXT 전체 점프 규칙과 POSTROUTING 확인
- [ ] kubectl로 실제 Service/EndpointSlice 및 트래픽 정책 확인
- [ ] HTTP 요청과 NAT 카운터 등을 활용한 실통신 검증

## 공식 참고 자료

- [Virtual IPs and Service Proxies](https://kubernetes.io/docs/reference/networking/virtual-ips/)
- [Service](https://kubernetes.io/docs/concepts/services-networking/service/)
- [Source IP for Services](https://kubernetes.io/docs/tutorials/services/source-ip/)
