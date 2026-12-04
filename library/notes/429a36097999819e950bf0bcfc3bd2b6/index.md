---
layout: page
title: "Network & Security 보관본"
permalink: /library/notes/429a36097999819e950bf0bcfc3bd2b6/
render_with_liquid: false
toc: true
library_group: linux
library_order: 91
library_archive: true
library_empty: false
---

[← 기술 서재](/library/) · [과목 목차](/library/linux/)

> Notion 원본 학습 필기. 공개용으로 접속 정보·개인정보를 가렸으며 첨부 이미지와 파일은 이전하지 않았습니다. 실습 당시 기록이므로 운영 환경에 적용하기 전에 검토가 필요합니다.

# 01. Network & Security

네트워크 통신, 주소 변환, 부하 분산 및 접근 제어를 이해하고 실습한다.

## 핵심 용어

| 용어 | 개념 | 역할 |
| --- | --- | --- |
| OSI | 통신 기능을 7개 계층으로 나눈 참조 모델 | 계층별 장애 분석 |
| NIC | 네트워크 인터페이스 | 서버의 네트워크 연결 |
| NAT | IP 주소 변환 | 내부와 외부 네트워크 연결 |
| SNAT | 출발지 주소 변환 | 내부 요청의 외부 전송 |
| DNAT | 목적지 주소 변환 | 외부 요청을 내부 서버에 전달 |
| HAProxy | 프록시 및 로드밸런서 | 요청 분산과 헬스체크 |
| IAM | 신원 및 접근 권한 관리 | 최소 권한 부여 |
| Firewall | 네트워크 접근 제어 | 허용·차단 규칙 적용 |

## 대표 실습

<b>NAT + HAProxy</b> — 외부 요청을 내부 웹 서버로 전달하고 분산한다. 원본 설정 및 검증 방법은 아래 NAT+HAProxy 챕터에 있다.

```bash
ip addr
ip route
ping -c 2 8.8.8.8
sudo iptables -t nat -L -n -v
```

위 명령은 네트워크 상태 및 NAT 규칙을 확인하기 위한 참고 명령이다.

---

# 상세 학습 자료



<details markdown="1">
<summary>OSI</summary>


OSI (원본 하위 자료)

LAN카드 → NIC카드 → 네트워크 인터페이스 카드 network interface card

\[원본 이미지: 원본 페이지에서 확인\]

