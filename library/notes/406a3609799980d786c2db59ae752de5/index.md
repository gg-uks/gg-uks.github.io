---
layout: page
title: "10/27 사용자 명령"
permalink: /library/notes/406a3609799980d786c2db59ae752de5/
render_with_liquid: false
toc: true
library_group: linux
library_order: 15
library_archive: false
library_empty: false
---

[← 기술 서재](/library/) · [과목 목차](/library/linux/)

> Notion 원본 학습 필기. 공개용으로 접속 정보·개인정보를 가렸으며 첨부 이미지와 파일은 이전하지 않았습니다. 실습 당시 기록이므로 운영 환경에 적용하기 전에 검토가 필요합니다.

> 원본 이미지·첨부자료 위치 (파일 미이전)



<p>
이파일에 로그인 을 할수 있는 설정이 있다
PermitRootLogin yes
[공개 제외: 인증·접속 관련 내용]
요거를 다 반대로 설정하면된다 
</p>



> 원본 이미지·첨부자료 위치 (파일 미이전)



2222 설정 하면 222번으로 설정가능하다 근데 다만 설정할게 남아있다.


```javascript
[root@server1 ~]# vi /etc/ssh/sshd_config
[root@server1 ~]# dnf install policycoreutils-python-utils -y
\Last metadata expiration check: 0:22:38 ago on Tue 27 Oct 2026 10:35:34 AM KST.
Package policycoreutils-python-utils-3.10-2.el10_2.noarch is already installed.
Dependencies resolved.
Nothing to do.
Complete!
[root@server1 ~]# semanage port -a -t ssh_port_t -p tcp 2222
[root@server1 ~]# semanage port -l | grep ssh
ssh_port_t                     tcp      2222, 22
[root@server1 ~]# fw_enavle.sh
input service:
ssh
input port:
2222
input protocol[tcp|udp]:
tcp
Warning: ALREADY_ENABLED: ssh
success
success
success
public (default, active)
  target: default
  ingress-priority: 0
  egress-priority: 0
  icmp-block-inversion: no
  interfaces: enp0s3 enp0s8
  sources:
  services: cockpit dhcpv6-client http ssh
  ports: 80/tcp 25/tcp 2222/tcp
  protocols:
  forward: yes
  masquerade: no
  forward-ports:
  source-ports:
  icmp-blocks:
  rich rules:
[root@server1 ~]# systemctl restart sshd
[root@server1 ~]# ssh -p 2222 root@localhost
The authenticity of host '[localhost]:2222 ([::1]:2222)' can't be established.
ED25519 key fingerprint is SHA256:ft6JPdsDRGlEyJFI300KTiS4QHM2ncLqAqq8sUZarjw.
This host key is known by the following other names/addresses:
    ~/.ssh/known_hosts:5: 192.0.2.101
    ~/.ssh/known_hosts:12: server1
Are you sure you want to continue connecting (yes/no/[fingerprint])? tes
Please type 'yes', 'no' or the fingerprint: ㅛ te
Please type 'yes', 'no' or the fingerprint: yes
Warning: Permanently added '[localhost]:2222' (ED25519) to the list of known hosts.
Web console: https://server1.cloude.com:9090/ or https://203.0.113.15:9090/

Last login: Tue Oct 27 09:39:14 2026 from 192.0.2.1
-bash: /root: Is a directory
-bash: /root: Is a directory
[root@server1 ~]# exit
logout
Connection to localhost closed.
[root@server1 ~]# ssh-keygen -t ed25519 -f ~/.ssh/my_rock_key
Generating public/private ed25519 key pair.
[공개 제외: 인증·접속 관련 내용]
[공개 제외: 인증·접속 관련 내용]
Your identification has been saved in /root/.ssh/my_rock_key
Your public key has been saved in /root/.ssh/my_rock_key.pub
The key fingerprint is:
SHA256:gLH5NKq6e/Av1EEAl1HQ1+/2OghOck3J4mA+196HTgw user@example.invalid
The key's randomart image is:
+--[ED25519 256]--+
|..=Bo  .         |
| .. o=. .        |
|   .+.+. o       |
|    ++.o+ .      |
|   +.+.=E.       |
|. ..= * ooo      |
| +.  B o +oo     |
| .+   . o.+ o    |
|++ o.    .o+     |
+----[SHA256]-----+
[root@server1 ~]# ssh-copy-id -i ~/.ssh/my_rock_key.pub root@server2
/usr/bin/ssh-copy-id: INFO: Source of key(s) to be installed: "/root/.ssh/my_rock_key.pub"
/usr/bin/ssh-copy-id: INFO: attempting to log in with the new key(s), to filter out any that are already installed
/usr/bin/ssh-copy-id: INFO: 1 key(s) remain to be installed -- if you are prompted now it is to install the new keys
[공개 제외: 인증·접속 관련 내용]

Number of key(s) added: 1

Now try logging into the machine, with: "ssh -i /root/.ssh/my_rock_key 'root@server2'"
and check to make sure that only the key(s) you wanted were added.

[root@server1 ~]# vi /etc/ssh/sshd_config
[root@server1 ~]# systemctl restart sshd
[root@server1 ~]# cat /root/.ssh/authorized_keys
[공개 제외: 인증·접속 관련 내용]
[공개 제외: 인증·접속 관련 내용]
[root@server1 ~]# vi /root/.ssh/authorized_keys

--서버2 --
[root@server2 ~]# ssh -p 2222 root@192.0.2.101
The authenticity of host '[192.0.2.101]:2222 ([192.0.2.101]:2222)' can't be established.
ED25519 key fingerprint is SHA256:ft6JPdsDRGlEyJFI300KTiS4QHM2ncLqAqq8sUZarjw.
This host key is known by the following other names/addresses:
    ~/.ssh/known_hosts:4: server1
Are you sure you want to continue connecting (yes/no/[fingerprint])? yes
Warning: Permanently added '[192.0.2.101]:2222' (ED25519) to the list of known hosts.
[공개 제외: 인증·접속 관련 내용]
Web console: https://server1.cloude.com:9090/ or https://203.0.113.15:9090/

Last login: Tue Oct 27 11:01:25 2026 from ::1
-bash: /root: Is a directory
-bash: /root: Is a directory
[root@server1 ~]# scp /root/.ssh/my_rock_key root@server2:/root/.ssh/
[공개 제외: 인증·접속 관련 내용]
my_rock_key                                                                                                                                                                 100%  419   872.6KB/s   00:00
[root@server1 ~]# scp /root/.ssh/my_rock_key.pub root@server2:/root/.ssh/
[공개 제외: 인증·접속 관련 내용]
my_rock_key.pub                                                                                                                                                             100%  105   103.5KB/s   00:00
[root@server1 ~]# cd .ssh/
[root@server1 .ssh]# ls
authorized_keys  id_rsa  id_rsa.pub  known_hosts  known_hosts.old  my_rock_key  my_rock_key.pub
[root@server1 .ssh]# ssh -i ~/.ssh/my_rock_key root@server2
Web console: https://server2:9090/ or https://203.0.113.15:9090/

Last login: Tue Oct 27 11:01:46 2026 from 192.0.2.1
[root@server2 ~]# exit
logout
Connection to server2 closed.
[root@server1 .ssh]# ssh -p 2222 -i ~/.ssh/my_rock_key root@server1
[공개 제외: 인증·접속 관련 내용]
Web console: https://server1.cloude.com:9090/ or https://203.0.113.15:9090/

Last login: Tue Oct 27 11:02:14 2026 from 192.0.2.102
-bash: /root: Is a directory
-bash: /root: Is a directory
[root@server1 ~]# exot
bash: exot: command not found...
[root@server1 ~]# exit
logout
Connection to server1 closed.
[root@server1 .ssh]# ssh -p 2222 -i ~/.ssh/my_rock_key root@server1
[공개 제외: 인증·접속 관련 내용]
[root@server1 .ssh]# ssh -p 2222 -i ~/.ssh/my_rock_key root@server1
[공개 제외: 인증·접속 관련 내용]
[root@server1 .ssh]# ssh -i ~/.ssh/my_rock_key root@server2
Web console: https://server2:9090/ or https://203.0.113.15:9090/

Last login: Tue Oct 27 11:17:12 2026 from 192.0.2.101
[root@server2 ~]# exit
logout
Connection to server2 closed.
[root@server1 .ssh]# exit
logout
Connection to 192.0.2.101 closed.
[root@server2 ~]# ssh -p 2222 -i ~/.ssh/my_rock_key root@server1
[공개 제외: 인증·접속 관련 내용]
[root@server2 ~]# ls -l ~/.ssh/my_rock_key
-rw------- 1 root root 419 Oct 27 11:15 /root/.ssh/my_rock_key
[root@server2 ~]# ls -l ~/.ssh/my_rock_key.pub
-rw-r--r-- 1 root root 105 Oct 27 11:16 /root/.ssh/my_rock_key.pub
[root@server2 ~]# chmod 600 ~/.ssh/my_rock_key
[root@server2 ~]# ssh-keygen -y -f ~/.ssh/my_rock_key
[공개 제외: 인증·접속 관련 내용]
[root@server2 ~]# ssh-keygen -y -f ~/.ssh/my_rock_key > ~/.ssh/my_rock_key.pub
[root@server2 ~]# cat ~/.ssh/my_rock_key.pub
[공개 제외: 인증·접속 관련 내용]
[root@server2 ~]# ssh -p 2222 -i ~/.ssh/my_rock_key root@server1
Web console: https://server1.cloude.com:9090/ or https://203.0.113.15:9090/

Last login: Tue Oct 27 11:18:59 2026 from 192.0.2.103
-bash: /root: Is a directory
-bash: /root: Is a directory
[root@server1 ~]#

설명->
```


