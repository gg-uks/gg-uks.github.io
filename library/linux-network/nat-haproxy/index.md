---
layout: page
title: "NAT + HAProxy 정리"
permalink: /library/linux-network/nat-haproxy/
toc: true
render_with_liquid: false
---

[← Linux & Network 목차](/library/linux-network/) · [기술 서재](/library/)

> Notion 원본 필기. LAB-IP는 실제 실습 주소를 가린 표기입니다. 인증정보 및 첨부 이미지 일부를 제외했습니다. 원문 실습 명령은 실행 전 환경을 확인하세요.

| 서버 | IP | 역할 | OS |
| --- | --- | --- | --- |
| HAProxy | LAB-IP-56-105 | 로드밸런서 (WEB1/WEB2로 요청 분산) | Rocky Linux 10 |
| NAT | LAB-IP-56-106 | 외부 요청을 HAProxy로 전달 | Rocky Linux 10 |
| WEB1 | LAB-IP-56-107 | 웹 서버 1 (WEB-01 페이지) | Rocky Linux 10 |
| WEB2 | LAB-IP-56-108 | 웹 서버 2 (WEB-02 페이지) | Rocky Linux 10 |

- 네트워크: VirtualBox 호스트 전용 네트워크(LAB-IP-56-0/24). Windows에서 4대 모두 직접 접속할 수 있습니다.
- 각 VM에는 인터넷용 NAT 어댑터(LAB-IP-2-15)가 따로 있어서 `dnf` 설치가 됩니다.

 

```javascript
# 1) MobaXterm → Session → SSH
# 2) Remote host  : 서버 IP (예: LAB-IP-56-107)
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
# C:\Users\labuser\Desktop\haproxy_web_pages\server1\index.html 을 끌어다 놓음


# SFTP로 올린 파일(/root)을 Apache 웹 루트(/var/www/html)로 복사
#  → Apache는 /var/www/html 안의 파일만 웹으로 보여주기 때문
cp ~/index.html /var/www/html/index.html

# 맞는 파일이 들어갔는지 확인 (WEB-01이 나와야 정상)
grep WEB- /var/www/html/index.html


```

  


