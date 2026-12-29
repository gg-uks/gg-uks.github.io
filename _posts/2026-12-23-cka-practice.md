---
title: "CKA 실습 문제집: DNS 검증 · 노드 복구 · 스케줄링"
date: 2026-12-23 00:00:00 +0900
categories: [CKA]
tags: [cka, kubernetes, deployment, redis, service, endpointslice, coredns, dns, kubelet, troubleshooting]
permalink: /posts/cka-practice/
toc: true
toc_sticky: true
---

[Kubernetes 3일차 실습](/posts/kubernetes-day-3/) · [Kubernetes 학습 기록](/study/kubernetes/)

> CKA(Certified Kubernetes Administrator) 대비 실습 문제집. 일차별 강의 노트와 별도로 문제 조건, 풀이, 검증, 오답을 기록한다. 실제 시험 문항의 원문이 아니라 2026년 12월 23~29일 수업 실습을 바탕으로 구성한 연습 문제다.

## 문제 목록

| 번호 | 문제 | 학습 범위 | 검증 상태 |
| --- | --- | --- | --- |
| 01 | Redis Deployment · ClusterIP Service · CoreDNS | Services & Networking | 리소스 확인 및 Pod·Service IP 역방향 DNS 조회 성공 |
| 02 | NotReady Worker 노드 복구 | Troubleshooting | 복구 절차 정리, 실제 전후 상태 미확인 |
| 03 | [etcd 상태 확인 · Backup & Restore](/posts/kubernetes-day-4/) | Cluster Architecture, Installation & Configuration | 4일차 실습 기록 참조 |
| 04 | Node Label · nodeSelector | Workloads & Scheduling | k8s-node2 배치 및 Running 확인 |

---

## CKA 문제 01. Redis Service DNS 검증

### 문제 조건

lab-ns Namespace에서 Redis Deployment를 생성하고 Service를 노출한 뒤 DNS 이름 해석을 검증한다.

- Deployment 이름: redis-dns
- 컨테이너 이미지: redis
- Replica: 1
- Service 이름: redis-dns-svc
- Service 유형: ClusterIP
- Service port / targetPort: 6379 / 6379
- 테스트용 이미지: busybox
- Deployment, Pod, Service 상태와 주소를 먼저 확인하고 Pod IP 및 Service ClusterIP를 각각 역방향 DNS 조회한다.
- 두 조회 결과를 시험 지정 경로의 텍스트 파일에 각각 저장한다.

### 정답 풀이

#### 1. Namespace 및 Deployment 확인

```bash
kubectl get namespace lab-ns
# Namespace가 없는 실습 환경에서만: kubectl create namespace lab-ns
kubectl -n lab-ns create deployment redis-dns --image=redis --replicas=1
```

실행 결과: deployment.apps/redis-dns created. 기존에 default에 생성된 redis-dns Deployment를 삭제하고 lab-ns에 다시 생성한 기록이 있었다. 동일 이름이어도 Namespace가 다르면 다른 객체이므로 삭제 전 Namespace를 확인한다.

#### 2. Deployment를 Service로 노출

```bash
kubectl -n lab-ns expose deployment redis-dns \
  --name=redis-dns-svc --port=6379 --target-port=6379
```

실행 결과: service/redis-dns-svc exposed. type을 생략하면 기본 ClusterIP가 생성된다.

#### 3. 핵심 리소스 조회 (실제 결과)

```bash
kubectl -n lab-ns get deploy,po,svc -o wide | grep redis
```

```txt
deployment.apps/redis-dns               1/1   1   1   2m13s   redis   redis   app=redis-dns
pod/redis-dns-7f8bbd9f9c-6s9kh        1/1   Running   0   2m13s   10.111.218.77   k8s-node3   <none>   <none>
service/redis-dns-svc                   ClusterIP   20.96.127.7   <none>   6379/TCP   34s   app=redis-dns
```

| 리소스 | 확인할 항목 | 실습 결과 |
| --- | --- | --- |
| Deployment | READY, UP-TO-DATE, AVAILABLE | 1/1, 1, 1 |
| Pod | STATUS, IP, NODE | Running, 10.111.218.77, k8s-node3 |
| Service | TYPE, CLUSTER-IP, PORT, SELECTOR | ClusterIP, 20.96.127.7, 6379/TCP, app=redis-dns |