| 파일 | 역할 |
| --- | --- |
| <code>my_rock_key</code> | 내 신원을 증명하기 위한 개인키 |
| <code>authorized_keys</code> | 이 서버에 접속하도록 허용한 공개키 목록 |

## 2. 각 명령어의 역할

| 명령어 | 수행한 작업 | 필요한 이유 |
| --- | --- | --- |
| <code>dnf install policycoreutils-python-utils -y</code> | SELinux 관리 도구 설치 | <code>semanage</code> 사용 |
| <code>semanage port -a -t ssh_port_t -p tcp 2222</code> | SELinux에 SSH 포트 등록 | sshd가 2222를 바인딩하도록 허용 |
| <code>semanage port -l \| grep ssh</code> | SSH 허용 포트 확인 | 22, 2222 등록 검증 |
| <code>fw_enavle.sh</code> | 방화벽 2222/tcp 허용 | 외부 접속 가능하도록 설정 |
| <code>systemctl restart sshd</code> | SSH 서비스 재시작 | 변경된 설정 적용 |
| <code>ssh -p 2222 root@localhost</code> | 로컬 접속 테스트 | 2222 포트 동작 확인 |
| <code>ssh-keygen -t ed25519 -f ~/.ssh/my_rock_key</code> | SSH 키 쌍 생성 | 공개키 인증 준비 |
| <code>ssh-copy-id -i ... root@server2</code> | Server2에 공개키 등록 | Server1에서 Server2로 키 인증 |
| <code>vi /etc/ssh/sshd_config</code> | SSH 설정 편집 | 포트와 인증 정책 설정 |
| <code>vi /root/.ssh/authorized_keys</code> | 접속 허용 키 편집 | Server1에 접속할 클라이언트의 키 등록 |



