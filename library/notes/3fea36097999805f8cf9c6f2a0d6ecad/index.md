---
layout: page
title: "Nginx 웹 서버와 로드밸런서"
permalink: /library/notes/3fea36097999805f8cf9c6f2a0d6ecad/
render_with_liquid: false
toc: true
library_group: linux
library_order: 20
library_archive: false
library_empty: false
library_summary: "WEB 3대, upstream, 응답 검증"
---

[← 기술 서재](/library/) · [과목 목차](/library/linux/)

WEB 3대, upstream, 응답 검증.

## 핵심 정리

- WEB 서버별 식별 페이지를 구성하고 upstream으로 연결했다.
- nginx -t로 설정을 검사하고 수신 포트와 서비스 상태를 확인한다.
- 반복 요청을 보내 어떤 서버가 응답하는지 확인한다.

## 세부 필기와 실습

## 흐름도

```bash
[외부 PC / 브라우저]
        |
        |  접속
        |  http://198.51.100.235:8080
        v
[NAT 서버]
198.51.100.235
        |
        |  DNAT / MASQUERADE
        |  8080 -> 192.0.2.101:8080
        v
[Nginx 로드밸런서]
192.0.2.101:8080
        |
        |  Round Robin
        |  요청 분산
        |
   +----+----+----+
   |         |    |
   v         v    v
[WEB1]    [WEB2] [WEB3]
192.0.2.103
192.0.2.104
192.0.2.105
   :80        :80      :80

※ 기존 HAProxy는 192.0.2.101:80 에서 별도로 동작
※ Nginx는 192.0.2.101:8080 으로 로드밸런싱 수행
```


```bash
# ==========================================
# STEP 1. WEB 서버 3대 구축
# 작업 위치: WEB1, WEB2, WEB3 각각
# ==========================================

# 1. 서버 접속 (각각 따로 접속)
# WEB1: ssh root@192.0.2.103
# WEB2: ssh root@192.0.2.104
# WEB3: ssh root@192.0.2.105

# 2. 현재 서버 및 IP 확인
hostname
ip -br addr

# 3. Nginx 로드밸런서와 Ping 테스트
ping -c 4 192.0.2.101

# 4. Nginx 설치
dnf install -y nginx

# 5. Nginx 버전 확인
nginx -v

# 6. Nginx 실행 + 부팅 시 자동 실행
systemctl enable --now nginx

# 7. Nginx 실행 상태 확인
systemctl status nginx
# 정상: active (running)

# 8. 웹 서버의 80번 포트 확인
ss -nltp | grep ':80'

# 9. 웹페이지 디렉터리 확인
ls -l /usr/share/nginx/html/

# 10. HTML 파일 작성 또는 수정
vi /usr/share/nginx/html/index.html

# WEB1 → WEB SERVER 1
# WEB2 → WEB SERVER 2
# WEB3 → WEB SERVER 3

# 11. HTML 파일의 SELinux 컨텍스트 복원
restorecon -v /usr/share/nginx/html/index.html

# 12. 웹 서버 내부 HTTP 접속 확인
curl -I http://127.0.0.1
# 정상: HTTP/1.1 200 OK

# 13. 방화벽 실행 상태 확인
firewall-cmd --state

# 14. 현재 허용 서비스 확인
firewall-cmd --list-services

# 15. HTTP 80번 포트 허용
firewall-cmd --permanent --add-service=http

# 16. 방화벽 설정 적용
firewall-cmd --reload

# 17. HTTP 허용 확인
firewall-cmd --list-services
# 정상: http 포함

# 위 작업을 WEB1, WEB2, WEB3 각각 반복한다.
```


## 2. WEB3 HTML 파일 업로드 (실제로 사용한 방법)

