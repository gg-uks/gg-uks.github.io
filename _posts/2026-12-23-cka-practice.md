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
| 05 | NoSchedule Taint · nodeSelector / nodeName | Workloads & Scheduling | Taint 제거 후 두 Pod Running 확인 |
| 06 | NodeSelector · Equal Toleration | Workloads & Scheduling | k8s-node1에서 sch-test4 Running 확인 |
| 07 | Static Pod 생성 · 삭제 | Workloads & Scheduling | k8s-node3에서 Running 및 파일 제거 후 조회되지 않음 확인 |
| 08 | Deployment · ClusterIP · DNS · HTTP | Workloads & Scheduling / Services & Networking | Pod 3/3, Service 생성, PTR 조회 및 HTTP 응답 확인 |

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

## CKA 문제 05. NoSchedule Taint와 노드 배치 비교

### 문제 조건

2026-12-29 실습을 CKA 대비 연습 문제로 재구성한다. 실제 시험 문항 원문은 아니다.

- Worker 노드 k8s-node1에 `NoSchedule` Taint를 추가한다.
- 동일 노드를 대상으로 `nodeSelector`를 사용하는 Pod와 `nodeName`을 사용하는 Pod의 차이를 확인한다.
- Taint를 제거한 후 Pending Pod가 Running으로 바뀌는지 확인한다.

### 1. Taint 등록 및 조회 (실제 실습)

```bash
kubectl taint node k8s-node1 kubernetes.io/k8s-node1:NoSchedule
kubectl describe nodes | grep -i taint
```

실제 출력:

```text
node/k8s-node1 tainted
Taints: node-role.kubernetes.io/control-plane:NoSchedule
Taints: kubernetes.io/k8s-node1:NoSchedule
Taints: <none>
Taints: <none>
Taints: <none>
```

이 Taint는 값이 없는 key:effect 형태이다. key=value:effect 형태도 지원한다. 실습에서 사용한 키는 그대로 기록하되, 운영자가 새로 정의하는 사용자 지정 Taint에는 Kubernetes 예약 접두사 대신 조직 소유 도메인이나 일반 키를 권장한다.

#### Taint를 조회하는 올바른 방법

`kubectl get nodes | grep taint`는 일반 Node 목록에 Taints 열이 없으므로 출력되지 않았다. Taint가 없다는 의미는 아니다.

```bash
# 단일 노드 상세 확인
kubectl describe node k8s-node1 | grep -i '^Taints:'

# 전체 노드의 이름과 Taint를 한눈에 확인 (추가 복습용)
kubectl get nodes -o custom-columns='NAME:.metadata.name,TAINTS:.spec.taints'

# 특정 노드 Taint만 조회 (추가 복습용)
kubectl get node k8s-node1 -o jsonpath='{.spec.taints}{"\n"}'
```

### 2. 두 Pod 비교 — nodeSelector vs nodeName

수업에서 taint-pod.yaml에 두 Pod를 작성했다. 원본 전체 YAML과 이미지 정보는 제공되지 않았으므로 아래는 앞선 실습 이미지로 재구성한 복습용 예제이다. 기존 실습 Namespace인 lab-ns를 명시했으며 현재 컨텍스트가 다른 경우 시험 지정 Namespace를 사용한다.

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: taint-ns-pod
  namespace: lab-ns
spec:
  nodeSelector:
    kubernetes.io/hostname: k8s-node1
  containers:
    - name: app
      image: dbgurum/k8s-lab:initial
---
apiVersion: v1
kind: Pod
metadata:
  name: taint-nn-pod
  namespace: lab-ns
spec:
  nodeName: k8s-node1
  containers:
    - name: app
      image: dbgurum/k8s-lab:initial
