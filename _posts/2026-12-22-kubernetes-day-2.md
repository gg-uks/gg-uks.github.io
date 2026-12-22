---
title: "Kubernetes 2일차: Namespace와 NetworkPolicy"
date: 2026-12-22 00:00:00 +0900
categories: [Kubernetes]
tags: [kubernetes, namespace, networkpolicy, calico, ingress, egress, cni, security, troubleshooting]
study_order: 20
permalink: /posts/kubernetes-day-2/
---

Kubernetes 1일차 클러스터 초기화와 CNI 설치 절차에 이어 Namespace의 논리적 분리와 NetworkPolicy를 활용한 네트워크 접근 제어를 공부했다. 2일차 실제 시스템 Pod 상태를 확인하고 프론트엔드·백엔드·DB 간 3-Tier 정책 예제를 정리한다.

[일차별 Kubernetes 학습 기록](/study/kubernetes/) · [Kubernetes 핵심 키워드](/library/kubernetes/) · [이전 1일차](/posts/kubernetes-day-1/)

## 2일차 한눈에 보기

| 학습 주제 | 핵심 개념 | 왜 필요한가 |
| --- | --- | --- |
| Namespace | 쿠버네티스 리소스의 논리적 분리 | 프론트·백엔드·DB 워크로드를 구분하여 관리 |
| NetworkPolicy | Pod 통신 접근 제어 | 불필요한 접근을 제한하고 계층별 보안 구성 |
| Ingress / Egress | 선택된 Pod의 수신 / 송신 연결 제어 | 접근 방향을 기준으로 허용 범위를 명시 |
| Calico CNI | Pod 네트워크 구성 및 정책 적용 | 노드 간 Pod 통신과 네트워크 정책을 실제로 구현 |
| 시스템 Pod 확인 | STATUS와 READY를 함께 확인 | 프로세스 실행 여부와 준비 상태를 구분 |

## 강의 필기

### 1. Namespace는 논리적인 영역

Namespace(NS)는 한 Kubernetes 클러스터 안의 리소스를 이름 공간으로 나누어 관리한다. 같은 이름의 Pod 등을 서로 다른 Namespace에 생성할 수 있고, RBAC·ResourceQuota 등 관리 범위를 나눌 수 있다.

예를 들어 프론트엔드, 백엔드, 데이터베이스를 별도의 Namespace로 구분할 수 있다. Namespace 자체는 네트워크를 분리하지 않는다. NetworkPolicy가 없고 다른 네트워크 제약도 없다면 서로 다른 Namespace의 Pod도 Pod IP 또는 서비스 이름으로 접근할 수 있다.

### 2. NetworkPolicy로 3-Tier 통신 제한

![Namespace와 NetworkPolicy 한 방 정리](/assets/images/kubernetes/kubernetes-namespace-networkpolicy.svg)

| 통신 경로 | 정책 적용 전 | DB Ingress 정책 적용 후 |
| --- | --- | --- |
| Frontend → Backend | 기본 허용 | 이 정책으로는 제한하지 않음 |
| Backend → DB TCP 3306 | 기본 허용 | 허용 |
| Frontend → DB TCP 3306 | 기본 허용 | 차단 |
| Backend → DB의 다른 포트 | 기본 허용 | 차단 |

표는 선택된 DB Pod에 다른 허용 정책이 없고, 양쪽 Pod의 네트워크와 애플리케이션이 정상이라는 전제의 예시다.

| 방향 | 의미 | 예시 |
| --- | --- | --- |
| Ingress | 선택된 Pod로 들어오는 연결 | DB에 들어오는 TCP 3306을 backend NS만 허용 |
| Egress | 선택된 Pod에서 나가는 연결 | Backend에서 필요한 DB나 DNS 등으로의 연결 허용 |

주의: NetworkPolicy의 Ingress는 웹 트래픽 라우팅용 Ingress 리소스와 다른 개념이다. 정책의 대상은 Namespace 자체가 아니라 그 안에서 podSelector로 선택된 Pod다. 해당 방향에 적용되는 정책이 없으면 기본 허용이며, 여러 정책의 허용 조건은 합집합으로 적용된다. 한 연결은 송신자의 Egress와 수신자의 Ingress 양쪽에서 허용되어야 한다. 허용된 연결의 응답 트래픽은 자동으로 허용된다. 노드 로컬 트래픽 등은 일반 Pod 간 제어와 다를 수 있다.

