---
title: "Kubernetes 6일차: Scheduler · Filtering · Scoring · Binding"
date: 2026-12-29 00:00:00 +0900
categories: [Kubernetes]
tags: [kubernetes, scheduler, scheduling, filtering, scoring, binding, requests, limits, cgroups, node-affinity, cka]
study_order: 60
permalink: /posts/kubernetes-day-6/
---

[일차별 Kubernetes 학습 기록](/study/kubernetes/) · [Kubernetes 핵심 키워드](/library/kubernetes/) · [이전 5일차](/posts/kubernetes-day-5/)

## 학습 목표

Control Plane의 kube-scheduler가 새 Pod를 어떤 Node에 배치할지 결정하는 흐름을 이해한다. 수업 이미지의 CPU 10 예제는 개념 설명용이며 실제 클러스터에서 실행한 결과는 아니다.

## 1. kube-scheduler의 역할

kube-scheduler는 API Server를 통해 아직 노드가 정해지지 않은 Pod를 감시하고 스케줄링 큐에서 처리한다. Pod의 리소스 요구량과 배치 조건을 판단하여 노드를 선택하고 Binding을 요청한다. 컨테이너를 직접 실행하는 것은 Scheduler가 아니라 선택된 노드의 kubelet과 컨테이너 런타임이다.

```text
kubectl apply → API Server → etcd (미배정 Pod)
                    │
                    ▼ Watch
              kube-scheduler
              Queue → Filter → Score → Bind
                    │
                    ▼ Binding API 요청
             API Server → etcd (spec.nodeName 기록)
                    │
                    ▼ Watch
              선택된 Node의 kubelet
                    │
                    ▼ CRI / containerd
              Pod Sandbox 및 Container 실행
```

| 단계 | 역할 |
| --- | --- |
| Queue | 아직 배치되지 않은 Pod를 대기열에서 처리 |
| Filtering | 배치 조건을 만족하지 못하는 노드를 제외 |
| Scoring | 필터링을 통과한 후보 노드의 점수를 계산 |
| Binding | 선정된 노드와 Pod의 연결 정보를 API Server에 전달 |

## 2. Filtering — 실행할 수 있는 후보 노드 찾기

강의의 simple-webapp Pod는 CPU request가 10이다(10 CPU 단위, 10000m). 그림의 숫자는 설명을 위해 각 노드의 배치 가능한 CPU 잔여량이라고 가정한다.

| Node | 배치 가능 CPU | Pod CPU request | 결과 |
| --- | ---: | ---: | --- |
| Node 1 | 4 | 10 | 제외: CPU 부족 |
| Node 2 | 4 | 10 | 제외: CPU 부족 |
| Node 3 | 12 | 10 | 통과 |
| Node 4 | 16 | 10 | 통과 |

```text
simple-webapp (CPU request: 10)
               │
          Filtering
               │
   Node 1: 4   ✗    Node 2: 4   ✗
   Node 3: 12  ✓    Node 4: 16  ✓
               │
          후보: Node 3, Node 4
```

실제 NodeResourcesFit 플러그인은 Node의 Allocatable과 이미 배정된 Pod들의 요청량을 고려한다. CPU 실시간 사용률이 낮더라도 요청량 기준으로 남은 자원이 부족하면 배치되지 않을 수 있다. 메모리, 노드 선택 조건, taint/toleration, 볼륨 조건 등도 필터링에 영향을 준다. 후보가 없으면 Pod는 대체로 Pending 상태에서 재시도를 기다리며, 이벤트에서 FailedScheduling 원인을 확인한다.

## 3. Scoring — 후보 노드 순위 결정

강의에서는 CPU 10을 배정한 후 남는 CPU를 단순 비교한다.

| 후보 Node | CPU 배치 가능량 | 배정 후 남은 CPU | 예제 순위 |
| --- | ---: | ---: | --- |
| Node 3 | 12 | 12 - 10 = 2 | 2위 |
| Node 4 | 16 | 16 - 10 = 6 | 1위 |

이 예시에서는 Node 4가 선택된다. 단, 2와 6은 이해를 위한 잔여 CPU 단위이지 실제 kube-scheduler 플러그인의 점수가 아니다.

실제 스케줄러는 여러 Score 플러그인의 결과와 가중치를 합산한다. NodeResourcesFit의 기본 LeastAllocated 전략은 CPU·메모리 등의 요청량 대비 남은 자원 비율을 고려한다. 설정에 따라 MostAllocated, RequestedToCapacityRatio 전략을 사용할 수 있으며, NodeAffinity, 이미지 존재 여부, topology spread 등 다른 플러그인의 결과도 합산된다. 최고 종합점수가 같은 노드가 여러 개면 그중 하나를 임의 선택한다. 따라서 CPU 숫자가 가장 큰 노드가 언제나 선택되는 것은 아니다.