```bash

# ==========================================
# STEP 2. WEB3 HTML 파일 업로드
# 파일 이동: Windows → NAT → WEB3
# ==========================================

# 1. Windows PC에서 WinSCP 실행
# 접속 주소: 198.51.100.235
# 프로토콜: SFTP
# 포트: 22
# 계정: root

# 2. Windows Downloads 폴더의 index.html
# 파일을 NAT 서버 /root/에 업로드

# ------------------------------------------
# 아래 명령어는 NAT 서버에서 실행
# ------------------------------------------

# 3. NAT 서버 업로드 확인
ls -lh /root/index.html

# 4. NAT 서버에서 WEB3로 HTML 전송
scp /root/index.html root@192.0.2.105:/root/

# 5. WEB3 접속
ssh root@192.0.2.105

# ------------------------------------------
# 아래 명령어는 WEB3에서 실행
# ------------------------------------------

# 6. HTML 파일 확인
ls -lh /root/index.html

# 7. 기존 HTML 파일 백업
# 기존 파일이 있을 경우 실행
cp /usr/share/nginx/html/index.html \
/usr/share/nginx/html/index.html.bak

# 8. HTML 파일 적용
cp /root/index.html /usr/share/nginx/html/index.html
# 덮어쓰기 메시지가 나오면 y 입력

# 9. SELinux 컨텍스트 복원
restorecon -v /usr/share/nginx/html/index.html

# 10. WEB3 HTML 확인
curl -s http://127.0.0.1 | grep 'WEB SERVER 3'
# 정상: WEB SERVER 3 · WEB-03

# 11. Nginx 웹 서비스 상태 확인
systemctl is-active nginx

```

## 3. Nginx 로드밸런서 설정 (192.0.2.101)

```bash

# ==========================================
# STEP 3. Nginx 로드밸런서 구축
# 작업 위치: 192.0.2.101
# ==========================================

# 1. NAT 서버에서 Nginx LB 서버 접속
ssh root@192.0.2.101

# 2. 기존 HAProxy 포트 확인
ss -nltp | grep haproxy
# HAProxy는 192.0.2.101:80 사용
# Nginx는 8080 포트로 구성

# 3. Nginx 설치
dnf install -y nginx

# 4. Nginx 버전 확인
nginx -v

# 5. 로드밸런싱 파일 생성
vi /etc/nginx/conf.d/loadbalancer.conf

# 아래 코드는 별도 nginx 코드 블록에서 복사하여 입력

# 6. Nginx 기본 설정 백업
cp /etc/nginx/nginx.conf /etc/nginx/nginx.conf.bak

# 7. 기본 포트 변경
vi /etc/nginx/nginx.conf

# 기존:
# listen 80;
# listen [::]:80;

# 변경:
# listen 127.0.0.1:8081;
# 두 번째 listen [::]:80; 은 주석 처리
#
# 이유: 기존 HAProxy의 80 포트와 충돌 방지

# 8. SELinux 상태 확인
getenforce

# 9. SELinux HTTP 포트 확인
semanage port -l | grep http_port_t

# 10. 8081 포트가 허용되지 않았다면 등록
# 다른 SELinux 유형에 등록돼 있다면 먼저 확인
semanage port -a -t http_port_t -p tcp 8081

# 11. Nginx 설정 문법 검사
nginx -t

# 12. Nginx 실행
systemctl start nginx

# 13. Nginx 실행 상태 확인
systemctl status nginx
# 정상: active (running)

# 14. 백엔드 연결 권한 확인
getsebool httpd_can_network_connect

# 15. SELinux 연결 거부가 확인된 경우 허용
setsebool -P httpd_can_network_connect on

# 16. Nginx 접속 테스트
curl -I http://192.0.2.101:8080

# 17. 방화벽 허용 포트 확인
firewall-cmd --list-ports

# 18. Nginx 8080 포트 허용
firewall-cmd --permanent --add-port=8080/tcp

# 19. 방화벽 적용
firewall-cmd --reload

# 20. 변경된 설정 검사 및 재적용
nginx -t
systemctl reload nginx

# 21. 정상 실행 확인
systemctl is-active nginx

# 22. 웹 서버 접속 테스트
curl -I http://192.0.2.101:8080
# 정상: HTTP/1.1 200 OK

```

## 4. NAT 서버 설정 (198.51.100.235)

