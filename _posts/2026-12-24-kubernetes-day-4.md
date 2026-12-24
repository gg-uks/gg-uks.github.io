---
title: "Kubernetes 4일차: CKA · etcd Backup & Restore"
date: 2026-12-24 00:00:00 +0900
categories: [Kubernetes]
tags: [kubernetes, cka, etcd, etcdctl, etcdutl, backup, restore, tls, disaster-recovery]
study_order: 40
permalink: /posts/kubernetes-day-4/
---

[일차별 Kubernetes 학습 기록](/study/kubernetes/) · [Kubernetes 핵심 키워드](/library/kubernetes/) · [이전 3일차](/posts/kubernetes-day-3/) · [CKA 실습 문제집](/posts/cka-practice/)

## CKA 실습: etcd Backup & Restore

etcd는 Kubernetes API 리소스의 상태를 저장하는 분산 Key-Value 저장소다. 오늘은 수업 사진에 나온 명령어로 버전과 상태, 멤버를 확인하고 스냅샷을 생성·검증한 뒤 별도 디렉터리에 백업하는 과정을 정리한다. 사진 속 명령과 출력은 강의 시연이며, 직접 실행 여부 및 결과는 구분한다.

| 도구 / 명령 | 역할 |
| --- | --- |
| `etcdctl version` | CLI 버전 확인 |
| `endpoint health` | etcd 정상 동작 확인 |
| `member list` | 멤버 구성 확인 |
| `snapshot save` | 실행 중인 etcd의 스냅샷 백업 |
| `etcdutl snapshot status` | 스냅샷 메타데이터 확인 |
| `etcdutl snapshot restore` | etcd 3.6 이상에서 오프라인 복구 |

### 1. etcd 버전 확인

```bash
kubectl -n kube-system exec etcd-k8s-master -- etcdctl version
```

강의 출력: `etcdctl version: 3.7.0`, `API version: 3.7`.

### 2. etcd 설정 파일 확인

```bash
sudo vi /etc/kubernetes/manifests/etcd.yaml
```

`command` 및 볼륨 설정에서 endpoint, 인증서 경로, 데이터 디렉터리와 멤버 구성을 확인한다. 시험에서는 문제에서 지정한 경로와 실제 Pod 이름을 사용한다.

### 3. etcd 상태 확인 (Endpoint Health)

```bash
kubectl exec -it -n kube-system etcd-k8s-master -- etcdctl \
--endpoints=https://127.0.0.1:2379 \
--cacert=/etc/kubernetes/pki/etcd/ca.crt \
--cert=/etc/kubernetes/pki/etcd/peer.crt \
--key=/etc/kubernetes/pki/etcd/peer.key \
endpoint health
```

강의 출력: `https://127.0.0.1:2379 is healthy: successfully committed proposal: took = 8.498832ms`. `healthy`가 표시되면 해당 endpoint가 정상 동작하고 있음을 확인할 수 있다.

### 4. etcd 멤버 목록 확인 (Member List)

```bash
kubectl exec -it -n kube-system etcd-k8s-master -- etcdctl \
--endpoints=https://127.0.0.1:2379 \
--cacert=/etc/kubernetes/pki/etcd/ca.crt \
--cert=/etc/kubernetes/pki/etcd/peer.crt \
--key=/etc/kubernetes/pki/etcd/peer.key \
member list
```

멤버 ID, 상태, 이름, Peer URL(2380), Client URL(2379), Learner 여부를 확인한다. 강의에서 단일 멤버가 `started` 상태로 표시되었다.

### 5. etcd 스냅샷 백업

```bash
kubectl -n kube-system exec -it etcd-k8s-master -- etcdctl \
--endpoints=https://127.0.0.1:2379 \
--cacert=/etc/kubernetes/pki/etcd/ca.crt \
--cert=/etc/kubernetes/pki/etcd/server.crt \
--key=/etc/kubernetes/pki/etcd/server.key \
snapshot save /var/lib/etcd/snapshot.db
```

`--endpoints`는 접속 주소, `--cacert`는 CA 인증서, `--cert`와 `--key`는 TLS 인증서 및 대응하는 개인키다. 위 인증서 경로는 강의 기록이며, 실제 시험에서는 지정된 클라이언트 인증서를 사용한다.

### 6. 백업 파일 확인