```

#### 오류 해결 — YAML 필드 이름은 대소문자를 구분

실제 최초 apply 결과:

```text
pod/taint-ns-pod created
Error from server (BadRequest): error when creating "taint-pod.yaml":
Pod in version "v1" cannot be handled as a Pod:
strict decoding error: unknown field "spec.nodename"
```

`spec.nodename`은 잘못된 필드이고 `spec.nodeName`이 올바른 필드이다. 여러 리소스를 한 파일에 정의하면 일부 리소스만 먼저 생성되고 나머지에서 오류가 발생할 수 있다. 위 로그에서도 첫 Pod는 생성되었다.

```bash
vi taint-pod.yaml
kubectl apply -f taint-pod.yaml
```

실제 수정 후 결과:

```text
pod/taint-ns-pod unchanged
pod/taint-nn-pod created
```

### 3. Taint가 적용된 상태의 결과

```bash
kubectl get pods | grep taint
```

실제 결과 (AGE 생략):

| Pod | READY | STATUS | RESTARTS |
| --- | --- | --- | --- |
| taint-nn-pod | 1/1 | Running | 0 |
| taint-ns-pod | 0/1 | Pending | 0 |

nodeSelector는 Scheduler의 Filtering을 거친다. 해당 노드를 선택하도록 설정했더라도 일치하는 Toleration이 없으면 NoSchedule Taint가 적용된 노드는 후보에서 제외된다. 반면 nodeName을 명시하면 기본 Scheduler를 거치지 않고 해당 노드로 직접 할당되므로 NoSchedule만 놓고 보면 배치 제한을 우회한다.

```text
taint-ns-pod (nodeSelector)
    → Scheduler → NoSchedule Taint 확인 → 배치 불가 / Pending

taint-nn-pod (nodeName)
    → Node 직접 지정 → Scheduler 선택 과정 생략
    → kubelet / CRI → Running
```

실제 로그는 두 Pod의 상태를 확인한 것이다. NODE 열, Pod 이벤트 및 YAML 전체를 별도 제공받지 않았으므로 제시한 배치 흐름은 실습 조건에 따른 설명으로 구분한다.

### 4. Taint 제거 및 Pending → Running (실제 성공)

```bash
kubectl taint node k8s-node1 kubernetes.io/k8s-node1:NoSchedule-
kubectl get pods | grep taint
```

실제 결과:

```text
node/k8s-node1 untainted
taint-nn-pod   1/1   Running   0
taint-ns-pod   1/1   Running   0
```

| 구분 | Taint 제거 전 | Taint 제거 후 |
| --- | --- | --- |
| nodeName Pod | Running | Running |
| nodeSelector Pod | Pending | Running |

Taint가 제거되면 Scheduler가 대기 중인 Pod를 재평가하여 다른 조건이 충족될 때 실제 배치를 진행할 수 있다.

### 5. Taint의 세 가지 Effect

| Effect | 새로운 일반 Pod | 이미 실행 중인 Pod |
| --- | --- | --- |
| NoSchedule | 매칭 Toleration 없으면 Scheduler 배치 불가 | 기존 Pod 유지 |
| PreferNoSchedule | 매칭 Toleration 없으면 가능하면 배치 회피 | 기존 Pod 유지 |
| NoExecute | 매칭 Toleration 없으면 배치되지 않으며 실행 중 Pod도 퇴거 | 퇴거 또는 tolerationSeconds에 따른 유예 |

nodeName으로 직접 지정해도 NoExecute Taint에 대한 허용 조건이 없으면 퇴거될 수 있고, 자원·런타임 등 다른 조건의 제한도 남는다. 따라서 일반 운영에서는 Scheduler와 Toleration을 통해 배치하는 것이 권장된다.

### 6. Toleration을 이용한 배치 허용 — 추가 복습 (미실행)

Taint를 제거하지 않고 해당 Pod만 NoSchedule 조건을 허용하는 방법이다. 값이 없는 실습 Taint에 대해서는 Exists로 키와 효과를 매칭한다.

```yaml
spec:
  nodeSelector:
    kubernetes.io/hostname: k8s-node1
  tolerations:
    - key: kubernetes.io/k8s-node1
      operator: Exists
      effect: NoSchedule
  containers:
    - name: app
      image: dbgurum/k8s-lab:initial
