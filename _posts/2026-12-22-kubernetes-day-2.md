---
title: "Kubernetes 2일차: 네트워크 보안 · 모니터링 · Pod 스케줄링"
date: 2026-12-22 00:00:00 +0900
categories: [Kubernetes]
tags: [kubernetes, namespace, networkpolicy, calico, ingress, egress, cni, security, troubleshooting, dashboard, rbac, portainer, pv, pvc, nodeport, kube-proxy, prometheus, grafana, k9s, kubectl, scheduler, crictl]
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
| Calico 장애 복구 | 토큰 인증 및 CNI ADD/DEL 오류 분석 | 장애 구성 요소만 순차 복구 |
| Dashboard / RBAC | GUI 관리와 API 접근 권한 분리 | 역할 기반 최소 권한 관리 |
| Local PV / PVC · Portainer | 영구 볼륨 연결과 GUI 배포 | 저장소 및 노드 배치 제어 |
| kube-proxy 장애 복구 | Service 경로와 API 인증 문제 구분 | 신규 ClusterIP 및 NodePort 통신 복구 |
| Prometheus · Grafana | 메트릭 수집과 시각화 | 모니터링 환경 구축 및 검증 |
| K9s / crictl | API 기반 TUI / CRI 런타임 조회 | 클러스터 관리와 노드 장애 진단 구분 |
| API Resource · kubectl run | 객체 유형과 Pod 생성 | API 리소스 및 매니페스트 이해 |
| Pod Scheduling | 인증·인가·Admission·etcd·Bind·kubelet | 실제 myweb의 node2 배치와 CNI 역할 이해 |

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

CoreDNS가 1/1 Running으로 전환됐다는 사실은 1일차의 Pending 상태에서 진전된 결과다. 이 초기 점검에서는 Node Ready 상태 전체 및 Pod 간 통신 검증, NetworkPolicy 적용 테스트를 아직 확인하지 않았다. 이후의 복구 결과는 아래에 별도로 기록한다.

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

## Calico CNI 장애 복구 (2026-12-22)

### 실제 증상과 원인 분석

초기 상태에서는 calico-kube-controllers가 0/1 Running이었고 readiness probe가 HTTP 503을 반환했다. API Server 로그에는 `invalid bearer token, service account token is not valid yet`가, Calico 로그에는 `connection is unauthorized: Unauthorized`가 반복됐다. 이전 종료 시간이 새 시작 시간보다 약 9시간 뒤에 기록돼 있었고 RESTARTS에 `<invalid> ago`가 표시됐다. 시간 역행으로 기존 토큰의 유효 시작 시각이 현재보다 미래가 된 것으로 판단했다. 시간 변경이 발생한 원인 자체는 확인하지 않았다.

```text
시간 역행 → 토큰 유효 시작 시각 불일치 → API 인증 실패(401)
   ├─ 기존 Pod의 CNI DEL 실패 → Terminating 지속
   └─ 새 Pod의 CNI ADD 실패 → ContainerCreating 지속
```

컨트롤러 Deployment의 전략은 Recreate였다. 기존 ReplicaSet이 0으로 축소됐지만 기존 Pod의 네트워크 삭제 실패 때문에 새 ReplicaSet 생성이 지연됐다. node2 kubelet 로그에서 `KillPodSandboxError`와 Calico CNI delete 인증 실패를 확인했고, 이후 node1에서도 `FailedCreatePodSandBox` 및 add 인증 실패를 확인했다. Node Ready 및 calico-node 1/1만으로 CNI의 모든 API 요청이 정상인지 보장할 수 없다.

### 복구 순서 (실제 수행)

```bash
# 1. 모든 노드의 UTC 및 동기화 확인 (마스터에서)
date -u
for node in k8s-node1 k8s-node2 k8s-node3; do
  ssh USER@$node 'hostname; date -u; timedatectl show -p NTPSynchronized'
done

# 2. Deployment, 이벤트와 kubelet 로그 확인
kubectl describe deployment calico-kube-controllers -n kube-system
kubectl get events -n kube-system --sort-by=.lastTimestamp | tail -n 25
ssh -t USER@k8s-node2 'sudo journalctl -u kubelet --since "10 minutes ago" --no-pager | grep -Ei "sandbox|unauthorized|killpod|calico" | tail -n 30'

# 3. 노드별 Calico Pod 이름 확인
kubectl get pods -n kube-system -l k8s-app=calico-node -o wide
```

UTC 시각은 네 노드에서 1초 이내로 일치했고 NTP 동기화도 확인됐다. node2 → node3 → node1 → control-plane 순서로 문제가 있는 Calico Pod를 **한 번에 하나씩** 삭제하여 DaemonSet이 재생성하도록 했다. 각 노드가 1/1 Running이 된 다음 다음 노드로 진행했다. 다음 명령의 Pod명은 실행 시점의 실제 이름으로 바꾼다.

```bash
kubectl delete pod CALICO_NODE_POD -n kube-system --wait=false
kubectl get pods -n kube-system -o wide -w
```

재생성 과정에서 init 컨테이너가 다시 실행되면서 CNI 인증 정보가 갱신된 것으로 판단한다. 실제 토큰 내용은 조회하지 않았다. 기존 컨트롤러가 정상 종료되었고 새 컨트롤러는 IP를 할당받고 1/1 Running이 됐다. 강제 삭제 또는 kubeadm reset은 사용하지 않았다. 운영 환경에서는 CNI 재시작이 해당 노드의 네트워크에 영향을 미칠 수 있으므로 변경 영향과 복구 계획을 먼저 검토한다.

```bash
kubectl get nodes
kubectl get ds -n kube-system
kubectl get deploy -n kube-system
kubectl get po -A -o wide
```

| 최종 검증 | 실제 결과 |
| --- | --- |
| 전체 노드 | 4/4 Ready |
| calico-node DaemonSet | 4/4 Ready |
| kube-proxy DaemonSet | 4/4 Ready |
| calico-kube-controllers Deployment | 1/1 Ready |
| CoreDNS Deployment | 2/2 Ready |
| Control Plane | 4개 Pod 모두 1/1 Running |

시스템 구성 요소 복구 완료. 실제 Pod 간 통신, Service DNS, NetworkPolicy 적용 후 통신 검증은 별도 수행 필요. 이전의 `<invalid> ago`는 과거 시간 기록의 영향으로 보이며 표시만 없애려고 정상 Pod를 재시작할 필요는 없다.

## Kubernetes Dashboard 설치 및 RBAC 권한 확인

### 1. Dashboard와 RBAC의 역할

Dashboard는 웹 기반으로 클러스터 리소스를 조회·관리하는 GUI다. RBAC(Role-Based Access Control)는 사용자, 그룹, ServiceAccount가 Kubernetes API의 어떤 리소스에 어떤 작업(verb)을 할 수 있는지 결정하는 인가 방식이다. Dashboard 자체가 권한을 부여하는 것은 아니다.

```text
kubectl 또는 Dashboard
           ↓
kube-apiserver: 인증(누구인가?) → RBAC 인가(무엇을 할 수 있는가?)
                      ├─ 허용 → 리소스 조회/변경
                      └─ 거부 → 403 Forbidden
```

| 오브젝트 | 역할 | 범위 |
| --- | --- | --- |
| Role | API 권한 규칙 정의 | 특정 Namespace |
| ClusterRole | API 권한 규칙 정의 | 클러스터 수준 정의 |
| RoleBinding | Role 또는 ClusterRole을 사용자·그룹·ServiceAccount에 연결 | 해당 Namespace |
| ClusterRoleBinding | ClusterRole을 사용자·그룹·ServiceAccount에 연결 | 클러스터 전체 |

RBAC는 API 접근을 제어하며 NetworkPolicy는 Pod 네트워크 접근을 제어한다. Metrics 수집 및 시각화는 별도의 모니터링 기능이다.

### 2. 설치 및 YAML 로컬 관리 (실제 수행)