```javascript
2단계. WEB2 설정 (탭 12, LAB-IP-56-108)
# WEB1과 동일하게 Apache 설치, 실행, 방화벽 허용
dnf install -y httpd
systemctl enable --now httpd
firewall-cmd --permanent --add-service=http
firewall-cmd --reload

index.html 업로드:

# 반드시 "탭 12"를 먼저 클릭해서 SFTP 창이 WEB2를 가리키게 한 뒤
# C:\Users\labuser\Desktop\haproxy_web_pages\server2\index.html 을 끌어다 놓음
# 업로드가 제대로 됐는지 확인 (파일 정보가 나와야 함)
ls -l ~/index.html

# 웹 루트로 복사
cp ~/index.html /var/www/html/index.html

# 확인 (WEB-02가 나와야 정상)
grep WEB- /var/www/html/index.html

겪었던 문제: 처음에는 SFTP 창이 WEB1을 가리킨 상태에서 파일을 올려서 cp: cannot stat '/root/index.html' 오류가 났습니다. 탭 12에서 다시 업로드하고 ls -l로 확인하니 해결됐습니다.
브라우저 확인: http://LAB-IP-56-108에서 파란색 WEB-02 화면이 나와야 합니다.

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
#---------------------------------------------------------------------
# global : HAProxy 프로세스 전체에 적용되는 설정
#---------------------------------------------------------------------
global
    log         127.0.0.1 local2       # 로그 전송 위치
    chroot      /var/lib/haproxy       # 보안을 위해 이 폴더 안에 가둬서 실행
    pidfile     /var/run/haproxy.pid
    maxconn     4000                   # 최대 동시 접속 수
    user        haproxy                # root가 아닌 haproxy 계정으로 실행
    group       haproxy
    daemon                             # 백그라운드로 실행

#---------------------------------------------------------------------
# defaults : 아래 frontend/backend에 공통으로 적용되는 기본값
#---------------------------------------------------------------------
defaults
    mode                http           # HTTP(L7) 모드로 동작
    log                 global
    option              httplog        # HTTP 요청 단위로 로그 기록
    option              dontlognull    # 빈 연결(헬스체크 등)은 로그 생략
    option              forwardfor     # 원래 클라이언트 IP를 X-Forwarded-For 헤더로 전달
    timeout connect     5s             # 백엔드 서버 연결 대기 시간
    timeout client      30s            # 클라이언트 응답 대기 시간
    timeout server      30s            # 백엔드 서버 응답 대기 시간

#---------------------------------------------------------------------
# frontend : 클라이언트 요청을 받는 입구
#---------------------------------------------------------------------
frontend web_front
    bind *:80                          # 모든 IP의 80번 포트로 요청을 받음
    default_backend web_back           # 받은 요청을 web_back 그룹으로 전달

#---------------------------------------------------------------------
# backend : 실제 요청을 처리할 웹 서버 그룹
#---------------------------------------------------------------------
backend web_back
    balance roundrobin                 # 요청을 WEB1 → WEB2 → WEB1 ... 순서로 번갈아 분배
    option httpchk GET /               # 서버가 살아있는지 GET / 요청으로 주기적으로 검사
    http-response set-header Cache-Control no-store   # 브라우저 캐시 방지 (새로고침마다 실제로 서버에 요청)
    # check : 헬스체크 사용 / inter 2s : 2초마다 검사
    # fall 2 : 2번 연속 실패하면 DOWN / rise 2 : 2번 연속 성공하면 다시 UP
    server web1 LAB-IP-56-107:80 check inter 2s fall 2 rise 2
    server web2 LAB-IP-56-108:80 check inter 2s fall 2 rise 2

#---------------------------------------------------------------------
# stats : 서버 상태를 웹에서 볼 수 있는 모니터링 페이지
#---------------------------------------------------------------------
listen stats
    bind *:8404                        # 8404 포트로 접속
    stats enable
    stats uri /stats                   # 접속 주소: http://LAB-IP-56-105:8404/stats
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

**① HAProxy 서버 안에서 확인:**

```javascript
# HAProxy(자기 자신)에 6번 요청을 보내서 어느 서버가 응답했는지 출력

for i in 1 2 3 4 5 6; do curl -s http://localhost | grep -o 'WEB-0[12]' | head -1; done
-> WEB-01, WEB-02, WEB-01, WEB-02 ... 처럼 번갈아 나오면 성공입니다.

② Windows 브라우저에서 확인:

http://LAB-IP-56-105에서 새로고침 테스트 버튼을 누를 때마다 청록색(WEB-01)과 파란색(WEB-02) 화면이 번갈아 나와야 합니다.
http://LAB-IP-56-105:8404/stats에서는 web_back 표의 web1, web2가 초록색(UP)이어야 합니다.
```

### 문제가 생기면

| 증상 | 확인할 것 |
| --- | --- |
| 문법 검사 오류 | 붙여넣기가 중간에 잘렸을 수 있습니다. `cat`으로 파일을 보고 3-2를 다시 붙여넣으세요. |
| `systemctl` 실행 실패 | `journalctl -u haproxy -n 30`으로 로그를 확인하세요. |
| 503 Service Unavailable | WEB 서버에 연결이 안 되는 상태입니다. HAProxy에서 `curl LAB-IP-56-107`, `curl LAB-IP-56-108`이 되는지 확인하세요. |
| 한 서버만 계속 나옴 | stats에서 한쪽이 빨간색(DOWN)인지 확인하세요. 브라우저에서는 Ctrl+F5로 새로고침해 보세요. |

### 4단계에서 할 일

```txt
[Windows] → LAB-IP-56-106:80 (NAT) → LAB-IP-56-105:80 (HAProxy) → WEB1 / WEB2
```

NAT 서버로 들어온 80번 요청을 HAProxy로 넘겨줍니다. 여기에는 두 가지 설정이 필요합니다.

- **DNAT(포트포워딩):** 도착지 주소를 .106에서 .105로 바꿉니다.
- **MASQUERADE:** 출발지 주소를 NAT 서버(.106)로 바꿉니다.

> **이전 안내에서 바뀐 점:** 처음에는 `--direct` 규칙으로 MASQUERADE를 안내했습니다. 그런데 Rocky 10에서는 이 방식이 지원되지 않을 수 있습니다. 그래서 같은 역할을 하는 firewalld 기본 기능인 `--add-masquerade`로 바꿨습니다.



```javascript
4-1. 인터페이스와 방화벽 존 확인
# 인터페이스 이름과 IP 확인 → LAB-IP-56-106이 붙은 인터페이스 이름을 확인 (보통 enp0s8)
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