```

Toleration은 해당 노드를 반드시 선택하게 하는 조건이 아니라 Taint에 의한 제한을 허용하는 조건이다. 노드 선택은 별도로 nodeSelector 또는 Affinity를 사용한다. 현재 실습에서 Taint는 이미 제거했으므로 위 예제는 추가 복습이며 실행 결과가 없다.

### 검증 체크리스트

- [x] k8s-node1에 NoSchedule Taint 추가 및 전체 조회
- [x] 잘못된 nodename을 nodeName으로 수정해 Pod 생성
- [x] 두 Pod의 Running과 Pending 상태 비교
- [x] 대상 Taint 제거
- [x] 두 Pod 모두 Running 확인
- [ ] kubectl get pod -o wide 및 describe로 실제 배치 노드·이벤트 추가 확인
- [ ] Toleration을 이용한 배치 및 다른 Effect 비교 (추가 실습)

참고: [Taints and Tolerations](https://kubernetes.io/docs/concepts/scheduling-eviction/taint-and-toleration/) · [Assigning Pods to Nodes](https://kubernetes.io/docs/concepts/scheduling-eviction/assign-pod-node/) · [kubectl taint](https://kubernetes.io/docs/reference/kubectl/generated/kubectl_taint/)

[관련 Kubernetes 6일차 학습 기록](/posts/kubernetes-day-6/)

---

## CKA 문제 06. NodeSelector와 Equal Toleration을 이용한 배치

### 문제 조건

2026-12-29 실제 수업 실습을 CKA 대비 문제로 재구성한다. 실제 시험 문항 원문은 아니다.

- k8s-node1에 `cputype=gpu` Label이 있는지 확인한다.
- Taint `cputype=gpu:NoSchedule`을 설정한다.
- lab-ns Namespace에 sch-test4 Pod를 만들고 nodeSelector 및 Toleration을 함께 설정한다.
- 이미지: nginx:1.31.1-alpine, 컨테이너 포트: 80.
- k8s-node1에서 Running인지 확인한다. 실습 후 Pod 삭제 방법도 익힌다.

### 1. 노드 Label 확인 및 Taint 등록 (실제 성공)

```bash
kubectl get no k8s-node1 --show-labels
kubectl describe no | grep -i taint
kubectl taint node k8s-node1 cputype=gpu:NoSchedule
kubectl describe no | grep -i taint
```

실제 로그에서 k8s-node1은 Ready, worker이며 기존 Label `cputype=gpu`를 확인했다. 변경 전에는 Worker에 Taint가 없었고, 등록 후 기존 Control Plane Taint 외에 `cputype=gpu:NoSchedule`이 추가되었다.

### 2. 원본 Pod YAML (실습 화면에서 확인)

```bash
cp taint-pod.yaml sch-test4.yaml
vi sch-test4.yaml
```

```yaml
apiVersion: v1
kind: Pod
metadata:
  namespace: lab-ns
  name: sch-test4
spec:
  nodeSelector:
    cputype: gpu
  tolerations:
    - key: "cputype"
      operator: "Equal"
      value: "gpu"
      effect: "NoSchedule"
  containers:
    - name: sch-test4
      image: nginx:1.31.1-alpine
      ports:
        - containerPort: 80
```

| 필드 | 의미 |
| --- | --- |
| nodeSelector.cputype | GPU Label을 가진 노드로 후보 제한 |
| tolerations.key | Node Taint의 Key에 일치 |
| operator: Equal | Key와 Value가 모두 일치해야 함 |
| value: gpu | Node Taint의 값과 일치 |
| effect: NoSchedule | 해당 효과의 배치 제한 허용 |
| containerPort: 80 | 컨테이너가 사용하는 포트를 기술하며 Service나 외부 접근을 자동 생성하는 설정은 아님 |

Node의 Label과 Taint는 다른 메타데이터이다. NodeSelector는 Label을 확인하고 Toleration은 Taint를 확인한다. GPU라는 문자열은 배치용 조건으로 사용되며 실제 GPU 장치 탐지나 GPU 리소스 할당을 증명하지 않는다.

### 3. Pod 생성 및 배치 확인 (실제 성공)

```bash
kubectl apply -f sch-test4.yaml
kubectl get po -o wide | grep sch-test4
```

실제 결과 (핵심 열):

```text
pod/sch-test4 created
NAME        READY   STATUS    RESTARTS   NODE
sch-test4   1/1     Running   0          k8s-node1
```

```text
Node Label: cputype=gpu       Pod nodeSelector: cputype=gpu
Node Taint: cputype=gpu:NoSchedule
                  ↕  Pod toleration: Equal, gpu, NoSchedule
               Scheduler Filtering
                       ↓
               Binding → k8s-node1
                       ↓
               kubelet → sch-test4 Running