```bash
# 원격 YAML을 읽어서 클러스터에 바로 적용
kubectl apply -f https://raw.githubusercontent.com/kubernetes/dashboard/v2.7.0/aio/deploy/recommended.yaml
```

Namespace, ServiceAccount, Service, Secret, ConfigMap, Role, ClusterRole, RoleBinding, ClusterRoleBinding, Deployment 등이 생성됐다. 원격 URL로 apply를 실행하면 현재 디렉터리에 YAML 파일이 자동으로 저장되지 않으므로 다음 명령은 처음에 실패했다.

```bash
kubectl apply -f recommended.yaml
# error: the path "recommended.yaml" does not exist
```

```bash
# 로컬 파일로 다운로드 후 확인 및 적용
curl -O https://raw.githubusercontent.com/kubernetes/dashboard/v2.7.0/aio/deploy/recommended.yaml
ls -l recommended.yaml
kubectl apply -f recommended.yaml
```

실습에서는 7,621바이트의 recommended.yaml 파일이 확인됐다. 재적용 시 대다수 리소스는 unchanged, CSRF 및 key-holder Secret은 configured로 표시됐다. 이미 같은 설정이 적용된 리소스는 중복 생성할 필요가 없다.

| apply 결과 | 의미 |
| --- | --- |
| created | 새로운 리소스 생성 |
| unchanged | 변경할 선언적 설정이 없음 |
| configured | 기존 리소스 설정 반영 |
| Warning | 주의 사항이며 반드시 실패를 뜻하지는 않음 |

key-holder Secret에 `kubectl.kubernetes.io/last-applied-configuration` annotation이 없다는 경고가 나왔고 kubectl이 이를 자동으로 패치했다. Client-side apply는 해당 annotation을 이전 선언 설정과 비교하는 데 사용한다. 런타임에서 별도로 생성 또는 관리된 Secret일 수 있으므로 경고만으로 장애를 판단하지 않는다. Secret 값을 출력하거나 공개 저장소에 올리지 않는다.

### 3. 설치 결과 검증

```bash
kubectl get all -n kubernetes-dashboard
```

| 리소스 | 실제 결과 |
| --- | --- |
| Dashboard Pod | 1/1 Running, RESTARTS 0 |
| Metrics Scraper Pod | 1/1 Running, RESTARTS 0 |
| Dashboard Service | ClusterIP, 443/TCP |
| Metrics Scraper Service | ClusterIP, 8000/TCP |
| Dashboard Deployment / ReplicaSet | 1/1 Ready |
| Metrics Scraper Deployment / ReplicaSet | 1/1 Ready |

Dashboard와 Metrics Scraper 모두 설치 및 기동은 정상이다. Dashboard Service는 ClusterIP라 클러스터 내부 접근용이며 EXTERNAL-IP가 없는 것은 정상이다. 웹 브라우저 접속과 로그인 검증은 아직 수행하지 않았다. 접근할 때는 로컬 포트 포워딩 등 제한된 접근 방법을 쓰고 외부에 무방비로 노출하지 않는다.

### 4. cluster-admin 권한을 확인하는 이유

```bash
kubectl describe clusterrole cluster-admin
```

실제 출력의 PolicyRule에는 Resources `*.*`, Verbs `[*]`, Non-Resource URLs `[*]`처럼 와일드카드가 보였다. 이는 모든 API 그룹의 리소스 및 작업과 비리소스 URL에 대한 광범위한 허용을 뜻한다. Resource Names가 비어 있으면 특정 리소스 이름으로 한정하지 않는다. `cluster-admin`은 권한을 **정의한** ClusterRole이며, 그 역할이 존재한다고 Dashboard의 ServiceAccount나 로그인 사용자가 자동으로 관리자 권한을 가지는 것은 아니다.

```bash
# 실제 권한 연결을 확인하는 추가 검증 예시 (미실행)
kubectl get role,rolebinding -n kubernetes-dashboard
kubectl get clusterrole,clusterrolebinding | grep dashboard
kubectl auth can-i get pods -n kubernetes-dashboard
kubectl auth can-i delete deployments -n kubernetes-dashboard
```

모니터링 담당자는 읽기 전용 권한 등 업무에 필요한 최소 권한만 사용한다. 전역 cluster-admin 바인딩이나 장기 관리자 토큰의 공유·공개는 지양한다. 이후 실습에서 admin-user ServiceAccount와 같은 이름의 ClusterRoleBinding 생성까지 확인했다. 바인딩의 roleRef 및 subjects 상세와 토큰 발급·로그인은 아직 확인되지 않았다.

### 5. Dashboard 로그인용 ServiceAccount와 ClusterRoleBinding 구성

ServiceAccount는 Kubernetes API에 접근할 수 있는 Namespace 단위의 서비스 계정이다. RBAC로 권한을 별도로 부여해야 한다. 이 실습에서는 Dashboard 로그인용 admin-user라는 ServiceAccount와 ClusterRoleBinding을 생성했다.

```text
ServiceAccount: kubernetes-dashboard/admin-user (계정)
       ↓ subjects
ClusterRoleBinding: admin-user (권한 연결)
       ↓ roleRef
ClusterRole: cluster-admin (권한 정의)
       ↓
API Server 인가: 클러스터 전체 관리자 권한
```

위 흐름은 실제 바인딩의 roleRef가 cluster-admin이고 subjects에 해당 ServiceAccount가 포함된 경우에 성립한다.

**실습용 YAML 예시 — 실제 작성한 파일 내용은 아직 미확인**

```yaml
apiVersion: v1
kind: ServiceAccount
metadata:
  name: admin-user
  namespace: kubernetes-dashboard
---
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRoleBinding
metadata:
  name: admin-user
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: ClusterRole
  name: cluster-admin
subjects:
  - kind: ServiceAccount
    name: admin-user
    namespace: kubernetes-dashboard
```

- ServiceAccount의 namespace는 계정이 속한 Namespace다.
- ClusterRoleBinding 자체는 클러스터 범위 리소스이며 namespace를 지정하지 않는다.
- roleRef는 연결할 권한 규칙을, subjects는 권한을 지급받는 대상을 정의한다.
- ClusterRoleBinding으로 cluster-admin을 연결하면 모든 Namespace와 클러스터 범위 리소스에 대한 관리자 권한을 부여할 수 있다.

**실제 수행 결과**

```bash
vi dashboard-admin-user.yaml
kubectl apply -f dashboard-admin-user.yaml
kubectl get sa -n kubernetes-dashboard
```

```text
serviceaccount/admin-user created
clusterrolebinding.rbac.authorization.k8s.io/admin-user created

NAME                   AGE
admin-user             29s
default                10m
kubernetes-dashboard   10m
```

| ServiceAccount | 의미 |
| --- | --- |
| admin-user | 실습용 Dashboard 로그인 계정 |
| default | Namespace 기본 ServiceAccount |
| kubernetes-dashboard | Dashboard 워크로드용 ServiceAccount |

**실제 권한 검증 및 로그인 토큰 발급 (다음 단계, 미실행)**

```bash
kubectl describe clusterrolebinding admin-user
kubectl auth can-i get nodes --as=system:serviceaccount:kubernetes-dashboard:admin-user
kubectl auth can-i get pods -A --as=system:serviceaccount:kubernetes-dashboard:admin-user
```

describe에서 Role이 ClusterRole/cluster-admin인지, Subjects에 kubernetes-dashboard Namespace의 admin-user가 있는지 확인한다. auth can-i로 실제 권한을 점검하려면 실행 계정에 impersonation 권한이 필요하다.

```bash
kubectl create token admin-user -n kubernetes-dashboard --duration=1h
```

이 명령은 해당 ServiceAccount로 인증할 수 있는 기간 제한 토큰을 요청한다. 실제 유효기간은 API Server 설정에 따라 달라질 수 있다. Dashboard 로그인 화면에서 사용하되 토큰은 터미널 화면 외부에 공개하거나 GitHub·Notion에 저장하지 않는다. cluster-admin은 실습 환경에만 제한하고 일반 운영 계정은 최소 권한으로 설계해야 한다. 실습 종료 후 더 이상 필요 없는 관리자 바인딩과 서비스 계정은 제거하는 것을 권장한다.

