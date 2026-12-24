---
title: "강의 필기 정리 · Kubernetes 클러스터와 운영 실습"
date: 2026-12-24 00:00:00 +0900
categories: [Kubernetes]
tags: [lecture-notes, kubernetes, kubeadm, containerd, calico, rbac, coredns, cka, storage]
study_order: 5
permalink: /posts/lecture-notes-kubernetes/
---

[강의 필기 전체 목차](/posts/bootcamp-study-index/) · [Kubernetes 학습 기록](/study/kubernetes/) · [기술 서재](/library/kubernetes/) · [CKA 문제집](/posts/cka-practice/)

Kubernetes 강의 원본을 구축 준비부터 Pod/Service, Calico, 운영 도구, 노드 수명주기, DNS 검증 및 Control Plane 내부 동작과 etcd 백업·복구 실습으로 정리한다. 일차별 상세 기록은 유지하며 로그인 정보, 인증 데이터, 실제 접속 주소는 공개하지 않는다.

## 1. 아키텍처와 역할

| 구성요소 | 역할 |
| --- | --- |
| API Server | 리소스 조회·변경 중심 API |
| etcd | API 객체 상태 저장 |
| Scheduler | 배치할 노드 선택 |
| Controller Manager | 선언 상태와 실제 상태의 차이 조정 |
| kubelet | 노드에서 Pod 실행·상태 보고 |
| containerd | CRI 호환 런타임 |
| CNI | Pod 네트워크 설정 |
| kube-proxy | Service 전달 규칙 구성 |
| CoreDNS | 서비스와 Pod DNS 이름 해석 |

Docker Engine은 이미지 빌드와 컨테이너 실행에 활용하고 Kubernetes는 오케스트레이션을 담당한다. containerd처럼 CRI 호환 런타임을 이용하면 Docker Engine 전체를 설치할 필요는 없다.

## 2. 모든 노드의 구축 준비

### Swap 및 시간 동기화

~~~bash
sudo swapoff -a
swapon --show
free -m
sudo apt install ntpsec
sudo systemctl enable --now ntpsec
ntpq -p
timedatectl
~~~

강의에서는 swapoff 서비스와 /etc/fstab 설정을 통해 재부팅 후 swap을 끄는 방법을 다뤘다. cron @reboot와 같은 작업을 중복 등록할 필요는 없다. 최근 버전에서는 kubelet swap 정책을 설정할 수 있으므로 환경별 가이드를 확인한다. 시간 동기화는 TLS 인증서와 로그·분산 구성의 시간 기준을 맞춘다. 방화벽을 통째로 끄기보다는 필요한 포트만 허용한다.

### 커널 모듈 및 forwarding

~~~bash
sudo modprobe overlay
sudo modprobe br_netfilter
~~~

/etc/modules-load.d/containerd.conf:

~~~text
overlay
br_netfilter
~~~

/etc/sysctl.d/99-kubernetes-cri.conf:

~~~text
net.bridge.bridge-nf-call-iptables = 1
net.ipv4.ip_forward = 1
net.bridge.bridge-nf-call-ip6tables = 1
~~~

~~~bash
sudo sysctl --system
sysctl net.ipv4.ip_forward
~~~

overlay는 계층형 파일시스템, br_netfilter는 브리지 패킷과 netfilter 처리, IP forwarding은 노드의 패킷 전달에 관련된다. CNI 구성별 필요 여부를 검토한다. 강의에서 forwarding 미설정 시 kubeadm 사전 검사에 실패하는 경우를 확인했다.

## 3. Containerd 및 패키지 준비

강의에서 기본 config.toml을 생성하고 runc의 SystemdCgroup을 true로 수정했다. 이미 운영 중인 설정을 덮어쓰기 전에 백업하고 containerd 1.x/2.x 테이블 구조를 확인한다.

