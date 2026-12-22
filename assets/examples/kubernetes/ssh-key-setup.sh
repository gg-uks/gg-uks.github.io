#!/usr/bin/env bash
set -euo pipefail

# Control Plane에서 관리할 노드 목록
NODES=("lab-k8s-master" "k8s-node1" "k8s-node2" "k8s-node3")
REMOTE_USER="${REMOTE_USER:-labuser}"
KEY_PATH="$HOME/.ssh/id_ed25519_k8s"
failed=0

# 1. SSH 인증 키 생성: 기존 키는 덮어쓰지 않음
mkdir -p "$HOME/.ssh"
chmod 700 "$HOME/.ssh"
if [[ ! -f "$KEY_PATH" ]]; then
    [[ ! -e "$KEY_PATH.pub" ]] || { echo "공개키만 존재합니다."; exit 1; }
    ssh-keygen -t ed25519 -C "$REMOTE_USER@kubernetes" -f "$KEY_PATH"
fi
if [[ ! -f "$KEY_PATH.pub" ]]; then
    ssh-keygen -y -f "$KEY_PATH" > "$KEY_PATH.pub"
fi
chmod 600 "$KEY_PATH"
# 암호가 설정된 키는 미리 시작한 ssh-agent에 등록
if [[ -n "${SSH_AUTH_SOCK:-}" ]]; then
    ssh-add "$KEY_PATH"
fi

# 2. 각 노드에 공개키 배포
for NODE in "${NODES[@]}"; do
    if ssh-copy-id -i "$KEY_PATH.pub" "$REMOTE_USER@$NODE"; then
        echo "$NODE: 공개키 배포 성공"
    else
        echo "$NODE: 배포 실패" >&2
        failed=1
    fi
done

# 3. SSH 접속 검증
for NODE in "${NODES[@]}"; do
    if ssh -o BatchMode=yes -o ConnectTimeout=5 -o IdentitiesOnly=yes \
        -i "$KEY_PATH" "$REMOTE_USER@$NODE" hostname; then
        echo "$NODE: SSH 접속 성공"
    else
        echo "$NODE: 접속 실패" >&2
        failed=1
    fi
done
(( failed == 0 )) || exit 1
echo "모든 노드의 SSH 공개키 인증 검증 완료"