이 조회가 핵심이다. Deployment가 Pod를 유지하고, Service의 selector가 app=redis-dns인 Pod를 선택하는 구조를 한눈에 파악할 수 있다. 다만 실제 백엔드 연결은 EndpointSlice로 확인해야 한다.

```bash
kubectl -n lab-ns get endpointslice \
  -l kubernetes.io/service-name=redis-dns-svc -o wide
```

위 명령의 실제 출력은 아직 미확인이다. 예상 주소는 10.111.218.77:6379이며, Pod 재생성 시 현재 IP를 다시 조회한다.

#### 4. Pod IP 및 Service IP 역방향 DNS 검증 (실제 성공)

```bash
kubectl run dns-verify --image=busybox --restart=Never --rm -it \
  -- nslookup 10.111.218.77
```

실제 조회 결과 (핵심 부분):

```txt
Server:         20.96.0.10
Address:        20.96.0.10:53

77.218.111.10.in-addr.arpa      name = 10-111-218-77.redis-dns-svc.lab-ns.svc.cluster.local

pod "dns-verify" deleted from default namespace
```

| 결과 | 의미 |
| --- | --- |
| 20.96.0.10:53 | kube-dns Service (CoreDNS 접속점) |
| 10.111.218.77 | 조회 대상 Redis Pod IP |
| `77.218.111.10.in-addr.arpa` | IPv4 역방향 DNS 질의용 이름 |
| 10-111-218-77.redis-dns-svc.lab-ns.svc.cluster.local | 실제 응답으로 반환된 서비스 범위의 Pod DNS 이름 |
| default Namespace | 테스트 Pod는 Namespace를 명시하지 않아 default에 생성됨 |
| --rm | 테스트 종료 시 임시 Pod 삭제 |

위 결과는 Pod IP → DNS 이름(PTR) 조회 성공을 보여 준다.

이제 3번의 핵심 리소스 조회에서 확인한 Service ClusterIP(20.96.127.7)도 동일한 방식으로 검증한다.

```bash
kubectl run dns-verify --image=busybox --restart=Never --rm -it \
  -- nslookup 20.96.127.7
```

실제 조회 결과 (핵심 부분):

```text
Server:         20.96.0.10
Address:        20.96.0.10:53

7.127.96.20.in-addr.arpa        name = redis-dns-svc.lab-ns.svc.cluster.local

pod "dns-verify" deleted from default namespace
```

| 조회 대상 (실제 IP) | CoreDNS가 반환한 PTR 이름 | 검증 |
| --- | --- | --- |
| Pod IP: 10.111.218.77 | 10-111-218-77.redis-dns-svc.lab-ns.svc.cluster.local | 성공 |
| Service IP: 20.96.127.7 | redis-dns-svc.lab-ns.svc.cluster.local | 성공 |

**핵심 시험 풀이 순서:** kubectl get deploy,po,svc -o wide로 Pod IP와 Service IP를 먼저 확인한 후, BusyBox의 nslookup으로 두 IP를 각각 역방향 조회한다. 실습마다 주소가 달라질 수 있으므로 이전 IP를 그대로 암기하지 않는다.

```bash
kubectl -n lab-ns get deploy,po,svc -o wide | grep redis
kubectl run dns-verify --image=busybox --restart=Never --rm -it -- nslookup 10.111.218.77
kubectl run dns-verify --image=busybox --restart=Never --rm -it -- nslookup 20.96.127.7
```

실제 오류 및 경고:

- 최초 실행에서 busybox를 buxybox로 잘못 입력하여 `error: timed out waiting for the condition`이 발생했다. 이미지 이름 수정 후 정상 조회했다. 당시 이미지 pull 이벤트는 제공되지 않았으므로 타임아웃의 세부 원인은 추정으로 둔다.
- Service IP 조회 시 `couldn't attach to pod/dns-verify, falling back to streaming logs` 경고가 표시됐다. 짧게 실행되는 nslookup 컨테이너가 attach 전에 종료되었을 가능성이 있으며, 로그에 올바른 PTR 응답이 출력되고 테스트 Pod도 삭제되었으므로 DNS 검증 자체는 성공이다.

두 결과 모두 IP → 이름인 역방향 DNS 검증이다. 이름 → IP 정방향 검증, 실제 Redis TCP 연결은 별도의 추가 실습이다.

