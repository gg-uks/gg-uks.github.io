---
title: "Kubernetes 5일차: Namespace · kubens · Label과 Service"
date: 2026-12-28 00:00:00 +0900
categories: [Kubernetes]
tags: [kubernetes, namespace, kubens, kubeconfig, labels, selector, service, endpointslice]
study_order: 50
permalink: /posts/kubernetes-day-5/
---

[일차별 Kubernetes 학습 기록](/study/kubernetes/) · [Kubernetes 핵심 키워드](/library/kubernetes/) · [이전 4일차](/posts/kubernetes-day-4/) · [GitHub 실습 자료](https://github.com/gg-uks/kubernetes_Project/tree/main/study/day-05)
## 학습 목표

Namespace의 범위와 kubeconfig의 컨텍스트를 구분하고, `kubens`로 기본 Namespace를 바꾸는 방법을 정리한다. 5일차 노션에 남은 직접 실습 기록은 kubens 설치 및 현재 Namespace 확인이다. Label·Service는 같은 날의 복습용 추가 예제이며, 실제 수행 결과와 구분한다.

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
kubectl apply -f pod-service.yaml  # GitHub 예제 YAML을 내려받은 디렉터리에서
kubectl -n day5-lab get pods --show-labels
kubectl -n day5-lab wait --for=condition=Ready pod/day5-web --timeout=120s
kubectl -n day5-lab get svc
kubectl -n day5-lab get endpointslice -l kubernetes.io/service-name=day5-web-svc -o wide
kubectl -n day5-lab port-forward svc/day5-web-svc 18080:8080
# 다른 터미널에서
curl http://127.0.0.1:18080/
```

예상 결과: Service 포트 8080이 이름 `http`로 지정된 Pod의 80번 포트와 연결되고, Nginx 기본 페이지가 반환된다. 실제 실행 결과가 아니므로 실습 후 확인한다. port-forward는 연결 확인용이며 ClusterIP 데이터 플레인의 트래픽 분산 전체를 검증하는 것은 아니다.

## 6. 핵심 복습

- Namespace와 Context는 구분한다. `kubens`는 현재 컨텍스트를 유지한 채 기본 Namespace를 변경한다.
- Namespace는 관리 경계이지 자동 네트워크 격리가 아니다.
- Label은 리소스의 메타데이터, Selector는 Label을 고르는 조건이다.
- Service의 대상은 같은 Namespace에 있으며 Label이 일치하는 Pod를 EndpointSlice로 관리한다.
- `port`, `targetPort`, `containerPort`의 역할을 구분한다.

## 참고 자료

- [Kubernetes 공식 문서: Namespaces](https://kubernetes.io/docs/concepts/overview/working-with-objects/namespaces/)
- [Kubernetes 공식 문서: kubectl config set-context](https://kubernetes.io/docs/reference/kubectl/generated/kubectl_config/kubectl_config_set-context/)
- [kubectx / kubens 공식 저장소](https://github.com/ahmetb/kubectx)
- [Kubernetes 공식 문서: Recommended Labels](https://kubernetes.io/docs/concepts/overview/working-with-objects/common-labels/)
- [Kubernetes 공식 문서: Service](https://kubernetes.io/docs/concepts/services-networking/service/)