### **4-3. DNAT + MASQUERADE 설정**

```txt
# [DNAT] NAT 서버 80번 포트로 들어온 요청을 HAProxy(LAB-IP-56-105)의 80번 포트로 전달
firewall-cmd--permanent--add-forward-port=port=80:proto=tcp:toaddr=LAB-IP-56-105:toport=80

# [MASQUERADE] NAT 서버를 거쳐 나가는 패킷의 출발지 IP를 NAT 서버 IP(.106)로 바꿈
#  → 이게 없으면 HAProxy가 응답을 NAT를 거치지 않고 Windows로 바로 보내서 접속이 멈춤
#    (NAT 서버와 HAProxy가 같은 네트워크 대역에 있기 때문)
firewall-cmd--permanent--add-masquerade

# 설정 적용
firewall-cmd--reload

# 적용 결과 확인
firewall-cmd--list-all
```

- `-list-all` 결과에서 아래 두 줄을 확인하세요.

```txt
  masquerade: yes
  forward-ports:
        port=80:proto=tcp:toport=80:toaddr=LAB-IP-56-105
```

### 4-4. 동작 확인

**Windows 브라우저**에서 아래 주소로 접속합니다. **NAT 서버 주소**라는 점에 주의하세요.

```txt
http://LAB-IP-56-106
```

**새로고침 테스트** 버튼을 누를 때마다 WEB-01과 WEB-02가 번갈아 나오면 성공입니다.

이 경우 요청은 **Windows → NAT(.106) → HAProxy(.105) → WEB1/WEB2** 순서로 지나갑니다.

**PowerShell에서 확인할 수도 있습니다.**

```txt
1..6 | % { (curl.exe -s http://LAB-IP-56-106 | Select-String -Pattern "WEB-0\d").Matches[0].Value }
```

---

### 문제가 생기면

| 증상 | 확인할 것 |
| --- | --- |
| 접속이 계속 로딩만 됨 | `firewall-cmd --list-all`에서 `masquerade: yes`인지 확인하세요. |
| 연결 거부(Connection refused) | forward-ports 줄이 있는지 확인하세요. 4-1에서 인터페이스가 `public` 존인지도 확인하세요. |
| `.105`로는 되는데 `.106`으로는 안 됨 | `sysctl net.ipv4.ip_forward`가 1인지 확인하세요. NAT 서버에서 `curl LAB-IP-56-105`가 되는지도 확인하세요. |

---

## 1\~2단계. WEB1 / WEB2: 웹 서버 만들기

> **설명할 때 한 문장:** “WEB1과 WEB2에 Apache 웹 서버를 설치하고, 서로 다른 페이지를 넣어 어느 서버가 응답했는지 구분할 수 있게 했습니다.”

```txt
dnf install -y httpd
```

- `dnf`는 Rocky Linux의 **패키지 설치 도구**입니다(Windows의 프로그램 설치와 비슷).
- `httpd`가 **Apache 웹 서버** 패키지 이름입니다.
- `y`는 "설치할까요?" 질문에 자동으로 Yes를 답합니다.

```txt
systemctl enable --now httpd
```

- `systemctl`은 리눅스에서 **서비스(프로그램)를 켜고 끄는 명령**입니다.
- `enable`은 **재부팅해도 자동 실행**되게 등록합니다.
- `-now`는 등록과 동시에 **지금 바로 실행**합니다.

```txt
firewall-cmd --permanent --add-service=http
firewall-cmd --reload
```

- Rocky는 방화벽(firewalld)이 기본으로 켜져 있어서 **외부 접속이 막혀** 있습니다.
- `-add-service=http`는 웹 포트인 **80번을 엽니다**.
- `-permanent`는 재부팅해도 유지되게 **설정 파일에 저장**합니다. 대신 바로 적용되지는 않습니다.
- `-reload`로 저장한 설정을 **지금 적용**합니다.