### CKA 필수 제출 연습: 두 역방향 DNS 조회 결과를 텍스트 파일로 저장

Pod IP와 Service IP를 조회한 뒤 시험에서 지정한 각각의 경로에 nslookup 결과를 리다이렉션으로 저장한다. 아래 파일명은 실습용 예시이며, 시험 지시의 경로를 우선한다.

```bash
# Pod IP 조회 결과
kubectl run dns-verify --image=busybox --restart=Never --rm -i \
  -- nslookup 10.111.218.77 > redis-pod-dns.txt

# Service ClusterIP 조회 결과
kubectl run dns-verify --image=busybox --restart=Never --rm -i \
  -- nslookup 20.96.127.7 > redis-service-dns.txt

# 두 파일 확인
cat redis-pod-dns.txt
cat redis-service-dns.txt
```

| 제출 파일 (예시) | 예상 핵심 결과 |
| --- | --- |
| redis-pod-dns.txt | 77.218.111.10.in-addr.arpa → 10-111-218-77.redis-dns-svc.lab-ns.svc.cluster.local |
| redis-service-dns.txt | 7.127.96.20.in-addr.arpa → redis-dns-svc.lab-ns.svc.cluster.local |

> 표준 출력 리다이렉션(>)은 파일을 생성하거나 덮어쓰고, >>는 기존 파일에 내용을 추가한다. 파일이 마스터의 현재 디렉터리에 생성되므로 지정된 경로가 있으면 그 경로를 사용한다. 파일 저장 시에는 -t 없이 -i로 실행한다. 두 역방향 조회 자체는 실제 성공했지만, 파일 생성 및 내용 확인 출력은 아직 제공되지 않았다.

#### 5. 정방향 DNS 검증 (추가 연습)

```bash
kubectl run dns-verify --image=busybox:1.36 --restart=Never --rm -it \
  -- nslookup redis-dns-svc.lab-ns.svc.cluster.local
```

예상 반환값: 20.96.127.7 (Service ClusterIP). 실제 Service IP가 바뀌지 않았는지 조회한다.

Pod의 서비스 범위 DNS 이름을 직접 검증할 때는 앞서 반환된 이름을 조회한다.

```bash
kubectl run dns-verify --image=busybox:1.36 --restart=Never --rm -it \
  -- nslookup 10-111-218-77.redis-dns-svc.lab-ns.svc.cluster.local
```

예상 반환값: 10.111.218.77. 이 레코드는 현재 CoreDNS 설정과 Service의 백엔드 정보에 의존한다.

시험에서 조회 결과를 파일에 저장하라고 요구하는 경우, 문제에 지정된 절대 경로를 사용한다. 예시:

```bash
kubectl run dns-verify --image=busybox:1.36 --restart=Never --rm -i \
  -- nslookup redis-dns-svc.lab-ns.svc.cluster.local > redis-service-forward.txt
cat redis-service-forward.txt
```

#### 6. 실제 Redis 접속 검증 (추가 연습)

```bash
kubectl -n lab-ns run redis-client --image=redis --restart=Never --rm -i \
  -- redis-cli -h redis-dns-svc -p 6379 ping
```

인증이 별도로 필요하지 않은 기본 실습 Redis의 예상 응답은 PONG이다. 이는 DNS 조회만 하는 것과 달리 Redis 연결을 실제 검증한다. 추가 연습 명령은 아직 실행 결과가 없다.

### 동작 구조

```txt
Deployment redis-dns
        │ 관리
        ▼
    ReplicaSet
        │ 유지
        ▼
Redis Pod: 10.111.218.77:6379 (k8s-node3)
        ▲
        │ EndpointSlice가 백엔드 주소 동기화
        │ kube-proxy가 서비스 전달 규칙 설정
        │
Service redis-dns-svc: 20.96.127.7:6379
        ▲
        │ DNS 질의 응답으로 Service IP 획득 후 실제 연결
        │
Client Pod
        └── DNS 조회 → kube-dns 20.96.0.10:53 → CoreDNS
```

Label/Selector는 백엔드 선택 기준이고, CoreDNS는 DNS 이름 해석을 담당한다. 실제 통신은 IP와 포트로 이루어진다.

### 오답 및 주의 사항

