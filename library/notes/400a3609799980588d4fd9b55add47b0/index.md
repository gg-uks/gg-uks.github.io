---
layout: page
title: "로드밸런싱 알고리즘 검증"
permalink: /library/notes/400a3609799980588d4fd9b55add47b0/
render_with_liquid: false
toc: true
library_group: linux
library_order: 21
library_archive: false
library_empty: false
library_summary: "Round Robin, Weighted, Least Connections, Source Hash"
---

[← 기술 서재](/library/) · [과목 목차](/library/linux/)

Round Robin, Weighted, Least Connections, Source Hash.

## 핵심 정리

- Round Robin은 순차, Weighted는 가중치, Least Connections는 현재 연결 수 기준이다.
- Source Hash는 출발지 주소를 기준으로 선택한다.
- 실습의 5:3:1 가중치와 서버별 응답 집계를 살펴본다.

## 세부 필기와 실습

구현은 다되있음

외부아이피는 198.51.100.235
NAT = 192.0.2.100
Haproxy & Nginx = 192.0.2.101
192.0.2.103\~5 = web1,2,3


```javascript

6. 전체 구현 순서 요약

1. 웹 서버 3대

Nginx 설치 → 테스트 페이지 생성 → HTTP 허용 → 통신 확인

2. NAT VM

IP 포워딩 → 영구 설정 → 8080 포트 전달 → Masquerade → 확인

3. HAProxy VM

설치 → 설정 파일 작성 → 설정 검사 → 실행 → 방화벽 → 백엔드 확인

4. 같은 VM의 Nginx

8080 리슨 확인 → 설정 검사 → 서비스 실행 확인

5. 최종 시연

외부 접속 → 알고리즘별 분배 → 서버 중지 → 자동 제외 → 서버 복구

[공개 제외: 인증·접속 관련 내용]
1. 먼저 웹 서버 3대 준비
HAProxy가 요청을 전달할 대상이 먼저 실행되고 있어야 해. web1, web2, web3 각각에서
아래 작업을 해.

1-1. Nginx 설치 및 실행
각 웹 서버에서 실행:
sudo dnf install nginx -y
sudo systemctl enable --now nginx

설치 상태 확인:
sudo systemctl status nginx


1-2. 서버마다 다른 테스트 페이지 만들기
web1 (192.0.2.103):
echo "Hello from WEB1" | sudo tee /usr/share/nginx/html/index.html


web2 (192.0.2.104):
echo "Hello from WEB2" | sudo tee /usr/share/nginx/html/index.html


web3 (192.0.2.105):
echo "Hello from WEB3" | sudo tee /usr/share/nginx/html/index.html


1-3. 웹 서버 방화벽 설정
각 웹 서버에서 실행:
sudo firewall-cmd --permanent --add-service=http
sudo firewall-cmd --reload


HAProxy VM에서 연결을 확인해.
curl http://192.0.2.103/
curl http://192.0.2.104/
curl http://192.0.2.105/


세 서버의 서로 다른 메시지가 출력되면 다음 단계로 진행하면 돼.

2. NAT VM 설정 (192.0.2.100)
모든 명령어는 NAT VM에서 실행해.
2-1. IP 포워딩 활성화
sudo sysctl -w net.ipv4.ip_forward=1


현재 값 확인:
sysctl net.ipv4.ip_forward


net.ipv4.ip_forward = 1이 출력되어야 해.
2-2. IP 포워딩 영구 적용
echo 'net.ipv4.ip_forward=1' | sudo tee /etc/sysctl.d/99-router.conf
sudo sysctl --system


이렇게 하면 재부팅한 뒤에도 설정이 유지돼.
2-3. 활성화된 방화벽 영역 확인
sudo firewall-cmd --get-active-zones


이후 명령어는 외부 인터페이스가 public 영역에 있다고 가정해. 실제 결과가 다르면 해당 영역을 사용해야 해.
2-4. 외부 8080(사용자가 접속하는 포트) → HAProxy 80(HAProxy가 요청을 받는 포트 전달)

sudo firewall-cmd --permanent --zone=public --add-port=8080/tcp

sudo firewall-cmd --permanent --zone=public \
  --add-forward-port=port=8080:proto=tcp:toport=80:toaddr=192.0.2.101

sudo firewall-cmd --permanent --zone=public --add-masquerade

sudo firewall-cmd --reload


설정 의미:
코드 역할
--add-port=8080/tcp	외부 TCP 8080 포트 허용
--add-forward-port	요청을 192.0.2.101:80으로 전달
--add-masquerade	NAT의 주소 변환 기능 활성화
--reload	영구 방화벽 설정 적용
2-5. NAT 설정 확인
sysctl net.ipv4.ip_forward
sudo firewall-cmd --zone=public --list-all
ip addr
ip route


확인할 사항은 IP 포워딩 값이 1인지, 포트 전달 규칙이 등록되었는지, 외부 및 내부 네트워크 인터페이스가 실제로 연결되어 있는지야.

3. HAProxy 설치 및 설정 (192.0.2.101)
3-1. HAProxy 설치
HAProxy VM에서 실행해.
sudo dnf install haproxy -y


3-2. 기존 설정 파일 백업
sudo cp /etc/haproxy/haproxy.cfg /etc/haproxy/haproxy.cfg.bak


3-3. 설정 파일 편집
sudo vi /etc/haproxy/haproxy.cfg


기존 설정을 교체할 경우 :%d로 내용을 지울 수 있어. 백업한 뒤 아래의 전체 설정을 입력해.
global
    log 127.0.0.1 local0
    maxconn 4000

defaults
    log global
    mode http
    option httplog
    option dontlognull
    timeout connect 5s
    timeout client 30s
    timeout server 30s

frontend web_front
    bind 192.0.2.101:80

    # URL의 algo 파라미터로 알고리즘 선택
    acl algo_rr       url_param(algo) -m str roundrobin
    acl algo_weighted url_param(algo) -m str weighted
    acl algo_least    url_param(algo) -m str leastconn
    acl algo_source   url_param(algo) -m str source

    use_backend be_weighted if algo_weighted
    use_backend be_leastconn if algo_least
    use_backend be_source if algo_source
    use_backend be_roundrobin if algo_rr

    # 알고리즘이 없으면 Round Robin
    default_backend be_roundrobin

# 1. Round Robin: 순차 분배
backend be_roundrobin
    balance roundrobin
    option httpchk GET /
    server web1 192.0.2.103:80 check
    server web2 192.0.2.104:80 check
    server web3 192.0.2.105:80 check

# 2. Weighted Round Robin: 가중치 5:3:1
backend be_weighted
    balance roundrobin
    option httpchk GET /
    server web1 192.0.2.103:80 check weight 5
    server web2 192.0.2.104:80 check weight 3
    server web3 192.0.2.105:80 check weight 1

# 3. Least Connections: 최소 연결 수 우선
backend be_leastconn
    balance leastconn
    option httpchk GET /
    server web1 192.0.2.103:80 check
    server web2 192.0.2.104:80 check
    server web3 192.0.2.105:80 check

# 4. Source Hash: 클라이언트 IP 기반 분배
backend be_source
    balance source
    option httpchk GET /
    server web1 192.0.2.103:80 check
    server web2 192.0.2.104:80 check
    server web3 192.0.2.105:80 check


기존 코드에서 중요한 수정 사항은 다음과 같아.
- bind 192.0.2.101:80: HAProxy의 실제 IP와 포트 사용
- 백엔드 서버 IP: .103, .104, .105로 통일
- check: 서버 상태 검사
- weight 5, weight 3, weight 1: 가중치 분배 설정
- default_backend be_roundrobin: 알고리즘을 지정하지 않으면 기본 분배 방식 사용
3-5. 설정 검사
sudo haproxy -c -f /etc/haproxy/haproxy.cfg


오류가 없다면 다음 단계로 진행해.
3-6. HAProxy 실행 및 자동 시작
sudo systemctl enable --now haproxy
sudo systemctl status haproxy


설정을 수정한 뒤에는 다음 순서로 적용해.
sudo haproxy -c -f /etc/haproxy/haproxy.cfg
sudo systemctl reload haproxy


3-7. HAProxy 방화벽 설정
sudo firewall-cmd --permanent --add-service=http
sudo firewall-cmd --reload


이렇게 하면 기본적으로 TCP 80 포트가 허용돼. 실제 방화벽 영역이 public이 아니라면 해당 영역에 맞춰 설정해야 해.
3-8. HAProxy에서 웹 서버 연결 확인
curl http://192.0.2.103/
curl http://192.0.2.104/
curl http://192.0.2.105/


여기서 세 서버가 모두 응답해야 HAProxy 로드밸런싱 테스트를 진행할 수 있어.

4. 같은 VM의 Nginx 설정 (192.0.2.101:8080)
HAProxy와 Nginx가 같은 VM에 있으므로, 두 서비스가 서로 다른 포트를 사용하도록 확인해야 해.
4-1. 현재 포트 사용 상태 확인
HAProxy VM에서 실행해.
sudo ss -lntp | grep -E ':80|:8080'


HAProxy는 192.0.2.101:80, Nginx는 192.0.2.101:8080에서 리슨하는 것이 목표야.
4-2. Nginx 설정 확인
sudo grep -R "listen" /etc/nginx/


Nginx 설정에 이미 listen 8080;이 있다면 중복으로 추가하지 마. 없다면 /etc/nginx/conf.d/nginx8080.conf에 다음과 같은 서버 설정을 추가할 수 있어.
server {
    listen 8080;
    server_name _;

    root /usr/share/nginx/html;
    index index.html;
}


설정을 새로 만들었다면 검사하고 적용해.
sudo nginx -t
sudo systemctl enable --now nginx
sudo systemctl reload nginx


이 설정은 Nginx가 제공할 페이지가 /usr/share/nginx/html/에 있다는 전제야.

중요: NAT의 외부 8080 포트는 이미 HAProxy의 80 포트로 전달되도록 설정했어. 따라서 http://198.51.100.235:8080/으로 접속하면 Nginx가 아니라 HAProxy가 요청을 받아. Nginx에 직접 접속할 때는 내부에서 http://192.0.2.101:8080/을 사용하면 돼.

5. 최종 테스트 및 시연 순서
5-1. HAProxy 직접 접속 테스트
HAProxy VM 또는 내부 네트워크에서 접속해.
curl "http://192.0.2.101/?algo=roundrobin"
curl "http://192.0.2.101/?algo=weighted"
curl "http://192.0.2.101/?algo=leastconn"
curl "http://192.0.2.101/?algo=source"


5-2. 외부 주소로 접속
외부 클라이언트에서 다음 주소를 사용해.
- 기본 분배: http://198.51.100.235:8080/
- Round Robin: http://198.51.100.235:8080/?algo=roundrobin
- Weighted: http://198.51.100.235:8080/?algo=weighted
- Least Connections: http://198.51.100.235:8080/?algo=leastconn
- Source Hash: http://198.51.100.235:8080/?algo=source
5-3. 웹 서버 한 대 중지 테스트
예를 들어 web2에서 실행해.
sudo systemctl stop nginx


HAProxy에서 다음 명령어를 실행해.
curl -s http://192.0.2.101/


여러 번 요청을 보내면 web2가 정상적으로 제외됐는지 확인할 수 있어. 상태 확인에는 잠시 시간이 걸릴 수 있어.

web2 복구:
sudo systemctl start nginx


HAProxy가 web2를 다시 정상 서버로 인식하는지 확인해.
```

---

[과목 목차로 돌아가기](/library/linux/)