## 4. Binding — Pod와 Node 연결

Node 4로 결정되면 Scheduler는 API Server의 Pod binding 서브리소스에 Binding 요청을 보내고, API Server는 해당 Pod의 spec.nodeName을 기록한다. 성공한 스케줄링은 보통 Scheduled 이벤트에서도 확인할 수 있지만, 이벤트 객체 자체가 Pod를 배치하는 것은 아니다.

```text
Scheduler → Bind(simple-webapp, Node 4) → API Server
             ↓
Pod.spec.nodeName = Node 4 (예시 이름)
             ↓
Node 4의 kubelet → containerd → 컨테이너 실행
```

Scheduler의 성공은 노드 배치가 완료되었다는 뜻이며 컨테이너 실행이나 Ready 상태까지 보장하지는 않는다.

## 5. requests, limits와 cgroups

| 항목 | 역할 |
| --- | --- |
| requests.cpu | 스케줄링 자원 계산의 기준이며 Linux에서는 CPU 경쟁 시 상대적인 배분 기준이 됨 |
| limits.cpu | 컨테이너 CPU 사용 상한. 초과하려 하면 throttling |
| requests.memory | 메모리 배치 판단에 사용되는 요청량 |
| limits.memory | 메모리 상한. 초과 시 OOM kill이 발생할 수 있음 |
| Allocatable | 시스템 예약 등을 제외하고 워크로드에 제공 가능한 노드 자원 |
| cgroups | kubelet 및 런타임이 설정한 CPU·메모리 제약 등을 Linux 커널에서 적용하는 기능 |

1000m은 1 CPU, 500m은 0.5 CPU이다. CPU request는 10개의 전용 물리 코어를 항상 확보한다는 의미가 아니다. 여유가 있으면 request보다 더 쓸 수 있으며 limit이 있다면 그 범위로 제한된다.

## 6. 복습용 Pod YAML 및 명령어 (아직 실행하지 않음)

수업의 10 CPU 예제는 소규모 VM에서 Pending이 될 수 있으므로 아래는 100m request의 별도 복습용 예제다. 이미 존재하는 lab-ns 네임스페이스를 전제로 한다.

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: scheduler-demo
  namespace: lab-ns
spec:
  containers:
    - name: nginx
      image: nginx:stable
      resources:
        requests:
          cpu: "100m"
          memory: "64Mi"
        limits:
          cpu: "300m"
          memory: "128Mi"
```

```bash
# scheduler-demo.yaml 파일로 저장 후
kubectl apply -f scheduler-demo.yaml
kubectl -n lab-ns get pod scheduler-demo -o wide
kubectl -n lab-ns describe pod scheduler-demo
kubectl -n lab-ns get pod scheduler-demo -o jsonpath='{.spec.nodeName}{"\n"}'
kubectl -n lab-ns get events --field-selector involvedObject.name=scheduler-demo
kubectl get nodes
kubectl describe node
kubectl -n kube-system get pods -l component=kube-scheduler -o wide
```

- get pod -o wide: NODE 열에서 배치 결과 확인
- describe pod: Events의 Scheduled / FailedScheduling과 원인 확인
- describe node: Allocatable 및 Allocated resources 확인
- kube-scheduler는 kubeadm 환경에서 일반적으로 Static Pod로 실행되므로 Control Plane에서 아래 파일을 조회할 수 있다. 강의 필기에 적은 sudo vi 명령은 수정에 쓰이며 단순 확인은 less가 안전하다.

```bash
sudo less /etc/kubernetes/manifests/kube-scheduler.yaml
```

실습을 마친 뒤 해당 예제 Pod만 삭제한다.

```bash
kubectl -n lab-ns delete pod scheduler-demo
```

## 7. CKA 복습 — 사용자가 Node 선택 조건 지정

기존 노션 필기의 '사용자에 의한 노드 선택'과 관련된 추가 개념이다.

| 설정 | 동작 |
| --- | --- |
| spec.nodeName | 특정 Node를 직접 지정하여 기본 Scheduler의 선택 과정을 건너뜀 |
| spec.nodeSelector | Node Label과 일치하는 노드만 후보로 제한하고 Scheduler가 배치 |
| Node Affinity | Label 조건을 필수 또는 선호 조건으로 표현 |
| Taint / Toleration | Node의 배치 제한과 Pod가 이를 허용할 수 있는 조건 표현 |

Toleration은 해당 Node에 반드시 배치하라는 의미가 아니며, nodeName을 직접 지정한다고 자원·런타임 제약까지 해결되는 것도 아니다.

## 8. 직접 실습 — nodeSelector와 Taint에 따른 스케줄링

### 8-1. Pod YAML 생성 및 기본 스케줄링

기존 lab-ns 네임스페이스에 별도의 노드 선택 조건 없이 nosch-pod1을 생성했다. 명령어에서 이미지 옵션은 image=가 아니라 --image=로 지정한다.

```bash
kubectl run nosch-pod1 -n lab-ns \
  --image=dbgurum/k8s-lab:initial \
  --dry-run=client -o yaml > nosch-pod1.yaml