| 실패 명령 또는 혼동 | 정답 |
| --- | --- |
| kubectl create deployment redis-dns --name=redis-dns-svc ... | Service 생성은 kubectl expose deployment |
| --image=buxybox | --image=busybox (이미지 오타) |
| Namespace 생략 | 동일 Namespace라면 짧은 Service 이름, 다른 경우 Namespace 또는 FQDN 사용 |
| nslookup에 Pod IP 입력 | 역방향(PTR) 조회. Service 이름 조회는 정방향 |
| DNS 성공 = Redis 연결 성공 | redis-cli ping 등으로 실제 포트 및 애플리케이션 응답 검증 |
| Pod IP 고정 암기 | 현재 Pod IP를 kubectl로 다시 조회 |

### 검증 체크리스트

- [x] lab-ns에 Redis Deployment 생성, 1/1 확인
- [x] ClusterIP Service 생성, 6379/TCP 및 selector 확인
- [x] Pod IP·배치 노드 확인
- [x] BusyBox를 이용한 Pod IP 역방향 조회 및 테스트 Pod 자동 삭제 확인
- [x] BusyBox를 이용한 Service ClusterIP 역방향 조회 및 FQDN 확인
- [ ] 두 역방향 조회 결과를 각각 텍스트 파일로 리다이렉션하고 내용 확인
- [ ] EndpointSlice에서 실제 Service 백엔드 확인
- [ ] Service DNS 정방향 조회 및 Redis PONG 응답 확인

---

## CKA 문제 02. NotReady Worker 노드를 Ready 상태로 복구

### 문제 조건

클러스터의 k8s-node3 Worker가 NotReady 상태일 때 원인을 찾아 정상적인 Ready 상태로 복구한다. 아래는 kubelet이 중지되었거나 비정상 동작하는 경우를 포함한 장애 대응 연습 절차다. 실제로 문제 노드가 NotReady에서 Ready로 전환된 출력은 아직 별도 제공되지 않았다.

### 정답 풀이

#### 1. Control Plane에서 장애 노드 찾기

```bash
kubectl get nodes -o wide
kubectl describe node k8s-node3
```

describe 출력의 Conditions, Reason, Message, Events를 집중적으로 확인한다.

| 상태 | 의미 |
| --- | --- |
| Ready=True | 노드 정상 상태 |
| Ready=False | kubelet이 노드의 비정상 상태를 보고함 |
| Ready=Unknown | 노드에서 상태 보고를 일정 시간 받지 못함 |
| DiskPressure / MemoryPressure / PIDPressure | 디스크, 메모리 또는 프로세스 자원 부족 점검 |
| NetworkUnavailable | 네트워크 구성 장애 점검 |

#### 2. 해당 Worker에 접속하여 kubelet 확인

```bash
ssh kevin@192.168.56.103
sudo systemctl status kubelet --no-pager
sudo journalctl -u kubelet -n 100 --no-pager
```

장애 노드의 실제 IP는 첫 조회 결과에 맞춰 사용한다.

#### 3. kubelet 서비스 복구 (kubelet 장애인 경우)

```bash
sudo systemctl restart kubelet
sudo systemctl status kubelet --no-pager
```

kubelet이 부팅 시 자동 실행되지 않도록 비활성화된 것이 원인이라면 상태 확인 후 enable도 수행한다.

```bash
sudo systemctl is-enabled kubelet
# 필요할 때만
sudo systemctl enable --now kubelet
```

#### 4. Control Plane에서 최종 Ready 확인

```bash
kubectl get nodes -o wide
kubectl get nodes -w
```

대기 조건을 명확히 지정하는 방법:

```bash
kubectl wait --for=condition=Ready node/k8s-node3 --timeout=120s
kubectl get pods -A -o wide --field-selector spec.nodeName=k8s-node3
```

정상 복구 기준은 노드 STATUS=Ready 및 Ready Condition=True, 해당 노드의 필요한 시스템 Pod와 워크로드 정상 동작이다. wait가 실패하면 로그와 Conditions로 돌아가 원인을 추가 진단한다.

### kubelet 재시작이 필요한 이유

```txt
Worker의 kubelet
      │ Node 상태 및 Lease 갱신
      ▼
API Server → Node 상태 관리
      │
      ▼
kubectl get nodes → Ready / NotReady
```

kubelet은 노드 상태를 보고하고 Pod를 실행·관리한다. kubelet이 멈추거나 API Server에 접근할 수 없으면 상태 보고가 끊겨 NotReady로 표시될 수 있다. 해당 Worker의 kubelet을 정상적으로 실행하면 상태 보고가 재개되지만, 다른 문제가 있을 경우 재시작만으로 해결되지 않는다.