~~~bash
containerd --version
grep -n SystemdCgroup /etc/containerd/config.toml
sudo systemctl restart containerd
sudo systemctl enable containerd
systemctl status containerd
~~~

kubelet 및 런타임의 cgroup driver를 일치시키기 위한 설정이다. 원문에는 1.38 표제, v1.37.1 패키지 설치 로그와 kubeadm init에서 v1.37.4가 선택된 로그가 함께 있다. 같은 버전이라고 단정하지 않고 사용 중인 버전을 각각 확인한다.

~~~bash
apt-cache policy kubeadm kubelet kubectl
# 수업 패키지 버전 예시, 해당 저장소에 존재하는지 먼저 확인
sudo apt-get install -y kubelet=1.37.1-1.1 kubeadm=1.37.1-1.1 kubectl=1.37.1-1.1
sudo apt-mark hold kubelet kubeadm kubectl
kubeadm version
kubelet --version
kubectl version --client
~~~

신규 설치에서는 공식 키링·버전별 저장소 절차를 따른다. Docker 그룹도 높은 권한을 제공하므로 필요한 사용자에만 부여한다.

## 4. Control Plane 초기화 및 Worker 가입

복제한 VM은 hostname·IP 중복을 제거한다. Pod CIDR, Service CIDR, 노드망 및 기존 외부 네트워크가 겹치지 않게 설계한다. 수업의 Service CIDR은 RFC1918 사설 주소가 아니므로 신규 환경에 그대로 적용하지 않는다.

~~~bash
# 예시: 실제 Control Plane 주소, CNI 대역 및 Service 대역에 맞춰 변경
# sudo kubeadm init --apiserver-advertise-address=<CONTROL_PLANE_IP> \
#   --pod-network-cidr=10.244.0.0/16 --service-cidr=10.96.0.0/12
mkdir -p "$HOME/.kube"
sudo cp -i /etc/kubernetes/admin.conf "$HOME/.kube/config"
sudo chown "$(id -u):$(id -g)" "$HOME/.kube/config"
~~~

kubeadm init은 인증서, kubeconfig, Static Pod 매니페스트, bootstrap 정보를 생성한다. CNI 미설치 시 노드 NotReady 및 CoreDNS Pending이 발생할 수 있다. 각 Worker는 init 출력의 join 명령으로 가입한다.

~~~bash
# 필요 시 Control Plane에서 join 명령 발급 (출력 비공개)
sudo kubeadm token create --print-join-command
sudo kubeadm token list
kubectl get nodes -o wide
kubectl get pods -A
~~~

강의에서는 만료되지 않는 ttl 0 토큰도 발급했지만, 운영에서는 짧은 유효기간을 부여하고 불필요한 토큰을 폐기한다.

| 주요 포트 | 역할 |
| --- | --- |
| 6443 | API Server |
| 2379 / 2380 | etcd client / peer |
| 10250 | kubelet API |
| 10257 / 10259 | controller-manager / scheduler |
| 10256 | kube-proxy healthz (구성에 따라 다름) |

## 5. Calico, IPAM, BIRD

강의에서는 Calico v3.33.1 적용 후 4대 노드 Ready 상태를 확인했다. 설치 전 Kubernetes 및 Calico 버전 호환성, IPPool, 접근 정책을 확인한다.

~~~bash
kubectl -n kube-system get ds
kubectl -n kube-system get po -o wide | grep calico
kubectl -n kube-system exec calicoctl -- calicoctl ipam show
kubectl -n kube-system exec calicoctl -- calicoctl ipam show --show-blocks
~~~

호환되는 calicoctl Pod가 준비되어 있다는 전제의 명령이다. 강의에서 사용한 이전 버전 아카이브 매니페스트는 신규 배포 전에 권한 및 호환성 검증이 필요하다.

강의 결과: /12 Pool에 약 1,048,576개 주소, 사용량 17개. 4개 /26 블록은 64개 주소씩 보유하며 사용량 1, 6, 5, 5로 합계 17개였다. 실제 할당은 환경에 따라 달라진다.