- [ServiceAccount 설정 및 토큰 발급](https://kubernetes.io/docs/tasks/configure-pod-container/configure-service-account/)
- [kubectl create token](https://kubernetes.io/docs/reference/kubectl/generated/kubectl_create/kubectl_create_token/)

**버전 주의:** v2.7.0은 강의에서 사용한 레거시 Dashboard 버전이다. Kubernetes 공식 프로젝트는 2026년 보관 처리되어 후속 GUI로 Headlamp를 안내하고 있다. 현재 클러스터에서 리소스가 Running이라는 사실이 지원·보안 업데이트·완전한 호환성을 보장하는 것은 아니다.

### 참고 자료

- [Kubernetes RBAC 공식 문서](https://kubernetes.io/docs/reference/access-authn-authz/rbac/)
- [kubectl apply 공식 문서](https://kubernetes.io/docs/reference/kubectl/generated/kubectl_apply/)
- [Dashboard에서 Headlamp로의 전환](https://kubernetes.io/blog/2026/06/01/dashboard-to-headlamp/)
- [Calico Troubleshooting](https://docs.tigera.io/calico/latest/operations/troubleshoot/troubleshooting)

## Dashboard 보안 접속 실습: 클라이언트 인증서와 JWT

### 1. API Server Proxy 접속 및 403 확인

기본 Dashboard Service는 ClusterIP이므로 브라우저에서 API Server의 Service Proxy URL을 통해 접근하려고 했다. 초기에는 `403 Forbidden`, `system:anonymous` 및 `services/proxy` 권한 거부가 표시됐다. 서버에 네트워크 요청이 도달했지만 브라우저 사용자 인증·인가가 이뤄지지 않은 경우다.

```text
Windows Chrome
  → TLS 서버 인증 및 클라이언트 인증서 선택
  → kube-apiserver:6443 (인증 + RBAC services/proxy 인가)
  → kubernetes-dashboard Service:443
  → Dashboard Pod:8443
  → Dashboard 로그인용 ServiceAccount JWT
```

| 구분 | 목적 |
| --- | --- |
| 서버 인증서(TLS) | 서버 신원 확인 및 HTTPS 암호화 |
| 클라이언트 인증서(X.509) | 브라우저 사용자의 API Server 인증 |
| JWT ServiceAccount 토큰 | Dashboard 로그인 및 API 접근 인증 |
| RBAC | 인증된 사용자 또는 계정의 API 권한 검사 |

Dashboard v2.7.0은 기본 manifest에서 HTTPS 인증서 자동 생성 옵션을 사용한다. API Server 서버 인증서나 CA 개인키를 변경할 필요는 없다.

### 2. 클라이언트 인증서 작성 및 발급 절차

아래는 dashboard-proxy-user 인증서를 생성하는 실습용 절차다. 실제 화면에서는 kubernetes가 발급한 dashboard-proxy 계열 클라이언트 인증서를 Windows 개인 인증서 저장소에 등록한 것을 확인했다. 개별 명령의 실행 출력과 CSR 상세는 별도 확인하지 않았다.

```bash
mkdir -p ~/dashboard-client
cd ~/dashboard-client
umask 077
openssl req -new -newkey rsa:2048 -nodes \
  -keyout dashboard-client.key -out dashboard-client.csr \
  -subj "/CN=dashboard-proxy-user"

cat <<EOF | kubectl apply -f -
apiVersion: certificates.k8s.io/v1
kind: CertificateSigningRequest
metadata:
  name: dashboard-proxy-user
spec:
  request: $(base64 -w 0 dashboard-client.csr)
  signerName: kubernetes.io/kube-apiserver-client
  expirationSeconds: 86400
  usages:
    - client auth
EOF

# 요청자의 신원 및 CSR 내용을 확인한 관리자가 승인
kubectl certificate approve dashboard-proxy-user
kubectl get csr dashboard-proxy-user \
  -o jsonpath='{.status.certificate}' | base64 -d > dashboard-client.crt
openssl pkcs12 -export -inkey dashboard-client.key \
  -in dashboard-client.crt -out dashboard-client.p12
```

P12는 인증서와 개인키를 포함하므로 비밀번호로 보호하고 개인 저장소에서만 관리한다. 이 실습에서는 기본 관리자 인증서 자체를 내보내는 대신 접속 전용 인증서를 사용하도록 안내했다.

```bash
# Dashboard Proxy에만 접근할 Role/RoleBinding 예시 (실제 권한 상세 미검증)
kubectl create role dashboard-proxy --verb=get,create \
  --resource=services/proxy --resource-name='https:kubernetes-dashboard:' \
  -n kubernetes-dashboard
kubectl create rolebinding dashboard-proxy \
  --role=dashboard-proxy --user=dashboard-proxy-user \
  -n kubernetes-dashboard

kubectl auth can-i get 'services/https:kubernetes-dashboard:' \
  --subresource=proxy --as=dashboard-proxy-user -n kubernetes-dashboard
```

Windows의 Chrome 인증서 관리자 → 내 인증서 → Windows에서 가져온 인증서 관리 → 개인 → 가져오기에서 P12를 등록한다. 등록은 확인되었으나 재접속 시 여전히 403 화면이 나타났다. 오류의 사용자명이 익명인지 인증서 사용자명인지 확인하고 RBAC를 검사해야 한다. 브라우저 최종 Dashboard 로그인 성공은 확인하지 않았다. 서버 신뢰 경고를 무작정 우회하지 않고 실습 CA를 검증한다.

### 3. JWT 로그인 토큰 15분 발급 및 자동 복사

```bash
kubectl create token admin-user -n kubernetes-dashboard --duration=15m
# ~/.bashrc에 명령어 별칭 등록
alias dtoken='kubectl create token admin-user -n kubernetes-dashboard --duration=15m'
```

사용자는 dtoken이라는 별칭을 만들었다. 토큰의 요청 유효기간은 15분이며 API Server가 실제 발급 시간을 결정한다. alias를 ~/.bashrc에 저장하고 source ~/.bashrc로 적용한다. 토큰 원문이 아닌 명령어만 저장한다.

MobaXterm의 SSH 원격 셸과 Windows 클립보드는 별개다. OSC 52 방식으로 자동 복사가 되지 않아, 실제로 Windows PowerShell의 다음 명령어로 클립보드 복사에 성공했다고 확인했다.

```powershell
ssh USER@NODE_IP "kubectl create token admin-user -n kubernetes-dashboard --duration=15m" | Set-Clipboard
```

MobaXterm X11 Forwarding 및 xclip 연동 방법도 안내했지만 성공 여부는 확인되지 않았다. JWT, P12, 개인키는 공개하지 않는다. 단순 Dashboard 접속만 필요한 경우 로컬 port-forward + SSH 터널도 대안이다.

- [Kubernetes CSR API](https://kubernetes.io/docs/reference/access-authn-authz/certificate-signing-requests/)
- [Kubernetes ServiceAccount 토큰](https://kubernetes.io/docs/tasks/configure-pod-container/configure-service-account/)

## Portainer CE 구축 실습: Local PV · PVC · NodePort

Docker Swarm에서 사용했던 Portainer를 이제 Kubernetes의 Deployment로 구성했다. 목적은 GUI를 통해 로컬 Kubernetes 클러스터를 관리하고 Kubernetes의 스토리지 및 Service 동작을 이해하는 것이다.

### 1. Local PersistentVolume 구성

```bash
vi portainer-pv.yaml
kubectl apply -f portainer-pv.yaml
kubectl get pv
kubectl describe pv portainer-pv
```

실제 describe 결과에 LocalVolume, 경로 /DATA1, 노드 k8s-node1, 10Gi, RWO, Retain, StorageClass 없음이 확인됐다. 아래는 해당 결과를 바탕으로 재구성한 YAML 예시이며 실제 파일 원문은 확인하지 않았다.

```yaml
apiVersion: v1
kind: PersistentVolume
metadata:
  name: portainer-pv
spec:
  capacity:
    storage: 10Gi
  volumeMode: Filesystem
  accessModes:
    - ReadWriteOnce
  persistentVolumeReclaimPolicy: Retain
  storageClassName: ""
  local:
    path: /DATA1
  nodeAffinity:
    required:
      nodeSelectorTerms:
        - matchExpressions:
            - key: kubernetes.io/hostname
              operator: In
              values:
                - k8s-node1
```

| 설정 | 의미 |
| --- | --- |
| Local PV | 특정 노드의 로컬 디스크 또는 디렉터리를 사용하는 PV |
| PVC | 애플리케이션이 필요한 스토리지를 요청하는 리소스 |
| RWO(ReadWriteOnce) | 하나의 노드에서 읽기·쓰기로 마운트 가능한 접근 모드 |
| Retain | PVC가 삭제돼도 PV 및 데이터의 회수·정리는 수동 관리 |
| Node Affinity | 로컬 볼륨을 사용할 수 있는 노드로 Pod 배치 제한 |
| 10Gi | PV가 선언한 할당 용량; 단순 디렉터리에 실제 용량 제한을 강제하는 것은 아님 |

처음에는 마스터에서 /DATA1을 mkdir 하려다 권한 오류가 발생하여 sudo로 생성했다. 그러나 PV는 k8s-node1에 묶여 있으므로 실제 데이터 디렉터리도 node1에 생성해야 한다.

### 2. Portainer YAML 다운로드 및 에러 해결

초기 raw.githubusercontent.com URL로 curl -O를 실행한 결과 14바이트 파일만 다운로드되었다. apply에서 apiVersion 및 kind가 없다는 검증 오류가 발생했다. 정상 YAML 대신 HTTP 오류 응답을 다운로드한 것으로 판단했다. 404 본문 자체는 확인하지 않았다.

```bash
# 공식 CE LTS NodePort 설치 manifest로 재다운로드
curl -fL https://downloads.portainer.io/ce-lts/portainer.yaml -o portainer.yaml
head -n 20 portainer.yaml
kubectl apply -f portainer.yaml
kubectl get all -n portainer
kubectl get pv,pvc -A
```

curl -fL은 HTTP 오류를 실패로 처리하고 리다이렉션을 따른다. --validate=false로 오류를 숨기지 않는다.

실제 적용 결과 namespace/portainer, serviceaccount/portainer-sa-clusteradmin, persistentvolumeclaim/portainer, clusterrolebinding/portainer, service/portainer, deployment/portainer가 생성됐다. PVC는 portainer-pv와 Bound 상태가 됐다.

### 3. FailedMount 해결 및 Pod 시작

PVC는 Bound였으나 Portainer Pod가 ContainerCreating이었다. Events에 다음 오류가 보였다.

```text
FailedMount: MountVolume.NewMounter initialization failed
path "/DATA1" does not exist
```

PV Node Affinity에 맞춰 node1에서 디렉터리를 만들었다.

```bash
ssh -t USER@k8s-node1 'sudo mkdir -p /DATA1 && sudo ls -ld /DATA1'
kubectl get po -n portainer -o wide -w
kubectl describe pod -n portainer -l app.kubernetes.io/name=portainer
```

node1의 /DATA1은 root:root 소유, 0755 권한으로 생성된 것을 확인했다. 이후 kubelet의 재시도로 볼륨 마운트가 이루어지고 Portainer 이미지가 다운로드되었다. 초기에 Readiness probe가 connection refused였으나 최종 1/1 Running, RESTARTS 0, k8s-node1 배치, /data RW 마운트를 확인했다.

```text
Portainer Pod(k8s-node1) 의 /data
                ↓
PVC: portainer/portainer
                ↓ Bound
PV: portainer-pv (10Gi, Retain)
                ↓ nodeAffinity
k8s-node1의 실제 /DATA1
```

Bound는 PV-PVC 매칭 성공을 의미한다. 실제 디렉터리 마운트까지 성공했는지는 Pod Events와 READY를 별도로 확인해야 한다. 로컬 디스크는 해당 노드의 장애에도 종속되므로 공유 스토리지나 백업을 대체하지 않는다.

### 4. Service / NodePort 구조

```bash
kubectl get svc -n portainer -o wide
kubectl get endpointslice -n portainer -o wide
```

| 포트 | 역할 |
| --- | --- |
| NodePort 30777 → 9000/TCP | HTTP |
| NodePort 30779 → 9443/TCP | HTTPS (관리 UI) |
| NodePort 30776 → 30776/TCP | Edge Agent 연결용 |

```text
Windows 브라우저 → Node IP:30779
         → NodePort / kube-proxy (Service 처리 규칙)
         → Service ClusterIP:9443
         → EndpointSlice가 가리키는 Portainer Pod:9443
         → /data (PVC → Local PV)
```

이 흐름은 논리적인 Service 매핑이며 NodePort 패킷이 반드시 ClusterIP를 별도 중간 홉으로 거치는 것은 아니다. kube-proxy는 각 노드에서 Service 및 EndpointSlice 변경을 감시해 데이터플레인 규칙을 구성한다.

### 5. NodePort 접속 실패: 계층별 트러블슈팅

Portainer가 1/1 Running인데 Windows에서 마스터와 node1의 30779 포트 모두 TCP 연결에 실패했다. Ping은 양쪽 모두 성공. EndpointSlice는 Pod IP 및 포트들을 정상적으로 가지고 있었다.

```bash
# 실제 IP 대신 kubectl get po/svc 결과로 지정
kubectl get po -n portainer -o wide
kubectl get svc -n portainer -o wide
kubectl get endpointslice -n portainer -o wide
curl -kI --connect-timeout 5 https://POD_IP:9443
curl -kI --connect-timeout 5 https://CLUSTER_IP:9443
curl -kI --connect-timeout 5 https://NODE_IP:30779
```

| 테스트 | 실제 결과 | 판단 |
| --- | --- | --- |
| Windows → 노드 Ping | 성공 | 호스트 도달 가능 |
| Pod IP:9443 | HTTP 200 OK | Portainer 및 해당 Pod IP 경로 정상 |
| ClusterIP:9443 | Timeout | Service 전달 경로 문제 |
| NodePort:30779 | 연결 실패 | 외부 Service 경로 문제 |

-k는 자체 서명 인증서 검증을 생략하는 실습용 연결 진단 옵션이며, 인증 정보 전송에는 사용하지 않는다.

### 6. kube-proxy 인증 오류 확인 및 복구

```bash
kubectl logs -n kube-system -l k8s-app=kube-proxy --tail=30 --prefix=true
```

4개 kube-proxy 로그에서 Service, EndpointSlice, Node에 대한 list/watch 요청이 Unauthorized로 반복 실패했다. 오전 시간 역행에 따른 토큰 문제와 연관됐을 가능성이 높으나 이번 kube-proxy 토큰 자체의 시간 클레임은 확인하지 않았다. Running 상태만으로 API 접근 및 Service 규칙 동기화를 보장하지 못한다.

```text
API Server 인증 실패 (401)
    → kube-proxy Service/EndpointSlice 갱신 실패
    → 신규 ClusterIP/NodePort 전달 규칙 반영 실패
    → Pod IP는 통신 가능하나 Service 경유 접속 실패
```

```bash
kubectl rollout restart daemonset/kube-proxy -n kube-system
kubectl rollout status daemonset/kube-proxy -n kube-system --timeout=120s
kubectl get ds kube-proxy -n kube-system
curl -kI --connect-timeout 5 https://CLUSTER_IP:9443
```

실제 결과: rollout 성공, DESIRED/CURRENT/READY/UP-TO-DATE/AVAILABLE 모두 4. 이후 ClusterIP 접속에 HTTP 307 Temporary Redirect 및 Location: /timeout.html 응답을 받았다. 네트워크 접속 자체는 복구된 것이다. API 인증 원인 추적 및 영향을 받는 DaemonSet만 재시작했으며 클러스터와 데이터 볼륨은 삭제하지 않았다.

### 7. Portainer 초기 설정 및 보안

Portainer는 초기 관리자 설정이 일정 시간(공식 안내 5분) 안에 완료되지 않으면 보안 목적으로 초기 설정을 차단한다. /timeout.html 리다이렉션은 이 초기 설정 시간 초과에 해당한다.

```bash
# 초기 설정 시간이 초과된 경우
kubectl rollout restart deployment/portainer -n portainer
kubectl rollout status deployment/portainer -n portainer

# 현재 Portainer Pod의 Setup Token 확인 (토큰 원문은 기록하지 않음)
kubectl logs -n portainer deployment/portainer | grep setup_token
```

브라우저에서 https://NODE_IP:30779에 접속해 초기 관리자 이름, 최소 12자리 비밀번호 및 로그의 일회용 Setup Token을 입력한다. Dashboard JWT와 달리 Portainer Setup Token은 최초 설치 인수 방지용이다. 실제 비밀번호와 토큰은 공개하지 않는다.

초기 설정 후 Edge Compute 설정 화면에 도달한 것을 확인했다. Edge Compute는 직접 접근하기 어려운 원격 클러스터/장비를 리버스 터널 방식으로 관리할 때 적합하다. 지금처럼 Portainer가 로컬 Kubernetes 클러스터 안에서 API에 접근하는 실습에서는 Skip을 선택하도록 안내했다. 환경 선택 후 실제 리소스 조회까지 완료했는지는 확인하지 않았다.

### 8. 실습 결과와 복습

| 작업 | 결과 |
| --- | --- |
| Local PV/PVC | 10Gi Bound |
| Local 저장소 | node1 /DATA1 생성, Pod /data 마운트 |
| Portainer 배포 | 1/1 Running |
| kube-proxy 롤아웃 | 4/4 Ready |
| ClusterIP 통신 | HTTP 응답 정상 |
| 브라우저 초기 설정 | Edge Compute 설정 화면 도달 |
| Edge Compute | 로컬 실습이므로 Skip 안내 |
| 전체 Pod 간 통신 및 DNS/NetworkPolicy | 별도 검증 필요 |

- [Portainer CE Kubernetes 설치](https://docs.portainer.io/start/install-ce/server/kubernetes/baremetal)
- [Portainer 초기 설정 토큰](https://docs.portainer.io/faqs/installing/setup-token)
- [Portainer 초기 설정 시간 초과](https://docs.portainer.io/faqs/installing/your-portainer-instance-has-timed-out-for-security-purposes-error-fix)
- [Kubernetes PersistentVolume](https://kubernetes.io/docs/concepts/storage/persistent-volumes/)
- [Kubernetes EndpointSlice](https://kubernetes.io/docs/concepts/services-networking/endpoint-slices/)
- [Kubernetes Service Proxy](https://kubernetes.io/docs/reference/networking/virtual-ips/)

## Prometheus·Grafana 모니터링 구성

Dashboard·Portainer는 Kubernetes 리소스 관리용 GUI이고, Prometheus·Grafana는 수집한 데이터를 분석하는 모니터링 도구다. 애플리케이션 배포 전에 준비하면 배포·장애·성능 변화를 관찰하기 쉽지만 두 GUI는 필수 구성 요소가 아니다.

| 구성 | 역할 |
| --- | --- |
| Node Exporter | 노드 CPU, 메모리, 디스크, 네트워크 지표 |
| kube-state-metrics | API 객체의 상태(Deployment, Pod, Node 등)를 메트릭으로 제공 |
| Prometheus | 대상의 메트릭을 Pull 방식으로 수집하고 시계열 저장 |
| Grafana | PromQL 조회·시각화와 대시보드 |
| Metrics Server | kubectl top, HPA 등을 위한 기본 CPU·메모리 지표 제공 (별도 구성) |
| Dashboard / Portainer / K9s | Kubernetes 객체 조회 및 관리 |

```text
Node Exporter ─┐
kube-state-metrics ─┼─→ Prometheus (scrape/저장) ←─ Grafana (조회/시각화)
kubelet/cAdvisor ──┘ (scrape 설정 시)
```

### 1. 설치와 Namespace 오류 (실제 수행)

```bash
cd ~/git_dashboard/k8s-prometheus
kubectl apply -f prometheus/ -f kube-state/ -f grafana/ -R
```

일부 RBAC·Service·kube-state-metrics 리소스는 생성됐지만 monitoring Namespace가 없어 Prometheus Deployment, Service, ConfigMap, node-exporter DaemonSet 및 Grafana 리소스 생성이 실패했다. kubectl apply는 여러 리소스 전체에 대한 원자적 트랜잭션이 아니다.

```text
namespaces "monitoring" not found
apiVersion not set, kind not set (Grafana dashboard JSON)
```

```bash
kubectl create namespace monitoring
kubectl apply -f prometheus/ -f kube-state/ -f grafana/ -R
```

두 번째 실행에서 monitoring 관련 리소스는 생성되었고 앞서 생성된 리소스는 unchanged로 표시됐다. 마지막 Grafana JSON 오류는 Kubernetes 매니페스트가 아니라 Grafana Import용 설정을 -R로 함께 읽었기 때문이다. --validate=false로 우회하지 않는다.

오류 없이 재적용하는 예시:

```bash
kubectl apply -f prometheus/ -f kube-state/ -R
kubectl apply -f grafana/grafana-Deployment.yaml -f grafana/grafana-Service.yaml
kubectl get all -n monitoring
kubectl get pods,svc -A -o wide
kubectl get endpointslice -A
```

앞서 생성된 node-exporter Service 및 kube-state-metrics가 다른 Namespace에 있을 수 있으므로 전체 조회 및 Prometheus scrape 설정을 확인한다. created는 API 등록 성공이지 Ready·데이터 수집 성공을 뜻하지 않는다.

### 2. Grafana 데이터 소스 및 Dashboard Import (실습 화면)

| 항목 | 실제 확인 |
| --- | --- |
| Grafana 접속 | http://192.168.56.101:30004 |
| Prometheus 데이터 소스 | prometheus (default) |
| 등록된 URL | http://192.168.56.101:30003/ |
| Dashboard ID | 15661 (K8S Dashboard) |
| Import 결과 | ID 조회 및 설정 화면 도달, 최종 Import 및 메트릭 표시 미확인 |

- Connections → Data sources → Prometheus → Save & test.
- Dashboards → New → Import → 숫자 15661만 입력 → Load.
- DS_VICTORIAMETRICS-PROD-ALL에서 prometheus 데이터 소스 지정 → Import. 이 이름은 Dashboard의 데이터 소스 변수이며 VictoriaMetrics 설치가 반드시 필요한 것은 아니다. 실제 메트릭 이름·레이블의 호환성은 확인해야 한다.
- 로컬 JSON으로 Import하려면 grafana/kubernetes-cluster-prometheus_rev1.json을 업로드하거나 JSON 모델로 붙여넣는다.
- 같은 클러스터 내에서 서비스 간 통신 시 NodePort 대신 Service DNS 사용 권장. 서비스 포트는 get svc에서 실제 값을 확인한다.

```bash
kubectl get svc prometheus-service -n monitoring
kubectl get svc -n monitoring
# Service port가 9090일 때의 내부 주소 예시:
# http://prometheus-service.monitoring.svc.cluster.local:9090
```

Prometheus의 Targets 화면에서 scrape 대상이 UP인지 확인하고 Grafana Explore에서 up, kube_node_info, node_cpu_seconds_total 등 실제 수집 여부를 확인한다. No data인 경우 데이터 소스 연결, Target Down, 메트릭·레이블 불일치를 구분한다.

### 3. 향후 목표: 자체 통합 관제 플랫폼 (설계 구상, 미구현)

React 기반 토폴로지 화면에서 노드 및 Pod 배치 상태와 트래픽·로그·장애 알림을 통합 관리하고 상세 분석은 Grafana/Kibana, 리소스 운영은 Kubernetes API/Portainer와 연결한다. Kubernetes API Watch로 객체 관계를 갱신하고, Prometheus로 메트릭, Fluent Bit + Elasticsearch로 웹/컨테이너 로그, OpenTelemetry와 Tempo/Jaeger 등으로 실제 서비스 호출 경로를 수집하는 구상이다. 객체 배치 관계만으로 실제 트래픽을 증명할 수 없다. 처음에는 2D 토폴로지 및 조회 전용 API부터 구현하고, 3D 시각화 및 권한별 운영 기능을 확장한다. API 토큰을 프론트엔드에 노출하지 않고 민감 로그를 마스킹한다.

## K9s: 터미널 기반 Kubernetes 관리

K9s는 kubeconfig를 통해 API Server의 리소스를 조회·관리하는 TUI다. kubectl·Dashboard·Portainer와 같은 클러스터를 다른 인터페이스로 관리한다. crictl처럼 노드의 런타임에 직접 접근하는 도구는 아니다.

실습에서는 k9s-0.60.0.tar.gz를 해제했으나 find 결과 실행 파일이 없어 소스코드 아카이브임을 확인했다. 별도 빌드 대신 공식 릴리스 바이너리를 설치하는 방법을 안내했다 (설치 성공 로그 미확인).

```bash
uname -m
# x86_64일 때 Linux amd64 바이너리 예시
curl -fLO https://github.com/derailed/k9s/releases/download/v0.60.0/k9s_Linux_amd64.tar.gz
mkdir -p ~/k9s-bin
tar -zxvf k9s_Linux_amd64.tar.gz -C ~/k9s-bin
sudo install -m 755 ~/k9s-bin/k9s /usr/local/bin/k9s
k9s version
k9s -n monitoring
k9s --readonly
```

| 명령/키 | 의미 |
| --- | --- |
| :po / :no / :ns | Pods / Nodes / Namespaces |
| :svc / :deploy / :ds | Service / Deployment / DaemonSet |
| :pv / :pvc / :cm | PV / PVC / ConfigMap |
| :events / :ctx | 이벤트 / Context |
| d / l / y | 상세 정보 / 로그 / YAML |
| s / e | 지원되는 컨테이너 Shell / 리소스 수정 |
| /, ?, Ctrl+A, Esc | 필터 / 도움말 / 별칭 / 이전 화면 |

실제 키는 선택된 화면의 도움말로 확인한다. CKA 대비는 kubectl 중심, 운영 조회 연습은 K9s --readonly부터 진행한다.

## Kubernetes API Resource와 Object

실제 kubectl api-resources 결과는 API가 제공하는 리소스 유형 목록이다. 생성된 개별 Pod 목록이 아니다.

| NAME | SHORTNAMES | APIVERSION | NAMESPACED | KIND |
| --- | --- | --- | --- | --- |
| pods | po | v1 | true | Pod |
| nodes | no | v1 | false | Node |
| services | svc | v1 | true | Service |
| deployments | deploy | apps/v1 | true | Deployment |
| persistentvolumeclaims | pvc | v1 | true | PersistentVolumeClaim |
| persistentvolumes | pv | v1 | false | PersistentVolume |
| clusterroles | - | rbac.authorization.k8s.io/v1 | false | ClusterRole |
| networkpolicies | netpol | networking.k8s.io/v1 | true | NetworkPolicy |

Resource는 REST API에서 사용하는 유형/경로(예: pods), Kind는 객체 스키마 종류(Pod), Object는 실제 인스턴스(lab-ns/myweb)이다. 모든 API 리소스가 영구 저장 객체인 것은 아니며 TokenReview 같은 요청·응답 전용 유형도 있다. Namespace 범위 객체와 클러스터 범위 객체를 구분한다. 일반 객체의 metadata에는 이름·레이블 등이, spec에는 원하는 상태가, status에는 관찰된 상태가 들어가는 경우가 많다.

```bash
kubectl api-resources
kubectl api-resources --namespaced=true
kubectl api-resources --namespaced=false
kubectl api-resources --api-group=apps
kubectl get pods -A
kubectl explain pod
kubectl explain pod.spec
```

Calico 설치 후 crd.projectcalico.org/v1 그룹에서 IPPool, BGPConfiguration, GlobalNetworkPolicy 등이 추가로 보였다. CRD(CustomResourceDefinition)로 Kubernetes API를 확장한 결과다. 같은 NetworkPolicy 이름이라도 networking.k8s.io와 crd.projectcalico.org 그룹은 구별된다.

## kubectl run: Pod 생성 명령어와 실제 실습

### 1. 명령어 도움말과 옵션

```bash
kubectl -n lab-ns run -h
kubectl -n lab-ns run NAME --image=IMAGE
```

kubectl run은 현재 기본적으로 단일 Pod 객체를 생성한다. Deployment를 생성하는 명령이 아니므로 복제본 유지가 필요하면 kubectl create deployment 또는 Deployment YAML을 사용한다.

| 옵션 | 의미 |
| --- | --- |
| -n lab-ns | Namespace 지정 (전역 옵션) |
| --image | 컨테이너 이미지 |
| --port=80 | containerPort 선언 (Service/포트 공개와는 별개) |
| --expose --port=80 | Pod에 연결되는 ClusterIP Service도 생성 |
| --labels 또는 -l | Pod 레이블 지정 |
| --env | 컨테이너 환경변수 (비밀값 직접 입력 주의) |
| --restart=Always/OnFailure/Never | 컨테이너의 재시작 정책, Pod 자체 자동 재생성과 구분 |
| --image-pull-policy | 이미지 다운로드 정책 |
| -i -t / --attach | stdin / TTY / 표준 입출력 연결 |
| --rm | attach된 임시 Pod가 종료된 후 삭제 |
| --command -- | 이미지 기본 실행 명령을 재정의, 없으면 뒤 인자는 args |
| --dry-run=client | 서버 저장 없이 클라이언트에서 객체 생성 미리보기 |
| --dry-run=server | API Server에서 검증 및 Admission 처리, 저장하지 않음 |
| -o yaml / json | 객체 출력 형식 |
| --overrides | JSON으로 생성 객체 일부 설정 변경 |
| --save-config | 이후 apply에 활용할 초기 구성 기록 |
| --privileged / --force | 특권 실행·강제 삭제 관련 위험 옵션. 운영 환경에서 무분별하게 사용하지 않음 |

### 2. 사용 예제 (추가 실습용)

```bash
# Namespace 존재 확인; 없을 때만 생성
kubectl get ns lab-ns

# 실제 리소스 생성 없이 YAML 생성 (이미 생성된 myweb과 별개 이름)
kubectl -n lab-ns run web-demo --image=nginx:1.31.1-alpine \
  --port=80 --labels=app=web-demo --dry-run=client -o yaml > web-demo.yaml

# 미리보기 파일 검증 후 필요한 경우에만 적용
kubectl apply -f web-demo.yaml -n lab-ns

# 임시 진단용 Pod (예제)
kubectl -n lab-ns run net-test --image=busybox --restart=Never \
  -it --rm --command -- sh
```

### 3. 실제 생성 및 결과

```bash
kubectl -n lab-ns run myweb --image=nginx:1.31.1-alpine
kubectl -n lab-ns get po -o wide
```

```text
pod/myweb created
NAME    READY   STATUS    RESTARTS   AGE   IP             NODE
myweb   1/1     Running   0          19s   10.109.131.9   k8s-node2
```

Pod 이름 myweb, Namespace lab-ns, 실제 배치 k8s-node2, Pod IP 10.109.131.9, READY 1/1 및 Running을 확인했다. 정확히 어떤 점수/조건으로 node2가 선택됐는지는 이 출력만으로 알 수 없다.

## Pod 생성 전체 과정: API Server · 인증 · etcd · Scheduler · kubelet

![Pod 요청부터 API Server 인증·인가·Admission, etcd, Scheduler Bind, kubelet과 CRI 실행까지](/assets/images/kubernetes/kubernetes-day2-pod-api-scheduling.svg)

강의 필기에서 다룬 kubectl apply -f pod.yaml을 기준으로, 실제 myweb 생성 결과와 연결한다. API Server가 모든 구성 요소의 API 연결점이다. 스케줄러와 kubelet이 etcd에 직접 접근하는 것은 아니다.

| 순서 | 구성 요소 | 동작 |
| --- | --- | --- |
| 1 | 개발자 / kubectl | kubectl apply -f pod.yaml 또는 kubectl run으로 Pod 생성 요청 |
| 2 | TLS / kube-apiserver | TLS로 전송 보호, API 요청 처리 |
| 3 | Authentication / Authorization / Admission | 사용자 인증, 요청 권한(RBAC 등) 판단, 정책 기반 검증·필요 시 변형 |
| 4 | API Server → etcd | 허용된 Pod 객체 저장. etcd는 클러스터 API 상태의 일관된 저장소(SSOT) |
| 5-1 | Scheduler → API Server | List/Watch를 통해 Node 미할당 Pod와 노드 정보 확인 |
| 5-2 | Scheduler → API Server → etcd | Filter 및 Score 후 Binding 요청, API Server가 spec.nodeName에 노드 배치 결과 기록 |
| 6 | kubelet → API Server | 자신의 노드에 배정된 Pod 명세 감시 |
| 7 | kubelet → CRI → containerd | Pod sandbox 생성, 이미지 필요 시 다운로드, 컨테이너 생성·실행 요청 |
| 8 | Calico CNI / IPAM | 일반 Pod의 네트워크 및 IP 구성 (sandbox 준비 과정) |
| 9 | kubelet → API Server → etcd | Pod 상태·노드 정보 등을 API를 통해 보고하고 저장 |

Authentication은 누구인지 식별, Authorization은 요청을 수행할 권한(RBAC 등)을 판단, Admission은 객체 변경 시 추가 정책 적용이다. 필기의 '승인'은 일반적으로 Admission 정책 처리이며 사람이 매번 승인하는 과정이 아니다. etcd는 객체 상태 저장소이지 인증/인가 결과를 모두 별도 기록하는 감사 로그 저장소라는 뜻이 아니다. kubelet은 컨테이너를 직접 만드는 대신 CRI 런타임에 요청한다. CNI 네트워크 준비는 컨테이너 실행 전 Pod sandbox 구성 과정에 포함되므로 그림은 역할 중심의 단순화된 흐름이다.

### Bind 결과 검증 (추가 확인)

```bash
kubectl -n lab-ns describe pod myweb
kubectl -n lab-ns get pod myweb -o yaml
kubectl -n lab-ns get pod myweb -o jsonpath='{.spec.nodeName}'
kubectl -n lab-ns get events --field-selector involvedObject.name=myweb
```

spec.nodeName은 바인딩된 노드, status.podIP는 할당된 IP. Events의 Scheduled 메시지는 배치 확인에 유용하지만 이벤트가 만료될 수 있으며 선택 점수 상세까지 항상 남는 것은 아니다.

### 10.109.131.9 접속 오류와 Node-to-Pod 통신

실제 오류는 10.09.131.9:80로 잘못 입력하여 curl: (6) Could not resolve host가 발생했다. DNS 장애나 Calico 장애로 단정하지 않는다.

```bash
curl http://10.109.131.9:80
ip route get 10.109.131.9
kubectl get ippools.crd.projectcalico.org -o yaml
```

올바른 IP 접속 성공 여부는 추가 확인이 필요하다. 정상 통신 시 마스터(192.168.56.100)에서 다른 노드 k8s-node2(192.168.56.102)의 Pod(10.109.131.9)로 접근한 사례다. Calico가 노드 간 Pod 네트워크의 경로를 구성하고 Linux IP forwarding이 패킷 전달을 지원한다. 직접 Pod IP에 접근하므로 Service 가상 IP나 kube-proxy의 Service 변환 경로가 필수는 아니다. IP-in-IP/VXLAN 또는 비캡슐화 라우팅 여부는 실제 IPPool 및 라우팅을 확인한다. Pod IP는 재생성 시 바뀔 수 있으므로 서비스 접근점에는 Service를 사용한다.

### Pod 생성 시퀀스 다이어그램 (Sequence Diagram)

Pod 생성은 API Server를 중심으로 각 컴포넌트가 요청하고, 상태를 저장하고, 감시(Watch)하며 실행하는 과정이다. 아래 그림은 수업 자료의 12단계 흐름을 실제 Kubernetes의 동작에 맞춰 다시 정리한 것이다.

![Pod 생성 12단계 시퀀스 다이어그램](/assets/images/kubernetes/kubernetes-day2-pod-sequence.svg)

[Mermaid 편집용 원본](/assets/images/kubernetes/kubernetes-day2-pod-sequence.mmd)

| 단계 | 주체 → 대상 | 동작 |
|---|---|---|
| 1 | kubectl → API Server | YAML로 Pod 생성·변경 요청. HTTPS(TLS), 인증(Authentication), 인가(Authorization/RBAC), Admission(변경·검증) 처리 |
| 2 | API Server → etcd | 아직 노드가 지정되지 않은 Pod 객체 저장. 일반적으로 Pending 상태로 관찰된다. |
| 3 | Scheduler ↔ API Server | List/Watch로 미할당 Pod 및 노드 정보를 수집하고 Filter·Score로 적합한 노드 선택 |
| 4 | Scheduler → API Server | Bind 요청으로 Pod를 k8s-node2에 할당 |
| 5 | API Server → etcd | Pod의 노드 할당 정보(spec.nodeName) 저장 |
| 6 | kubelet ↔ API Server | 자신의 노드에 할당된 Pod를 감시하고 실행 준비. 필요한 경우 볼륨을 준비한다. |
| 7 | kubelet → containerd | CRI의 RunPodSandbox(gRPC) 호출. 런타임이 CNI(Calico)를 호출하여 Pod 네트워크와 IP 등을 구성한다. |
| 8 | kubelet → containerd | 필요한 이미지 PullImage, CreateContainer, StartContainer 호출 |
| 9 | containerd → kubelet | 호출 결과 반환. kubelet은 런타임의 컨테이너 상태도 조회한다. |
| 10 | kubelet → API Server | Pod 상태 및 조건(예: Running, Ready)을 보고 |
| 11 | API Server → etcd | Pod 상태(status) 저장 |
| 12 | kubectl ↔ API Server | kubectl get po 요청을 보내고 최신 조회 결과를 응답받는다. |

**정확하게 이해할 핵심**

- Scheduler는 etcd에 직접 접근하거나 kubelet에 직접 명령하지 않는다. API Server로 정보를 조회하고 Bind 요청을 보낸다.
- kubelet은 Pod 내부가 아니라 각 노드에서 실행되는 에이전트(시스템 서비스)다. API Server에 List/Watch 연결을 하므로 5초마다 반드시 조회하는 방식은 아니다.
- API Server가 etcd에 상태를 저장하며 Watch 이벤트를 노출한다. 조회는 Watch cache를 통해 처리될 수도 있다.
- CRI Runtime은 containerd 또는 CRI-O이며 kubelet은 gRPC로 요청한다. CNI 설정은 일반 Pod의 Sandbox를 생성하는 과정에서 런타임이 호출한다. 이미지가 이미 존재하면 정책에 따라 다운로드를 생략할 수 있다.
- kubectl apply는 객체 생성 시 POST, 기존 객체 변경 시 PATCH 등의 요청을 사용할 수 있다. kubectl get은 별도의 조회 요청이다.
- Running은 Pod의 단계(phase)이고 Ready는 트래픽을 받을 준비 상태다. Running이어도 Ready가 0/1일 수 있다.

#### 인터페이스 구분 (CKA)

| 인터페이스 | 연결 대상 | 역할 |
|---|---|---|
| Kubernetes REST API | kubectl, Scheduler, kubelet, Controller Manager ↔ API Server | 객체 생성·조회·변경·감시 |
| CRI (Container Runtime Interface) | kubelet ↔ containerd/CRI-O | Pod Sandbox 및 컨테이너 실행·상태 조회 |
| CNI (Container Network Interface) | 런타임 ↔ Calico 등 CNI 플러그인 | Pod 네트워크 연결 및 IPAM을 통한 IP 할당 |
| CSI (Container Storage Interface) | Kubernetes 스토리지 구성요소 ↔ CSI 드라이버 | 볼륨 프로비저닝·연결·마운트 등 (필요한 경우) |

**Controller Manager는 어디에 들어갈까?** 이번 실습은 kubectl run으로 직접 Pod 객체를 생성하므로 Deployment를 통한 Pod 생성 과정은 생략된다. Deployment를 생성하면 Deployment Controller가 ReplicaSet을 관리하고 ReplicaSet Controller가 필요한 Pod 객체를 생성한 뒤 동일한 스케줄링 과정을 거친다. Controller Manager는 원하는 상태를 유지하고, Scheduler는 배치 노드를 선택하고, kubelet은 배치된 Pod를 실제로 실행한다. kubeadm 환경에서 Scheduler와 Controller Manager 자체는 kubelet이 실행하는 Static Pod다.

#### 실습 검증: myweb Pod

수업에서 확인한 결과: lab-ns/myweb, nginx:1.31.1-alpine, k8s-node2, Pod IP 10.109.131.9, 1/1 Running.

```bash
kubectl -n lab-ns get pod myweb -o wide
kubectl -n lab-ns get pod myweb -o yaml
kubectl -n lab-ns get pod myweb -o jsonpath='{.spec.nodeName}{"\n"}{.status.podIP}{"\n"}{.status.phase}{"\n"}'
kubectl -n lab-ns describe pod myweb
kubectl -n lab-ns get events --field-selector involvedObject.name=myweb
```

할당된 노드에서 CRI 런타임 상태를 검증하는 추가 명령(실행 예시):

```bash
ssh kevin@k8s-node2
sudo crictl pods
sudo crictl ps
```

기억할 문장: **Scheduler가 위치를 정하고, kubelet이 감시하여 실행을 요청하고, containerd가 컨테이너를 실행하며, API Server가 전체 상태를 중개하고 etcd가 상태를 저장한다.**

참고: [Kubernetes API Concepts](https://kubernetes.io/docs/reference/using-api/api-concepts/) · [Scheduler](https://kubernetes.io/docs/concepts/scheduling-eviction/kube-scheduler/) · [CRI](https://kubernetes.io/docs/concepts/containers/cri/) · [Pod Lifecycle](https://kubernetes.io/docs/concepts/workloads/pods/pod-lifecycle/) · [Admission Controllers](https://kubernetes.io/docs/reference/access-authn-authz/admission-controllers/)

## crictl: CRI 컨테이너 런타임 진단 (CKA)

kubectl은 API Server를 통해 클러스터 전체의 리소스를 조작한다. crictl은 현재 접속한 노드의 CRI 호환 런타임(containerd 등)과 직접 통신해 로컬 sandbox, 컨테이너, 이미지와 로그를 점검한다. ctr은 containerd 전용 저수준 도구다. 실제 myweb 컨테이너가 배치된 node2로 SSH 접속하여 확인할 수 있다.

```bash
ssh kevin@k8s-node2
sudo crictl pods
sudo crictl ps
sudo crictl ps -a
sudo crictl images
sudo crictl info
# 컨테이너 ID 확인 후 logs / inspect
sudo crictl logs CONTAINER_ID
sudo crictl inspect CONTAINER_ID
```

endpoint 경고가 나오면 /etc/crictl.yaml에서 runtime-endpoint 및 image-endpoint를 unix:///run/containerd/containerd.sock으로 정확히 지정한다 (실제 경로 확인). API Server 장애 시 마스터의 sudo crictl ps -a에서 kube-apiserver 컨테이너를 찾아 로그를 확인할 수 있다. runtime이 정상이고 권한/endpoint가 맞다는 전제이며 crictl 실제 실행 결과는 아직 기록되지 않았다. Kubernetes가 관리하는 컨테이너를 crictl로 직접 변경하는 작업은 일반 운영 방식이 아니다.

## 추가 복습 및 검증 체크리스트

- [x] monitoring Namespace 생성 후 Prometheus·Grafana 매니페스트 생성
- [x] Grafana 데이터 소스 등록 및 Import 옵션 화면 확인
- [ ] Prometheus Targets UP, Grafana Save & test 및 실제 대시보드 값 검증
- [x] k9s 소스코드 압축 해제 및 바이너리 부재 확인
- [ ] K9s 바이너리 설치 및 버전 검증
- [x] kubectl api-resources 및 kubectl run 도움말 확인
- [x] lab-ns/myweb Pod 생성, Ready 1/1, node2 배치 확인
- [ ] 정확한 Pod IP curl 접속 성공 및 실제 Calico 라우팅 방식 확인
- [ ] crictl로 node2의 컨테이너 및 마스터 Static Pod 로그 확인

참고 자료: [Kubernetes API Concepts](https://kubernetes.io/docs/reference/using-api/api-concepts/) · [kubectl run](https://kubernetes.io/docs/reference/kubectl/generated/kubectl_run/) · [Scheduler](https://kubernetes.io/docs/concepts/scheduling-eviction/kube-scheduler/) · [Admission Controllers](https://kubernetes.io/docs/reference/access-authn-authz/admission-controllers/) · [crictl](https://kubernetes.io/docs/tasks/debug/debug-cluster/crictl/) · [Calico Overlay](https://docs.tigera.io/calico/latest/networking/configuring/vxlan-ipip) · [Prometheus](https://prometheus.io/docs/introduction/overview/) · [Grafana Import](https://grafana.com/docs/grafana/latest/visualizations/dashboards/build-dashboards/import-dashboards/) · [K9s Commands](https://k9scli.io/topics/commands/).

## 복습 체크리스트

- [x] Namespace의 논리적 분리와 기본 통신 개념 정리
- [x] NetworkPolicy Ingress / Egress 차이와 YAML 예시 정리
- [x] Calico 및 CoreDNS의 실제 화면 상태 확인
- [x] 전체 노드 Ready 확인
- [x] Calico 컨트롤러 0/1 원인 확인 및 Ready 검증
- [x] Dashboard 설치 및 cluster-admin 역할 정의 확인
- [x] admin-user ServiceAccount 및 ClusterRoleBinding 생성
- [ ] admin-user의 실제 roleRef, subjects 및 권한 검증
- [x] Dashboard 클라이언트 인증서 Windows 등록 및 15분 토큰 클립보드 복사
- [ ] Dashboard 접속 및 로그인 검증
- [x] Portainer Local PV/PVC 및 Pod 정상화
- [x] kube-proxy 재시작 및 ClusterIP 응답 복구
- [x] Portainer 초기 설정 Edge Compute 화면 도달
- [ ] Portainer 로컬 환경의 실제 리소스 조회 검증
- [ ] 실제 Pod 간 통신과 Service DNS 검증
- [ ] NetworkPolicy 적용 후 Frontend → DB 차단 / Backend → DB 허용 실제 검증

## 참고 자료

- [Kubernetes Namespace](https://kubernetes.io/docs/concepts/overview/working-with-objects/namespaces/)
- [Kubernetes NetworkPolicy](https://kubernetes.io/docs/concepts/services-networking/network-policies/)
- [Kubernetes NetworkPolicy API](https://kubernetes.io/docs/reference/kubernetes-api/networking/network-policy-v1/)
- [Calico NetworkPolicy](https://docs.tigera.io/calico/latest/network-policy/get-started/kubernetes-policy/kubernetes-network-policy)