kubectl apply -f nosch-pod1.yaml
kubectl -n lab-ns get pods -o wide
```

--dry-run=client는 API 객체를 실제로 생성하지 않고 YAML을 출력한다. apply로 생성한 뒤 Scheduler가 배치 노드를 선택했다.

실제 확인 결과: nosch-pod1은 k8s-node4에 배치되고 Running, Ready=True, PodScheduled=True가 되었다. Scheduler의 Scheduled 이벤트 이후 kubelet의 Pulled → Created → Started 이벤트를 확인했다. 노드 4가 선택된 구체적인 점수는 로그에 없으므로 그 이유를 임의로 추정하지 않는다.

### 8-2. 기존 Pod의 nodeSelector 수정 시 오류

기존 Pod의 이름을 유지한 채 nosch-mastar.yaml에 nodeSelector를 추가하고 apply했다.

```bash
kubectl apply -f nosch-mastar.yaml
```

실제 오류 (핵심 부분):

```text
The Pod "nosch-pod1" is invalid: spec: Forbidden:
pod updates may not change fields other than ...
- "NodeSelector": null,
+ "NodeSelector": {
+   "kubernetes.io/hostname": "k8s-mastar"
+ },
```

기존 Pod의 spec.nodeSelector는 이와 같은 일반적인 업데이트로 변경할 수 없기 때문에 API Server가 요청을 거부했다. YAML 파일명을 바꿔도 같은 namespace와 metadata.name을 사용하면 기존 Pod에 대한 요청이 된다.

해결: 기존 Pod를 지우지 않고 새 Pod의 metadata.name을 nosch-mastar로 변경하여 비교 실습을 할 수 있도록 했다. Label과 컨테이너 이름도 알아보기 쉽게 통일했다.

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: nosch-mastar
  namespace: lab-ns
  labels:
    run: nosch-mastar
spec:
  nodeSelector:
    kubernetes.io/hostname: k8s-mastar
  containers:
    - name: nosch-mastar
      image: dbgurum/k8s-lab:initial
  dnsPolicy: ClusterFirst
  restartPolicy: Always
```

```bash
kubectl apply -f nosch-mastar.yaml
kubectl -n lab-ns describe pod/nosch-mastar
kubectl -n lab-ns describe pod/nosch-pod1
```

### 8-3. Master 대상 Pod의 실제 실행 결과

| 항목 | nosch-pod1 | nosch-mastar |
| --- | --- | --- |
| Namespace | lab-ns | lab-ns |
| NodeSelector | 없음 | kubernetes.io/hostname=k8s-mastar |
| Node | k8s-node4 | 미배정 |
| PodScheduled | True | False |
| Status | Running | Pending |
| 이벤트 | Scheduled, Pulled, Created, Started | Warning / FailedScheduling |

실제 nosch-mastar의 이벤트:

```text
Warning  FailedScheduling  default-scheduler
0/5 nodes are available:
1 node(s) had untolerated taint(s),
4 node(s) didn't match Pod's node affinity/selector.
preemption: 0/5 nodes are available:
5 Preemption is not helpful for scheduling.
```

| 출력 | 분석 |
| --- | --- |
| 1 node(s) had untolerated taint(s) | Master의 Taint를 Pod가 허용하지 않으므로 후보 제외 |
| 4 node(s) didn't match Pod's node affinity/selector | 4대 Worker는 지정한 hostname Label과 불일치 |
| 0/5 nodes are available | 5대 모두 Filtering에서 제외 |
| Preemption is not helpful | 다른 Pod를 퇴거시켜도 Label 불일치 및 Taint 조건을 해결할 수 없음 |
| Node: none / PodScheduled: False | 아직 Binding이 완료되지 않음 |

```text
nosch-mastar 생성 성공 → API Server에 Pod 객체 저장
                    ↓
            Scheduler Filtering
                    ├─ Master: selector 일치, Taint 불허 → 제외
                    └─ Worker 4대: selector 불일치 → 제외
                    ↓
                 후보 0/5
                    ↓
             FailedScheduling / Pending
```

Master(Control Plane)는 관리 역할을 수행하며 kubeadm 환경에서는 일반 워크로드의 배치를 제한하는 Taint가 보통 설정된다. 하지만 Master도 kubelet과 런타임이 있다면 Pod를 실행할 수 있다. 시스템 Pod도 Master에 실행될 수 있다.