~~~bash
kubectl -n kube-system get pods -l k8s-app=calico-node
# BIRD 모드인 경우 실제 Pod 이름으로 실행
# kubectl -n kube-system exec POD_NAME -c calico-node -- birdcl show protocols
# kubectl -n kube-system exec POD_NAME -c calico-node -- birdcl show route
ip route
~~~

강의 BIRD 출력은 3개의 BGP mesh peer가 Established였고 remote /26 경로가 교환됨을 보여 주었다. IPAM은 주소 할당, veth pair는 실제 네트워크 연결, BGP는 도달 가능한 경로 광고, Felix는 라우팅 및 정책 규칙 관리와 관련된다. 실제 패킷은 Linux 커널 데이터 경로를 따른다. tunl0은 IP-in-IP 구성에서 사용한다. Calico 모든 모드가 BGP를 사용하지는 않으며 Istio는 서비스 메시로 기본 CNI와 동일한 역할이 아니다.

## 6. Pod와 Service

~~~bash
kubectl create namespace lab-ns
kubectl -n lab-ns run myweb --image=nginx:1.31.1-alpine
kubectl -n lab-ns get po -o wide
kubectl -n lab-ns get po myweb -o yaml
kubectl -n lab-ns expose pod myweb --name=myweb-svc \
  --type=NodePort --port=8001 --target-port=80
kubectl -n lab-ns get po,svc -o wide --show-labels
kubectl -n lab-ns describe svc myweb-svc
kubectl -n lab-ns get endpointslice -l kubernetes.io/service-name=myweb-svc
~~~

이미지 태그는 강의 기록이며 실제 사용 가능 여부와 보안 상태를 확인한다. 강의 출력의 NodePort는 32095였다. 현재 NodePort를 조회하고 실제 Node IP 및 해당 포트로 접근한다.

| 항목 | 의미 |
| --- | --- |
| Pod IP | 재생성 시 달라질 수 있는 Pod 네트워크 주소 |
| ClusterIP | Service의 안정적 내부 가상 주소 |
| port | Service 접속 포트 |
| targetPort | 대상 애플리케이션 포트 |
| nodePort | NodePort Service의 노드 접속 포트 |

EndpointSlice Controller는 selector와 일치하는 백엔드를 동기화하고 kube-proxy는 API 리소스를 감시해 전달 규칙을 구성한다.

## 7. CLI와 런타임 진단

~~~bash
kubectl api-resources
kubectl get pods -A -o wide
kubectl describe pod -n lab-ns myweb
alias pall='kubectl get pods -A -o wide'
sudo crictl --runtime-endpoint unix:///run/containerd/containerd.sock pods
~~~

강의에서 crictl 기본 endpoint 탐색 경고가 발생했다. 소켓 경로는 containerd 환경 예시이며 /etc/crictl.yaml에 실제 런타임 endpoint를 설정한다. kubectl은 API 리소스, crictl은 노드의 Pod sandbox 및 컨테이너 상태를 확인한다.

## 8. 운영 UI와 스토리지

| 도구 | 강의 활용 |
| --- | --- |
| Dashboard | 리소스 UI, TLS 및 RBAC |
| Portainer | 워크로드 관리 UI |
| Prometheus / Grafana | 관제 데이터·시각화 |
| k9s | 터미널 기반 클러스터 탐색 |
| FreeLens / Headlamp / Chaterm / Aptakube | 관리 UI 비교 |

Dashboard v2.7.0 매니페스트, cluster-admin ServiceAccount 및 관리자 인증서/토큰 발급은 과거 실습 기록이다. 신규 환경에 낡은 Dashboard나 넓은 권한을 그대로 배포하지 않는다. 토큰·관리자 kubeconfig·인증서 개인키는 공개하지 않고 최소 권한 RBAC를 사용한다.