```txt
cp ~/index.html /var/www/html/index.html
```

- `cp`는 **파일 복사**입니다.
- `~/index.html`은 SFTP로 올린 파일입니다(`~`는 홈 폴더, root는 `/root`).
- `/var/www/html`은 **Apache가 웹 페이지를 찾는 폴더(DocumentRoot)**입니다. 이 폴더에 넣어야 브라우저에 보입니다.

```txt
grep WEB- /var/www/html/index.html
```

- `grep`은 파일에서 **특정 글자가 들어간 줄을 찾는** 명령입니다.
- WEB1에는 `WEB-01`, WEB2에는 `WEB-02`가 나오면 맞는 파일이 들어간 겁니다.

---

## 3단계. HAProxy: 로드밸런서 만들기

> **설명할 때 한 문장:** “HAProxy가 80번 포트로 요청을 받아서 WEB1과 WEB2에 번갈아 나눠 주고, 2초마다 서버 상태를 검사해서 죽은 서버는 자동으로 제외합니다.”

```txt
dnf install -y haproxy
```

- HAProxy(로드밸런서 프로그램)를 설치합니다.

```txt
setsebool -P haproxy_connect_any 1
```

- Rocky에는 **SELinux**라는 보안 기능이 있어서, 프로그램이 정해진 포트 외에는 쓰지 못하게 막습니다.
- 이 설정으로 HAProxy가 **8404(통계 페이지) 같은 포트를 쓰고 다른 서버에 접속하는 것**을 허용합니다.
- `P`는 재부팅 후에도 유지되게 합니다.

```txt
firewall-cmd --permanent --add-port=80/tcp --add-port=8404/tcp
firewall-cmd --reload
```

- 방화벽에서 **80(웹)**과 **8404(통계 페이지)** 포트를 엽니다.

```txt
cp /etc/haproxy/haproxy.cfg /etc/haproxy/haproxy.cfg.bak
```

- 원래 설정 파일을 **백업**합니다. 문제가 생기면 이 파일로 되돌릴 수 있습니다.

```txt
cat > /etc/haproxy/haproxy.cfg <<'EOF'
...
EOF
```

- `cat > 파일 <<'EOF' ... EOF`는 **EOF 사이의 내용으로 파일을 새로 쓰는** 방법입니다. vi로 고치는 대신 붙여넣기 한 번으로 끝납니다.

#### 설정 파일 핵심 부분

```txt
frontend web_front
    bind *:80
    default_backend web_back
```

- **frontend는 입구**입니다. 80번 포트로 들어온 요청을 `web_back` 그룹으로 보냅니다.

```txt
backend web_back
    balance roundrobin
    option httpchk GET /
    http-response set-header Cache-Control no-store
    server web1 LAB-IP-56-107:80 check inter 2s fall 2 rise 2
    server web2 LAB-IP-56-108:80 check inter 2s fall 2 rise 2
```

- **backend는 요청을 실제로 처리할 서버 목록**입니다.
- `balance roundrobin`은 **WEB1 → WEB2 → WEB1...** 순서로 번갈아 보냅니다. 새로고침할 때마다 화면이 바뀌는 이유입니다.
- `option httpchk GET /`는 각 서버에 `GET /` 요청을 보내서 **살아 있는지 검사**합니다(헬스체크).
- `Cache-Control no-store`는 브라우저가 페이지를 **저장해 두지 못하게** 합니다. 그래야 새로고침할 때마다 실제로 서버에 요청이 갑니다.
- `check inter 2s fall 2 rise 2`는 2초마다 검사하고, **2번 연속 실패하면 DOWN**, **2번 연속 성공하면 UP**으로 판단합니다.

```txt
listen stats
    bind *:8404
    stats enable
    stats uri /stats
    stats refresh 3s
```

- `listen`은 입구와 처리를 한 번에 정의하는 블록입니다.
- `http://LAB-IP-56-105:8404/stats`에서 **서버 상태 모니터링 페이지**를 보여주고, 3초마다 자동으로 새로고침합니다.

