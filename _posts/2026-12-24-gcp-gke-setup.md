---
title: "GCP 실습 01 · 프로젝트 구성, GKE 생성 및 Google Cloud CLI 연결"
date: 2026-12-24 00:00:00 +0900
categories: [GCP]
tags: [gcp, gke, kubernetes, gcloud, cloud, iam]
study_order: 1
permalink: /posts/gcp-gke-setup/
---

[학습 기록 목차](/study/) · [로컬 Kubernetes 학습 기록](/study/kubernetes/) · [Kubernetes 강의 필기](/posts/lecture-notes-kubernetes/)

로컬 VirtualBox 환경에서 kubeadm으로 Control Plane과 Worker를 직접 구축한 뒤, Google Cloud의 관리형 Kubernetes인 GKE를 활용하는 실습이다. 2026-12-24 강의에서 확인한 콘솔 화면과 Google Cloud CLI 공식 설치 문서를 기준으로 정리한다. 화면에서 확인한 설정과 이후 수행할 명령어를 구분하며, 클러스터 생성 완료나 CLI 접속 성공은 아직 확인되지 않았다.

## 1. GCP와 GKE 구조

| 구분 | 역할 |
| --- | --- |
| Google Cloud 프로젝트 | API, IAM, 리소스와 결제 연결을 관리하는 단위 |
| Google Kubernetes Engine (GKE) | Google Cloud에서 관리하는 Kubernetes 서비스 |
| Control Plane | Google이 관리하는 Kubernetes 제어 영역 |
| Node Pool | 같은 구성의 워커 노드(Compute Engine VM 등)를 관리하는 단위 |
| Google Cloud CLI (gcloud) | 프로젝트, API 및 GKE 클러스터를 관리하는 도구 |
| kubectl | 클러스터의 Kubernetes API에 리소스 조회·변경 요청을 보내는 도구 |

~~~text
관리 PC 또는 Ubuntu VM
      ├─ gcloud CLI ── Google Cloud API ── 프로젝트 / GKE 관리
      └─ kubectl ───── GKE Kubernetes API Server
                               │
                       Google 관리 Control Plane
                               │
                        Worker Node Pool
                               │
                            Pod·Service
~~~

로컬 kubeadm 실습은 운영체제, kubelet, 컨테이너 런타임, CNI와 Control Plane을 직접 구성했다. GKE는 Control Plane 운영을 Google이 담당하며 Standard의 사용자 관리형 노드 풀에서는 워커의 머신 종류, 수량, 확장 정책 등을 직접 선택한다.

## 2. Google Cloud 프로젝트 설정