Portainer 실습에서는 Worker의 /DATA1 경로와 10Gi local PV를 구성하려 했다. PV는 클러스터 범위 리소스이므로 namespace를 붙이지 않는다. local PV에는 nodeAffinity와 PVC/StorageClass의 일치가 중요하며 노드 간 자동 복제는 제공되지 않는다. 아래는 원문을 수정한 복습 예시다.

~~~yaml
apiVersion: v1
kind: PersistentVolume
metadata:
  name: lab-local-pv
spec:
  capacity:
    storage: 10Gi
  accessModes:
    - ReadWriteOnce
  persistentVolumeReclaimPolicy: Retain
  storageClassName: local-static
  local:
    path: /DATA1
  nodeAffinity:
    required:
      nodeSelectorTerms:
        - matchExpressions:
            - key: kubernetes.io/hostname
              operator: In
              values: [k8s-node1]
~~~

해당 Worker에서 경로를 준비하고 적절한 StorageClass·PVC·워크로드를 연결한 후 바인딩과 재시작 지속성을 검증한다. 위 예시는 단독으로 완전한 Portainer 배포가 아니다.

~~~bash
kubectl get pv
kubectl -n portainer get pvc,po,svc -o wide
kubectl -n monitoring get pods,svc -o wide
k9s version
~~~

## 9. Node.js 이미지 빌드 및 Pod 실행

수업에서 Node.js HTTP 서버를 Docker 이미지로 빌드한 뒤 레지스트리에 등록하고 Pod로 실행하였다. 다음은 공개용으로 다시 구성한 코드 예시다.

~~~javascript
const http = require('http');
http.createServer((_req, res) => {
  res.setHeader('Content-Type', 'text/plain');
  res.end('Welcome to Kubernetes!\n');
}).listen(8000);
~~~

~~~dockerfile
FROM node:22-slim
WORKDIR /app
COPY runapp.js .
EXPOSE 8000
CMD ["node", "runapp.js"]
~~~

~~~bash
docker build -t example/mynode:1.0 .
docker run --rm -d --name lab-node -p 8000:8000 example/mynode:1.0
curl http://localhost:8000
docker stop lab-node
# 권한 있는 레지스트리에 실제 이미지 이름으로 push 후:
# kubectl -n lab-ns run mynode-pod --image=REGISTRY/OWNER/mynode:1.0 --port=8000
~~~

원문의 Node.js 21 대신 지원 버전 예시를 사용했다. 실제 배포에는 보안 업데이트가 적용된 이미지 및 digest를 검토한다. EXPOSE는 이미지 메타데이터이며 호스트 포트를 자동으로 게시하지 않는다.

## 10. Worker 노드 수명주기

강의에서는 추가 Worker를 join 후 Ready 확인, drain, delete node, 대상 Worker reset 순으로 제거하였다.

~~~bash
kubectl get nodes
kubectl get pods -A -o wide --field-selector spec.nodeName=k8s-node4
# 유지보수용 drain
kubectl drain k8s-node4 --ignore-daemonsets
# 유지보수 완료 후 다시 사용할 경우
kubectl uncordon k8s-node4
~~~

영구 제거라면 워크로드 및 PV의 가용성을 점검하고 drain 성공 후 Control Plane에서 kubectl delete node, 해당 Worker에서 kubeadm reset을 수행한다. 원문의 --force, --delete-emptydir-data는 관리되지 않는 Pod나 임시 데이터가 사라질 수 있어 조건을 확인한 후에만 적용한다. 단순 NotReady 복구 과정에서 kubeadm reset을 기본 명령으로 사용하지 않는다.

## 11. CKA · CoreDNS 검증