복제후 hostname 및 ip 변경
hostnamectl set-hostname [server3.cloud.com](http://server3.cloud.com)  -호스트네임 변경
hostname  - 지금호스트네임이 뭔지
ifconfig  - 인터페이스 구성
ping 192.0.2.1 -c 2   - 핑테스트 카운트 2번
ping 8.8.8.8 -c 2  -구글 DNS 변

ping 이란 Packet Internet Gropher

DNS 192.126.63.1\~3  —— KT DNS

198.51.100.50


브릿지모드 로 네부네트워크끼리 같이 쓰고 싶을때

\[원본 이미지: 원본 페이지에서 확인\]

\[원본 이미지: 원본 페이지에서 확인\]


<p>
터미널에서 설정하는방법 
</p>

yum -y install openssh-server

systemctl start sshd

systemctl status sshd

vi /etc/ssh/sshd\_config

vi 들어가서 PermitRootLoing yes

\[원본 이미지: 원본 페이지에서 확인\]


\[원본 이미지: 원본 페이지에서 확인\]

<p>
세션클릭 → SSH 
</p>

\[원본 이미지: 원본 페이지에서 확인\]


\[원본 이미지: 원본 페이지에서 확인\]

윈드서퍼 새사이트 누른후 SCP 선택 
호스트 이름 192.0.2.101
사용자 이름 root
[공개 제외: 인증·접속 관련 내용]


분산시스템 → cluster → Kubernetes


</details>


<details markdown="1">
<summary>NAT+HAproxy정리</summary>


NAT+HAproxy정리 (원본 하위 자료)

| 서버 | IP | 역할 | OS |
| --- | --- | --- | --- |
| HAProxy | 192.0.2.105 | 로드밸런서 (WEB1/WEB2로 요청 분산) | Rocky Linux 10 |
| NAT | 192.0.2.106 | 외부 요청을 HAProxy로 전달 | Rocky Linux 10 |
| WEB1 | 192.0.2.107 | 웹 서버 1 (WEB-01 페이지) | Rocky Linux 10 |
| WEB2 | 192.0.2.108 | 웹 서버 2 (WEB-02 페이지) | Rocky Linux 10 |

- 네트워크: VirtualBox 호스트 전용 네트워크(192.0.2.0/24). Windows에서 4대 모두 직접 접속할 수 있습니다.
- 각 VM에는 인터넷용 NAT 어댑터(203.0.113.15)가 따로 있어서 <code>dnf</code> 설치가 됩니다.

<p> </p>

```javascript
# 1) MobaXterm → Session → SSH
# 2) Remote host  : 서버 IP (예: 192.0.2.107)
#    Username     : root      ← 서버 이름(HAproxy 등)이 아니라 "로그인 계정"을 넣어야 함
# 3) 4대 모두 접속해서 탭 4개 생성
#    탭 7  = HAProxy (.105)
#    탭 11 = NAT     (.106)
#    탭 10 = WEB1    (.107)
#    탭 12 = WEB2    (.108)
```

```javascript
# Apache 웹 서버 설치 (Rocky에서는 패키지 이름이 httpd)
dnf install -y httpd

# Apache를 지금 실행하고, 재부팅해도 자동으로 켜지게 설정
systemctl enable --now httpd

# 방화벽에서 http(80번 포트)를 영구적으로 허용
firewall-cmd --permanent --add-service=http

# 바꾼 방화벽 설정을 바로 적용
firewall-cmd --reload

# MobaXterm 왼쪽 SFTP 창(/root/)에
# C:\Users\hi\Desktop\haproxy_web_pages\server1\index.html 을 끌어다 놓음


# SFTP로 올린 파일(/root)을 Apache 웹 루트(/var/www/html)로 복사
#  → Apache는 /var/www/html 안의 파일만 웹으로 보여주기 때문
cp ~/index.html /var/www/html/index.html

# 맞는 파일이 들어갔는지 확인 (WEB-01이 나와야 정상)
grep WEB- /var/www/html/index.html


```


```javascript
2단계. WEB2 설정 (탭 12, 192.0.2.108)
# WEB1과 동일하게 Apache 설치, 실행, 방화벽 허용
dnf install -y httpd
systemctl enable --now httpd
firewall-cmd --permanent --add-service=http
firewall-cmd --reload

index.html 업로드:

# 반드시 "탭 12"를 먼저 클릭해서 SFTP 창이 WEB2를 가리키게 한 뒤
# C:\Users\hi\Desktop\haproxy_web_pages\server2\index.html 을 끌어다 놓음
# 업로드가 제대로 됐는지 확인 (파일 정보가 나와야 함)
ls -l ~/index.html

# 웹 루트로 복사
cp ~/index.html /var/www/html/index.html

# 확인 (WEB-02가 나와야 정상)
grep WEB- /var/www/html/index.html

겪었던 문제: 처음에는 SFTP 창이 WEB1을 가리킨 상태에서 파일을 올려서 cp: cannot stat '/root/index.html' 오류가 났습니다. 탭 12에서 다시 업로드하고 ls -l로 확인하니 해결됐습니다.
브라우저 확인: http://192.0.2.108에서 파란색 WEB-02 화면이 나와야 합니다.

참고: Apache 동작 원리
# Apache 실행 상태 확인 (active (running)이면 정상, q로 종료)
systemctl status httpd

# 웹 루트 위치 확인 → DocumentRoot "/var/www/html"
#  (Apache 기본 설정이라 따로 바꾸지 않았음)
grep ^DocumentRoot /etc/httpd/conf/httpd.conf
SFTP 경로를 /var/www/html/로 바꾸고 바로 올리면 cp 단계는 생략할 수 있습니다.
```

3-1

```javascript
3-1. HAProxy 설치와 사전 설정
# HAProxy 설치
dnf install -y haproxy

# SELinux가 HAProxy의 8404(통계 페이지) 포트 사용과 백엔드 접속을 막지 않도록 허용
#  (-P: 재부팅 후에도 유지)
setsebool -P haproxy_connect_any 1

# 방화벽에서 80(웹), 8404(통계 페이지) 포트를 영구 허용하고 바로 적용
firewall-cmd --permanent --add-port=80/tcp --add-port=8404/tcp
firewall-cmd --reload

# 원본 설정 파일 백업 (문제가 생기면 되돌릴 수 있게)
cp /etc/haproxy/haproxy.cfg /etc/haproxy/haproxy.cfg.bak

setsebool은 몇 초 정도 걸릴 수 있습니다. 아무 메시지 없이 끝나면 정상입니다.

```

```javascript
3-2. 설정 파일 작성
아래 블록을 cat으로 시작하는 줄부터 EOF까지 통째로 복사해서 터미널에 붙여넣으세요. MobaXterm에서는 마우스 우클릭이 붙여넣기입니다. 마지막 EOF 줄까지 들어가야 파일 작성이 끝납니다.

cat > /etc/haproxy/haproxy.cfg <<'EOF'
[공개 제외: 인증·접속 관련 내용]
# global : HAProxy 프로세스 전체에 적용되는 설정
[공개 제외: 인증·접속 관련 내용]
global
    log         127.0.0.1 local2       # 로그 전송 위치
    chroot      /var/lib/haproxy       # 보안을 위해 이 폴더 안에 가둬서 실행
    pidfile     /var/run/haproxy.pid
    maxconn     4000                   # 최대 동시 접속 수
    user        haproxy                # root가 아닌 haproxy 계정으로 실행
    group       haproxy
    daemon                             # 백그라운드로 실행

[공개 제외: 인증·접속 관련 내용]
# defaults : 아래 frontend/backend에 공통으로 적용되는 기본값
[공개 제외: 인증·접속 관련 내용]
defaults
    mode                http           # HTTP(L7) 모드로 동작
    log                 global
    option              httplog        # HTTP 요청 단위로 로그 기록
    option              dontlognull    # 빈 연결(헬스체크 등)은 로그 생략
    option              forwardfor     # 원래 클라이언트 IP를 X-Forwarded-For 헤더로 전달
    timeout connect     5s             # 백엔드 서버 연결 대기 시간
    timeout client      30s            # 클라이언트 응답 대기 시간
    timeout server      30s            # 백엔드 서버 응답 대기 시간

[공개 제외: 인증·접속 관련 내용]
# frontend : 클라이언트 요청을 받는 입구
[공개 제외: 인증·접속 관련 내용]
frontend web_front
    bind *:80                          # 모든 IP의 80번 포트로 요청을 받음
    default_backend web_back           # 받은 요청을 web_back 그룹으로 전달

[공개 제외: 인증·접속 관련 내용]
# backend : 실제 요청을 처리할 웹 서버 그룹
[공개 제외: 인증·접속 관련 내용]
backend web_back
    balance roundrobin                 # 요청을 WEB1 → WEB2 → WEB1 ... 순서로 번갈아 분배
    option httpchk GET /               # 서버가 살아있는지 GET / 요청으로 주기적으로 검사
    http-response set-header Cache-Control no-store   # 브라우저 캐시 방지 (새로고침마다 실제로 서버에 요청)
    # check : 헬스체크 사용 / inter 2s : 2초마다 검사
    # fall 2 : 2번 연속 실패하면 DOWN / rise 2 : 2번 연속 성공하면 다시 UP
    server web1 192.0.2.107:80 check inter 2s fall 2 rise 2
    server web2 192.0.2.108:80 check inter 2s fall 2 rise 2

[공개 제외: 인증·접속 관련 내용]
# stats : 서버 상태를 웹에서 볼 수 있는 모니터링 페이지
[공개 제외: 인증·접속 관련 내용]
listen stats
    bind *:8404                        # 8404 포트로 접속
    stats enable
    stats uri /stats                   # 접속 주소: http://192.0.2.105:8404/stats
    stats refresh 3s                   # 3초마다 자동 새로고침
EOF
붙여넣은 뒤 제대로 들어갔는지 확인합니다.

# 작성된 파일 내용 확인
cat /etc/haproxy/haproxy.cfg
3-3. 문법 검사 후 실행
# 설정 파일 문법 검사 → "Configuration file is valid"가 나와야 함
haproxy -c -f /etc/haproxy/haproxy.cfg

# HAProxy 실행 + 재부팅 시 자동 실행
systemctl enable --now haproxy

# 실행 상태 확인 → active (running)이면 정상 (q로 빠져나오기)
systemctl status haproxy
```

### 3-4. 동작 확인

<b>① HAProxy 서버 안에서 확인:</b>

```javascript
# HAProxy(자기 자신)에 6번 요청을 보내서 어느 서버가 응답했는지 출력

for i in 1 2 3 4 5 6; do curl -s http://localhost | grep -o 'WEB-0[12]' | head -1; done
-> WEB-01, WEB-02, WEB-01, WEB-02 ... 처럼 번갈아 나오면 성공입니다.

② Windows 브라우저에서 확인:

http://192.0.2.105에서 새로고침 테스트 버튼을 누를 때마다 청록색(WEB-01)과 파란색(WEB-02) 화면이 번갈아 나와야 합니다.
http://192.0.2.105:8404/stats에서는 web_back 표의 web1, web2가 초록색(UP)이어야 합니다.
```

### 문제가 생기면

| 증상 | 확인할 것 |
| --- | --- |
| 문법 검사 오류 | 붙여넣기가 중간에 잘렸을 수 있습니다. <code>cat</code>으로 파일을 보고 3-2를 다시 붙여넣으세요. |
| <code>systemctl</code> 실행 실패 | <code>journalctl -u haproxy -n 30</code>으로 로그를 확인하세요. |
| 503 Service Unavailable | WEB 서버에 연결이 안 되는 상태입니다. HAProxy에서 <code>curl 192.0.2.107</code>, <code>curl 192.0.2.108</code>이 되는지 확인하세요. |
| 한 서버만 계속 나옴 | stats에서 한쪽이 빨간색(DOWN)인지 확인하세요. 브라우저에서는 Ctrl+F5로 새로고침해 보세요. |

### 4단계에서 할 일

```txt
[Windows] → 192.0.2.106:80 (NAT) → 192.0.2.105:80 (HAProxy) → WEB1 / WEB2
```

NAT 서버로 들어온 80번 요청을 HAProxy로 넘겨줍니다. 여기에는 두 가지 설정이 필요합니다.

- <b>DNAT(포트포워딩):</b> 도착지 주소를 .106에서 .105로 바꿉니다.
- <b>MASQUERADE:</b> 출발지 주소를 NAT 서버(.106)로 바꿉니다.

> <b>이전 안내에서 바뀐 점:</b> 처음에는 <code>--direct</code> 규칙으로 MASQUERADE를 안내했습니다. 그런데 Rocky 10에서는 이 방식이 지원되지 않을 수 있습니다. 그래서 같은 역할을 하는 firewalld 기본 기능인 <code>--add-masquerade</code>로 바꿨습니다.


```javascript
4-1. 인터페이스와 방화벽 존 확인
# 인터페이스 이름과 IP 확인 → 192.0.2.106이 붙은 인터페이스 이름을 확인 (보통 enp0s8)
ip -br a

# 각 인터페이스가 어떤 방화벽 존(zone)에 속해 있는지 확인
firewall-cmd --get-active-zones

보통은 이렇게 나옵니다.
public
  interfaces: enp0s3 enp0s8
  
 4-2. IP 포워딩 켜기
# 리눅스가 받은 패킷을 다른 서버로 넘길 수 있게 함 (라우터 역할)
#  /etc/sysctl.d/ 에 파일로 저장 → 재부팅해도 유지

echo 'net.ipv4.ip_forward=1' > /etc/sysctl.d/99-ip-forward.conf

# 설정을 지금 바로 적용
sysctl -p /etc/sysctl.d/99-ip-forward.conf

# 확인 → net.ipv4.ip_forward = 1 이 나와야 함
sysctl net.ipv4.ip_forward
```

### <b>4-3. DNAT + MASQUERADE 설정</b>

```txt
# [DNAT] NAT 서버 80번 포트로 들어온 요청을 HAProxy(192.0.2.105)의 80번 포트로 전달
[공개 제외: 인증·접속 관련 내용]

# [MASQUERADE] NAT 서버를 거쳐 나가는 패킷의 출발지 IP를 NAT 서버 IP(.106)로 바꿈
#  → 이게 없으면 HAProxy가 응답을 NAT를 거치지 않고 Windows로 바로 보내서 접속이 멈춤
#    (NAT 서버와 HAProxy가 같은 네트워크 대역에 있기 때문)
firewall-cmd--permanent--add-masquerade

# 설정 적용
firewall-cmd--reload

# 적용 결과 확인
firewall-cmd--list-all
```

- <code>-list-all</code> 결과에서 아래 두 줄을 확인하세요.

```txt
  masquerade: yes
  forward-ports:
        port=80:proto=tcp:toport=80:toaddr=192.0.2.105
```

### 4-4. 동작 확인

<b>Windows 브라우저</b>에서 아래 주소로 접속합니다. <b>NAT 서버 주소</b>라는 점에 주의하세요.

```txt
http://192.0.2.106
```

<b>새로고침 테스트</b> 버튼을 누를 때마다 WEB-01과 WEB-02가 번갈아 나오면 성공입니다.

이 경우 요청은 <b>Windows → NAT(.106) → HAProxy(.105) → WEB1/WEB2</b> 순서로 지나갑니다.

<b>PowerShell에서 확인할 수도 있습니다.</b>

```txt
1..6 | % { (curl.exe -s http://192.0.2.106 | Select-String -Pattern "WEB-0\d").Matches[0].Value }
```

---

### 문제가 생기면

| 증상 | 확인할 것 |
| --- | --- |
| 접속이 계속 로딩만 됨 | <code>firewall-cmd --list-all</code>에서 <code>masquerade: yes</code>인지 확인하세요. |
| 연결 거부(Connection refused) | forward-ports 줄이 있는지 확인하세요. 4-1에서 인터페이스가 <code>public</code> 존인지도 확인하세요. |
| <code>.105</code>로는 되는데 <code>.106</code>으로는 안 됨 | <code>sysctl net.ipv4.ip_forward</code>가 1인지 확인하세요. NAT 서버에서 <code>curl 192.0.2.105</code>가 되는지도 확인하세요. |

---

## 1\~2단계. WEB1 / WEB2: 웹 서버 만들기

> <b>설명할 때 한 문장:</b> “WEB1과 WEB2에 Apache 웹 서버를 설치하고, 서로 다른 페이지를 넣어 어느 서버가 응답했는지 구분할 수 있게 했습니다.”

```txt
dnf install -y httpd
```

- <code>dnf</code>는 Rocky Linux의 <b>패키지 설치 도구</b>입니다(Windows의 프로그램 설치와 비슷).
- <code>httpd</code>가 <b>Apache 웹 서버</b> 패키지 이름입니다.
- <code>y</code>는 "설치할까요?" 질문에 자동으로 Yes를 답합니다.

```txt
systemctl enable --now httpd
```

- <code>systemctl</code>은 리눅스에서 <b>서비스(프로그램)를 켜고 끄는 명령</b>입니다.
- <code>enable</code>은 <b>재부팅해도 자동 실행</b>되게 등록합니다.
- <code>-now</code>는 등록과 동시에 <b>지금 바로 실행</b>합니다.

```txt
firewall-cmd --permanent --add-service=http
firewall-cmd --reload
```

- Rocky는 방화벽(firewalld)이 기본으로 켜져 있어서 <b>외부 접속이 막혀</b> 있습니다.
- <code>-add-service=http</code>는 웹 포트인 <b>80번을 엽니다</b>.
- <code>-permanent</code>는 재부팅해도 유지되게 <b>설정 파일에 저장</b>합니다. 대신 바로 적용되지는 않습니다.
- <code>-reload</code>로 저장한 설정을 <b>지금 적용</b>합니다.

```txt
cp ~/index.html /var/www/html/index.html
```

- <code>cp</code>는 <b>파일 복사</b>입니다.
- <code>~/index.html</code>은 SFTP로 올린 파일입니다(<code>~</code>는 홈 폴더, root는 <code>/root</code>).
- <code>/var/www/html</code>은 <b>Apache가 웹 페이지를 찾는 폴더(DocumentRoot)</b>입니다. 이 폴더에 넣어야 브라우저에 보입니다.

```txt
grep WEB- /var/www/html/index.html
```

- <code>grep</code>은 파일에서 <b>특정 글자가 들어간 줄을 찾는</b> 명령입니다.
- WEB1에는 <code>WEB-01</code>, WEB2에는 <code>WEB-02</code>가 나오면 맞는 파일이 들어간 겁니다.

---

## 3단계. HAProxy: 로드밸런서 만들기

> <b>설명할 때 한 문장:</b> “HAProxy가 80번 포트로 요청을 받아서 WEB1과 WEB2에 번갈아 나눠 주고, 2초마다 서버 상태를 검사해서 죽은 서버는 자동으로 제외합니다.”

```txt
dnf install -y haproxy
```

- HAProxy(로드밸런서 프로그램)를 설치합니다.

```txt
setsebool -P haproxy_connect_any 1
```

- Rocky에는 <b>SELinux</b>라는 보안 기능이 있어서, 프로그램이 정해진 포트 외에는 쓰지 못하게 막습니다.
- 이 설정으로 HAProxy가 <b>8404(통계 페이지) 같은 포트를 쓰고 다른 서버에 접속하는 것</b>을 허용합니다.
- <code>P</code>는 재부팅 후에도 유지되게 합니다.

```txt
firewall-cmd --permanent --add-port=80/tcp --add-port=8404/tcp
firewall-cmd --reload
```

- 방화벽에서 <b>80(웹)</b>과 <b>8404(통계 페이지)</b> 포트를 엽니다.

```txt
cp /etc/haproxy/haproxy.cfg /etc/haproxy/haproxy.cfg.bak
```

- 원래 설정 파일을 <b>백업</b>합니다. 문제가 생기면 이 파일로 되돌릴 수 있습니다.

```txt
cat > /etc/haproxy/haproxy.cfg <<'EOF'
...
EOF
```

- <code>cat > 파일 <<'EOF' ... EOF</code>는 <b>EOF 사이의 내용으로 파일을 새로 쓰는</b> 방법입니다. vi로 고치는 대신 붙여넣기 한 번으로 끝납니다.

#### 설정 파일 핵심 부분

```txt
frontend web_front
    bind *:80
    default_backend web_back
```

- <b>frontend는 입구</b>입니다. 80번 포트로 들어온 요청을 <code>web_back</code> 그룹으로 보냅니다.

```txt
backend web_back
    balance roundrobin
    option httpchk GET /
    http-response set-header Cache-Control no-store
    server web1 192.0.2.107:80 check inter 2s fall 2 rise 2
    server web2 192.0.2.108:80 check inter 2s fall 2 rise 2
```

- <b>backend는 요청을 실제로 처리할 서버 목록</b>입니다.
- <code>balance roundrobin</code>은 <b>WEB1 → WEB2 → WEB1...</b> 순서로 번갈아 보냅니다. 새로고침할 때마다 화면이 바뀌는 이유입니다.
- <code>option httpchk GET /</code>는 각 서버에 <code>GET /</code> 요청을 보내서 <b>살아 있는지 검사</b>합니다(헬스체크).
- <code>Cache-Control no-store</code>는 브라우저가 페이지를 <b>저장해 두지 못하게</b> 합니다. 그래야 새로고침할 때마다 실제로 서버에 요청이 갑니다.
- <code>check inter 2s fall 2 rise 2</code>는 2초마다 검사하고, <b>2번 연속 실패하면 DOWN</b>, <b>2번 연속 성공하면 UP</b>으로 판단합니다.

```txt
listen stats
    bind *:8404
    stats enable
    stats uri /stats
    stats refresh 3s
```

- <code>listen</code>은 입구와 처리를 한 번에 정의하는 블록입니다.
- <code>http://192.0.2.105:8404/stats</code>에서 <b>서버 상태 모니터링 페이지</b>를 보여주고, 3초마다 자동으로 새로고침합니다.

```txt
haproxy -c -f /etc/haproxy/haproxy.cfg
```

- <code>c</code>(check)는 실행하지 않고 <b>설정 파일 문법만 검사</b>합니다.
- <code>f</code>는 검사할 설정 파일을 지정합니다.
- <code>Configuration file is valid</code>가 나오면 정상입니다.

```txt
systemctl enable --now haproxy
```

- HAProxy를 지금 실행하고, 재부팅할 때도 자동으로 실행되게 합니다.

```txt
for i in 1 2 3 4 5 6; do curl -s http://localhost | grep -o 'WEB-0[12]' | head -1; done
```

- <code>for ... do ... done</code>은 <b>6번 반복</b>합니다.
- <code>curl -s http://localhost</code>는 HAProxy에 <b>웹 요청</b>을 보냅니다(<code>s</code>는 진행 표시 숨김).
- <code>grep -o 'WEB-0[12]'</code>는 응답에서 <code>WEB-01</code>이나 <code>WEB-02</code> <b>글자만 뽑아냅니다</b>.
- <code>head -1</code>은 그중 <b>첫 줄만</b> 보여줍니다.
- 결과가 WEB-01, WEB-02로 번갈아 나오면 roundrobin이 동작한다는 증거입니다.

---

## 4단계. NAT: 주소 변환 서버 만들기

> <b>설명할 때 한 문장:</b> "사용자는 NAT 서버 주소만 알고 접속합니다. NAT 서버가 요청의 도착지를 HAProxy로 바꾸고(DNAT), 출발지를 자기 자신으로 바꿔서(MASQUERADE) 응답이 다시 NAT를 거쳐 돌아오게 했습니다."

```txt
ip -br a
firewall-cmd --get-active-zones
```

- <code>ip -br a</code>는 인터페이스별 IP를 <b>간단히(brief)</b> 보여줍니다.
- <code>-get-active-zones</code>는 각 인터페이스가 <b>어느 방화벽 존</b>에 속하는지 보여줍니다. 설정이 적용될 존을 확인하려는 것입니다.

```txt
echo 'net.ipv4.ip_forward=1' > /etc/sysctl.d/99-ip-forward.conf
sysctl -p /etc/sysctl.d/99-ip-forward.conf
```

- 리눅스는 기본적으로 <b>자기한테 온 패킷만 처리</b>하고, 다른 서버로 넘기지 않습니다.
- <code>ip_forward=1</code>로 바꾸면 <b>받은 패킷을 다른 서버로 넘길 수 있습니다</b>. 라우터 역할을 하게 되는 것입니다.
- <code>echo ... ></code>는 설정을 <b>파일로 저장</b>합니다(재부팅해도 유지).
- <code>sysctl -p</code>는 저장한 설정을 <b>지금 적용</b>합니다.

```txt
firewall-cmd --permanent --add-forward-port=port=80:proto=tcp:toaddr=192.0.2.105:toport=80
```

- <b>DNAT(포트포워딩)</b> 설정입니다.
- NAT 서버의 <b>80번 포트</b>로 들어온 TCP 요청을 <b>192.0.2.105(HAProxy)의 80번</b>으로 넘깁니다.
- 패킷의 <b>도착지 주소</b>가 <code>.106</code>에서 <code>.105</code>로 바뀝니다.

```txt
firewall-cmd --permanent --add-masquerade
```

- <b>MASQUERADE(출발지 변환)</b> 설정입니다.
- NAT를 거쳐 나가는 패킷의 <b>출발지 주소</b>를 Windows에서 <b>NAT 자신(.106)</b>으로 바꿉니다.
- 이 설정이 없으면 HAProxy가 응답을 Windows로 바로 보내고, Windows는 요청을 보낸 적 없는 <code>.105</code>의 응답이라 버립니다. 그래서 접속이 멈춥니다.

```txt
firewall-cmd --reload
firewall-cmd --list-all
```

- 설정을 적용하고, <code>masquerade: yes</code>와 <code>forward-ports</code> 줄이 생겼는지 확인합니다.

---

## 전체 흐름 정리

```txt
① Windows ──요청──▶ NAT(.106)
                     │  DNAT: 도착지 .106 → .105
                     │  MASQUERADE: 출발지 Windows → .106
② NAT ──────────▶ HAProxy(.105)
                     │  roundrobin으로 서버 선택 (헬스체크로 살아있는 서버만)
③ HAProxy ──────▶ WEB1(.107) 또는 WEB2(.108)
                     │  /var/www/html/index.html 응답
④ 응답은 왔던 길을 거꾸로: WEB → HAProxy → NAT → Windows
```

| 서버 | 핵심 명령/설정 | 역할 |
| --- | --- | --- |
| WEB1/WEB2 | <code>dnf install httpd</code>, /var/www/html/index.html | 실제 웹 페이지 제공 |
| HAProxy | <code>balance roundrobin</code>, <code>check</code> | 요청 분산 + 헬스체크 |
| NAT | <code>ip_forward</code>, <code>add-forward-port</code>, <code>add-masquerade</code> | 외부 요청을 내부로 전달 + 주소 변환 |
| 모든 서버 | <code>firewall-cmd --add-...</code>, <code>--reload</code> | 필요한 포트만 열기 |

\[원본 이미지: 원본 페이지에서 확인\]


</details>


<details markdown="1">
<summary>보안</summary>


보안 (원본 하위 자료)

보안(security)
 ㄴ IAM (Identity and Access Management)
 ㄴ 인가(권한, Authorization → AuthZ)
          ㄴ접근 제어(ACL)
                 ㄴ업무에 필요한 권한만 부여
                  =최소 권한의 원칙(PoLP)
PoLP = Principle of Least Privilege


chmod \[-R\] xxx file \| directory

xxx → 숫자 표기

(u \| g \| o) → r,w,x

---

chmod +x file  → all user에 실행권한 부여
chmod u+x file → 소유자만 실행권한 부여
chmod u+x,g+x file → 소유자,그룹사용자만 실행권한 부여

chmod 700 dir-test → dir-test 만 권한변경
chmod -R 700 dir-test -> dir-test 디렉터리 하위에 모든 파일에 상속


Q) 방화벽 관련 shellscript를 생성했다. 이 스크립트는 관리자(소유자)인
나만 읽고,쓰고,실행 가능해야 한다.
-> chmod 700 [abc.sh](http://abc.sh/)

---

```bash
root@server1 ~]# mkdir -p /opt/se_lab/webroot /opt/se_lab/scripts
[root@server1 ~]# touch /opt/se_lab/scripts/deploy.sh
[root@server1 ~]# touch /opt/se_lab/webroot/index.html
[root@server1 ~]# ls -l /opt/se_lab/webroot
-rw-r--r--. 1 root root 0 Oct 21 10:00 index.html

Q1) webserver 문서(index.html)는 누구나 읽을 수 있어야 하지만, 수정은 소유자만
  가능해야 하며, 디렉토리는 실행권한이 필수적이다.
  1) /opt/se_lab/webroot 권한 -> 소유자 r/w/x, 그룹/기타 r/x 	=> 
	chmod 755 /opt/se_lab/webroot

  2) /opt/se_lab/webroot/index.html -> 소유자 r/w, 그룹/기타 r 	=>  
	chmod 644 /opt/se_lab/webroot/index.html
	
[root@server1 ~]# ls -l /opt/se_lab/webroot


Q2) 배포 자동화 스크립트(deploy.sh)는 외부 유출 및 임의 변조를 막기 위해 소유자 외에는 어떠한 권한도 주지 않고, 실행 권한만 추가해야한다.
요구사항:
	1) 초기 권한을 완전히 차단 (ugo-rwx 또는 000)
	2) 소유자(User)에게만 읽기, 쓰기, 실행 권한 부여
	3) 기호 방식(Symbolic mode)을 사용하여 실행 권한 추가 테스트
-> 정답

--정리--
#!/bin/bash

[공개 제외: 인증·접속 관련 내용]
# 리눅스 사용자(User), 그룹(Group), 파일 권한(Permission) 정리
[공개 제외: 인증·접속 관련 내용]

# [1] 사용자와 그룹의 개념
#
# root   : 리눅스 시스템 관리자 계정
# User   : 리눅스에 생성된 사용자 계정 (user1, user2 등)
# Group  : 여러 사용자 계정을 묶어 관리하는 단위
# Others : 파일 소유자도 아니고 파일 소유 그룹에도 속하지 않은 사용자
#
# 파일 권한은 다음 3가지 대상으로 나누어 관리함
#
# u (User)   : 파일 소유자 (사용자 계정 1명)
# g (Group)  : 파일에 지정된 그룹에 속한 사용자
# o (Others) : 소유자도 아니고 해당 그룹에도 속하지 않은 사용자
#
# ※ root는 관리자 권한으로 일반적인 파일 접근 제한을 우회할 수 있음


# [2] 사용자 및 그룹 관리 구조
#
#                 root (관리자)
#                       |
#              사용자 및 그룹 생성
#                       |
#          +------------+------------+
#          |                         |
#     developers 그룹           designers 그룹
#          |                         |
#     +----+----+               +----+----+
#     |         |               |         |
#   user1     user2           user3     user4
#
# 하나의 사용자는 여러 그룹에 소속될 수도 있음


# [3] 그룹 생성
#
# groupadd : 새로운 그룹을 생성하는 명령어
#
# developers 그룹 생성
groupadd developers

# designers 그룹 생성
groupadd designers


# [4] 사용자 계정 생성
#
# useradd : 새로운 사용자 계정 생성
#
# 일반적으로 사용자를 생성하면 기본 그룹도 지정됨
# Rocky Linux에서는 기본 설정에 따라 사용자 전용 그룹이 생성될 수 있음

useradd user1
useradd user2
useradd user3
useradd user4


# [5] 사용자 계정을 그룹에 추가
#
# usermod : 사용자 계정 정보 변경
# -a      : 기존 보조 그룹 유지 (append)
# -G      : 보조 그룹 지정
#
# -aG     : 기존 보조 그룹을 유지하면서 새 그룹에 추가

usermod -aG developers user1
usermod -aG developers user2

usermod -aG designers user3
usermod -aG designers user4


# [6] 사용자 및 그룹 확인

# 현재 로그인한 사용자 확인
whoami

# user1의 UID, GID, 소속 그룹 확인
id user1

# 예시 결과
# uid=1001(user1) gid=1001(user1) groups=1001(user1),1005(developers)
#
# UID    : 사용자 식별 번호
# GID    : 기본 그룹 식별 번호
# groups : 사용자가 소속된 모든 그룹

# 시스템 사용자 목록 확인
[공개 제외: 인증·접속 관련 내용]

# 시스템 그룹 목록 확인
cat /etc/group


# [7] 파일 생성 시 소유자와 그룹
#
# 일반적으로 파일을 생성한 사용자가 소유자가 됨
# 파일의 그룹은 생성 당시 기본 그룹 또는 부모 디렉터리의
# SGID 설정 등에 따라 결정됨

# 예시: user1 계정에서 파일 생성
su - user1
touch ~/deploy.sh

# 파일 소유자와 그룹 확인
ls -l ~/deploy.sh

# 예시 결과
# -rw-r--r-- 1 user1 user1 0 Oct 21 deploy.sh
#               |     |
#             소유자  그룹

# 관리자 계정으로 돌아가기
exit


# [8] 파일 소유자와 그룹 변경
#
# chown : 파일 소유자 변경
# chgrp : 파일 소유 그룹 변경
#
# 소유자 변경은 일반적으로 root 권한이 필요함

# user1의 파일을 root 계정에서 변경
chown user2 /home/user1/deploy.sh

# 파일 소유 그룹 변경
chgrp developers /home/user1/deploy.sh

# 소유자와 그룹 동시에 변경
chown user1:developers /home/user1/deploy.sh

# 변경 결과 확인
ls -l /home/user1/deploy.sh


# [9] 파일 권한의 종류
#
# r (Read)    = 4 : 읽기
# w (Write)   = 2 : 쓰기 및 수정
# x (Execute) = 1 : 실행
#
# 권한 숫자
#
# 7 = 4+2+1 = rwx (읽기, 쓰기, 실행)
# 6 = 4+2   = rw- (읽기, 쓰기)
# 5 = 4+1   = r-x (읽기, 실행)
# 4 = 4     = r-- (읽기)
# 0 =       = --- (권한 없음)


# [10] chmod 명령어로 파일 권한 설정
#
# chmod : 파일 및 디렉터리 권한 변경

# 소유자 : rwx (7)
# 그룹   : r-x (5)
# 기타   : --- (0)
chmod 750 /home/user1/deploy.sh

# 예상 권한
# -rwxr-x--- 1 user1 developers deploy.sh
#
# user1                 : 읽기, 쓰기, 실행 가능
# developers 그룹의 다른 사용자 : 읽기, 실행 가능
# 기타 사용자            : 접근 불가능


# [11] deploy.sh 보안 권한 설정
#
# 문제:
# 소유자 외에는 어떠한 권한도 주지 않고,
# 소유자에게 실행 권한만 추가해야 한다.
#
# u+x : 소유자의 기존 권한을 유지하면서 실행 권한 추가
# go= : 그룹과 기타 사용자의 모든 권한 제거

chmod u+x,go= /home/user1/deploy.sh

# 소유자에게 rwx를 모두 부여하는 경우
chmod 700 /home/user1/deploy.sh

# 700 = rwx------
#
# 소유자 : 읽기, 쓰기, 실행 가능
# 그룹   : 모든 권한 없음
# 기타   : 모든 권한 없음


# [12] 핵심 명령어 정리
#
# useradd  : 사용자 생성
[공개 제외: 인증·접속 관련 내용]
# groupadd : 그룹 생성
# usermod  : 사용자 계정 및 그룹 정보 변경
# whoami   : 현재 사용자 확인
# id       : UID, GID, 그룹 확인
# chown    : 파일 소유자 변경
# chgrp    : 파일 소유 그룹 변경
# chmod    : 파일 접근 권한 변경
# ls -l    : 파일 권한, 소유자, 그룹 확인
#
[공개 제외: 인증·접속 관련 내용]
# 최종 핵심 정리
[공개 제외: 인증·접속 관련 내용]
#
# 1. root 권한으로 사용자 계정과 그룹을 생성할 수 있음
#
# 2. 사용자를 원하는 그룹에 추가하여 관리할 수 있음
#
# 3. 사용자 한 명은 여러 그룹에 소속될 수 있음
#
# 4. 파일에는 소유자 1명과 소유 그룹 1개가 지정됨
#
# 5. 파일 소유자는 사용자 계정이며 그룹은 사용자들의 모임임
#
# 6. chown은 파일 소유자와 소유 그룹을 지정하는 명령어
#
# 7. chmod는 파일을 읽고, 쓰고, 실행할 권한을 지정하는 명령어
#
# 8. 그룹 구성원이라도 그룹에 권한이 없으면 접근할 수 없음
#
# ※ 이 코드는 학습용 명령어 모음이므로
#    이미 존재하는 사용자나 그룹을 다시 생성하면 오류가 발생할 수 있음
#    실제 실습에서는 각 명령어를 필요한 순서대로 실행할 것
[공개 제외: 인증·접속 관련 내용]
```


# UMASK

```bash
[공개 제외: 인증·접속 관련 내용]
# UMASK (User File Creation Mask)
# 새 파일과 디렉터리를 생성할 때 권한을 제한하는 값
[공개 제외: 인증·접속 관련 내용]

# chmod  : 이미 존재하는 파일/디렉터리 권한 변경
# umask  : 앞으로 생성할 파일/디렉터리의 기본 권한 제한

# 기본 생성 권한
# 일반 파일   : 666 (rw-rw-rw-)
# 디렉터리    : 777 (rwxrwxrwx)

# UMASK 022 의미
# 첫 번째 0 : 소유자 권한 제한 없음
# 두 번째 2 : 그룹 쓰기(w) 권한 제거
# 세 번째 2 : 기타 사용자 쓰기(w) 권한 제거

umask 022

# 결과
# 새 일반 파일 : 644 (rw-r--r--)
# 새 디렉터리  : 755 (rwxr-xr-x)

# 현재 UMASK 값 확인
umask

# 기호 형태로 확인
umask -S

# UMASK 077 설정
# 소유자를 제외한 그룹 및 기타 사용자 권한 제거
umask 077

# 결과
# 새 일반 파일 : 600 (rw-------)
# 새 디렉터리  : 700 (rwx------)

# 주의
# umask 명령어로 변경한 값은 일반적으로
# 현재 셸과 그 자식 프로세스에 적용됨
# 로그인 시 설정 파일에 의해 다시 변경될 수 있음
#
# 새 일반 파일에는 기본적으로 실행(x) 권한이 부여되지 않음
# 실행 권한이 필요하다면 chmod +x 등을 사용
[공개 제외: 인증·접속 관련 내용]

한 줄 암기: chmod는 만들어진 파일의 권한을 변경하고, 
umask는 앞으로 만들어질 파일의 기본 권한을 제한
```

# SUID=4000  SGID= 2000 스티키비트

```bash
SUID = 사용자의 권한이 아니라 소유자 권한으로
ls -l 을 쳤을때 권한설정에 s가 붙음 
이걸로 악용하는 사례가있음 왜냐 아무나 다 사용이 가능하게 바꿔주니까
그래서 메일 실습할때 SUID랑 SGID를 메일로 보내는 걸로 보내 원래 권한갯수가 바뀌면 
의심해볼수 있다


스티키비트는 /tmp 디렉터리가 대표적이다  - 공유되는 파일
파일은 파일을 생성한 계정으로 소유자가 설정되며,다른 사용자가 생성한 파일은 삭제 
불가
ls -l을 쳤을때 t가 붙는다 

실습
->
[root@server1 ~]# cd /DATA/
[root@server1 DATA]# vi update_log.c
[root@server1 DATA]# gcc -o update_log update_log.c
[root@server1 DATA]# chown root:root update_log
[root@server1 DATA]# chmod 4755 update_log
[root@server1 DATA]# ls -l
total 24
-rwsr-xr-x. 1 root root 17104 Oct 21 11:01 update_log
-rw-r--r--. 1 root root   720 Oct 21 11:01 update_log.c
[root@server1 DATA]# su - kebyin
Last login: Tue Oct 20 09:28:03 KST 2026 on pts/0
(11:03:15:server1.cloude.com-w)$/DATA/update_log


```



<details markdown="1">
<summary>실습</summary>


```bash
설명 -> 

■ sXid를 이용하여 suid/sgid 모니터링


1. sxid 다운 및 압축해제

-- monitoring 대상 생성 ----------------------------------------
[root@server1 ~]# cd /tmp/
[root@server1 tmp]# touch file_su
[root@server1 tmp]# touch file_sg
[root@server1 tmp]# ls -al file*
-rw-r--r-- 1 root root 0 Jun 10 11:23 file_sg		
-rw-r--r-- 1 root root 0 Jun 10 11:23 file_su
		
[root@server1 tmp]# chmod 4644 file_su		//setuid
[root@server1 tmp]# chmod 2644 file_sg		//setguid
[root@server1 tmp]# ls -al file*
-rw-r-Sr-- 1 root root 0 Jun 10 11:23 file_sg
-rwSr--r-- 1 root root 0 Jun 10 11:23 file_su


[공개 제외: 인증·접속 관련 내용]
[root@server1 ~]# cp sxid-4.20130802.tar.gz  /usr/local/src/
[root@server1 ~]# cd /usr/local/src/
[root@server1 src]# ls
sxid-4.20130802.tar.gz
[root@server1 src]# tar xvzf sxid-4.20130802.tar.gz
...
[root@server1 src]# ls
sxid-4.20130802  sxid-4.20130802.tar.gz
[root@server1 src]# cd sxid-4.20130802
[root@server1 sxid-4.20130802]# ls
aclocal.m4  configure     COPYING  examples     Makefile.in  README.md
autogen.sh  configure.ac  depcomp  install-sh   missing      src
ChangeLog   contrib       docs     Makefile.am  NEWS
[root@server1 sxid-4.20130802]#

 
[공개 제외: 인증·접속 관련 내용]
Compile version : 
./configure(소스파일추출) >> make(소스파일을 *.c) >> make install(실행)
[공개 제외: 인증·접속 관련 내용]


2. sxid 설치
 
[root@server1 Desktop]# cd /usr/local/src
[root@server1 src]# ls
sxid-4.20130802
[root@server1 src]# cd sxid-4.20130802/
[root@server1 sxid-4.20130802]# ls
Makefile  acconfig.h  configure     debian  install-sh  sxid.spec
README    aclocal.m4  configure.in  docs    source

[root@server1 sxid-4.20130802]# ./configure --help
Usage: configure [options] [host]
Options: [defaults in brackets after descriptions]
Configuration:
  --cache-file=FILE       cache test results in FILE
  --help                  print this message
  --no-create             do not create output files
  --quiet, --silent       do not print `checking...' messages
  --version               print the version of autoconf that created configure
Directory and file names:
  --prefix=PREFIX         install architecture-independent files in PREFIX  - 기본적으로 /usr/local/ 에 설치된다.
                          [/usr/local]

- 중략 

[root@server1 sxid-4.20130802]# ./configure	★★		

[root@server1 sxid-4.20130802]# make 	★★

[root@server1 sxid-4.20130802]# make install 	★★

[root@server1 sxid-4.20130802]# whereis sxid	
sxid: /usr/local/bin/sxid



3. sxid 환경 설정 파일
[root@server1 sxid-4.20130802]# cd /usr/local/etc
[root@server1 etc]# ls
[root@server1 etc]# vi sxid.conf		<<< 아래 내용 모두(4번 전까지) 이 파일에 저장

# Configuration file for sXid
# Note that all directories must be absolute with no trailing /'s

# Where to begin our file search
SEARCH = "/" - 파일을 찾을 경로 설정

# Which subdirectories to exclude from searching
EXCLUDE = "/proc /mnt /cdrom /floppy" - 검색에서 제외할 디렉토리 설정

# Who to send reports to
EMAIL = "root" - 작성된 보고서를 수신할 e-mail 주소

# Always send reports, even when there are no changes?
ALWAYS_NOTIFY = "no" - 변경할 내용이 없더라도 메일을 보낼 것인지 설정

# Where to keep interim logs. This will rotate 'x' number of
# times based on KEEP_LOGS below
LOG_FILE = "/var/log/sxid.log"

# How many logs to keep
KEEP_LOGS = "5" - 얼마나 많은 로그파일을 만들 것인지 설정

# Rotate the logs even when there are no changes?
ALWAYS_ROTATE = "no" - 변화가 없을 때도 로그를 순환할 것인지 설정

# Directories where +s is forbidden (these are searched
# even if not explicitly in SEARCH), EXCLUDE rules apply
FORBIDDEN = "/home /tmp" - +s 가 금지된 디렉토리 설정

# Remove (-s) files found in forbidden directories?
ENFORCE = "no" - 금지된 디렉토리에서 발견시 s비트 제거 설정

# This implies ALWAYS_NOTIFY. It will send a full list of
# entries along with the changes
LISTALL = "no" - 변경된 것과 함께 모든 항목의 리스트를 발송

# Ignore entries for directories in these paths
# (this means that only files will be recorded, you
# can effectively ignore all directory entries by
# setting this to "/"). The default is /home since
# some systems have /home g+s.
IGNORE_DIRS = "/home" - 이 경로에서의 디렉토리 항목을 무시하고 파일만 기록한다.

# File that contains a list of (each on it's own line)
# other files that sxid should monitor. This is useful
# for files that aren't +s, but relate to system
# integrity (tcpd, inetd, apache...).
# EXTRA_LIST = "/etc/sxid.list" - sxid 가 모니터링 해야할 파일 목록이 정의된 파일 설정

# Mail program. This changes the default compiled in
# mailer for reports. You only need this if you have changed
# it's location and don't want to recompile sxid.
# MAIL_PROG = "/usr/bin/mail"  - 메일 프로그램

 



4. sXid 실행

[root@server1 ~]# whereis sxid
sxid: /usr/local/bin/sxid /usr/local/etc/sxid.conf


1) 위에서 생성한 setuid, setgid, stickybit 모니터링 수행