### 3. Calico와 iptables의 관계

사용자가 NetworkPolicy YAML을 Kubernetes API에 제출하면, Calico 등 이를 지원하는 CNI가 노드의 데이터플레인에서 정책을 적용한다. Calico의 방식은 구성에 따라 iptables·nftables·eBPF 등으로 달라질 수 있다. 지금 실습에서 특정 데이터플레인 적용 상태를 직접 검사하지 않았으므로 하나로 단정하지 않는다.

Docker 실습에서 bridge/internal 네트워크를 별도로 만들어 접근을 제한했던 목적과 유사하지만, Kubernetes에서는 Namespace를 생성한다고 통신이 격리되는 것이 아니라 CNI가 지원하는 NetworkPolicy로 연결을 제어한다.

## 핵심 용어

| 용어 | 의미 |
| --- | --- |
| Namespace | 리소스의 논리적 이름 공간 |
| NetworkPolicy | Pod의 ingress/egress 허용 조건을 선언하는 Kubernetes 리소스 |
| podSelector | Label로 정책 적용 대상 또는 통신 상대 Pod를 선택 |
| namespaceSelector | Label로 통신 상대 Namespace를 선택 |
| policyTypes | 정책을 적용할 방향(Ingress, Egress) |
| Calico | 패킷 전달 및 정책 적용을 담당할 수 있는 CNI |
| Default Deny | 선택된 Pod의 지정 방향 연결을 기본 차단하고 필요한 연결만 허용하는 설계 |

## 실습 명령어 및 결과

### 1. 실제 클러스터 상태 확인 (2026-12-22)

```bash
kubectl get po -A -o wide
```

-A는 전체 Namespace, -o wide는 Pod IP 및 실행 노드 등 상세 정보까지 표시하는 옵션이다. 실제 수업 화면에서 다음 결과를 확인했다.

| kube-system 구성 요소 | 개수 | READY / STATUS | 판단 |
| --- | --- | --- | --- |
| calico-node | 4 | 1/1 Running | 네 노드에 Calico 에이전트 실행 |
| calico-kube-controllers | 1 | 0/1 Running | 프로세스는 실행 중이나 아직 Ready 아님 |
| CoreDNS | 2 | 1/1 Running | 내부 DNS Pod 준비 완료 |
| etcd | 1 | 1/1 Running | 클러스터 상태 저장 컴포넌트 실행 |
| kube-apiserver | 1 | 1/1 Running | API 컴포넌트 실행 |
| kube-controller-manager | 1 | 1/1 Running | 컨트롤러 실행 |
| kube-scheduler | 1 | 1/1 Running | 스케줄러 실행 |
| kube-proxy | 4 | 1/1 Running | 노드마다 Service 처리 컴포넌트 실행 |

화면에 Control Plane 1대, Worker 3대의 Calico 및 kube-proxy Pod가 보인다. 시스템 Pod 중 calico-node·kube-proxy·Control Plane 구성 요소가 Node IP를 사용하는 것은 hostNetwork 설정과 관련된다. CoreDNS와 Calico 컨트롤러처럼 일반 Pod IP를 사용하는 구성 요소와 구분한다.

실제 화면의 Pod IP는 지정 Pod CIDR인 10.96.0.0/12 안에 있었다. 공개 글에서는 개별 노드 및 Pod의 실제 접속 주소를 생략했다.

CoreDNS가 1/1 Running으로 전환됐다는 사실은 1일차의 Pending 상태에서 진전된 결과다. 단, Node Ready 상태 전체 및 Pod 간 통신 검증, NetworkPolicy 적용 테스트는 아직 확인하지 않았다.

### 2. NetworkPolicy 작성 (예제, 실제 적용 미확인)

프론트엔드·백엔드·DB의 Namespace를 준비하고, DB Pod에 app=db Label이 있는지 확인한다. 아래 명령은 재현용 예시이므로 이미 존재하는 Namespace를 중복 생성하지 않는다.

```bash
kubectl get namespaces
kubectl get pods -A --show-labels
kubectl create namespace frontend
kubectl create namespace backend
kubectl create namespace database
```