~~~bash
kubectl -n kube-system get po,svc -l k8s-app=kube-dns -o wide
kubectl -n kube-system get endpointslice -l kubernetes.io/service-name=kube-dns
kubectl -n kube-system logs -l k8s-app=kube-dns --tail=50
kubectl -n lab-ns create deployment redis-dns --image=redis --replicas=1
kubectl -n lab-ns expose deployment redis-dns --name=redis-dns-svc --port=6379 --target-port=6379
kubectl -n lab-ns get deploy,po,svc -o wide
~~~

강의에서 Pod IP와 ClusterIP를 각각 nslookup으로 역방향 조회해 DNS 이름이 반환되는 것을 확인했다. 시험에서 결과를 파일에 저장하는 경우 현재 주소를 먼저 조회하고 -t를 제외한 다음 지정된 경로에 저장한다.

~~~bash
POD_IP=$(kubectl -n lab-ns get pod -l app=redis-dns -o jsonpath='{.items[0].status.podIP}')
SVC_IP=$(kubectl -n lab-ns get svc redis-dns-svc -o jsonpath='{.spec.clusterIP}')
kubectl run dns-pod --image=busybox --restart=Never --rm -i -- nslookup "$POD_IP" > dns-verify.txt
kubectl run dns-svc --image=busybox --restart=Never --rm -i -- nslookup "$SVC_IP" > dns-verify-svc.txt
cat dns-verify.txt dns-verify-svc.txt
~~~

PTR 반환값은 CoreDNS 설정과 현재 Service/Pod 연결에 따라 달라진다. DNS 검증과 Redis 애플리케이션 TCP 연결 검증은 별개다.

## 12. API Server · 중앙 제어 허브

강의에서 kube-apiserver를 Hub로 이해했다. kubectl, kubelet, Scheduler, Controller Manager는 Kubernetes API를 통해 리소스 상태를 조회하고 변경한다. API Server는 일반적인 Kubernetes 객체를 etcd에 영속화하는 중개자이며, 클라이언트나 스케줄러가 etcd를 직접 조작하지 않는다. Pod 간 애플리케이션 트래픽까지 API Server를 경유하는 것은 아니다.

| 개념 | 역할 |
| --- | --- |
| SSOT (Single Source of Truth) | etcd에 저장된 Kubernetes API 객체 상태를 기준으로 일관성 유지 |
| resourceVersion | 객체 변경을 감지하고 낙관적 동시성 제어에 활용 |
| Watch cache | 요청 종류와 버전 조건에 따라 캐시된 객체 상태를 제공해 etcd 조회 부담 완화 |
| List / Watch | 현재 객체 상태를 읽고 이후 변경 이벤트를 구독 |

### API 요청 처리 순서

1. 전송: HTTPS/TLS로 API 연결을 보호한다.
2. 인증(Authentication): 요청자의 신원을 확인한다.
3. 인가(Authorization): 해당 리소스에 요청한 동작을 수행할 권한을 확인한다.
4. 승인(Admission): 해당하는 변경 요청에 대해 Mutating(변형), Validating(검증) 단계를 거친다.
5. 영속화: 승인된 리소스 변경을 etcd에 저장한다.
6. 응답: 처리 결과를 클라이언트에 반환한다.

GET/LIST와 같은 조회 요청은 객체를 변경하지 않으므로 일반적인 변경 승인·저장 과정을 거치지 않는다. API Server도 메모리 캐시 등을 유지하지만 etcd를 대신하는 영속 저장소는 아니다.

### REST API 직접 조회 (강의 원본)

~~~bash
kubectl api-resources
kubectl get --raw /api/v1
kubectl get --raw /apis/apps
kubectl get --raw /api/v1/pods
kubectl get --raw /api/v1/namespaces/lab-ns/pods/mynode-pod
~~~

| API 경로 | 조회 대상 |
| --- | --- |
| /api/v1 | Core API v1의 리소스 정보 |
| /apis/apps | apps API 그룹 정보 |
| /api/v1/pods | 전체 네임스페이스의 Pod 목록 |
| /api/v1/namespaces/lab-ns/pods/mynode-pod | lab-ns의 특정 Pod |