> 원본 이미지·첨부자료 위치 (파일 미이전)


```javascript
[root@server1 ~]# cd /etc/pam.d/
[root@server1 pam.d]# ls
[공개 제외: 인증·접속 관련 내용]
[공개 제외: 인증·접속 관련 내용]
[공개 제외: 인증·접속 관련 내용]
[공개 제외: 인증·접속 관련 내용]
config-util  gdm-fingerprint   gdm-smartcard                  other                         remote         smtp.postfix    sudo              vlock
[root@server1 pam.d]#

PAM -> 플러그 로 시작 플러그를 꽃다 라고 생각하면됨  su 파일에 보면 설정하는게 있다 

vi /etc/ssh/sshd_config
```

## 1. 두 설정 파일의 차이

| 구분 | <code>/etc/pam.d/su</code> | <code>/etc/ssh/sshd_config</code> |
| --- | --- | --- |
| 담당 | PAM 인증 정책 | SSH 서버 설정 |
| 주요 명령 | <code>su</code>, <code>su -</code> | <code>ssh</code>, <code>scp</code>, <code>sftp</code> |
| 목적 | 사용자 계정 전환 제어 | 원격 로그인 제어 |
[공개 제외: 인증·접속 관련 내용]
| 적용 시점 | <code>su</code> 실행 시 | SSH 연결 및 인증 시 |
| 재시작 | 일반적으로 불필요 | 설정 변경 후 sshd 재로드 또는 재시작 |

---

[과목 목차로 돌아가기](/library/linux/)