```bash

# ==========================================
# STEP 4. NAT 포트 포워딩 설정
# 작업 위치: NAT 서버 198.51.100.235
# ==========================================

# 1. NAT 서버 접속
# 현재 다른 서버라면 NAT 서버로 SSH 접속
ssh root@198.51.100.235

# 2. NAT 서버 IP/인터페이스 확인
ip -br addr
ip route

# 3. IP 포워딩 확인
sysctl net.ipv4.ip_forward
# 정상: net.ipv4.ip_forward = 1

# 4. 포워딩이 꺼져 있으면 활성화 (임시)
# 값이 0일 때만 실행
sysctl -w net.ipv4.ip_forward=1

# 5. 기존 NAT 설정 확인
iptables -t nat -L -n -v --line-numbers

# 기존 HAProxy 80 포트 규칙 유지
# PREROUTING: 80 → 192.0.2.101:80
# POSTROUTING: MASQUERADE

# 6. Nginx용 DNAT 규칙 추가
# 이미 있으면 중복 실행하지 않음
iptables -t nat -A PREROUTING \
-p tcp -d 198.51.100.235 --dport 8080 \
-j DNAT --to-destination 192.0.2.101:8080

# 외부 PC가 NAT:8080으로 접속하면
# Nginx 192.0.2.101:8080으로 전달

# 7. Nginx용 MASQUERADE 추가
# 이미 있으면 중복 실행하지 않음
# enp0s8이 실제 내부망 출력 인터페이스인지 확인
iptables -t nat -A POSTROUTING \
-p tcp -o enp0s8 -d 192.0.2.101 --dport 8080 \
-j MASQUERADE

# 요청의 출발지 IP를 NAT 서버 내부망 주소로 변경
# 응답이 NAT 서버를 경유하도록 구성

# 8. FORWARD 방화벽 정책 확인
iptables -L FORWARD -n -v --line-numbers
# 차단 규칙이 있다면 별도 허용 설정 필요

# 9. NAT 규칙 최종 확인
iptables -t nat -L -n -v --line-numbers

# 목표:
# PREROUTING
# 80   → 192.0.2.101:80
# 8080 → 192.0.2.101:8080

# POSTROUTING
# 80   → MASQUERADE
# 8080 → MASQUERADE

# 10. NAT 서버에서 Nginx 연결 확인
curl -I http://192.0.2.101:8080

# 주의
# iptables -A 중복 실행 금지
# 기존 HAProxy 80 포트 규칙 삭제 금지
# firewalld 정책 및 FORWARD 허용 여부 확인
# 재부팅 후 NAT 규칙 유지 여부는 별도 설정 필요

```

## 5. 최종 테스트 (Nginx 로드밸런서 서버에서)

```bash

# ==========================================
# STEP 5. 최종 로드밸런싱 테스트
# 작업 위치: 192.0.2.101
# ==========================================

# 1. Nginx 실행 확인
systemctl is-active nginx
# 정상: active

# 2. 기존 HAProxy 실행 확인
systemctl is-active haproxy
# 정상: active

# 3. Nginx 포트 확인
ss -nltp | grep ':8080'

# 4. WEB 서버 3대 직접 연결 확인
for ip in 103 104 105; do
    echo "===== WEB $ip ====="
    curl --connect-timeout 2 --max-time 5 -s \
    -o /dev/null -w "HTTP %{http_code}\n" \
    http://192.168.56.$ip/
done

# 정상: 103, 104, 105 모두 HTTP 200

# 5. Nginx 로드밸런싱 9회 테스트
for i in {1..9}; do
    echo -n "요청 $i: "
    curl -s --max-time 5 http://192.0.2.101:8080 \
    | grep -o 'WEB SERVER [123] · WEB-0[123]' | head -1
done

# 정상 예시
# 요청 1: WEB SERVER 1 · WEB-01
# 요청 2: WEB SERVER 2 · WEB-02
# 요청 3: WEB SERVER 3 · WEB-03
# 요청 4: WEB SERVER 1 · WEB-01
# 요청 5: WEB SERVER 2 · WEB-02
# 요청 6: WEB SERVER 3 · WEB-03

# 6. Nginx 오류 로그 확인
tail -n 30 /var/log/nginx/error.log

# 7. 외부 PC 브라우저 접속
# http://198.51.100.235:8080

# 8. 브라우저 새로고침 후
# WEB1 → WEB2 → WEB3 분산 여부 확인

```

---

[과목 목차로 돌아가기](/library/linux/)
