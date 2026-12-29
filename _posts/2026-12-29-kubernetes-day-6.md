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