```bash
sudo ls -lh /var/lib/etcd/
```

강의에서는 `member` 디렉터리와 7.2M 크기의 `snapshot.db`가 확인되었다. 기본 kubeadm 구성에서 해당 데이터 경로는 hostPath로 호스트에 연결되어 있다.

### 7. 스냅샷 상태 확인

```bash
kubectl -n kube-system exec -it etcd-k8s-master -- \
etcdutl snapshot status /var/lib/etcd/snapshot.db -w table
```

강의 출력:

| HASH | REVISION | TOTAL KEYS | TOTAL SIZE | VERSION |
| --- | ---: | ---: | ---: | --- |
| ae3d8799 | 135665 | 494 | 7.5 MB | 3.7.0 |

### 8. 백업 디렉터리 생성

```bash
mkdir $HOME/backup
```

### 9. 스냅샷 파일 날짜별 백업

```bash
sudo cp /var/lib/etcd/snapshot.db $HOME/backup/snapshot.db-$(date +%m-%d-%y)
```

### 10. kubeconfig 백업

```bash
sudo cp $HOME/.kube/config $HOME/backup
```

### 11. etcd 인증서 백업

```bash
sudo cp -r /etc/kubernetes/pki/etcd $HOME/backup
```

### 12. etcd 복구 (강의 사진 원문)

**주의: 다음은 강의 기록용 이전 버전 명령이며, etcd 3.7.0에서는 실행할 수 없다.**

```bash
kubectl -n kube-system exec -it etcd-k8s-master -- etcdctl \
--endpoints=127.0.0.1:2379 \
--cacert=/etc/kubernetes/pki/etcd/ca.crt \
--cert=/etc/kubernetes/pki/etcd/server.crt \
--key=/etc/kubernetes/pki/etcd/server.key \
snapshot restore /var/lib/etcd/snapshot.db
```

강의 주석: 다른 경로의 backup 경로와 파일명을 넣어야 함. `kubectl exec`의 파일 경로는 컨테이너 내부 기준이므로 호스트의 외부 백업 경로가 자동으로 보이는 것은 아니다. 최신 사진에서는 `sh -c`와 `ETCDCTL_API=3`이 빠졌다.

## 버전별 차이와 복구 시 주의사항 (공식 문서 추가 확인)

| 기능 | etcd 3.5 이하 (v3 API) | etcd 3.6 이상 |
| --- | --- | --- |
| 백업 | `etcdctl snapshot save` | `etcdctl snapshot save` |
| 스냅샷 검증 | `etcdctl snapshot status` | `etcdutl snapshot status` |
| 복구 | `etcdctl snapshot restore` | `etcdutl snapshot restore` |

호환되는 etcdutl이 호스트에 설치되어 있고 백업 파일을 읽을 수 있을 때의 기본 문법(추가 참고, 미실행):

```bash
sudo etcdutl snapshot restore /var/lib/etcd/snapshot.db \
--data-dir=/var/lib/etcd-restore
```

이는 복구 명령의 기본 문법일 뿐 실제 클러스터 복구 전체 절차는 아니다. 복구 전 API Server 및 etcd를 중지하고 기존 멤버 이름과 Peer URL 등 설정에 맞추어 복원한 다음 etcd Static Pod의 hostPath 및 kubeadm 설정을 변경하고 제어 구성 요소를 재기동하여 리소스를 검증한다. Kubernetes의 informer 캐시 일관성을 위해 `--bump-revision` 및 `--mark-compacted` 옵션도 검토한다.

스냅샷, kubeconfig, 인증서 개인키는 중요한 클러스터 정보가 포함될 수 있으므로 공개 저장소에 업로드하지 않고 접근 권한을 제한한다. 운영 환경은 별도 백업 서버에 암호화하여 보관한다. etcd 스냅샷은 PV 데이터나 외부 애플리케이션 DB의 백업을 대체하지 않는다.

## 참고 문서

- [Kubernetes: Operating etcd clusters](https://kubernetes.io/docs/tasks/administer-cluster/configure-upgrade-etcd/)
- [etcd 3.7: Disaster recovery](https://etcd.io/docs/v3.7/op-guide/recovery/)
- [etcd 3.6 변경사항](https://etcd.io/blog/2025/announcing-etcd-3.6/)
