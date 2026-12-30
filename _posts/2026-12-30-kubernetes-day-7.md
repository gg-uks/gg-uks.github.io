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