```txt
haproxy -c -f /etc/haproxy/haproxy.cfg
```

- `c`(check)는 실행하지 않고 **설정 파일 문법만 검사**합니다.
- `f`는 검사할 설정 파일을 지정합니다.
- `Configuration file is valid`가 나오면 정상입니다.

```txt
systemctl enable --now haproxy
```

- HAProxy를 지금 실행하고, 재부팅할 때도 자동으로 실행되게 합니다.

```txt
for i in 1 2 3 4 5 6; do curl -s http://localhost | grep -o 'WEB-0[12]' | head -1; done
```

- `for ... do ... done`은 **6번 반복**합니다.
- `curl -s http://localhost`는 HAProxy에 **웹 요청**을 보냅니다(`s`는 진행 표시 숨김).
- `grep -o 'WEB-0[12]'`는 응답에서 `WEB-01`이나 `WEB-02` **글자만 뽑아냅니다**.
- `head -1`은 그중 **첫 줄만** 보여줍니다.
- 결과가 WEB-01, WEB-02로 번갈아 나오면 roundrobin이 동작한다는 증거입니다.

---

## 4단계. NAT: 주소 변환 서버 만들기

> **설명할 때 한 문장:** "사용자는 NAT 서버 주소만 알고 접속합니다. NAT 서버가 요청의 도착지를 HAProxy로 바꾸고(DNAT), 출발지를 자기 자신으로 바꿔서(MASQUERADE) 응답이 다시 NAT를 거쳐 돌아오게 했습니다."

```txt
ip -br a
firewall-cmd --get-active-zones
```

- `ip -br a`는 인터페이스별 IP를 **간단히(brief)** 보여줍니다.
- `-get-active-zones`는 각 인터페이스가 **어느 방화벽 존**에 속하는지 보여줍니다. 설정이 적용될 존을 확인하려는 것입니다.

```txt
echo 'net.ipv4.ip_forward=1' > /etc/sysctl.d/99-ip-forward.conf
sysctl -p /etc/sysctl.d/99-ip-forward.conf
```

- 리눅스는 기본적으로 **자기한테 온 패킷만 처리**하고, 다른 서버로 넘기지 않습니다.
- `ip_forward=1`로 바꾸면 **받은 패킷을 다른 서버로 넘길 수 있습니다**. 라우터 역할을 하게 되는 것입니다.
- `echo ... >`는 설정을 **파일로 저장**합니다(재부팅해도 유지).
- `sysctl -p`는 저장한 설정을 **지금 적용**합니다.

```txt
firewall-cmd --permanent --add-forward-port=port=80:proto=tcp:toaddr=LAB-IP-56-105:toport=80
```

- **DNAT(포트포워딩)** 설정입니다.
- NAT 서버의 **80번 포트**로 들어온 TCP 요청을 **LAB-IP-56-105(HAProxy)의 80번**으로 넘깁니다.
- 패킷의 **도착지 주소**가 `.106`에서 `.105`로 바뀝니다.

```txt
firewall-cmd --permanent --add-masquerade
```

- **MASQUERADE(출발지 변환)** 설정입니다.
- NAT를 거쳐 나가는 패킷의 **출발지 주소**를 Windows에서 **NAT 자신(.106)**으로 바꿉니다.
- 이 설정이 없으면 HAProxy가 응답을 Windows로 바로 보내고, Windows는 요청을 보낸 적 없는 `.105`의 응답이라 버립니다. 그래서 접속이 멈춥니다.

```txt
firewall-cmd --reload
firewall-cmd --list-all
```

- 설정을 적용하고, `masquerade: yes`와 `forward-ports` 줄이 생겼는지 확인합니다.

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
| WEB1/WEB2 | `dnf install httpd`, /var/www/html/index.html | 실제 웹 페이지 제공 |
| HAProxy | `balance roundrobin`, `check` | 요청 분산 + 헬스체크 |
| NAT | `ip_forward`, `add-forward-port`, `add-masquerade` | 외부 요청을 내부로 전달 + 주소 변환 |
| 모든 서버 | `firewall-cmd --add-...`, `--reload` | 필요한 포트만 열기 |



> [원본 첨부 이미지 — 공개 검토 전]