```

제공된 YAML에는 nodeName이 없고 nodeSelector와 Toleration이 있으며, 실제 조회에서는 k8s-node1 배치 및 Running / Ready 1/1이 확인되었다. Scheduled 이벤트 자체는 아직 제공되지 않았으므로, 추가로 확인할 수 있다.

```bash
kubectl -n lab-ns describe pod sch-test4
kubectl -n lab-ns get pod sch-test4 -o yaml
```

### 4. Pod 삭제 오류와 해결

실제 실행:

```bash
kubectl delete sch-test4
```

실제 오류:

```text
error: the server doesn't have a resource type "sch-test4"
```

`kubectl delete`의 기본 형식은 TYPE NAME이다. sch-test4를 리소스 종류로 해석했기 때문에 오류가 발생한 것이다. 이후 조회에서도 sch-test4가 1/1 Running이므로 삭제 실패를 확인했다.

올바른 명령어 (아직 실제 실행 결과 없음):

```bash
kubectl -n lab-ns delete pod sch-test4
# 또는 동일 Pod만 정의된 파일 사용
kubectl delete -f sch-test4.yaml
```

삭제 확인:

```bash
kubectl -n lab-ns get pod sch-test4
# 예상: pods "sch-test4" not found
```

Pod를 삭제해도 Node에 설정한 Taint 및 Label은 자동으로 사라지지 않는다. 실습용 Taint 및 Label을 제거해야 할 때만 다음을 별도로 수행한다 (미실행).

```bash
kubectl taint node k8s-node1 cputype=gpu:NoSchedule-
kubectl label node k8s-node1 cputype-
```

기존 워크로드가 해당 Label이나 Taint에 의존할 수 있으므로 다른 실습에서 사용하는 경우 임의 제거하지 않는다.

### CKA 핵심 검증

- [x] Node Label 조회 및 NoSchedule Taint 등록
- [x] 원본 YAML에서 nodeSelector와 Equal Toleration 확인
- [x] sch-test4 생성, k8s-node1에서 Running 및 Ready 1/1 확인
- [x] Pod 삭제 명령의 리소스 종류 누락 오류 확인
- [ ] describe 이벤트 추가 확인
- [ ] 올바른 삭제 명령 실행 및 NotFound 확인

참고: [Taints and Tolerations](https://kubernetes.io/docs/concepts/scheduling-eviction/taint-and-toleration/) · [kubectl delete](https://kubernetes.io/docs/reference/kubectl/generated/kubectl_delete/)

[관련 Kubernetes 6일차 학습 기록](/posts/kubernetes-day-6/)

---

## CKA 문제 07. Static Pod 생성 및 삭제

### 문제 조건

2026-12-29 실습을 CKA 대비 문제로 재구성한다. 실제 시험 문항 원문이 아니다.

- k8s-node3에서 webtool.yaml을 kubelet의 Static Pod 매니페스트 경로에 배치한다.
- API Server에서 webtool-pod-k8s-node3의 Running 상태를 확인한다.
- 대상 YAML만 삭제하고 Pod가 조회되지 않는지 확인한다.

### 1. 대상 Node 및 매니페스트 경로 확인

Static Pod는 일반 Pod와 달리 kube-scheduler의 노드 선택 없이 해당 노드의 kubelet이 직접 관리한다. 파일 기반 구성에서는 kubelet 설정의 `staticPodPath`에 지정된 디렉터리를 주기적으로 감시한다.

복습용 사전 확인 (실제 실행 로그에는 없음):

```bash
# k8s-node3에서 실행
sudo grep -n '^staticPodPath:' /var/lib/kubelet/config.yaml
sudo ls -l /etc/kubernetes/manifests/
```

kubeadm 환경에서는 보통 /etc/kubernetes/manifests를 사용하지만 실제 설정을 기준으로 한다. 대상 노드에 접속해서 실행해야 하며 master에서 파일을 복사하면 master의 로컬 파일이 된다.

### 2. Static Pod 생성 (실제 성공)

k8s-node3에 이미 webtool.yaml이 존재했다.

```bash
sudo cp webtool.yaml /etc/kubernetes/manifests
```

원본 YAML의 전체 내용, 이미지와 Namespace는 이번 로그에 포함되지 않았다. 아래는 재현 연습용 예제이며 실제 원본이나 실행 결과가 아니다.

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: webtool-pod
spec:
  containers:
    - name: webtool
      image: nginx
      ports:
        - containerPort: 80
```