[root@server1 etc]# cd
[root@server1 ~]# sxid
[root@server1 ~]# sxid -k
sXid Vers  : 4.20130802
Check run  : Wed Jun 10 11:29:32 2015
This host  : server1
Spotcheck  : /root
Excluding  : /proc /mnt /cdrom /floppy
Ignore Dirs: /home
Forbidden  : /home /tmp


Checking for any additions or removals:
 + /tmp/file_su                    *root:root          4644
 + /tmp/file_sg                    root:*root          2644


Checking for changed attributes or sums/inodes:


Checking for no user/group matches:


Checking for forbidden s[ug]id items:
   /tmp/file_su                    *root:root          4644
   /tmp/file_sg                    root:*root          2644
```


</details>



# 접근제어 ACL

```bash
[root@server1 ~]# useradd jeff
useradd: user 'jeff' already exists

[root@server1 ~]# mkdir /ACLdir
[root@server1 ~]# touch /ACLdir/aclfile
[root@server1 ~]# ls -ld /ACLdir/aclfile
-rw-r--r--. 1 root root 0 Oct 21 11:55 /ACLdir/aclfile
[root@server1 ~]# cd /ACLdir/
[root@server1 ACLdir]# chmod 700 aclfile
[root@server1 ACLdir]# ls -l
total 0
-rwx------. 1 root root 0 Oct 21 11:55 aclfile