### 재시작 후에도 NotReady라면

| 확인할 대상 | 확인 명령 |
| --- | --- |
| kubelet 상세 로그 | sudo journalctl -u kubelet -n 100 --no-pager |
| containerd | sudo systemctl status containerd |
| IP 및 라우팅 | ip -br addr / ip route |
| 디스크 / 메모리 | df -h / free -h |
| 시간 동기화 | timedatectl |
| Calico 및 시스템 Pod | kubectl get pods -n kube-system -o wide |
| Node Conditions | kubectl describe node k8s-node3 |

kubeadm reset은 기존 노드의 클러스터 구성을 초기화하므로 단순 NotReady 복구에 함부로 사용하지 않는다. Control Plane의 kube-controller-manager를 무조건 재시작하지 않는다. SchedulingDisabled는 cordon 상태로 NotReady와 별개이며, 스케줄링을 재개할 의도가 있을 때만 kubectl uncordon NODE를 사용한다.

### 시험 직전 핵심 암기

```bash
# 마스터: 장애 노드 파악 및 진단
kubectl get nodes -o wide
kubectl describe node k8s-node3

# 장애 Worker: kubelet 상태 확인 후 필요한 경우 재시작
sudo systemctl status kubelet
sudo systemctl restart kubelet

# 마스터: 복구 결과 검증
kubectl get nodes -o wide
```

### 검증 체크리스트

- [ ] NotReady 노드 및 원인 확인
- [ ] 해당 Worker에서 kubelet 로그 및 상태 확인
- [ ] kubelet 장애일 때 해당 서비스 재시작
- [ ] Ready 상태 전환 및 시스템 Pod 정상 동작 확인

---

## CKA 문제 04. Node Label을 이용한 Pod 스케줄링

### 문제 조건

2026-12-29 수업에서 진행한 CKA 대비 실습을 문제 형식으로 재구성한다. 실제 시험 원문은 아니다.

- 대상 노드: `k8s-node2`
- Node Label: `disktype=ssd`
- Namespace: `lab-ns`
- Pod 이름: `ssd-pod`
- Pod에 `nodeSelector`를 설정하여 해당 Label을 가진 노드로 스케줄링하고, Running 및 배치 노드를 확인한다.
- 원본 ssd-pod.yaml의 컨테이너 이미지와 전체 내용은 제공되지 않았다. 아래 YAML은 앞선 실습 이미지로 재현한 예제이며, 시험에서는 지정된 이미지를 사용한다.

### 정답 풀이

#### 1. Node에 Label 등록

```bash
kubectl label nodes k8s-node2 disktype=ssd
kubectl get nodes k8s-node2 --show-labels
```

실제 결과 요약:

```text
node/k8s-node2 labeled
NAME        STATUS   LABELS
k8s-node2   Ready    ...,disktype=ssd,kubernetes.io/hostname=k8s-node2,...
```

Label은 Node에 사용자가 지정하는 메타데이터이다. 이 명령만으로 실제 디스크 종류를 검사하거나 SSD로 변경하는 것은 아니다.

#### 2. Pod YAML 작성

```bash
vi ssd-pod.yaml
```

재현용 YAML (이미지는 예시):

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: ssd-pod
  namespace: lab-ns
spec:
  nodeSelector:
    disktype: ssd
  containers:
    - name: ssd-pod
      image: dbgurum/k8s-lab:initial
