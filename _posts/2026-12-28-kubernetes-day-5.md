---
title: "Kubernetes 5일차: Namespace · Pod 구조와 네트워크"
date: 2026-12-28 00:00:00 +0900
categories: [Kubernetes]
tags: [kubernetes, namespace, kubens, kubeconfig, pod, deployment, replicaset, init-container, sidecar, pause, pod-network, labels, selector, service, endpointslice, cka]
study_order: 50
permalink: /posts/kubernetes-day-5/
---

[일차별 Kubernetes 학습 기록](/study/kubernetes/) · [Kubernetes 핵심 키워드](/library/kubernetes/) · [이전 4일차](/posts/kubernetes-day-4/)

## 학습 목표

Namespace와 kubeconfig Context의 차이를 이해하고 `kubens`로 기본 작업 대상을 전환한다. 이어서 Pod의 논리적 호스트 구조, Deployment와 ReplicaSet의 Desired State 관리, Init·Sidecar 컨테이너 설계 패턴, Pod 네트워크 및 CKA용 kubectl verbose 옵션을 정리한다. 노션의 실습 기록과 이론 필기를 바탕으로 하며, Label·Service 및 추가 YAML은 복습용 예제로 구분한다.

## 1. Namespace와 Context

Namespace는 한 클러스터 안에서 리소스의 이름과 관리 범위를 논리적으로 구분하는 단위다. Pod, Service, Deployment 등은 Namespace에 속하고 Node, Namespace 자체, PersistentVolume 등은 클러스터 범위 리소스다. Namespace만 만든다고 네트워크 통신이나 접근 권한이 자동으로 차단되는 것은 아니다. 필요하면 NetworkPolicy와 RBAC 등을 별도로 설계한다.

| Namespace | 역할 |
|---|---|
| `default` | Namespace를 따로 지정하지 않은 일반 요청의 기본 공간 |
| `kube-system` | Kubernetes 시스템 구성 요소 |
| `kube-public` | 클러스터에서 공개 읽기 용도로 사용할 수 있는 공간 |
| `kube-node-lease` | 노드 heartbeat에 쓰이는 Lease 객체 |

`kubeconfig`의 컨텍스트는 cluster, user, namespace 설정을 묶는다. `kubens`는 현재 컨텍스트의 기본 Namespace를 변경하는 도구이며 클러스터 자체나 Pod를 새로 생성하지 않는다.

```text
kubens lab-ns
      ↓
kubeconfig → 현재 context → namespace: lab-ns
      ↓
kubectl get pods → lab-ns의 Pod 조회
```

## 2. kubens 설치 및 확인 — 실제 실습

수업 기록에서는 로컬에 `kubens` 파일을 편집하고 실행 권한을 부여한 뒤 `/usr/local/bin`에 복사했다. 원본 스크립트 내용은 노션에 없으므로 임의로 복원하지 않는다. 설치 전 공식 저장소에서 받은 신뢰할 수 있는 실행 파일인지 확인한다.

실제 실습에서 사용한 순서 (일부 명령은 아래에서 개선):

```bash
vi kubens
chmod 777 kubens
$PATH
sudo cp kubens /us
sudo cp kubens /usr/local/bin
kubens -h
kubens -c
```

기록에서 `kubens -h`는 사용법을 출력했고 `kubens -c`는 `default`를 반환했다. 즉 CLI 실행과 기본 Namespace 조회까지 확인했다. `lab-ns`로 변경했다는 실행 결과는 기록에 없다.

### 권장 설치 및 재확인 (검증된 kubens 파일이 준비된 경우)

```bash
sudo install -m 755 kubens /usr/local/bin/kubens
command -v kubens
echo "$PATH"
kubens -h
kubens -c
```

| 명령 | 역할 |
|---|---|
| `kubens` | 현재 클러스터의 Namespace 조회 (설정에 따라 대화형 선택) |
| `kubens lab-ns` | 현재 컨텍스트의 기본 Namespace 변경 (이미 존재하는 Namespace) |
| `kubens -c` | 현재 Namespace 표시 |
| `kubens -` | 이전 Namespace로 전환 (이전 전환 기록이 있는 경우) |
| `kubens -h` | 도움말 확인 |