--유저 jeff를 생성후 디렉토리 ACLdir을 만든후 빈파일을 만들어 소유자
만 rwx권한을 주었다 --

[root@server1 ACLdir]# su - kebyin
Last login: Wed Oct 21 11:03:15 KST 2026 on pts/0
(11:56:40:server1.cloude.com-w)$cd /ACLdir/
(11:56:48:server1.cloude.com-w)$cat aclfile
cat: aclfile: Permission denied
(11:56:59:server1.cloude.com-w)$exit
logout
[root@server1 ACLdir]# su - jeff
[jeff@server1 ~]$ cd /ACLdir/
[jeff@server1 ACLdir]$ cat aclfile
cat: aclfile: Permission denied
[jeff@server1 ACLdir]$ exit
logout

-> 이렇게 보니까 권한을 소유자만 주니까 케빈이랑 제프는 기타사용자
에 해당되서 다 denied된다 



[root@server1 ACLdir]# setfacl -m u:jeff:rw- aclfile
[root@server1 ACLdir]# ls -l
total 4
-rwxrw----+ 1 root root 0 Oct 21 11:55 aclfile
[root@server1 ACLdir]# getfa
getfacl   getfattr
[root@server1 ACLdir]# getfacl  aclfile
# file: aclfile
# owner: root
# group: root
user::rwx
user:jeff:rw-
group::---
mask::rw-
other::---