조회는 현재 kubeconfig의 인증·인가 권한을 따른다.

## 13. etcd · 클러스터 상태 저장소

etcd는 일관성을 제공하는 분산 Key-Value 저장소다. 스토리지 백엔드로 bbolt(B+ tree 기반)를 사용한다. Kubernetes API 객체의 선언 상태와 보고된 상태를 저장하며, 컨테이너 이미지나 PV의 실제 애플리케이션 데이터까지 백업하는 것은 아니다.

| 관리 항목 | 설명 |
| --- | --- |
| Backup / Restore | 스냅샷을 저장하고 장애 시 상태를 복구 |
| 암호화 | TLS로 전송 보호, API Server의 저장 시 암호화 설정으로 지정된 리소스 보호 |
| Stacked etcd | Control Plane 노드에 etcd 멤버를 함께 배치 |
| External etcd | Control Plane과 별도 노드에 etcd 배치 |

## 14. CKA 실습 · etcd Backup & Restore

아래 명령은 2026-12-24 갱신된 강의 필기의 순서와 옵션을 유지했다. 실습 Pod 이름은 강의의 k8s-master 기준이다. 실제 환경의 Pod 이름이 다르면 조회 후 그 이름을 사용한다.

### 1) etcdctl 버전 확인

~~~bash
kubectl -n kube-system exec etcd-k8s-master -- etcdctl version
~~~

강의 출력:

~~~text
etcdctl version: 3.7.0
API version: 3.7
~~~

### 2) etcd 매니페스트 확인

~~~bash
sudo vi /etc/kubernetes/manifests/etcd.yaml
~~~

endpoint, TLS 인증서 경로, 데이터 디렉터리와 볼륨 마운트를 확인한다. 조회 목적이라면 내용 변경 없이 종료한다.

### 3) Endpoint Health

~~~bash
kubectl exec -it -n kube-system etcd-k8s-master -- etcdctl \
  --endpoints=https://127.0.0.1:2379 \
  --cacert=/etc/kubernetes/pki/etcd/ca.crt \
  --cert=/etc/kubernetes/pki/etcd/peer.crt \
  --key=/etc/kubernetes/pki/etcd/peer.key \
  endpoint health
~~~

강의에서는 endpoint가 healthy로 응답했다.

### 4) Member List

~~~bash
kubectl exec -it -n kube-system etcd-k8s-master -- etcdctl \
  --endpoints=https://127.0.0.1:2379 \
  --cacert=/etc/kubernetes/pki/etcd/ca.crt \
  --cert=/etc/kubernetes/pki/etcd/peer.crt \
  --key=/etc/kubernetes/pki/etcd/peer.key \
  member list
~~~

멤버 ID, 시작 상태, 이름, peer URL(2380), client URL(2379), learner 여부를 확인한다. 강의 결과는 started 상태의 단일 멤버이며 실제 접속 주소는 공개하지 않는다.

### 5) Snapshot Save

~~~bash
kubectl -n kube-system exec -it etcd-k8s-master -- etcdctl \
  --endpoints=https://127.0.0.1:2379 \
  --cacert=/etc/kubernetes/pki/etcd/ca.crt \
  --cert=/etc/kubernetes/pki/etcd/server.crt \
  --key=/etc/kubernetes/pki/etcd/server.key \
  snapshot save /var/lib/etcd/snapshot.db
~~~

### 6) 백업 파일 확인

~~~bash
sudo ls -lh /var/lib/etcd/
~~~

강의에서 member 디렉터리와 snapshot.db(7.2M)를 확인했다. 컨테이너 경로가 호스트의 /var/lib/etcd와 연결되어 있는 실습 환경이다.

### 7) Snapshot Status

~~~bash
kubectl -n kube-system exec -it etcd-k8s-master -- \
  etcdutl snapshot status /var/lib/etcd/snapshot.db -w table