## 3. 오류 분석과 개선

| 실제 명령 / 현상 | 원인 및 개선 |
|---|---|
| `$PATH` → `No such file or directory` | 셸이 확장된 PATH 문자열을 명령으로 실행하려 했다. 조회는 `echo "$PATH"`를 사용한다. |
| `chmod 777 kubens` | 모든 사용자에게 쓰기 권한까지 부여했다. 일반 실행 파일은 `755`로 충분하다. |
| `sudo cp kubens /us` | 복사 대상 경로 오타다. 의도한 경로인 `/usr/local/bin/kubens`로 지정한다. `/us`에 파일이 생겼는지는 별도 확인이 필요하다. |

## 4. kubectl만으로 Namespace 관리 — 복습 명령

```bash
kubectl get namespaces
kubectl config current-context
kubectl config view --minify
# lab-ns가 이미 존재할 때
kubectl -n lab-ns get pods
kubectl config set-context --current --namespace=lab-ns
kubectl get pods
kubectl get pods -A
kubectl config set-context --current --namespace=default
kubectl api-resources --namespaced=true
kubectl api-resources --namespaced=false
```

`-n`은 해당 명령에만 적용되고 `set-context`는 이후 요청의 기본 Namespace를 바꾼다. `-A`는 모든 Namespace를 조회한다. 작업 전 현재 컨텍스트를 확인한다.

## 5. Label과 Service Selector — 추가 복습

Label은 리소스의 `metadata.labels`에 기록하는 키-값 메타데이터다. Service의 `spec.selector`와 Pod의 Label이 일치해야 일반적인 selector 기반 Service의 대상이 된다. 아래 권장 Label은 조직과 도구 간 일관성을 위한 선택적 규칙이며 모두 작성할 의무는 없다.

| 권장 Label | 의미 |
|---|---|
| `app.kubernetes.io/name` | 애플리케이션 이름 |
| `app.kubernetes.io/instance` | 특정 인스턴스 식별 |
| `app.kubernetes.io/version` | 애플리케이션 버전 |
| `app.kubernetes.io/component` | frontend, backend 등 구성 요소 |
| `app.kubernetes.io/part-of` | 상위 애플리케이션 |
| `app.kubernetes.io/managed-by` | Helm 등 관리 도구 |

Pod의 `spec.containers[].ports[].containerPort`는 컨테이너 포트를 설명하며 프로세스의 리스닝 포트를 바꾸거나 외부에 공개하지 않는다. Service의 `port`는 Service가 제공하는 포트, `targetPort`는 실제 목적지 Pod의 포트(또는 이름)다.

```text
Service selector ── 일치 ── Pod labels (같은 Namespace)
         │
EndpointSlice Controller → EndpointSlice (대상 IP 및 포트)
         │
데이터 플레인 (예: kube-proxy) → Service:8080 → Pod:80
```

EndpointSlice는 대상 정보를 저장한다. 패킷 전달이나 NAT 자체는 EndpointSlice Controller가 아니라 클러스터의 Service 데이터 플레인이 처리한다. Service는 Pod보다 먼저 만들 수 있지만 일치하는 준비된 대상이 없으면 일반적인 Service에서 애플리케이션 요청을 처리할 수 없다.

### 재현용 YAML (추가 예제, 아직 직접 실행하지 않음)

```yaml
# 추가 복습용 예제 (5일차 실습 로그에서 실행 여부는 확인되지 않음)
apiVersion: v1
kind: Namespace
metadata:
  name: day5-lab
---
apiVersion: v1
kind: Pod
metadata:
  name: day5-web
  namespace: day5-lab
  labels:
    app.kubernetes.io/name: nginx
    app.kubernetes.io/instance: day5-demo
    app.kubernetes.io/component: frontend
    app.kubernetes.io/part-of: day5-lab
spec:
  containers:
    - name: nginx
      image: nginx:stable
      ports:
        - name: http
          containerPort: 80
---
apiVersion: v1
kind: Service
metadata:
  name: day5-web-svc
  namespace: day5-lab
spec:
  type: ClusterIP
  selector:
    app.kubernetes.io/name: nginx
    app.kubernetes.io/instance: day5-demo
  ports:
    - name: http
      protocol: TCP
      port: 8080
      targetPort: http
```