```

`spec.nodeSelector`는 Node의 Label에 대한 필수 일치 조건이다. Pod의 metadata.labels에 Label을 넣는 것으로는 노드 배치가 제한되지 않는다.

#### 3. Pod 생성

```bash
kubectl apply -f ssd-pod.yaml
```

실제 결과: `pod/ssd-pod created`

#### 4. 실제 실행 및 배치 검증

```bash
kubectl -n lab-ns get pod -o wide | grep ssd
```

실제 실습 결과 (핵심 열):

| NAME | READY | STATUS | RESTARTS | NODE |
| --- | --- | --- | --- | --- |
| ssd-pod | 1/1 | Running | 0 | k8s-node2 |

노드 Label 등록 성공, Pod 생성 성공, 지정 노드에서 Running 및 Ready 1/1 확인까지 기록되었다.

추가 확인 명령 (아직 실행 로그 없음):

```bash
kubectl get nodes -l disktype=ssd
kubectl -n lab-ns get pod ssd-pod -o wide
kubectl -n lab-ns describe pod ssd-pod
kubectl -n lab-ns get pod ssd-pod -o jsonpath='{.spec.nodeName}{"\n"}'
```

### 추가 실습 — GPU Pod 배치 및 Node Label 등록·조회·수정·삭제

#### 1. GPU Pod 별도 생성 및 배치 성공

ssd-pod.yaml을 복사한 gpu-pod.yaml에서 기존 `metadata.name: ssd-pod`를 그대로 사용한 상태로 nodeSelector를 `disktype: ssd`에서 `gpu: "true"`로 바꾸자 기존 Pod의 불변 필드 변경 오류가 발생했다.

```text
The Pod "ssd-pod" is invalid: spec: Forbidden:
pod updates may not change fields other than ...
- "disktype": "ssd"
+ "gpu": "true"
```

기존 SSD Pod의 이름은 그대로 두고 새로운 Pod 이름을 `gpu-pod`로 변경하여 생성한다. 아래는 핵심 YAML 필드의 예시이다. 원본 전체 YAML과 이미지 정보는 미제공이다.

```yaml
metadata:
  name: gpu-pod
  namespace: lab-ns
spec:
  nodeSelector:
    gpu: "true"
  # containers는 문제에서 지정된 이미지로 작성
```

YAML에서 Label 값인 true는 불리언이 아닌 문자열이므로 따옴표를 지정한다.

```bash
vi gpu-pod.yaml
kubectl apply -f gpu-pod.yaml
kubectl -n lab-ns get po -o wide | grep gpu
```

실제 결과:

```text
pod/gpu-pod created
NAME      READY   STATUS    RESTARTS   NODE
gpu-pod   1/1     Running   0          k8s-node3
```

GPU Pod는 Node 3에서 정상 실행되었다. 실제 노드의 gpu Label 등록 명령과 최종 Pod YAML은 제공되지 않았으며, `gpu=true`는 배치용 Label이지 GPU 하드웨어 검색 또는 GPU 리소스 할당 자체는 아니다.

#### 2. Label 생성 및 조회 (Create / Read)

```bash
# 앞선 실습에서 생성한 Label
kubectl label nodes k8s-node2 disktype=ssd

# 특정 노드의 전체 Label 조회
kubectl get nodes k8s-node2 --show-labels

# 모든 노드의 전체 Label 조회
kubectl get nodes --show-labels
```

Label은 Node 객체의 `metadata.labels`에 저장되는 키-값 메타데이터로, Pod의 불변 nodeSelector와 달리 수정 및 제거가 가능하다.

다음 조회는 추가 복습용이다:

```bash
# Label 값이 일치하는 노드만 조회
kubectl get nodes -l disktype=ssd

# 해당 Label 키를 가진 노드만 조회
kubectl get nodes -l disktype

# 원하는 Label을 각각 열로 표시
kubectl get nodes -L disktype,gpu

# YAML로 전체 노드 정보 확인
kubectl get node k8s-node2 -o yaml