~~~

| HASH | REVISION | TOTAL KEYS | TOTAL SIZE | VERSION |
| --- | ---: | ---: | ---: | --- |
| ae3d8799 | 135665 | 494 | 7.5 MB | 3.7.0 |

위 표는 강의에서 제공된 결과이며 새로운 실행 결과가 아니다. 파일 크기는 출력 단위에 따라 다르게 표시될 수 있다.

### 8) 백업 디렉터리와 파일 보관

~~~bash
mkdir $HOME/backup
sudo cp /var/lib/etcd/snapshot.db $HOME/backup/snapshot.db~$(date +%m-%d-%y)
sudo cp $HOME/.kube/config $HOME/backup
sudo cp -r /etc/kubernetes/pki/etcd $HOME/backup
~~~

파일명에 날짜를 붙인 스냅샷과 kubeconfig, etcd 인증서를 별도로 보관한다. 원본에는 물결표(~)가 들어간다. 스냅샷, kubeconfig 및 개인키에는 민감 정보가 포함될 수 있으므로 접근 권한을 제한하고 안전한 외부 백업 저장소에 보관한다.

### 9) Restore (강의 원본 기록 · 실행용 아님)

~~~bash
kubectl -n kube-system exec -it etcd-k8s-master -- etcdctl \
--endpoints=127.0.0.1:2379 \
--cacert=/etc/kubernetes/pki/etcd/ca.crt \
--cert=/etc/kubernetes/pki/etcd/server.crt \
--key=/etc/kubernetes/pki/etcd/server.key \
snapshot restore /var/lib/etcd/snapshot.db
~~~

강의 메모: 다른 경로의 backup 경로와 파일명을 넣어야 함.

**버전 차이:** 필기에는 위 복구 명령이 적혀 있지만 etcd 3.6 이상에서는 복구에 etcdutl을 사용한다. 실제 복구에서는 동작 중인 클러스터를 그대로 둔 채 원본 복구 명령을 실행하지 않는다.

- 기존 스냅샷, 매니페스트, 인증 정보와 데이터 디렉터리를 안전하게 보존한다.
- 모든 API Server 인스턴스를 중지하고 etcd 재시작을 제어할 수 있도록 준비한다.
- 호환 버전의 etcdutl이 준비된 환경에서 스냅샷을 새 데이터 디렉터리로 복원한다. Kubernetes의 Watch 캐시 일관성을 위해 적절한 revision bump 및 mark-compacted 옵션을 검토한다.
- 멤버 이름·피어 URL·클러스터 구성과 매니페스트의 data-dir/hostPath 연결을 실제 환경에 맞춘 뒤 etcd를 시작하고 API Server 및 관련 제어 구성요소를 재시작한다.
- etcd health, member list, 노드 및 Kubernetes 객체 상태를 검증한다.