```bash
kubectl apply -f pod-service.yaml  # 위 YAML을 파일로 저장한 디렉터리에서
kubectl -n day5-lab get pods --show-labels
kubectl -n day5-lab wait --for=condition=Ready pod/day5-web --timeout=120s
kubectl -n day5-lab get svc
kubectl -n day5-lab get endpointslice -l kubernetes.io/service-name=day5-web-svc -o wide
kubectl -n day5-lab port-forward svc/day5-web-svc 18080:8080
# 다른 터미널에서
curl http://127.0.0.1:18080/
```

예상 결과: Service 포트 8080이 이름 `http`로 지정된 Pod의 80번 포트와 연결되고, Nginx 기본 페이지가 반환된다. 실제 실행 결과가 아니므로 실습 후 확인한다. port-forward는 연결 확인용이며 ClusterIP 데이터 플레인의 트래픽 분산 전체를 검증하는 것은 아니다.

## 6. Pod의 역할과 Desired State Management — 강의 필기

Pod는 Kubernetes가 배치하고 관리하는 가장 작은 실행 단위다. 하나 이상의 밀접하게 연관된 컨테이너를 같은 Node에 배치하고, 네트워크와 필요한 볼륨을 공유하게 한다. 강의에서 Pod를 컨테이너의 논리적 Host로 설명한 이유가 여기에 있다. Pod는 별도의 VM이나 실제 물리 호스트는 아니다.

| Pod를 사용하는 이유 | 설명 |
|---|---|
| 배치 단위 | 관련 컨테이너를 동일한 Node에서 실행한다. |
| 네트워크 | 일반적인 Pod의 컨테이너가 하나의 IP와 포트 공간을 공유한다. |
| 스토리지 | 동일한 볼륨을 필요한 컨테이너에 마운트할 수 있다. |
| 수명 주기 | 컨테이너를 하나의 워크로드 단위로 관리한다. |

### Deployment → ReplicaSet → Pod → Container

```text
Deployment (원하는 Replica 수 및 배포 전략)
    └── ReplicaSet (원하는 Pod 수 유지)
         ├── Pod A
         │    └── Container → Application
         ├── Pod B
         │    └── Container → Application
         └── Pod C
              └── Container → Application
```

Deployment는 ReplicaSet을 관리하고, ReplicaSet은 지정된 조건에 맞는 Pod 수를 목표 상태에 가깝게 유지한다. 실제 각 Pod 안의 컨테이너 실행과 재시작은 노드의 kubelet이 컨테이너 런타임과 협력하여 처리한다.

| 담당 구성 요소 | 역할 |
|---|---|
| Deployment Controller | 배포 및 업데이트 전략을 ReplicaSet으로 구현 |
| ReplicaSet Controller | 목표 Pod 수 유지 |
| Scheduler | 아직 배치되지 않은 Pod에 Node 할당 |
| kubelet | 지정된 Node에서 Pod와 컨테이너 실행 상태 관리 |
| containerd | 컨테이너 및 Pod Sandbox 생성 등 CRI 요청 처리 |

Desired State Management는 실제 상태를 원하는 상태에 맞추도록 반복적으로 확인하고 조정하는 방식이다. 예를 들어 Deployment가 replicas: 3을 선언했는데 관리 대상 Pod가 2개만 남아 있다면 ReplicaSet 컨트롤러는 부족한 Pod를 생성하도록 조정한다. 독립 Pod는 Deployment 소속 Pod와 달리 삭제되거나 Node 장애로 사라졌을 때 자동으로 새 Pod를 만드는 별도 상위 컨트롤러가 없다.

## 7. Pod 내부 컨테이너 설계 패턴 — 강의 필기

| 유형 | 선언 위치 | 실행 방식 | 대표 활용 |
|---|---|---|---|
| App (Runtime) Container | `spec.containers` | 주 애플리케이션 실행 | 웹, API, 배치 |
| 일반 Init Container | `spec.initContainers` | 순서대로 실행하고 성공적으로 종료한 후 다음 단계로 진행 | 설정 준비, 파일 생성, 의존성 확인 |
| Sidecar Container | `spec.containers` 또는 네이티브 sidecar는 `spec.initContainers` + `restartPolicy: Always` | 주 컨테이너와 함께 동작 (네이티브 sidecar는 시작 순서 제어 가능) | 로그 수집, 프록시, 설정 동기화 |

