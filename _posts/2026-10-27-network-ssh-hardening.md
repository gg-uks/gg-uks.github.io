---
title: "03. SSH 키 인증, 포트 변경과 SELinux"
date: 2026-10-27 00:00:00 +0900
categories: [Network]
tags: [ssh, selinux, security]
study_order: 30
---

## 원격 접속 보안
SSH 설정에서 PermitRootLogin과 PasswordAuthentication의 역할을 확인했다. 키 인증은 공개키를 서버에 등록하고 개인키는 클라이언트가 관리한다.

~~~bash
ssh-keygen -t ed25519
ssh-copy-id labuser@lab-server
ssh labuser@lab-server
~~~

개인키를 저장소에 올리지 않는다. 키 인증이 정상인지 새 세션에서 확인한 뒤 비밀번호 로그인 정책을 변경한다.

## 2222 포트 실습
10/27 필기에서는 SSH 포트를 2222로 설정하고 SELinux ssh_port_t와 방화벽을 맞춘 뒤 로컬 SSH 접속을 확인했다.

~~~bash
sudo sshd -t
sudo semanage port -l | grep ssh_port_t
sudo firewall-cmd --list-all
sudo ss -lntp | grep sshd
~~~

새 포트가 아직 등록되지 않은 경우에만 해당 SELinux 포트 유형을 추가하고, 필요한 출발지로 방화벽 접근을 제한한다. sshd 설정을 검사한 후 변경을 반영하고 기존 세션을 유지한 채 별도 접속을 검증한다.

~~~bash
ssh -p 2222 labuser@lab-server
sudo journalctl -u sshd -n 50
~~~

포트 변경 자체가 강력한 보안 수단은 아니다. 키 인증, 최소 권한, 접근 제어가 중요하다.

기록 출처: 10/27 사용자 명령, 스케줄러 SSH_Key, 6장 Security [IAM].