실제로 지정할 경로와 멤버 옵션은 환경마다 다르다. 상세 절차는 [etcd 재해 복구 문서](https://etcd.io/docs/v3.7/op-guide/recovery/) 및 [Kubernetes etcd 운영 가이드](https://kubernetes.io/docs/tasks/administer-cluster/configure-upgrade-etcd/)를 참고한다. 강의 기록에는 실제 복구 완료 결과가 없으므로 성공했다고 단정하지 않는다.

## 15. kube-scheduler · 노드 배치 결정

Scheduler는 Pod를 실행할 노드를 선택하며 컨테이너를 직접 생성하지 않는다. API Server를 감시해 아직 배치되지 않은 Pod를 스케줄링 큐에 넣는다. 일반적으로 spec.nodeName이 이미 지정된 Pod는 기본 Scheduler의 선택 과정을 거치지 않는다.

| 단계 | 역할 |
| --- | --- |
| Queue | 스케줄링 대상 Pod의 처리 순서 관리 |
| Filtering | 리소스 요청량, 노드 조건, NoSchedule taint와 toleration, 볼륨 조건 등으로 불가능한 노드 제외 |
| Scoring | 적합한 노드들의 점수를 계산하고 최적의 노드 선택 |
| Binding | 결정된 노드를 API Server에 통보해 Pod에 연결 |

강의의 0~10점은 이해를 위한 설명이다. 실제 플러그인의 점수 범위와 가중합은 스케줄링 프레임워크 설정에 따라 이해해야 한다. 스케줄링 사이클은 순차적으로 처리될 수 있으며 바인딩 사이클은 겹쳐 실행될 수 있다.

~~~text
Pod 생성 요청 → API Server → etcd에 미배정 Pod 저장
                         ↓ Watch
                    Scheduler
              Queue → Filter → Score → Bind
                         ↓
                    API Server → etcd
                         ↓ Watch
                     대상 노드 kubelet → 컨테이너 실행
~~~

## 16. kube-controller-manager · 자동 상태 조정

Controller Manager는 여러 컨트롤러의 제어 루프를 실행한다. API Server를 통해 상태를 관찰하고 선언된 상태와 실제 상태가 맞아지도록 조정한다.

~~~text
Watch / 관찰 → Desired State와 Actual State 비교
                      ↓
             차이가 있으면 API 요청으로 조치
                      ↓
                    반복
~~~

예를 들어 Deployment의 replicas가 3으로 선언되어 있는데 Pod가 줄면, Deployment 및 ReplicaSet 컨트롤러가 필요한 객체를 조정한다. Scheduler가 새 Pod의 배치 노드를 결정하고 kubelet이 해당 노드에서 실행한다.

| 구성요소 | 핵심 구분 |
| --- | --- |
| API Server | 중앙 API 요청 처리 |
| etcd | 영속적인 객체 상태 저장 |
| Scheduler | 미배정 Pod의 실행 위치 결정 |
| Controller Manager | 선언 상태와 실제 상태를 조정 |
| kubelet | 노드에서 Pod 실행 및 상태 보고 |

## 17. 상세 학습 기록

- [1일차: 구축 준비](/posts/kubernetes-day-1/)
- [2일차: Pod 및 Service](/posts/kubernetes-day-2/)
- [3일차: TLS, RBAC, Scheduler, Calico](/posts/kubernetes-day-3/)
- [4일차: etcd Backup & Restore](/posts/kubernetes-day-4/)
- [CKA 실습 문제집](/posts/cka-practice/)

## 참고

- [Installing kubeadm](https://kubernetes.io/docs/setup/production-environment/tools/kubeadm/install-kubeadm/)
- [Container runtimes](https://kubernetes.io/docs/setup/production-environment/container-runtimes/)
- [Kubernetes Service](https://kubernetes.io/docs/concepts/services-networking/service/)
- [Persistent Volumes](https://kubernetes.io/docs/concepts/storage/persistent-volumes/)
- [DNS for Services and Pods](https://kubernetes.io/docs/concepts/services-networking/dns-pod-service/)
- [Safely Drain a Node](https://kubernetes.io/docs/tasks/administer-cluster/safely-drain-node/)
- [Kubernetes API Concepts](https://kubernetes.io/docs/reference/using-api/api-concepts/)
- [Kubernetes API 접근 제어](https://kubernetes.io/docs/concepts/security/controlling-access/)
- [Kubernetes Scheduler](https://kubernetes.io/docs/concepts/scheduling-eviction/kube-scheduler/)
- [Scheduling Framework](https://kubernetes.io/docs/concepts/scheduling-eviction/scheduling-framework/)
- [Controllers](https://kubernetes.io/docs/concepts/architecture/controller/)
- [etcd Disaster Recovery](https://etcd.io/docs/v3.7/op-guide/recovery/)
- [Operating etcd clusters for Kubernetes](https://kubernetes.io/docs/tasks/administer-cluster/configure-upgrade-etcd/)
