#!/usr/bin/env bash
set -euo pipefail

# 신규 Ubuntu 실습 노드에서만 실행
sudo -v
if sudo test -f /etc/kubernetes/kubelet.conf || \
   sudo test -f /etc/kubernetes/manifests/kube-apiserver.yaml || \
   sudo test -f /etc/kubernetes/pki/ca.crt; then
    echo "이미 초기화 또는 가입된 노드입니다. 중단합니다." >&2
    exit 1
fi

K8S_MINOR="v1.37"
K8S_PKG_VERSION="1.37.1-1.1"
STAMP="$(date +%Y%m%d-%H%M%S)"
echo "Kubernetes 사전 환경 구성 시작: $(date)"

# 1. 서버 관리 도구 / SSH
sudo apt-get update
sudo apt-get install -y net-tools vim openssh-server tree htop \
    ca-certificates curl gnupg python3 python3-pip git ansible
sudo systemctl enable --now ssh
if command -v ufw >/dev/null; then sudo ufw status; fi

# 2. Swap 비활성화 (fstab 백업 + 재부팅 후 적용)
sudo swapoff -a
sudo cp -a /etc/fstab "/etc/fstab.bak.$STAMP"
sudo sed -Ei '/^[[:space:]]*[^#[:space:]]+[[:space:]]+[^[:space:]]+[[:space:]]+swap([[:space:]]|$)/s/^/# /' /etc/fstab
sudo tee /etc/systemd/system/swapoff.service >/dev/null <<'EOF'
[Unit]
Description=Turn off all swap
After=swap.target local-fs.target

[Service]
Type=oneshot
ExecStart=/sbin/swapoff -a
RemainAfterExit=yes

[Install]
WantedBy=multi-user.target
EOF
sudo systemctl daemon-reload
sudo systemctl enable --now swapoff.service
free -h
swapon --show

# 3. 시간 동기화
sudo apt-get install -y ntpsec
sudo timedatectl set-timezone Asia/Seoul
sudo systemctl enable --now ntpsec.service
ntpq -p
timedatectl

# 4. 커널 모듈 / IP forwarding
sudo tee /etc/modules-load.d/containerd.conf >/dev/null <<'EOF'
overlay
br_netfilter
EOF
sudo modprobe overlay
sudo modprobe br_netfilter
sudo tee /etc/sysctl.d/99-kubernetes-cri.conf >/dev/null <<'EOF'
net.bridge.bridge-nf-call-iptables = 1
net.ipv4.ip_forward = 1
net.bridge.bridge-nf-call-ip6tables = 1
EOF
sudo sysctl --system
sysctl net.ipv4.ip_forward net.bridge.bridge-nf-call-iptables net.bridge.bridge-nf-call-ip6tables

# 5. containerd 설치 / CRI 및 systemd cgroup 설정
if ! command -v containerd >/dev/null 2>&1; then
    sudo apt-get install -y containerd
fi
sudo install -d -m 0755 /etc/containerd
if sudo test -f /etc/containerd/config.toml; then
    sudo cp -a /etc/containerd/config.toml "/etc/containerd/config.toml.bak.$STAMP"
fi
sudo containerd config default | sudo tee /etc/containerd/config.toml >/dev/null
sudo sed -i 's/SystemdCgroup = false/SystemdCgroup = true/g' /etc/containerd/config.toml
sudo grep 'SystemdCgroup = true' /etc/containerd/config.toml
sudo systemctl enable containerd
sudo systemctl restart containerd
sudo systemctl is-active containerd
sudo containerd config dump | grep 'SystemdCgroup = true'
sudo ctr plugins ls | grep cri

# 6. 호스트명 및 IP 확인 (hosts 수정은 별도 수행)
hostnamectl --static
ip -br addr
cat /etc/hosts

# 7. Kubernetes APT 저장소 등록 / 버전 지정
sudo install -d -m 0755 /etc/apt/keyrings
curl -fsSL "https://pkgs.k8s.io/core:/stable:/$K8S_MINOR/deb/Release.key" |
    sudo gpg --batch --yes --dearmor -o /etc/apt/keyrings/kubernetes-apt-keyring.gpg
sudo chmod 644 /etc/apt/keyrings/kubernetes-apt-keyring.gpg
echo "deb [signed-by=/etc/apt/keyrings/kubernetes-apt-keyring.gpg] https://pkgs.k8s.io/core:/stable:/$K8S_MINOR/deb/ /" |
    sudo tee /etc/apt/sources.list.d/kubernetes.list >/dev/null
sudo apt-get update
apt-cache madison kubeadm
sudo apt-get install -y "kubeadm=$K8S_PKG_VERSION" \
    "kubelet=$K8S_PKG_VERSION" "kubectl=$K8S_PKG_VERSION"
sudo apt-mark hold kubeadm kubelet kubectl
kubeadm version
kubelet --version
kubectl version --client
apt-mark showhold

# 8. kubelet 켜기
sudo systemctl enable kubelet
sudo systemctl start kubelet || true
sudo systemctl is-enabled kubelet
# init/join 전에는 kubelet이 설정을 기다리며 재시작할 수 있다.
sudo systemctl status kubelet --no-pager || true
echo "사전 환경 구성 종료: $(date)"
echo "다음 단계: kubeadm init/join 및 CNI 설치"