# 특정 노드의 Label 맵 조회
kubectl get node k8s-node2 -o jsonpath='{.metadata.labels}{"\n"}'
```

`--show-labels`는 모든 Label 표시, 소문자 `-l`은 Label 조건에 맞는 리소스 필터링, 대문자 `-L`은 지정한 Label을 열에 표시한다.

#### 3. 기존 Label 값 수정 (Update)

실제 처음에는 오타가 있는 다른 키를 추가했다.

```bash
kubectl label nodes k8s-node2 disstype=ssd2
```

실제 결과: `node/k8s-node2 labeled`. Kubernetes는 `disstype`과 `disktype`을 다른 Label 키로 구분한다. 따라서 오타 키가 추가되었고 기존 disktype 값은 변경되지 않았다.

다음으로 기존 키의 값을 업데이트하려 하자 오류가 발생했다.

```bash
kubectl label nodes k8s-node2 disktype=ssd2
```

```text
error: 'disktype' already has a value (ssd), and --overwrite is false
```

기존 Label의 값을 변경하려면 --overwrite를 지정한다.

```bash
kubectl label nodes k8s-node2 disktype=ssd2 --overwrite
```

실제 결과: `node/k8s-node2 labeled`. 기존 disktype=ssd는 disktype=ssd2로 수정되었다.

#### 4. Label 제거 (Delete)

Label 키 뒤에 하이픈(-)을 붙이고 값은 지정하지 않는다.

```bash
kubectl label nodes k8s-node2 disktype-
kubectl get nodes k8s-node2 --show-labels
```

실제 결과: disktype은 삭제되었고 오타 Label인 disstype=ssd2는 남아 있었다.

```bash
kubectl label nodes k8s-node2 disstype-
kubectl get nodes k8s-node2 --show-labels
```

실제 결과: disstype도 삭제되어 두 사용자 정의 Label이 모두 제거되었다. 기본 arch, os, hostname Label은 유지되었다.

| 실행 단계 | disktype | disstype |
| --- | --- | --- |
| 기존 SSD 실습 | ssd | 없음 |
| 오타 키 추가 | ssd | ssd2 |
| --overwrite 적용 | ssd2 | ssd2 |
| disktype- | 없음 | ssd2 |
| disstype- | 없음 | 없음 |

#### 5. Label 관리 명령어 요약 — CKA 암기

| 작업 | 명령 |
| --- | --- |
| 등록 | `kubectl label nodes k8s-node2 disktype=ssd` |
| 전체 조회 | `kubectl get nodes --show-labels` |
| 특정 노드 조회 | `kubectl get nodes k8s-node2 --show-labels` |
| Label 값으로 필터링 | `kubectl get nodes -l disktype=ssd` |
| Label 열로 조회 | `kubectl get nodes -L disktype,gpu` |
| 수정 | `kubectl label nodes k8s-node2 disktype=ssd2 --overwrite` |
| 삭제 | `kubectl label nodes k8s-node2 disktype-` |

스케줄링 이후 Node Label을 수정하거나 제거해도 일반적인 nodeSelector 기반의 이미 바인딩된 Pod가 자동으로 다른 노드로 이동하거나 퇴거하지는 않는다. 새로 생성되거나 다시 스케줄링되는 Pod에는 현재 Label 조건이 적용된다. SSD Pod의 Label 제거 후 상태는 별도로 조회하지 않았으므로 그 실제 상태는 미확인이다.

참고: [kubectl label](https://kubernetes.io/docs/reference/kubectl/generated/kubectl_label/) · [Labels and Selectors](https://kubernetes.io/docs/concepts/overview/working-with-objects/labels/)

### Scheduler 동작 구조

```text
Node Label          Pod nodeSelector
disktype=ssd  ───  disktype: ssd
           │
           ▼
Scheduler Filtering → 일치하는 Node만 후보로 유지
           │
           ▼
Scoring / Binding → k8s-node2
           │
           ▼
kubelet → ssd-pod (Running, 1/1)
```

다른 노드에도 같은 Label이 있으면 그 노드도 후보가 될 수 있으며, 리소스·Taint 등 다른 조건도 만족해야 한다. 특정 노드 하나에 직접 고정하는 `nodeName`과 달리 `nodeSelector`는 Scheduler를 거친다.

### 검증 체크리스트

- [x] 대상 Node에 disktype=ssd Label 추가
- [x] Node Label 등록 결과 조회
- [x] lab-ns에 ssd-pod 생성
- [x] k8s-node2에서 Running, Ready 1/1 확인
- [ ] 원본 YAML 또는 describe로 nodeSelector 내용 추가 확인

참고: [Assign Pods to Nodes](https://kubernetes.io/docs/tasks/configure-pod-container/assign-pods-nodes/) · [Assigning Pods to Nodes](https://kubernetes.io/docs/concepts/scheduling-eviction/assign-pod-node/)

[관련 Kubernetes 6일차 학습 기록](/posts/kubernetes-day-6/)

---

## 공식 참고 자료

- [CKA 공식 시험 영역 (Linux Foundation)](https://training.linuxfoundation.org/training/certified-kubernetes-administrator-cka/)
- [Kubernetes DNS for Services and Pods](https://kubernetes.io/docs/concepts/services-networking/dns-pod-service/)
- [DNS 장애 진단](https://kubernetes.io/docs/tasks/administer-cluster/dns-debugging-resolution/)
- [Kubernetes Node Status](https://kubernetes.io/docs/reference/node/node-status/)