[root@server1 ACLdir]# su - kebyin
Last login: Wed Oct 21 11:56:40 KST 2026 on pts/0
(11:58:50:server1.cloude.com-w)$cat aclfile
cat: aclfile: No such file or directory
(11:58:55:server1.cloude.com-w)$cd /ACLdir/
(11:58:59:server1.cloude.com-w)$cat aclfile
cat: aclfile: Permission denied
(11:59:00:server1.cloude.com-w)$exit
logout
[root@server1 ACLdir]# su - jeff
Last login: Wed Oct 21 11:57:16 KST 2026 on pts/0
[jeff@server1 ~]$ cd /ACLdir/
[jeff@server1 ACLdir]$ cat aclfile
[jeff@server1 ACLdir]$ exit
logout

-> 이렇게 jeff만 setfacl 명령어로 rw 권한을 읽고 쓰기만 줬더니 
cat명령어로 들어갈수 있다


[root@server1 ACLdir]# setfacl -x u:jeff aclfile
[root@server1 ACLdir]# getfacl aclfile
# file: aclfile
# owner: root
# group: root
user::rwx
group::---
mask::---
other::---

--> 실습해보고 유저에 대한 권한 삭제를 한다 
```



<details markdown="1">
<summary>SUID,SGID,스티키비트 정리본</summary>


```bash
[공개 제외: 인증·접속 관련 내용]
# 리눅스 특수 권한(SUID / SGID / Sticky Bit) 및 UMASK 정리
[공개 제외: 인증·접속 관련 내용]