일반 Init Container는 조건을 만족할 때까지 점검하는 스크립트를 실행할 수 있지만, 앱 시작을 허용하려면 성공적으로 종료해야 한다. Sidecar는 주 애플리케이션의 보조 기능을 분리하는 설계 패턴이다. 최신 Kubernetes는 네이티브 sidecar를 별도의 재시작 가능한 init container로 지원한다.

```text
Pod 시작
  ├─ 일반 Init: 초기화 실행 → 성공 종료
  ├─ 네이티브 Sidecar: 시작 ──────────────────┐
  └─ App Container:         시작 ──────────────┤
                                     Pod 종료 시 종료
```

### 복습용 YAML: 초기화, 로그 생성, Sidecar 로그 조회

아래는 공식 동작을 설명하기 위해 추가한 예제이며 강의에서 실제 실행한 결과는 아니다. `emptyDir` 볼륨을 통해 세 컨테이너가 동일한 로그 파일에 접근한다.

```yaml
apiVersion: v1
kind: Pod
metadata:
  name: pattern-demo
  namespace: lab-ns
spec:
  initContainers:
    - name: prepare
      image: busybox:1.36
      command: ['sh', '-c', 'echo initialized > /shared/app.log']
      volumeMounts:
        - name: logs
          mountPath: /shared
    - name: log-sidecar
      image: busybox:1.36
      restartPolicy: Always
      command: ['sh', '-c', 'tail -f /shared/app.log']
      volumeMounts:
        - name: logs
          mountPath: /shared
  containers:
    - name: app
      image: busybox:1.36
      command: ['sh', '-c', 'while true; do date >> /shared/app.log; sleep 5; done']
      volumeMounts:
        - name: logs
          mountPath: /shared
  volumes:
    - name: logs
      emptyDir: {}
```

예제를 파일 `pattern-demo.yaml`로 저장한 후 적용한다. `lab-ns`가 존재하고 네이티브 sidecar 기능을 지원하는 클러스터를 전제로 한다.

```bash
kubectl apply -f pattern-demo.yaml
kubectl get pod pattern-demo -n lab-ns -o wide
kubectl logs pattern-demo -n lab-ns -c prepare
kubectl logs pattern-demo -n lab-ns -c log-sidecar -f
```

## 8. Pod Network — 강의 필기

### Container-to-Container (동일 Pod)

일반적인 Linux Pod에서 컨테이너 런타임은 Pod Sandbox를 준비한다. containerd 기반 환경에서는 보통 Pause 컨테이너가 존재하며, 동일 Pod의 애플리케이션 컨테이너는 Sandbox의 Network Namespace를 함께 사용한다. Pod IP와 포트 공간이 공통이므로 같은 Pod 내부에서는 `localhost`로 통신할 수 있고, 같은 프로토콜·주소·포트를 충돌되게 바인딩할 수 없다.

```text
Node
 └─ Pod (하나의 공유 Network Namespace / Pod IP)
     ├─ Pause (Sandbox 유지)
     ├─ App Container :8080
     └─ Sidecar       :9090
         App → localhost:9090 → Sidecar
```

Pod IP는 일반 Pod에서 각 컨테이너마다 따로 부여되는 것이 아니라 Pod의 공유 네트워크에 할당된다. `hostNetwork: true` 등은 일반 모델과 구분해야 한다. 공유 네트워크가 모든 Linux Namespace의 공유를 의미하지는 않으며, 루트 파일시스템과 PID Namespace 등은 별도 설정에 따라 다르다.

### Pod-to-Pod (서로 다른 Pod)

```text
Node A                       Node B
Pod A → veth → CNI 라우팅 → veth → Pod B
Pod IP A                       Pod IP B
```