1. [Google Cloud Console](https://console.cloud.google.com/)에 로그인한다.
2. 화면 상단의 프로젝트 선택 버튼을 누른다.
3. 기존 실습 프로젝트를 선택하거나 새 프로젝트를 만든다.
4. 프로젝트 이름과 **프로젝트 ID**를 구분해 확인한다. CLI에서는 프로젝트 ID를 사용한다.
5. 결제 페이지에서 실습 프로젝트에 결제가 연결되어 있는지, 크레딧 및 비용 한도를 어떻게 관리할지 확인한다.

프로젝트 이름은 표시용이고 ID는 API/CLI에서 프로젝트를 식별한다. 실제 프로젝트 ID와 계정 정보는 공개 기록에 포함하지 않는다. 콘솔에서 API를 활성화하려면 대상 프로젝트에서 적절한 IAM 권한이 있어야 한다.

## 3. Kubernetes Engine API 활성화

강의 콘솔 화면의 메뉴 순서:

~~~text
Google Cloud Console
  → 왼쪽 탐색 메뉴
  → API 및 서비스
  → 라이브러리
  → Kubernetes Engine API 검색
  → Kubernetes Engine API 선택
  → 사용(Enable)
~~~

프로젝트가 맞는지 확인한 다음 API를 활성화한다. 활성화한 API는 **API 및 서비스 → 사용 설정된 API 및 서비스**에서 확인할 수 있다.

| 항목 | 내용 |
| --- | --- |
| 표시 이름 | Kubernetes Engine API |
| 서비스 식별자 | container.googleapis.com |
| 역할 | GKE 클러스터와 노드 풀을 Google Cloud API로 관리 |
| 필요 권한 예시 | Service Usage Admin 또는 API 활성화 권한이 포함된 역할 |

CLI를 설치하고 인증한 후에는 아래 방식으로도 활성화 및 확인할 수 있다. 이미 활성화한 프로젝트라면 다시 생성할 필요는 없다.

~~~bash
gcloud services enable container.googleapis.com --project="$PROJECT_ID"
gcloud services list --enabled --project="$PROJECT_ID" \
  --filter="config.name=container.googleapis.com"
~~~

이후 예시의 PROJECT_ID 변수는 6단계에서 실제 실습 프로젝트 ID로 지정한다.

## 4. Kubernetes Engine에서 GKE 클러스터 구성

### 콘솔 이동 경로

Google Cloud Console → Kubernetes Engine → 클러스터 → 만들기.

강의에서는 클러스터 기본사항에서 사용자 관리형 노드 풀을 선택하고 위치를 지역(Regional)으로 설정했다.

### 강의 사진에서 확인한 설정

| 항목 | 사진에서 확인한 설정 |
| --- | --- |
| 기본 모드 | 사용자 관리형 노드 풀 (Standard 방식) |
| 위치 유형 | 지역 (Regional) |
| 리전 | us-east4 |
| 노드 풀 | default-pool |
| 예상 월 비용 표시 | 약 419.92 USD (당시 화면의 추정치) |

클러스터 이름, 노드 수, 머신 유형, 디스크 및 생성 완료 화면은 제공되지 않았다. 예상 비용은 생성 화면에서 표시한 추정값일 뿐 실제 청구 내역이 아니다.

### Standard와 Autopilot 차이

| 항목 | 사용자 관리형(Standard) | Autopilot 관리형 |
| --- | --- | --- |
| 노드 구성 | 사용자가 머신 종류와 규모를 지정 | Google이 워크로드에 맞춰 인프라 관리 |
| 운영 책임 | 워커 구성을 더 세밀하게 제어 | 인프라 운영 부담 감소 |
| 비용 관점 | 노드 VM·디스크 등의 사용량 | 워크로드 및 선택한 컴퓨팅 구성에 따른 과금 |

최근 GKE 콘솔은 기본 모드와 노드 풀에서 사용자 관리형 및 Autopilot 관리형 구성을 조합할 수 있는 선택지를 표시한다. UI 문구가 버전에 따라 달라질 수 있으므로 현재 콘솔의 설명을 확인한다.

### 영역(Zonal)과 지역(Regional)

| 비교 | 영역 | 지역 |
| --- | --- | --- |
| 위치 | 하나의 Compute Zone | 여러 Zone에 걸친 Region |
| 제어 영역 | 단일 Zone | 여러 Zone에 걸쳐 복제 |
| 노드 배치 | 기본 단일 Zone, 추가 Zone 선택 가능 | 기본적으로 여러 Zone에 노드 풀 분산 |
| 활용 | 소규모 실습 | 고가용성 실습 또는 서비스 운영 |

Regional Standard에서 노드 풀의 위치가 여러 Zone으로 설정되면 노드 수가 Zone별로 적용될 수 있다. 예를 들어 3개 Zone에 각 2개 노드를 설정하면 총 6개 VM이 될 수 있다. 반드시 생성 화면에서 **전체 노드 수와 예상 비용**을 확인한다.

### 추가 설정 검토

| 설정 화면 | 확인할 사항 |
| --- | --- |
| 클러스터 기본사항 | 이름, 위치, 릴리스 채널, Kubernetes 버전 |
| 고급 설정 | 업데이트, 보안, 관리 옵션 |
| 네트워킹 | VPC, Subnet, Pod/Service IP 범위, Control Plane 접속 방식 |
| 백업 계획 | 백업 정책과 추가 비용 필요 여부 |
| default-pool | 노드 위치, 수량, 머신 유형, 디스크, 자동 확장 |

단순 기능 학습이라면 영역(Zonal)과 작은 노드 풀을 별도 대안으로 검토할 수 있다. 이는 강의 사진의 Regional 설정을 변경한 것이 아니라 비용을 줄이려는 추가 제안이다.

설정과 비용을 검토한 후 실제로 필요한 경우에만 만들기를 누르고, 클러스터 목록에서 준비 상태를 확인한다. 기존에 생성된 클러스터가 있다면 그 클러스터를 재사용한다.

## 5. Google Cloud CLI 설치

강의에서 제공한 공식 문서: [Google Cloud CLI 설치](https://docs.cloud.google.com/sdk/docs/install-sdk?hl=ko).

gcloud CLI는 관리 PC 또는 GCP API와 통신 가능한 Ubuntu VM에 설치한다. 모든 Kubernetes 노드에 설치할 필요는 없다.

### Windows 관리 PC

1. 공식 설치 문서에서 Windows 설치 프로그램을 내려받아 실행한다.
2. 설치 안내에 따라 CLI를 설치하고 설치된 터미널 또는 새 PowerShell을 연다.
3. 아래 명령으로 확인한다.

~~~powershell
gcloud --version
~~~

### Ubuntu / Debian 관리 VM (APT 방식)

아래는 Google 공식 저장소의 패키지를 사용하는 설치 예시다. 기존 저장소 등록이 있다면 중복 추가하지 않는다.

~~~bash
sudo apt-get update
sudo apt-get install -y ca-certificates gnupg curl

curl -fsSL https://packages.cloud.google.com/apt/doc/apt-key.gpg \
  | sudo gpg --dearmor -o /usr/share/keyrings/cloud.google.gpg

echo "deb [signed-by=/usr/share/keyrings/cloud.google.gpg] https://packages.cloud.google.com/apt cloud-sdk main" \
  | sudo tee /etc/apt/sources.list.d/google-cloud-sdk.list

sudo apt-get update
sudo apt-get install -y google-cloud-cli

gcloud --version
~~~

기존 키링이나 저장소 파일이 이미 있다면 내용을 확인해 필요한 경우에만 갱신한다. 설치 후 명령이 인식되지 않으면 새 터미널에서 PATH 및 설치 상태를 확인한다.

## 6. CLI 인증 및 프로젝트 연결

처음 설치한 환경에서는 초기화 명령으로 Google 계정 인증 및 프로젝트 선택을 진행한다.

~~~bash
gcloud init
~~~

브라우저가 없는 SSH 터미널에서는 다음 대안을 사용한다.

~~~bash
gcloud init --console-only
~~~

안내에 따라 인증 브라우저에서 허용 절차를 완료한다. 로그인 링크, 인증 코드, 액세스 토큰은 공유하거나 블로그에 기록하지 않는다.

현재 계정과 프로젝트 확인:

~~~bash
gcloud auth list
gcloud projects list
gcloud config get-value project
~~~

이후 명령에서 사용할 값은 자신의 환경에 맞게 바꾼다. 아래 문자열은 실제 프로젝트 정보가 아닌 예시다(Bash).

~~~bash
PROJECT_ID="YOUR_PROJECT_ID"
CLUSTER_NAME="YOUR_CLUSTER_NAME"
LOCATION="us-east4"

gcloud config set project "$PROJECT_ID"
gcloud services list --enabled --project="$PROJECT_ID" \
  --filter="config.name=container.googleapis.com"
gcloud container clusters list --project="$PROJECT_ID"
~~~

Windows PowerShell에서는 위 변수 설정을 해당 셸 문법으로 바꾸거나 명령 안에 실제 프로젝트 ID를 직접 지정한다. LOCATION은 생성된 클러스터 목록에서 확인한 실제 위치로 설정한다. 지역이면 us-east4 같은 리전, 영역이면 us-east4-a 같은 Zone 형태다.

## 7. kubectl 인증 플러그인 및 GKE 연결

Google Cloud 인증과 Kubernetes 인증을 연결하기 위해 gke-gcloud-auth-plugin이 필요하다.

설치 여부 확인:

~~~bash
kubectl version --client
gke-gcloud-auth-plugin --version
~~~

Ubuntu APT 방식으로 Google Cloud CLI를 설치했다면 다음 패키지를 설치한다. 기존 kubectl이 없을 때만 kubectl 패키지를 설치하고, 이미 로컬 Kubernetes 실습용 버전이 있다면 클러스터와의 버전 호환성을 확인한다.

~~~bash
sudo apt-get install -y google-cloud-cli-gke-gcloud-auth-plugin
# kubectl 명령이 설치되어 있지 않은 경우만:
# sudo apt-get install -y kubectl
~~~

Windows나 압축 파일 설치 등 gcloud 구성요소 관리자가 활성화된 환경이라면 다음 방법을 사용할 수 있다.

~~~bash
gcloud components install gke-gcloud-auth-plugin
# kubectl이 없을 경우:
# gcloud components install kubectl
~~~

### 로컬 Kubernetes와 GKE kubeconfig 분리

로컬 kubeadm 클러스터에 사용 중인 kubeconfig를 실수로 바꾸지 않도록 관리 VM의 Bash 세션에서 GKE 전용 파일을 먼저 지정하는 방법을 사용한다.

~~~bash
mkdir -p "$HOME/.kube"
export KUBECONFIG="$HOME/.kube/gke-lab-config"
~~~

실제로 생성된 GKE 클러스터의 접속 정보 가져오기:

~~~bash
gcloud container clusters get-credentials "$CLUSTER_NAME" \
  --location="$LOCATION" \
  --project="$PROJECT_ID"
~~~

이 명령은 GKE의 제어 영역 접속 정보와 인증 설정을 kubeconfig에 구성한다. 클러스터를 새로 만드는 명령이 아니다.

~~~bash
kubectl config current-context
kubectl cluster-info
kubectl get nodes -o wide
kubectl get pods -A
~~~

GKE 컨텍스트 및 노드 목록을 확인한 뒤에만 애플리케이션 실습을 진행한다. 접속 권한이 부족하다면 해당 IAM 및 Kubernetes RBAC 설정을 확인하고, 비공개 클러스터에 대한 접속이 막혀 있으면 승인된 네트워크 경로를 확인한다. 권한을 무제한으로 높이거나 인증을 비활성화하지 않는다.

로컬 kubeadm 환경으로 돌아갈 때 Bash 세션에서 다음 명령으로 전용 환경 변수 설정을 해제한다. 기존 KUBECONFIG 지정이 따로 있었던 환경이라면 그 설정을 복원한다.

~~~bash
unset KUBECONFIG
kubectl config current-context
~~~

클러스터 이름, 인증 정보 및 조회 결과는 실습 환경마다 달라지므로 위 명령의 성공 출력을 임의로 기록하지 않는다.

## 8. 비용 및 실습 종료 시 정리

GKE 클러스터는 무료 체험 크레딧이 있어도 VM, 디스크, 클러스터 관리 비용, 부하 분산기, 공인 IP, 네트워크 사용 등에 따른 비용이 발생할 수 있다. GKE 무료 등급의 클러스터 관리 비용 크레딧도 특정 유형에 한정되며 워커 VM 사용료 전체가 무료인 것은 아니다.

- 콘솔의 예상 비용, [GKE 요금](https://cloud.google.com/kubernetes-engine/pricing?hl=ko) 및 결제 페이지를 확인한다.
- 예산 및 알림을 설정한다. 예산 알림만으로 실제 지출이 자동 차단되는 것은 아니다.
- 실습 종료 시 보존할 데이터와 영구 볼륨을 확인하고, 사용 중인 LoadBalancer Service 및 불필요한 리소스를 정리한다.
- 필요한 백업을 마친 뒤 실습용 클러스터만 삭제한다.
- 삭제 이후에도 남은 디스크, 스냅샷, 부하 분산기, 예약 IP 등 과금 대상 리소스가 없는지 확인한다.

다음은 **삭제가 필요한 실습용 클러스터 이름·위치·프로젝트를 직접 검증한 이후에만 실행**할 명령어다.

~~~bash
gcloud container clusters list --project="$PROJECT_ID"
# 아래 명령은 해당 클러스터와 워크로드를 삭제한다.
# gcloud container clusters delete "$CLUSTER_NAME" \
#   --location="$LOCATION" --project="$PROJECT_ID"
~~~

관리 중인 다른 프로젝트나 클러스터에 영향을 주지 않도록 삭제 명령을 자동 실행하지 않는다. 클러스터 삭제 후에도 GKE가 보존한 Persistent Disk가 남을 수 있다.

## 9. 실습 체크리스트

| 확인 항목 | 현재 기록 |
| --- | --- |
| Google Cloud Console에서 프로젝트 구성 | 강의 화면 확인 |
| API 및 서비스 → 라이브러리 → GKE API 검색 및 활성화 절차 | 강의 절차 정리 |
| GKE 클러스터 만들기 → 사용자 관리형 노드 풀, Regional, us-east4 | 강의 화면 확인 |
| Google Cloud CLI 공식 다운로드 | 강의 링크 확인 |
| 실제 CLI 설치·인증 및 gcloud 프로젝트 설정 | 실행 결과 미확인 |
| 클러스터 생성 완료, get-credentials, kubectl 노드 조회 | 실행 결과 미확인 |
| 실습 종료 후 비용·리소스 정리 | 후속 확인 |

## 참고 문서

- [Google Cloud CLI 설치 (한국어)](https://docs.cloud.google.com/sdk/docs/install-sdk?hl=ko)
- [서비스 활성화 및 비활성화](https://docs.cloud.google.com/service-usage/docs/enable-disable)
- [GKE Regional 클러스터 만들기](https://docs.cloud.google.com/kubernetes-engine/docs/how-to/creating-a-regional-cluster)
- [GKE Zonal 클러스터 만들기](https://docs.cloud.google.com/kubernetes-engine/docs/how-to/creating-a-zonal-cluster)
- [kubectl 및 GKE 인증 플러그인](https://docs.cloud.google.com/kubernetes-engine/docs/how-to/cluster-access-for-kubectl)
- [gcloud CLI 초기화](https://docs.cloud.google.com/sdk/docs/initialize)
- [GKE 가격](https://cloud.google.com/kubernetes-engine/pricing?hl=ko)
- [Cloud Billing 예산 및 알림](https://docs.cloud.google.com/billing/docs/how-to/budgets)
- [GKE 클러스터 삭제](https://docs.cloud.google.com/kubernetes-engine/docs/how-to/deleting-a-cluster?hl=ko)