networkpolicy-db.yaml 작성:

```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: allow-backend-to-db
  namespace: database
spec:
  podSelector:
    matchLabels:
      app: db
  policyTypes:
    - Ingress
  ingress:
    - from:
        - namespaceSelector:
            matchLabels:
              kubernetes.io/metadata.name: backend
      ports:
        - protocol: TCP
          port: 3306
```

- metadata.namespace는 정책이 적용될 Namespace다.
- spec.podSelector는 해당 Namespace의 app=db Pod를 선택한다.
- from.namespaceSelector는 이름이 backend인 Namespace의 Pod를 선택한다.
- ports는 DB Pod의 목적지 TCP 3306을 허용한다.
- 더 엄격하게 제한하려면 같은 from 항목에 podSelector.matchLabels.app: backend를 추가한다. 두 selector를 한 항목에 두면 AND 조건이고, 별개의 from 항목이면 OR 조건이다.
- DB 서비스의 실제 targetPort가 다른 환경이라면 그 포트로 조정한다.

```bash
kubectl apply --dry-run=server -f networkpolicy-db.yaml
kubectl apply -f networkpolicy-db.yaml
kubectl get networkpolicy -A
kubectl describe networkpolicy -n database allow-backend-to-db
kubectl get pods -n database -l app=db -o wide
```

통신 검증 예시: 실제 배포한 Frontend / Backend의 Pod명과 DB Pod IP로 바꾸고, 테스트 Pod에 netcat이 설치되어 있는지 확인한다.

```bash
kubectl exec -n backend BACKEND_POD -- nc -vz -w 3 DB_POD_IP 3306
kubectl exec -n frontend FRONTEND_POD -- nc -vz -w 3 DB_POD_IP 3306
```

첫 명령은 DB가 정상 리스닝하고 별도 제한이 없으면 성공, 두 번째는 DB의 수신 정책으로 차단되는 것이 기대 결과다. 성공·실패 여부만으로 모든 원인을 확정하지 말고 DB 포트 리스닝과 NetworkPolicy 선택 Label을 함께 확인한다.

## 트러블슈팅

### 1. calico-kube-controllers: 0/1 Running

Running은 Pod가 실행 상태라는 뜻이지 모든 컨테이너가 준비됐다는 뜻은 아니다. 0/1은 컨테이너가 아직 Ready 판정을 받지 못했음을 의미한다. 원인을 단정하지 않고 이벤트 및 로그를 확인한다.

```bash
kubectl get nodes -o wide
kubectl get pods -n kube-system -o wide
kubectl describe pods -n kube-system -l k8s-app=calico-kube-controllers
kubectl logs -n kube-system deployment/calico-kube-controllers --tail=100
kubectl get events -A --sort-by=.lastTimestamp
```

화면의 RESTARTS는 1회이며 마지막 재시작 시간이 일부 `<invalid> ago`로 표시됐다. 이는 재시작 시각 표시를 추가 점검할 이유는 되지만 시간 동기화가 실제 원인이라는 증거는 아니다. 각 VM의 시스템 시각과 동기화 상태를 확인한다.

```bash
timedatectl
ntpq -p
ntpwait -v
```

## 복습 체크리스트

- [x] Namespace의 논리적 분리와 기본 통신 개념 정리
- [x] NetworkPolicy Ingress / Egress 차이와 YAML 예시 정리
- [x] Calico 및 CoreDNS의 실제 화면 상태 확인
- [ ] 전체 노드 Ready 확인
- [ ] Calico 컨트롤러 0/1 원인 확인 및 Ready 검증
- [ ] NetworkPolicy 적용 후 Frontend → DB 차단 / Backend → DB 허용 실제 검증

## 참고 자료

- [Kubernetes Namespace](https://kubernetes.io/docs/concepts/overview/working-with-objects/namespaces/)
- [Kubernetes NetworkPolicy](https://kubernetes.io/docs/concepts/services-networking/network-policies/)
- [Kubernetes NetworkPolicy API](https://kubernetes.io/docs/reference/kubernetes-api/networking/network-policy-v1/)
- [Calico NetworkPolicy](https://docs.tigera.io/calico/latest/network-policy/get-started/kubernetes-policy/kubernetes-network-policy)