서로 다른 Pod는 각자의 IP를 가진다. Kubernetes의 일반 네트워크 모델은 정책에 의해 제한되지 않는 한 노드가 달라도 Pod IP 간 직접 통신을 제공한다. Calico 환경에서는 CNI가 네트워크 인터페이스와 IPAM 구성을 처리하고, 설정된 라우팅/데이터 플레인이 패킷 전달을 담당한다. 고정된 서비스 주소가 필요하면 Service를 사용한다. 

## 9. CKA 복습: kubectl Verbose 출력

강의에서 언급한 `kubectl get po --v=5`는 일반 조회 결과 외에도 클라이언트 디버깅 로그를 자세히 출력한다. `po`는 `pods`의 축약형이며, 옵션 앞에는 일반 하이픈 두 개(`--`)를 사용한다.

```bash
kubectl get po --v=5
kubectl get pods -n lab-ns --v=5
```

| 옵션 | 의미 |
|---|---|
| `--v=4` | 디버그 수준 로그 |
| `--v=5` | 추적(Trace) 수준 로그 |
| `--v=6` | 요청 리소스 정보 확인 |

높은 verbose 수준에서는 HTTP 요청 관련 상세 정보가 포함될 수 있으므로 공개 로그를 공유하기 전 민감 정보가 없는지 확인한다. 강의에서는 CKA 대비 항목으로 언급되었지만 실제 시험 출제 여부는 확인되지 않았다.

- [강의 추천 자료: kubectl 치트시트(한국어)](https://kubernetes.io/ko/docs/reference/kubectl/cheatsheet/)
- [Kubernetes 공식 kubectl Quick Reference](https://kubernetes.io/docs/reference/kubectl/quick-reference/)

## 10. 핵심 복습

- Namespace와 Context는 구분한다. `kubens`는 현재 컨텍스트를 유지한 채 기본 Namespace를 변경한다.
- Namespace는 관리 경계이지 자동 네트워크 격리가 아니다.
- Label은 리소스의 메타데이터, Selector는 Label을 고르는 조건이다.
- Service의 대상은 같은 Namespace에 있으며 Label이 일치하는 Pod를 EndpointSlice로 관리한다.
- `port`, `targetPort`, `containerPort`의 역할을 구분한다.
- Deployment → ReplicaSet → Pod → Container의 관리 계층과 kubelet의 역할을 구분한다.
- 일반 Init Container는 성공 종료 후 앱을 시작하고, Sidecar는 보조 기능을 함께 제공한다.
- 같은 Pod의 컨테이너는 Network Namespace를 공유하며, 서로 다른 Pod는 Pod IP를 통해 통신한다.
- `kubectl get po --v=5`는 CLI 추적 로그를 확인하는 복습 명령이다.

## 참고 자료

- [Kubernetes 공식 문서: Namespaces](https://kubernetes.io/docs/concepts/overview/working-with-objects/namespaces/)
- [Kubernetes 공식 문서: kubectl config set-context](https://kubernetes.io/docs/reference/kubectl/generated/kubectl_config/kubectl_config_set-context/)
- [kubectx / kubens 공식 저장소](https://github.com/ahmetb/kubectx)
- [Kubernetes 공식 문서: Recommended Labels](https://kubernetes.io/docs/concepts/overview/working-with-objects/common-labels/)
- [Kubernetes 공식 문서: Service](https://kubernetes.io/docs/concepts/services-networking/service/)
- [Kubernetes 공식 문서: Pods](https://kubernetes.io/docs/concepts/workloads/pods/)
- [Kubernetes 공식 문서: Controllers](https://kubernetes.io/docs/concepts/architecture/controller/)
- [Kubernetes 공식 문서: Deployments](https://kubernetes.io/docs/concepts/workloads/controllers/deployment/)
- [Kubernetes 공식 문서: ReplicaSet](https://kubernetes.io/docs/concepts/workloads/controllers/replicaset/)
- [Kubernetes 공식 문서: Init Containers](https://kubernetes.io/docs/concepts/workloads/pods/init-containers/)
- [Kubernetes 공식 문서: Sidecar Containers](https://kubernetes.io/docs/concepts/workloads/pods/sidecar-containers/)
- [Kubernetes 공식 문서: Cluster Networking](https://kubernetes.io/docs/concepts/services-networking/)