apply가 성공했다는 것은 API 객체가 생성되었다는 의미이지, Pod가 실행되었다는 의미가 아니다. get pods는 API Server에 조회 요청을 보내므로 어떤 노드에서 kubectl을 실행하더라도 현재 컨텍스트와 Namespace에 해당하는 전체 Pod를 조회할 수 있다. Pending Pod도 조회되며 NODE 열에는 노드가 없다고 표시될 수 있다.

```bash
kubectl config current-context
kubectl -n lab-ns get pods -o wide
kubectl get pods -A -o wide
kubectl get nodes --show-labels
kubectl describe node k8s-mastar | grep Taints
```

### 8-4. 해결 방법 — Toleration 추가 (추가 실습 예정)

Master의 실제 Taint 출력은 아직 확인하지 않았다. 조회 결과 node-role.kubernetes.io/control-plane:NoSchedule인 경우에만 다음과 같이 기존 nosch-mastar.yaml의 spec 아래에 tolerations를 추가할 수 있다. 이는 해당 Pod만 Taint를 허용하는 방식이며 Master 전체의 보호 Taint를 제거하지 않는다.

```yaml
spec:
  nodeSelector:
    kubernetes.io/hostname: k8s-mastar
  tolerations:
    - key: node-role.kubernetes.io/control-plane
      operator: Exists
      effect: NoSchedule
  containers:
    - name: nosch-mastar
      image: dbgurum/k8s-lab:initial
```

기존 tolerations에 새 항목을 추가하는 업데이트는 허용되므로 변경 후 apply하고 확인한다. 실제 taint의 key와 effect가 다르면 그에 맞춰 작성해야 한다.

```bash
kubectl apply -f nosch-mastar.yaml
kubectl -n lab-ns get pod nosch-mastar -o wide
kubectl -n lab-ns describe pod nosch-mastar
```

예상 결과: 다른 배치 조건까지 만족하면 Master 후보가 필터링을 통과하여 Binding될 수 있다. 단, 아직 이 수정의 실제 성공 결과는 제공되지 않았다. Master는 운영 환경에서 제어 영역 안정성을 위해 일반 워크로드와 분리하는 것이 좋다.

### 8-5. 실습 결론 및 CKA 포인트

- NodeSelector는 배치할 노드의 Label 조건을 지정한다.
- Taint는 노드가 특정 Pod의 배치를 제한하고, Toleration은 이 제한을 허용할 수 있도록 한다.
- 기존 Pod의 nodeSelector 변경 오류는 새 이름으로 Pod를 만들어 해결했다.
- 실제 로그의 0/5는 리소스가 부족해서가 아니라 Label과 Taint 조건으로 모든 후보가 제거된 사례이다.
- Pod 객체 생성 성공, 스케줄링 성공, 컨테이너 실행 성공은 각각 다른 단계다.

참고: [Pod 업데이트 제약](https://kubernetes.io/docs/concepts/workloads/pods/#pod-update-and-replacement) · [Taints and Tolerations](https://kubernetes.io/docs/concepts/scheduling-eviction/taint-and-toleration/) · [kubectl run](https://kubernetes.io/docs/reference/kubectl/generated/kubectl_run/)

## 9. CKA 실습 문제 04 — Node Label과 nodeSelector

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

[CKA 실습 문제집](/posts/cka-practice/)

## 10. CKA 실습 문제 05 — Taint와 nodeSelector / nodeName 비교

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

## 11. CKA 실습 문제 06 — NodeSelector와 Equal Toleration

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

## 12. CKA 실습 문제 07 — Static Pod 생성 및 삭제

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


## 13. CKA 대비 실습 08 — Deployment · ClusterIP Service · DNS · HTTP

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


## 핵심 정리

- Filtering = 배치 가능 여부, Scoring = 적합한 노드 순위, Binding = 최종 연결.
- Scheduler는 실시간 CPU 사용률이 아닌 자원 request와 노드의 배치 조건을 중심으로 판단한다.
- Node 선택 결과는 spec.nodeName에서 확인하며 실제 실행은 해당 Node의 kubelet과 런타임이 담당한다.
- cgroups는 Node 내부에서 리소스 제어를 적용하며 스케줄링 계산 자체를 수행하지 않는다.

## 참고 자료

- [Kubernetes Scheduler](https://kubernetes.io/docs/concepts/scheduling-eviction/kube-scheduler/)
- [Scheduling Framework](https://kubernetes.io/docs/concepts/scheduling-eviction/scheduling-framework/)
- [Scheduler Configuration](https://kubernetes.io/docs/reference/scheduling/config/)
- [Resource Management for Pods and Containers](https://kubernetes.io/docs/concepts/configuration/manage-resources-containers/)
- [Assigning Pods to Nodes](https://kubernetes.io/docs/concepts/scheduling-eviction/assign-pod-node/)