시험에서 지정한 컨테이너 이미지, 이름, Namespace 등을 사용한다. 이 예제는 Namespace를 생략했으므로 원본에 맞춰 수정할 수 있다. 파일을 Static Pod 경로에 배치하며 일반 Pod처럼 kubectl apply를 수행할 필요가 없다.

### 3. Master에서 상태 확인 (실제 성공)

```bash
kubectl get pod | grep webt
```

실제 출력:

```text
webtool-pod-k8s-node3   1/1   Running   0   64s
```

kubelet은 API Server에 Static Pod의 Mirror Pod를 등록하여 kubectl로 상태를 조회할 수 있게 한다. 이름에는 노드 hostname이 접미사로 붙는다. 관찰된 이름은 webtool-pod-k8s-node3이다.

```text
k8s-node3 로컬 파일: /etc/kubernetes/manifests/webtool.yaml
                          ↓ 감시
                       kubelet
                       ↙     ↘
        CRI / containerd     API Server
            Static Pod       Mirror Pod
            직접 실행         kubectl 조회
```

추가 검증 명령 (미실행):

```bash
# Master 또는 kubectl 사용 환경에서 Namespace / NODE 확인
kubectl get pods -A -o wide | grep webtool-pod

# k8s-node3에서 런타임 확인
sudo crictl pods --name webtool-pod
```

### 4. Static Pod 삭제 및 오류 해결

실제로 실행한 잘못된 명령:

```bash
sudo rm /etc/kubernetes/manifests
```

```text
rm: cannot remove '/etc/kubernetes/manifests': Is a directory
```

rm은 기본적으로 디렉터리 자체를 제거하지 않는다. 이 경우 디렉터리를 지우는 것이 목적이 아니므로 재귀 삭제를 사용하지 않는다. 해당 Static Pod의 YAML 파일만 제거한다.

```bash
# k8s-node3에서 실행 (실제 성공)
sudo rm /etc/kubernetes/manifests/webtool.yaml
```

이후 Master에서 다시 조회했다.

```bash
kubectl get pod | grep webt
```

실제 결과: 출력 없음. 동일 조회 범위에서 webtool-pod-k8s-node3가 사라진 것을 확인했다. kubelet이 매니페스트 제거를 감지하여 Static Pod와 Mirror Pod를 정리하는 동작과 일치한다. 노드 런타임 상태까지 별도로 조회하지는 않았다.

### 5. 일반 Pod와 Static Pod 차이

| 구분 | 일반 Pod (직접 생성) | Static Pod |
| --- | --- | --- |
| 생성 | kubectl apply / API Server | 노드의 감시 디렉터리에 YAML 배치 |
| 노드 선택 | 기본 Scheduler (nodeName 직접 지정 예외) | 파일이 있는 노드의 kubelet |
| 관리 주체 | API Server의 Pod 정의와 kubelet | 해당 노드의 kubelet |
| kubectl 조회 | Pod 객체 조회 | Mirror Pod 조회 |
| 삭제 | kubectl delete pod NAME | 원본 매니페스트 파일 제거 |

Mirror Pod만 kubectl delete로 삭제해도 실제 Static Pod는 종료되지 않고 kubelet이 Mirror Pod를 다시 만든다. 파일을 변경·삭제하려면 원본 매니페스트를 관리한다. 실제 실습에서는 Mirror Pod 삭제를 따로 수행하지 않았다.

kubeadm 기반 클러스터에서는 kube-apiserver, kube-controller-manager, kube-scheduler 및 로컬 etcd 등이 Static Pod로 동작하는 경우가 대표적이다. 운영 중인 control-plane 파일은 실습용 YAML과 구분해야 한다. 매니페스트 디렉터리 전체 삭제나 중요 파일 삭제는 클러스터 장애를 유발할 수 있다. 백업 파일도 감시 경로 밖에 보관한다 (kubelet은 숨김 파일 외에는 확장자로 필터링하지 않는다).

### CKA 핵심 검증