# [0] 기본 개념
#
# 일반 권한:
# r = 4 = 읽기
# w = 2 = 쓰기
# x = 1 = 실행 (디렉터리에서는 진입 및 경로 탐색)
#
# 특수 권한:
# SUID       = 4000
# SGID       = 2000
# Sticky Bit = 1000
#
# chmod 숫자 구조:
#
# chmod 4755 파일명
#       ||||
#       |||+-- 기타 사용자 권한
#       ||+--- 그룹 권한
#       |+---- 소유자 권한
#       +----- 특수 권한
#
# 특수 권한은 맨 앞 숫자로 설정함.
# 일반 권한과 별도로 작동함.


[공개 제외: 인증·접속 관련 내용]
# [1] SUID (Set User ID) = 4000
[공개 제외: 인증·접속 관련 내용]

# 역할:
# 프로그램을 실행할 때 파일 소유자의 유효 사용자 권한으로 실행
#
# 예시:
# 파일 소유자 = root
# 실행 사용자 = jeff
#
# jeff가 SUID 프로그램을 실행하면
# 해당 프로그램은 root의 유효 사용자 권한으로 동작함.
#
# 주의:
# jeff 계정 자체가 root로 변경되는 것은 아님.
# 프로그램이 실행되는 동안 적용되는 권한임.


# SUID 설정 예시
chmod 4755 program

# 4 = SUID 설정
# 7 = 소유자 rwx
# 5 = 그룹 r-x
# 5 = 기타 사용자 r-x
#
# 결과:
# -rwsr-xr-x
#    |
#    s = SUID 설정 + 소유자 실행 권한(x) 있음


# 실행 권한이 없는 경우
chmod 4644 program

# 4 = SUID
# 6 = 소유자 rw-
# 4 = 그룹 r--
# 4 = 기타 r--
#
# 결과:
# -rwSr--r--
#    |
#    S = SUID는 있지만 소유자 실행 권한(x)이 없음
#
# 4644에서는 일반 사용자가 프로그램을 실행할 수 없음.
# SUID를 설정했다고 다른 사용자가 소유자의
# 읽기·쓰기 권한을 직접 얻는 것은 아님.


# [SUID 핵심]
#
# - 주로 실행 가능한 프로그램에 사용
# - 파일 소유자의 유효 사용자 권한으로 실행
# - Linux 디렉터리에서는 일반적으로 효과 없음
# - root 소유 파일에 잘못 설정하면 보안 위험 발생 가능
#
# ※ 실제 실행 파일이어야 하며 nosuid 등 보안 설정에
#    따라 SUID의 실행 효과가 제한될 수 있음.


[공개 제외: 인증·접속 관련 내용]
# [2] SGID (Set Group ID) = 2000
[공개 제외: 인증·접속 관련 내용]

# SGID는 파일과 디렉터리에서 역할이 다름.


[공개 제외: 인증·접속 관련 내용]
# 2-1. 파일에 SGID 설정
[공개 제외: 인증·접속 관련 내용]

# 역할:
# 프로그램을 실행하면 파일 소유 그룹의
# 유효 그룹 권한으로 실행됨.
#
# 예시:
#
# 파일 소유자 = root
# 파일 소유 그룹 = developers
# 실행 사용자 = jeff
#
# jeff가 실행하면 프로그램의 유효 그룹이 developers가 됨.
# jeff 계정 자체가 developers 그룹에 추가되는 것은 아님.


chmod 2755 program

# 2 = SGID
# 7 = 소유자 rwx
# 5 = 그룹 r-x
# 5 = 기타 r-x
#
# 결과:
# -rwxr-sr-x
#       |
#       s = SGID 설정 + 그룹 실행 권한(x) 있음


# 그룹 실행 권한이 없는 경우
chmod 2644 program

# 결과:
# -rw-r-Sr--
#       |
#       S = SGID 설정 + 그룹 실행 권한(x) 없음
#
# 2644는 실행 권한이 없는 파일에
# SGID 비트만 설정한 상태임.


[공개 제외: 인증·접속 관련 내용]
# 2-2. 디렉터리에 SGID 설정
[공개 제외: 인증·접속 관련 내용]

# 역할:
# SGID 디렉터리 안에 새로운 파일이나 폴더를 생성하면
# 소유 그룹이 부모 디렉터리의 그룹을 상속함.
#
# 파일 소유자는 실제로 파일을 생성한 사용자로 지정됨.
#
# 예시:
#
# developers 그룹:
#  - user1
#  - user2
#
# /project 디렉터리:
#  - 소유자: root
#  - 소유 그룹: developers


# 그룹 생성 (이미 존재하면 생략)
groupadd developers

# 디렉터리 생성
mkdir -p /project

# 디렉터리 소유자 및 소유 그룹 지정
chown root:developers /project

# SGID 및 소유자/그룹 rwx 권한 설정
chmod 2770 /project

# 2 = SGID
# 7 = 소유자 rwx
# 7 = 그룹 rwx
# 0 = 기타 사용자 권한 없음
#
# 결과:
# drwxrws---
#       |
#       s = SGID 설정 + 그룹 탐색(x) 권한 있음


# [파일 생성 결과 예시]
#
# /project/
#   |
#   +-- test1.txt  → user1:developers
#   |
#   +-- test2.txt  → user2:developers
#
# user1이 만든 파일:
#   소유자 = user1
#   그룹   = developers
#
# user2가 만든 파일:
#   소유자 = user2
#   그룹   = developers
#
# 새 하위 디렉터리도 SGID를 상속하는 것이 일반적임.


# [디렉터리에서 x 권한이 중요한 이유]
#
# 일반 파일의 x = 프로그램 실행
# 디렉터리의 x = 디렉터리 진입 및 경로 탐색
#
# 디렉터리에서:
#
# r   = 파일 이름 목록 확인
# x   = 디렉터리 진입 및 내부 경로 접근
# w+x = 파일 생성·삭제·이름 변경
#
# x가 포함된 숫자:
#
# 1 = --x
# 3 = -wx
# 5 = r-x
# 7 = rwx
#
# 주의:
# SGID는 x가 없어도 설정 가능함.
# 하지만 그룹 구성원이 디렉터리 내부에서 작업하려면
# 적절한 x 및 w 권한이 필요함.
#
# SGID만으로 새 파일에 쓰기 권한이 자동 부여되지는 않음.
# 실제 파일 권한은 umask 및 ACL 등의 영향을 받음.


[공개 제외: 인증·접속 관련 내용]
# [3] Sticky Bit = 1000
[공개 제외: 인증·접속 관련 내용]

# 역할:
# 여러 사용자가 함께 사용하는 공용 디렉터리에서
# 다른 사용자가 소유한 파일을 마음대로
# 삭제하거나 이름을 변경하지 못하도록 제한함.
#
# 주로 디렉터리에 사용함.


[공개 제외: 인증·접속 관련 내용]
# 3-1. Sticky Bit가 없는 경우
[공개 제외: 인증·접속 관련 내용]

# 공용 디렉터리 생성
mkdir -p /shared

# 모든 사용자에게 rwx 권한 부여
chmod 777 /shared

# 결과:
# drwxrwxrwx
#
# user1이 파일 생성
# /shared/user1.txt
#
# user2도 /shared에 w+x 권한이 있으므로
# user1의 파일을 삭제할 수 있음.
#
# 이유:
# 파일 삭제는 파일 자체의 w 권한이 아니라
# 부모 디렉터리의 w+x 권한에 의해 결정되기 때문.


[공개 제외: 인증·접속 관련 내용]
# 3-2. Sticky Bit 설정
[공개 제외: 인증·접속 관련 내용]

chmod 1777 /shared

# 1 = Sticky Bit
# 7 = 소유자 rwx
# 7 = 그룹 rwx
# 7 = 기타 rwx
#
# 결과:
# drwxrwxrwt
#          |
#          t = Sticky Bit + 기타 사용자 x 권한 있음


# [적용 결과]
#
# user1 → user1.txt 생성
# user2 → user2.txt 생성
#
# user1은 자신의 파일 삭제 가능
# user2는 자신의 파일 삭제 가능
#
# user1이 user2.txt 삭제 → 일반적으로 불가능
# user2가 user1.txt 삭제 → 일반적으로 불가능
#
# 파일 소유자, 디렉터리 소유자,
# 적절한 관리자 권한이 있는 사용자는 삭제 가능
#
# ※ Sticky Bit는 삭제와 이름 변경을 제한함.
#    파일 내용의 읽기나 수정을 제한하는 기능은 아님.


# [실제 사용 예시]
#
# /tmp 디렉터리
#
# 여러 사용자가 임시 파일을 생성할 수 있지만
# 다른 사용자의 파일을 마음대로 삭제하지 못하도록 설정

ls -ld /tmp

# 일반적인 결과:
# drwxrwxrwt


# [대문자 T와 소문자 t]

# t = Sticky Bit 설정 + 기타 사용자 x 권한 있음
# T = Sticky Bit 설정 + 기타 사용자 x 권한 없음

chmod 1777 /shared
# drwxrwxrwt

chmod 1776 /shared
# drwxrw-rwT


[공개 제외: 인증·접속 관련 내용]
# [4] 특수 권한을 동시에 적용하는 방법
[공개 제외: 인증·접속 관련 내용]

# 특수 권한은 숫자를 조합하여 설정할 수 있음.
#
# 1 = Sticky Bit
# 2 = SGID
# 3 = SGID + Sticky Bit
# 4 = SUID
# 5 = SUID + Sticky Bit
# 6 = SUID + SGID
# 7 = SUID + SGID + Sticky Bit


# 예시:
# SGID + Sticky Bit 동시 적용

chown root:developers /shared
chmod 3770 /shared

# 3 = SGID(2) + Sticky Bit(1)
# 7 = 소유자 rwx
# 7 = 그룹 rwx
# 0 = 기타 권한 없음
#
# 결과:
# drwxrws--T
#
# SGID:
# 새 파일과 디렉터리가 developers 그룹을 상속
#
# Sticky Bit:
# 다른 사용자가 소유한 파일 삭제·이름 변경 제한
#
# developers 그룹 사용자만 일반적인 접근 가능
#
# 기타 사용자는 x 권한이 없으므로
# Sticky Bit가 대문자 T로 표시됨.


[공개 제외: 인증·접속 관련 내용]
# [5] UMASK (User File Creation Mask)
[공개 제외: 인증·접속 관련 내용]

# 역할:
# 새 파일이나 디렉터리를 생성할 때
# 기본적으로 부여될 권한을 제한하는 설정값
#
# chmod = 이미 생성된 파일의 권한 변경
# umask = 앞으로 생성할 파일의 기본 권한 제한


[공개 제외: 인증·접속 관련 내용]
# 5-1. 파일과 디렉터리의 기본 생성 권한
[공개 제외: 인증·접속 관련 내용]

# 일반적인 기본 생성 기준:
#
# 일반 파일 : 666 = rw-rw-rw-
# 디렉터리  : 777 = rwxrwxrwx
#
# 일반 파일은 기본적으로 실행(x) 권한 없이 생성됨.
#
# UMASK는 기본 권한에서 특정 권한 비트를 제거함.


[공개 제외: 인증·접속 관련 내용]
# 5-2. UMASK 022
[공개 제외: 인증·접속 관련 내용]

umask 022

# 0 = 소유자 권한 제한 없음
# 2 = 그룹 쓰기(w) 권한 제거
# 2 = 기타 쓰기(w) 권한 제거
#
# 결과:
#
# 일반 파일 : 644 = rw-r--r--
# 디렉터리  : 755 = rwxr-xr-x

# 파일 생성
touch test.txt

# 디렉터리 생성
mkdir testdir

# 확인
ls -l test.txt
ls -ld testdir


[공개 제외: 인증·접속 관련 내용]
# 5-3. UMASK 077
[공개 제외: 인증·접속 관련 내용]

umask 077

# 0 = 소유자 권한 제한 없음
# 7 = 그룹의 모든 권한 제거
# 7 = 기타 사용자의 모든 권한 제거
#
# 결과:
#
# 일반 파일 : 600 = rw-------
# 디렉터리  : 700 = rwx------
#
# 소유자만 접근하도록 새 파일을 만들 때 유용함.


[공개 제외: 인증·접속 관련 내용]
# 5-4. UMASK 값 비교
[공개 제외: 인증·접속 관련 내용]

# UMASK      일반 파일       디렉터리
# ----------------------------------------
# 000        666 (rw-rw-rw-) 777 (rwxrwxrwx)
# 022        644 (rw-r--r--) 755 (rwxr-xr-x)
# 027        640 (rw-r-----) 750 (rwxr-x---)
# 077        600 (rw-------) 700 (rwx------)