- [x] k8s-node3에서 webtool.yaml을 매니페스트 디렉터리에 복사
- [x] webtool-pod-k8s-node3 Running, Ready 1/1 확인
- [x] 디렉터리와 파일 삭제 명령의 차이 확인
- [x] 대상 YAML 제거 후 동일 kubectl 조회에서 Pod가 사라짐 확인
- [ ] kubelet staticPodPath 설정과 원본 YAML 추가 확인
- [ ] crictl로 로컬 런타임의 생성·삭제 추가 검증

참고: [Create static Pods](https://kubernetes.io/docs/tasks/configure-pod-container/static-pod/) · [Static Pods 및 Mirror Pods](https://kubernetes.io/docs/concepts/workloads/pods/static-pods/)


[관련 Kubernetes 6일차 학습 기록](/posts/kubernetes-day-6/)

---

## CKA 문제 08. Deployment · ClusterIP Service · DNS · HTTP

### 문제 조건

2026-12-29 수업의 실제 실습을 CKA 대비 연습 문제로 재구성한다. 실제 시험 문항 원문은 아니다.

- lab-ns에서 app-deploy Deployment를 생성한다.
- Replica 3, 컨테이너 app-test, 이미지 dbgurum/k8s-lab:v1.0, 컨테이너 포트 8080을 지정한다.
- app-deploy-svc ClusterIP Service를 8080/TCP → 8080으로 노출한다.
- Deployment, ReplicaSet, Pod 및 Service 정보를 확인한 후 Service IP의 DNS 역방향 조회와 HTTP 응답을 검증한다.

### 1. Deployment 생성 — 제공된 원본 YAML

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: app-deploy
spec:
  selector:
    matchLabels:
      app: app-pod
  replicas: 3
  template:
    metadata:
      labels:
        app: app-pod
    spec:
      containers:
        - name: app-test
          image: dbgurum/k8s-lab:v1.0
          ports:
            - containerPort: 8080
```

원본에는 namespace가 없다. 실제 lab-ns 조회로 생성 위치가 확인되었으며, 다른 컨텍스트에서 재현할 때는 `kubectl -n lab-ns apply -f app-deploy.yaml`을 사용하거나 YAML metadata.namespace를 명시한다.

실제 실행:

```bash
vi app-deploy.yaml
kubectl apply -f app-deploy.yaml
```

```text
deployment.apps/app-deploy created
```

별도 kind: Pod 또는 kind: ReplicaSet 작성은 필요하지 않다. Deployment의 spec.template이 Pod 설계도이며, Controller가 ReplicaSet을 생성하고 ReplicaSet Controller가 원하는 수의 Pod를 유지한다.

| 필드 | 역할 |
| --- | --- |
| spec.selector.matchLabels | 관리할 Pod의 Label 조건 |
| spec.replicas | 원하는 Pod 수 |
| spec.template.metadata.labels | 생성할 Pod Label (selector와 일치 필요) |
| spec.template.spec.containers | 컨테이너 이미지 및 실행 설정 |
| containerPort | 컨테이너가 사용하는 포트의 선언; Service나 외부 노출을 자동 생성하지 않음 |

### 2. 생성 상태 및 실제 스케줄링 결과

```bash
kubectl -n lab-ns get deploy,rs,po,svc -o wide | grep app-
```

실제 결과 (해당 리소스 핵심 열):

| 리소스 | READY / DESIRED | CURRENT / AVAILABLE |
| --- | --- | --- |
| Deployment app-deploy | 3/3 | UP-TO-DATE 3, AVAILABLE 3 |
| ReplicaSet app-deploy-66994cb76b | DESIRED 3 | CURRENT 3, READY 3 |

| 실제 Pod | Node | 상태 |
| --- | --- | --- |
| app-deploy-66994cb76b-cs7vh | k8s-node3 | Running 1/1 |
| app-deploy-66994cb76b-lxcns | k8s-node4 | Running 1/1 |
| app-deploy-66994cb76b-tdcnd | k8s-node2 | Running 1/1 |

실제 IP 주소는 공개 기록에서 생략한다.

모든 Pod는 재시작 0회였다. 실제로 서로 다른 3개 Worker에 분산되었지만, replicas: 3만으로 노드 3대에 하나씩 배치됨을 보장하지는 않는다. 분산을 강제하려면 요구에 맞게 topologySpreadConstraints 또는 Pod anti-affinity를 검토한다.

ReplicaSet 이름의 66994cb76b는 Pod template hash이며 향후 템플릿 변경 시 다른 ReplicaSet이 생성될 수 있다. grep app- 조회에는 goapp-pod 같은 관련 없는 리소스도 섞일 수 있으므로 실제 검증은 리소스 이름이나 Label을 이용한다.

### 3. ClusterIP가 없는 이유와 Service 생성 (실제 성공)

Deployment 생성 직후 `kubectl get pod,svc -o wide`에서 app-deploy에 대응하는 Service가 아직 없었다. Pod IP는 각 Pod에 주어지지만 ClusterIP는 일반 ClusterIP Service에 할당되는 가상 접근 주소이다.

```bash
kubectl -n lab-ns expose deployment app-deploy \
  --name=app-deploy-svc \
  --type=ClusterIP \
  --port=8080 \
  --target-port=8080
```

```text
service/app-deploy-svc exposed
```

실제 조회 결과:

| Service | Type | ClusterIP | Port | Selector |
| --- | --- | --- | --- | --- |
| app-deploy-svc | ClusterIP | 할당 확인 (실제 IP 생략) | 8080/TCP | app=app-pod |

kubectl expose는 이 Deployment의 matchLabels를 Service selector로 사용했다. Service는 Deployment 오브젝트에 직접 트래픽을 보내는 것이 아니라 동일 Namespace에서 selector에 일치하는 Pod를 대상으로 한다.

동일 설정을 선언적으로 구성하는 복습용 YAML (실제 생성은 expose 명령으로 수행):

```yaml
apiVersion: v1
kind: Service
metadata:
  name: app-deploy-svc
  namespace: lab-ns
spec:
  selector:
    app: app-pod
  ports:
    - protocol: TCP
      port: 8080
      targetPort: 8080
  type: ClusterIP
```

### 4. EndpointSlice 및 네트워크 연결 원리

```text
Deployment → ReplicaSet → Pod 3개 (app=app-pod)
                             ↑ Label 일치
Service (app=app-pod) → EndpointSlice Controller
                             ↓ IP / Port / Ready 정보 반영
                        EndpointSlice
                             ↓ API Server Watch
                  kube-proxy / 데이터 플레인 규칙
                             ↓
                        대상 Pod로 전달
```

Service는 안정적인 접근점을 제공하는 논리적 네트워크 추상화이며 eth0 같은 물리/가상 NIC 자체는 아니다. Controller는 Service와 Pod의 상태에 따라 EndpointSlice를 관리하고, kube-proxy는 API Server를 통해 Service·EndpointSlice를 감시하여 트래픽 전달 규칙을 구성한다. 일반적으로 Ready 상태인 Endpoint가 트래픽 대상이며 설정에 따라 예외가 있다.

Deployment, ReplicaSet, Pod, Service, EndpointSlice 등의 API 오브젝트 정보는 API Server를 통해 etcd에 저장된다. 실제 컨테이너, iptables 규칙, PV 내부 파일이 etcd에 저장되는 것은 아니다.

추가 복습 및 검증 (실행 로그는 아직 없음):

```bash
kubectl -n lab-ns get deploy app-deploy
kubectl -n lab-ns get rs,pod -l app=app-pod -o wide
kubectl -n lab-ns get svc app-deploy-svc -o wide
kubectl -n lab-ns get endpointslice \
  -l kubernetes.io/service-name=app-deploy-svc -o wide
```

실제 EndpointSlice 목록 및 Ready Endpoint 3개 여부는 아직 별도로 조회하지 않았다.

### 5. Service ClusterIP 역방향 DNS 검증 (실제 성공)

실제 명령은 Service IP를 직접 입력했으며, 공개 기록에서는 현재 주소를 조회해 재현한다.

```bash
CLUSTER_IP=$(kubectl -n lab-ns get svc app-deploy-svc -o jsonpath='{.spec.clusterIP}')
kubectl -n lab-ns run dns-verify --image=busybox --restart=Never --rm -it \
  -- nslookup "$CLUSTER_IP"
```

실제 핵심 출력:

```text
[DNS Server IP 생략]
[Service IP의 in-addr.arpa] name = app-deploy-svc.lab-ns.svc.cluster.local
pod "dns-verify" deleted from lab-ns namespace
```

Service IP에서 Service FQDN으로 역방향 DNS(PTR) 조회가 성공했다. BusyBox 임시 Pod는 실제 lab-ns에서 삭제되었다. DNS 성공이 애플리케이션의 HTTP 동작까지 보장하는 것은 아니다.

추가 정방향 조회 (미실행):

```bash
kubectl -n lab-ns run dns-verify --image=busybox --restart=Never --rm -it \
  -- nslookup app-deploy-svc.lab-ns.svc.cluster.local
```

### 6. HTTP 응답 확인 및 포트 오류 해결 (실제 결과)

실제 명령은 Service IP를 직접 입력했으며, 아래는 주소를 변수로 표현한 동일한 요청이다.

```bash
curl "$CLUSTER_IP"
# 응답을 기다리다가 Ctrl+C로 중단
curl "$CLUSTER_IP:8080"
```

```text
No defined Path.
```

HTTP는 포트를 생략하면 기본 80번으로 요청한다. 이 Service의 노출 포트는 8080이므로 올바른 포트를 명시해야 한다. 실제 8080 요청은 애플리케이션으로부터 HTTP 본문을 받았다. 다만 HTTP 상태 코드 및 정상 API 경로는 아직 확인되지 않았다. 위 메시지는 요청 경로가 정의되지 않았다는 애플리케이션 응답으로 보이며, 정상 API 경로는 이미지의 문서 또는 애플리케이션 설정에서 확인한다.

추가 검증 (미실행):

```bash
CLUSTER_IP=$(kubectl -n lab-ns get svc app-deploy-svc -o jsonpath='{.spec.clusterIP}')
curl -i --connect-timeout 3 --max-time 10 "http://$CLUSTER_IP:8080/"
```

HTTP 응답 한 번만으로 3개 Pod 모두에 트래픽이 분산되는지 입증할 수는 없다. 애플리케이션이 제공하는 정상 경로와 Pod별 식별 응답 또는 로그를 이용해 추가 검증한다.

### 7. 사소한 명령어 오류도 구분하기

- kall은 Kubernetes 기본 명령이 아니다. 실제 셸에 정의되지 않아 command not found가 발생했다. 별도 alias로 설정하거나 아래처럼 직접 실행한다.
- vi app-deploy,yaml에는 쉼표가 들어갔다. 이후 올바른 파일명 app-deploy.yaml을 열고 apply에 성공했다. 쉼표 파일이 저장되었는지는 미확인이다.

```bash
kubectl -n lab-ns get deploy,rs,pod,svc -o wide
```

### CKA 핵심 검증

- [x] Deployment 3/3, ReplicaSet 3/3, Pod 3개 Running 확인
- [x] kubectl expose로 ClusterIP Service 생성 및 selector/포트 확인
- [x] BusyBox에서 Service IP 역방향 DNS 조회 성공 및 임시 Pod 삭제
- [x] 8080 포트 HTTP 응답 수신
- [ ] EndpointSlice의 실제 Endpoint 목록과 Ready 상태 확인
- [ ] HTTP 상태 코드, 정상 API 경로 및 Pod 3개 트래픽 분산 검증

참고: [Deployments](https://kubernetes.io/docs/concepts/workloads/controllers/deployment/) · [Service](https://kubernetes.io/docs/concepts/services-networking/service/) · [EndpointSlices](https://kubernetes.io/docs/concepts/services-networking/endpoint-slices/) · [kubectl expose](https://kubernetes.io/docs/reference/kubectl/generated/kubectl_expose/) · [DNS for Services and Pods](https://kubernetes.io/docs/concepts/services-networking/dns-pod-service/)


[관련 Kubernetes 6일차 학습 기록](/posts/kubernetes-day-6/)

---

## 공식 참고 자료

- [CKA 공식 시험 영역 (Linux Foundation)](https://training.linuxfoundation.org/training/certified-kubernetes-administrator-cka/)
- [Kubernetes DNS for Services and Pods](https://kubernetes.io/docs/concepts/services-networking/dns-pod-service/)
- [DNS 장애 진단](https://kubernetes.io/docs/tasks/administer-cluster/dns-debugging-resolution/)
- [Kubernetes Node Status](https://kubernetes.io/docs/reference/node/node-status/)