[공개 제외: 인증·접속 관련 내용]
# 5-5. 현재 UMASK 확인
[공개 제외: 인증·접속 관련 내용]

# 현재 설정값 확인
umask

# 기호 형식으로 확인
umask -S

# 주의:
# umask 명령어 변경은 일반적으로 현재 셸과
# 해당 셸에서 실행한 자식 프로세스에 적용됨.
#
# 시스템의 로그인 설정이나 사용자 설정 파일에 따라
# 새로운 로그인 시 값이 다시 변경될 수 있음.
#
# 실제 생성 권한은 프로그램의 생성 모드와
# 기본 ACL 등의 영향도 받을 수 있음.


[공개 제외: 인증·접속 관련 내용]
# [6] 최종 핵심 비교
[공개 제외: 인증·접속 관련 내용]

# SUID (4000)
# → 실행 파일에서 소유자 권한으로 프로그램 실행
#
# SGID (2000)
# → 실행 파일: 소유 그룹 권한으로 프로그램 실행
# → 디렉터리 : 새로운 파일/폴더의 그룹 상속
#
# Sticky Bit (1000)
# → 공용 디렉터리에서 다른 사람 파일 삭제·이름 변경 제한
#
# UMASK
# → 새 파일/디렉터리 생성 시 기본 권한 제한


# [자주 나오는 chmod 예시]
#
# chmod 4755 program
# → SUID + 소유자 rwx, 그룹/기타 r-x
#
# chmod 2755 program
# → SGID + 소유자 rwx, 그룹/기타 r-x
#
# chmod 2770 /project
# → SGID + 소유자/그룹 rwx, 기타 접근 금지
#
# chmod 1777 /shared
# → Sticky Bit + 모든 사용자 rwx
#
# chmod 3770 /shared
# → SGID + Sticky Bit + 소유자/그룹 rwx
#
# umask 022
# → 새 파일 644, 디렉터리 755
#
# umask 077
# → 새 파일 600, 디렉터리 700


[공개 제외: 인증·접속 관련 내용]
# [7] 시험 암기용 한 줄 요약
[공개 제외: 인증·접속 관련 내용]

# 4000 = SUID       = 파일 소유자 권한으로 실행
# 2000 = SGID       = 파일은 그룹 권한 실행 / 폴더는 그룹 상속
# 1000 = Sticky Bit = 공용 폴더에서 타인 파일 삭제 제한
# UMASK             = 새 파일·폴더의 기본 권한 제한
#
# chmod = 이미 존재하는 파일의 권한 변경
# umask = 앞으로 만들어질 파일의 권한 제한
#
[공개 제외: 인증·접속 관련 내용]
```

# UMASK를 써야 하는 이유 ?

```bash
[공개 제외: 인증·접속 관련 내용]
# UMASK를 사용하는 이유
[공개 제외: 인증·접속 관련 내용]

# 1. 파일/디렉터리 생성 시 기본 권한을 자동으로 제한
# 2. 다른 사용자의 불필요한 접근 방지
# 3. 매번 chmod를 실행할 필요가 없음
# 4. 사용자 및 서버의 기본 보안 정책 설정

# UMASK 022
umask 022
# 새 파일     = 644 (rw-r--r--)
# 새 디렉터리 = 755 (rwxr-xr-x)

# UMASK 077
umask 077
# 새 파일     = 600 (rw-------)
# 새 디렉터리 = 700 (rwx------)

# UMASK 002
umask 002
# 새 파일     = 664 (rw-rw-r--)
# 새 디렉터리 = 775 (rwxrwxr-x)

# chmod = 기존 파일의 권한 변경
# umask = 앞으로 생성되는 파일의 기본 권한 제한
#
# ※ 일반적인 생성 방식이며 프로그램 설정이나
#    기본 ACL에 따라 실제 권한은 달라질 수 있음
[공개 제외: 인증·접속 관련 내용]
```


</details>


</details>


<details markdown="1">
<summary>6 장 Security \[IAM\]</summary>


6 장 Security [IAM] (원본 하위 자료)

system(server) → firewall(iptables, firewall-cmd)
IAM → 계정보안  = 인증(ID/Pass) + 인가(chmod,setfacl)
[공개 제외: 인증·접속 관련 내용]
컨테이너 보안 (쿠버 + 도커)
————————————————————
클라우드 보안(전역 보안)

[공개 제외: 인증·접속 관련 내용]

\[원본 이미지: 원본 페이지에서 확인\]

ㄴ

## 1. 사용자 계정 관리 개념

| 구분 | 설명 |
| --- | --- |
| 사용자 관리 | Linux는 다중 사용자 시스템으로 여러 사용자를 구분하고 관리 |
| 사용자 계정 | 사용자가 Linux 시스템에 접근할 수 있는 식별 수단 |
| 접근 권한 | 사용자마다 파일, 디렉터리, 시스템 자원에 대한 접근 권한을 설정 |
| 사용자 관리 목적 | 보안 강화, 자원 관리, 사용자별 권한 통제 |
[공개 제외: 인증·접속 관련 내용]
[공개 제외: 인증·접속 관련 내용]

## 

[공개 제외: 인증·접속 관련 내용]

사용자 계정 정보는 콜론(<code>:</code>)으로 구분되며, 총 7개 필드로 구성됩니다.

예시: <code>root:x:0:0:root:/root:/bin/bash</code>

| 번호 | ① | ② | ③ | ④ | ⑤ | ⑥ | ⑦ |
| --- | --- | --- | --- | --- | --- | --- | --- |
[공개 제외: 인증·접속 관련 내용]
| 값 | <code>root</code> | <code>x</code> | <code>0</code> | <code>0</code> | <code>root</code> | <code>/root</code> | <code>/bin/bash</code> |
[공개 제외: 인증·접속 관련 내용]

### 핵심 정리

| 항목 | 설명 |
| --- | --- |
[공개 제외: 인증·접속 관련 내용]
[공개 제외: 인증·접속 관련 내용]
| UID | 사용자 식별 번호, root는 <code>0</code> |
| GID | 사용자가 속한 기본 그룹의 번호 |
| <code>/root</code> | root 계정의 홈 디렉터리 |
| <code>/bin/bash</code> | 로그인 시 실행되는 Bash 셸 |

## 3. UID 번호 구분

| UID 범위 | 사용자 유형 | 설명 |
| --- | --- | --- |
| <code>0</code> | root | 시스템 최고 관리자 |
| <code>1~999</code> | 시스템 계정 | 서비스 및 데몬 실행에 주로 사용 |
| <code>1000~</code> | 일반 사용자 | 일반 사용자 계정에 주로 할당 |

## 4. 실습 명령어

| 명령어 | 설명 |
| --- | --- |
[공개 제외: 인증·접속 관련 내용]
[공개 제외: 인증·접속 관련 내용]
[공개 제외: 인증·접속 관련 내용]
| <code>id user1</code> | user1의 UID, GID, 그룹 확인 |
| <code>whoami</code> | 현재 사용자 이름 확인 |
| <code>useradd user1</code> | 새로운 사용자 생성 |
[공개 제외: 인증·접속 관련 내용]
[공개 제외: 인증·접속 관련 내용]

## 5. 핵심 암기 포인트

| 질문 | 핵심 정답 |
| --- | --- |
[공개 제외: 인증·접속 관련 내용]
[공개 제외: 인증·접속 관련 내용]
| UID란? | 사용자를 구분하는 번호 |
| GID란? | 기본 그룹을 구분하는 번호 |
| root의 UID는? | <code>0</code> |
| 일반 사용자 UID는? | 보통 <code>1000</code>부터 |
| <code>/bin/bash</code>란? | 사용자 명령어를 해석하고 실행하는 셸 |
[공개 제외: 인증·접속 관련 내용]

기본권한인 파일들을 수정하면 권한문제가 생길수도 있어서 
systemctl status audit → 누가 접근했는지 볼수 있다.

# Linux Audit란?

- \*Audit(감사)\*\*는 리눅스 시스템에서 누가, 언제, 어떤 파일이나 시스템 자원에 접근하고 어떤 작업을 했는지 기록하는 보안 기능이야

\[원본 이미지: 원본 페이지에서 확인\]

## 2. Audit 관련 명령어

| 명령어 | 역할 |
| --- | --- |
| <code>auditd</code> | 감사 이벤트를 로그 파일에 저장하는 데몬 |
| <code>auditctl</code> | 커널 감사 규칙 등록, 삭제 및 조회 |
| <code>ausearch</code> | 감사 로그에서 특정 사건 검색 |
| <code>aureport</code> | 감사 로그 통계 및 보고서 출력 |
| <code>augenrules</code> | 영구 규칙 파일들을 합쳐 커널에 적용 |

사용자와 관련된 파일과 디렉터리

[공개 제외: 인증·접속 관련 내용]
[공개 제외: 인증·접속 관련 내용]
3. /etc/login.defs
4. /etc/group
5. etc/default/useradd

---

<p>
  6\) /etc/skel
</p>

실제는 루트로 작업 안한다 사용자계정으로 생성후 권한을 준다 sudo를 쓰려면 또 그에맞는 권한을 줘야 한다


</details>



Cloud & DevOps Portfolio | 더비즈온 8기 (원본 하위 자료)

---

[과목 목차로 돌아가기](/library/linux/)
