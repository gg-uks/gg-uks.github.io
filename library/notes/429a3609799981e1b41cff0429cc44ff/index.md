---
layout: page
title: "Monitoring 통합 실습 기록"
permalink: /library/notes/429a3609799981e1b41cff0429cc44ff/
render_with_liquid: false
toc: true
library_group: monitoring
library_order: 90
library_archive: true
library_empty: false
library_summary: "Cacti, 로그 수집, 메트릭, 백업"
---

[← 기술 서재](/library/) · [과목 목차](/library/monitoring/)

Cacti, 로그 수집, 메트릭, 백업.

## 핵심 정리

- 모니터링·로그·백업 관련 개별 실습을 통합한 자료다.
- 자주 보는 명령은 과목별 개별 글에서 찾고, 아래 통합 기록에서 설치 문맥을 확인한다.

## 세부 필기와 실습

## 05. Monitoring & Operations

서버 상태 수집, 시각화, 로그 관리 및 백업을 학습한다.

## 핵심 용어

| 용어 | 개념 | 역할 |
| --- | --- | --- |
| Metric | 수치로 측정한 시스템 상태 | 리소스 사용량·성능 추적 |
| Log | 시스템·애플리케이션의 이벤트 기록 | 장애 원인 분석 |
| SNMP | 네트워크 관리 프로토콜 | 장비 및 서버 정보 수집 |
| Cacti | 네트워크·시스템 그래프 도구 | 수집 지표 시각화 |
| RRDTool | 시계열 데이터 저장 및 그래프 도구 | 일정한 저장 공간에서 변화 추적 |
| Backup | 복구용 데이터 복사본 | 장애 복구 대비 |

## 대표 실습 — Cacti 구축

Rocky Linux 환경에서 Apache, MariaDB, PHP, SNMP, RRDtool 등을 활용하는 설치 매뉴얼을 작성했다. 아래 Cacti 상세 실습에서 명령어와 문제 해결 내용을 확인한다.

```bash
systemctl status httpd
systemctl status mariadb
systemctl status snmpd
```

위 명령은 구성 요소의 상태 확인 예시다.

---

## 상세 학습 자료



<details markdown="1">
<summary>Linux\_Cacti 설치하는방법</summary>


Linux_Cacti 설치하는방법 (원본 하위 자료)

```bash

############################################################
# CACTI 서버 모니터링 구축 매뉴얼
# OS      : Rocky Linux 10.2
# SERVER  : server2
# IP      : 192.0.2.102
# CACTI   : 1.2.x (실습 설치 버전 1.2.32)
#
# 주의: 신규 서버 최초 설치용
#       이미 DB와 Cacti가 설치된 서버에서는 초기화 재실행 금지
############################################################


############################################################
# 01. 운영체제 및 네트워크 확인
############################################################

# Rocky Linux 버전 확인
cat /etc/os-release

# 서버 IP 주소 확인
ip -4 addr

# enp0s3 : VirtualBox NAT 대역 (203.0.113.15)
# enp0s8 : Host-Only 대역 (192.0.2.102)
# 다른 실습 PC에서 접속하려면 접근 가능한 네트워크가 필요

# 서버 현재 시간과 타임존 확인
date
timedatectl

# 시간대가 다를 때만 한국 시간 설정
timedatectl set-timezone Asia/Seoul


############################################################
# 02. 패키지 저장소 설정
############################################################

# EPEL 저장소 설치
dnf install -y epel-release

# CRB 저장소 활성화
dnf config-manager --set-enabled crb

# 패키지 정보 갱신
dnf clean all
dnf makecache

# Cacti 패키지 검색
dnf search cacti

# Rocky Linux 10.2 실습 당시:
# No matches found.
#
# yum install cacti 불가능
# 따라서 공식 GitHub 소스 설치 방식 사용


############################################################
# 03. 필수 패키지 설치
############################################################

# Apache - 웹페이지 제공
# MariaDB - Cacti 설정 및 수집 정보 저장
# PHP - Cacti 웹 프로그램 실행
# RRDtool - 수집 데이터를 저장하고 그래프 생성
# SNMP - 서버와 네트워크 장비 정보 수집
# Git - Cacti 공식 소스 다운로드
# Composer - PHP 라이브러리 관리
# Node.js/npm - 프런트엔드 의존성 관리

dnf install -y \
  httpd httpd-devel \
  mariadb mariadb-server \
  php php-cli php-common php-devel \
  php-fpm php-mysqlnd \
  php-gd php-mbstring php-intl \
  php-xml php-gmp php-ldap php-zip \
  php-process \
  rrdtool \
  net-snmp net-snmp-utils \
  git composer nodejs npm \
  cronie wget tar

# 주요 버전 확인
php -v
mariadb --version
rrdtool --version

# 필수 PHP 확장 확인
php -m | grep -Ei 'mysqli|pdo_mysql|gmp|ldap'


############################################################
# 04. 서비스 실행 및 자동 시작 설정
############################################################

# --now : 서비스 즉시 실행 + 부팅 시 자동 시작

systemctl enable --now httpd
systemctl enable --now mariadb
systemctl enable --now php-fpm
systemctl enable --now snmpd
systemctl enable --now crond

# 전체 서비스 실행 상태 확인
systemctl is-active httpd mariadb php-fpm snmpd crond

# 모두 active가 나오면 정상


############################################################
# 05. MariaDB 초기 보안 설정 (신규 DB에서만)
############################################################

# root 인증 방식, 익명 계정, 테스트 DB 등 정리
mariadb-secure-installation

# MariaDB 접속 (Rocky Linux에서 root 소켓 인증 가능)
mariadb -u root

# 이후 데이터베이스 명령은 별도 SQL 코드 참조


############################################################
# 06. Cacti 소스 다운로드
############################################################

cd /var/www/html

# 폴더가 없을 때만 다운로드
# 1.2.x 안정화 브랜치 사용
git clone -b 1.2.x \
  https://github.com/Cacti/cacti.git cacti

# Cacti 설치 경로 이동
cd /var/www/html/cacti

# 브랜치 확인
git branch --show-current

# 설치 버전 확인
cat include/cacti_version

# 기본 데이터베이스 SQL 확인
ls -lh cacti.sql


############################################################
# 07. Cacti 의존성 설치
############################################################

cd /var/www/html/cacti

# PHP 라이브러리 설치
composer install --no-dev

# Composer 플랫폼 요구사항 확인
composer check-platform-reqs --no-dev

# 프런트엔드 라이브러리 설치
npm install

# 설치 결과 확인
ls -ld include/vendor node_modules

# 주의:
# 실제 운영에서는 검증된 릴리스/태그로 버전 고정 권장
# 신규 설치 중 composer 오류가 나면 누락 모듈부터 확인
############################################################


```

2\. MariaDB 데이터베이스 및 Cacti 테이블 생성

```bash

-- ########################################################
-- 08. MariaDB 데이터베이스 생성
-- 신규 설치에서 최초 1회 실행
-- ########################################################

-- MariaDB 접속
-- 터미널: mariadb -u root


-- 1. Cacti 전용 데이터베이스 생성
CREATE DATABASE cacti
CHARACTER SET utf8mb4
COLLATE utf8mb4_unicode_ci;


-- 2. Cacti 전용 DB 사용자 생성
[공개 제외: 인증·접속 관련 내용]
CREATE USER 'cacti'@'localhost'
[공개 제외: 인증·접속 관련 내용]


-- 3. Cacti 데이터베이스 접근 권한 부여
GRANT ALL PRIVILEGES ON cacti.*
TO 'cacti'@'localhost';


-- 4. 시간대 데이터 조회 권한
GRANT SELECT ON mysql.time_zone_name
TO 'cacti'@'localhost';


-- 5. 권한 반영
FLUSH PRIVILEGES;


-- 6. 데이터베이스 생성 확인
SHOW DATABASES;

-- 7. 접속 종료
EXIT;


```

```bash

############################################################
# 09. Cacti 데이터베이스 초기 테이블 설치
############################################################

# Cacti 전용 DB로 접속되는지 테스트
mysql -u cacti -p cacti

# 접속되면 EXIT; 입력

# SQL 파일 존재 확인
ls -lh /var/www/html/cacti/cacti.sql

# 기존 테이블 개수 확인
mysql -u cacti -p -N -e \
"SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='cacti';"

# 결과가 0인 신규 DB에서만 실행!
# SQL 파일의 테이블 구조를 cacti DB에 가져옴
mysql -u cacti -p cacti < /var/www/html/cacti/cacti.sql

# 테이블 생성 확인
mysql -u cacti -p -e "SHOW TABLES FROM cacti;"

# host, poller, settings, graph_templates 등이
# 출력되면 정상

# 핵심:
# CREATE DATABASE = 빈 데이터베이스 공간 생성
# cacti.sql 가져오기 = 필요한 테이블과 초기 데이터 생성
# SHOW TABLES = 실제 테이블 설치 결과 확인

# 같은 SQL을 기존 DB에 반복 실행하지 말 것
############################################################

```

## 3. MariaDB·PHP·Apache 설정

여기는 네가 실제로 겪었던 DB 연결 오류, PHP 모듈 누락, 시간대 문제를 예방

```bash

############################################################
# 10. MariaDB 성능 및 문자셋 설정
############################################################

# Cacti용 별도 설정 파일 생성
# 기존 DB 설정 파일을 직접 덮어쓰지 않음

vi /etc/my.cnf.d/cacti.cnf

# 아래 INI 설정 내용 입력
# 주의: 메모리 관련 값은 VM 사양에 맞춰 조정

############################################################
# 11. MariaDB 시간대 테이블 설치
############################################################

# 시스템 시간대 정보를 MariaDB에 가져오기
mariadb-tzinfo-to-sql /usr/share/zoneinfo | \
  mariadb -u root mysql

# 이 명령어가 없는 환경은 다음 경로 확인
command -v mysql_tzinfo_to_sql

# 시간대 데이터 확인
mariadb -u root -e \
"SELECT COUNT(*) FROM mysql.time_zone_name;"

# 0보다 크면 시간대 데이터가 존재

############################################################
# 12. MariaDB 설정 적용
############################################################

# root가 아닌 mysql 사용자로 설정 검사
runuser -u mysql -- mariadbd --validate-config

# 오류가 없을 때만 재시작
systemctl restart mariadb

# 실행 상태 확인
systemctl is-active mariadb

# DB 설정 확인
mariadb -u root -e "
SHOW VARIABLES LIKE 'character_set_server';
SHOW VARIABLES LIKE 'collation_server';
SHOW VARIABLES LIKE 'innodb_buffer_pool_size';
SHOW VARIABLES LIKE 'innodb_doublewrite';
"

############################################################
# 13. PHP 설정 수정
############################################################

vi /etc/php.ini

# 아래 설정값 적용
# 앞에 ;가 붙어 있으면 주석이므로 삭제해야 함

# 변경한 설정 적용
systemctl restart php-fpm

# PHP 모듈 확인
php -m | grep -Ei 'mysqli|pdo_mysql|gmp|ldap'

# PHP 시간대 확인
php -r 'echo date_default_timezone_get(), PHP_EOL;'

# 정상 결과: Asia/Seoul

# PHP 현재 시간 확인
php -r 'echo date("Y-m-d H:i:s T"), PHP_EOL;'

############################################################
# 14. Cacti 데이터베이스 연결 파일
############################################################

cd /var/www/html/cacti

# 기본 설정 파일이 없을 때만 복사
if [ ! -f include/config.php ]; then
    cp include/config.php.dist include/config.php
fi

# DB 계정 정보 수정
vi include/config.php

# 아래 PHP 설정값 참조

############################################################
# 15. Apache Cacti 웹 경로 설정
############################################################

cat > /etc/httpd/conf.d/cacti.conf <<'EOF'
Alias /cacti /var/www/html/cacti

<Directory "/var/www/html/cacti">
    Options FollowSymLinks
    AllowOverride None
    Require all granted
    DirectoryIndex index.php
</Directory>
EOF

# Apache 설정 문법 검사
httpd -t

# 정상: Syntax OK
############################################################



```

/etc/my.cnf.d/cacti.cnf에 입력할 내용:

```bash

[mysqld]

# 한글 등 유니코드 지원
character-set-server = utf8mb4
collation-server = utf8mb4_unicode_ci

# 메모리 임시 테이블 크기
max_heap_table_size = 64M
tmp_table_size = 64M

# 데이터 보호를 위해 기본값 유지
innodb_doublewrite = ON

# 아래 항목은 VM RAM 여유를 확인한 후 사용
# 예: RAM 4GB 이상인 실습 환경에서 검토
# innodb_buffer_pool_size = 1G

[client]
default-character-set = utf8mb4

```

`/etc/php.ini`에 입력할 주요 설정:

```bash

; PHP 실행 시간 제한 (초)
max_execution_time = 60

; PHP 최대 메모리
memory_limit = 800M

; PHP 시간대
date.timezone = Asia/Seoul

; 주의!
;date.timezone = Asia/Seoul
; 위처럼 앞에 ;가 있으면 적용되지 않음

```

`/var/www/html/cacti/include/config.php`에서 수정할 부분:

```bash

<?php
// 실제 파일 안의 기존 DB 설정 항목만 수정
// 전체 파일을 이 코드로 덮어쓰지 말 것

$database_type     = 'mysql';
$database_default  = 'cacti';
$database_hostname = 'localhost';
$database_username = 'cacti';
[공개 제외: 인증·접속 관련 내용]
$database_port     = '3306';

```

4\. Cacti 파일 권한 및 데이터 수집 자동화

```bash
############################################################
# 16. Cacti 파일 및 디렉터리 권한
############################################################

cd /var/www/html/cacti

# 데이터 저장 및 로그 디렉터리 생성
mkdir -p rra log cache

# Apache가 그래프 데이터와 로그를 작성하도록 설정
chown -R apache:apache rra log cache

# 설치 중 필요한 디렉터리 권한
chown -R apache:apache resource scripts

# 설정 파일 소유자와 권한
chown apache:apache include/config.php
chmod 640 include/config.php

# SELinux가 Enforcing이면 추가 정책이 필요할 수 있음
getenforce

# 주요 폴더 소유권 확인
ls -ld rra log cache

############################################################
# 17. Cacti Poller 자동 실행
############################################################

# Poller란?
# 등록한 장치의 데이터를 주기적으로 수집하는 프로그램
#
# 흐름:
# Poller 실행 -> 서버 상태 수집 -> RRD 기록 -> 그래프 출력

# 5분 간격 데이터 수집 설정 파일 생성
cat > /etc/cron.d/cacti <<'EOF'
*/5 * * * * apache /usr/bin/php /var/www/html/cacti/poller.php > /dev/null 2>&1
EOF

# crond가 읽을 수 있도록 권한 설정
chmod 644 /etc/cron.d/cacti

# cron 자동 시작
systemctl enable --now crond

# cron 서비스 확인
systemctl is-active crond

# Poller 스케줄 확인
cat /etc/cron.d/cacti

############################################################
# 18. Apache, PHP-FPM 적용 및 테스트
############################################################

# 서비스 재시작
systemctl restart php-fpm httpd

# 웹 서버 응답 확인
curl -I http://127.0.0.1/cacti/

# HTTP 200 OK는 웹 응답 성공
# 단, Cacti 내부 DB 연결까지 보장하는 것은 아님

# 실제 웹 접속 주소:
# http://192.0.2.102/cacti/
############################################################

```

6\. Cacti 데이터 수집 및 그래프 검증

```bash

############################################################
# 19. Poller 정상 작동 확인
############################################################

# Poller 자동 수집 스케줄 확인
cat /etc/cron.d/cacti

# cron 실행 상태
systemctl is-active crond

# Poller 수동 실행
# 예약 실행과 겹치지 않는 시점에 점검 목적으로 실행
runuser -u apache -- \
  /usr/bin/php /var/www/html/cacti/poller.php

# Poller 로그 확인
tail -n 30 /var/www/html/cacti/log/cacti.log

# 정상 로그 예시
# SYSTEM STATS: Method:cmd.php
# Hosts:1 DataSources:5 RRDsProcessed:5
#
# Hosts        : 수집 대상으로 처리한 장치 수
# DataSources  : 처리한 데이터 소스 수
# RRDsProcessed: 처리한 RRD 수


############################################################
# 20. RRD 파일 확인
############################################################

# RRD 파일 저장 디렉터리
ls -lh /var/www/html/cacti/rra/

# RRD란?
# Round Robin Database
# 시계열 데이터를 효율적으로 저장하는 데이터베이스

# 실제 데이터 확인
rrdtool lastupdate \
[공개 제외: 인증·접속 관련 내용]

# 실제 실습에서 확인한 값
# load_1min load_5min load_15min
# 1792634401: 0.24 0.20 0.15

# 0.24 : 1분 평균 부하
# 0.20 : 5분 평균 부하
# 0.15 : 15분 평균 부하

# 값이 숫자로 나오면 실제 RRD 데이터 기록 확인
# nan / U가 나오면 해당 시점의 유효한 데이터 없음


############################################################
# 21. 그래프 데이터가 안 나올 때
############################################################

# 서버 시간
date
timedatectl

# PHP 시간대
php -r 'echo date_default_timezone_get(), PHP_EOL;'

# PHP 시간대는 Asia/Seoul 권장
# MariaDB 시간대도 확인
mariadb -u root -e \
"SELECT @@global.time_zone, @@system_time_zone, NOW();"

# 최근 Poller 로그 확인
tail -n 50 /var/www/html/cacti/log/cacti.log

# RRD 최근 업데이트 시각 확인
rrdtool lastupdate \
[공개 제외: 인증·접속 관련 내용]

# 웹페이지에서 그래프 조회 기간을
# Last Hour 또는 Last Day로 변경하고 새로고침
############################################################

```

7\. 다른 서버를 Cacti에 추가하는 방법

```bash

############################################################
# 22. 원격 서버 SNMP 설정
# 아래 명령어는 모니터링 대상 server1에서 실행!
############################################################

# SNMP 설치
dnf install -y net-snmp net-snmp-utils

# 기존 SNMP 설정 백업
cp /etc/snmp/snmpd.conf /etc/snmp/snmpd.conf.bak

# 설정 파일 편집
vi /etc/snmp/snmpd.conf

# 아래 별도 설정 예시 참조
[공개 제외: 인증·접속 관련 내용]

# 서비스 실행
systemctl enable --now snmpd

# 서비스 확인
systemctl is-active snmpd

# UDP 161 포트 리스닝 확인
ss -lunp | grep :161


############################################################
# 23. 방화벽 설정 (server1)
############################################################

# firewalld가 실행 중인 경우:
# Cacti 서버 IP에서 오는 SNMP 요청만 허용

firewall-cmd --permanent \
  --add-rich-rule='rule family="ipv4" source address="192.0.2.102/32" port port="161" protocol="udp" accept'

firewall-cmd --reload

# 방화벽이 중지된 실습 환경이라면
# firewall-cmd는 실행되지 않을 수 있음


############################################################
# 24. server2에서 원격 SNMP 응답 확인
############################################################

# 아래는 Cacti 서버(server2)에서 실행
[공개 제외: 인증·접속 관련 내용]

snmpwalk -v2c \
[공개 제외: 인증·접속 관련 내용]
  192.0.2.101 \
  1.3.6.1.2.1.1

# 시스템 이름, 설명 등이 출력되면 응답 성공
# Timeout이 나오면 아래 사항 확인
#
# 1. server1 IP가 실제로 192.0.2.101인가?
# 2. server1 snmpd가 active인가?
[공개 제외: 인증·접속 관련 내용]
# 4. UDP 161 방화벽 허용했는가?
# 5. SNMP가 올바른 인터페이스에서 수신하는가?
############################################################

```

SNMP 설정 예시 (`/etc/snmp/snmpd.conf`):

```bash

# SNMP v2c 실습 예시
# server1에서 설정
# 기존 파일을 백업하고 중복 규칙을 정리한 뒤 적용

# UDP 161 포트에서 SNMP 요청 수신
agentAddress udp:161

# Cacti 서버 IP만 읽기 요청 허용
[공개 제외: 인증·접속 관련 내용]
[공개 제외: 인증·접속 관련 내용]

# 장치 정보
sysLocation Server-Room
sysContact Administrator

```

## 9. 실습 완료 후 점검용 핵심 명령어

이 부분은 평소에 Cacti가 정상 작동하는지 확인할 때 그대로 사용

```bash

############################################################
# CACTI 운영 상태 점검 명령어 모음
############################################################

# 1. 서버 IP 확인
ip -4 addr

# 2. 주요 서비스 상태
systemctl is-active httpd mariadb php-fpm snmpd crond

# 3. Cacti 웹 서버 확인
curl -I http://127.0.0.1/cacti/

# 4. DB 테이블 확인
mysql -u cacti -p -e "SHOW TABLES FROM cacti;"

# 5. PHP 모듈 확인
php -m | grep -Ei 'mysqli|pdo_mysql|gmp|ldap'

# 6. PHP 시간대 확인
php -r 'echo date_default_timezone_get(), PHP_EOL;'

# 7. Poller 스케줄 확인
cat /etc/cron.d/cacti

# 8. Poller 동작 로그 확인
tail -n 30 /var/www/html/cacti/log/cacti.log

# 9. RRD 파일 목록
ls -lh /var/www/html/cacti/rra/

# 10. 최근 RRD 실제 데이터 확인
rrdtool lastupdate \
[공개 제외: 인증·접속 관련 내용]

# 11. Apache 오류 로그
tail -n 30 /var/log/httpd/error_log

# 12. 메모리 확인
free -h

# 13. CPU 확인
nproc

# 14. 서버 시간 동기화 상태
timedatectl

# 15. 포트 확인
ss -nltp

############################################################
# 정상 판단 기준
#
# HTTP 응답      : 200 OK
# MariaDB        : active
# php-fpm        : active
# crond          : active
# Cacti Poller   : SYSTEM STATS 로그 출력
# RRD            : 실제 숫자 데이터 저장
# Graph          : 최근 시간 범위에서 그래프 표시
############################################################

```

## 10. 꼭 알아야 하는 핵심 개념

| 프로그램 | 역할 | 쉽게 이해하기 |
| --- | --- | --- |
| Apache | 웹 서버 | Cacti 화면을 보여줌 |
| PHP | 서버 프로그램 실행 | Cacti의 기능을 처리함 |
| MariaDB | 관계형 데이터베이스 | 장치 설정, 사용자, 그래프 설정 등을 저장 |
| SNMP | 네트워크 관리 프로토콜 | 서버 정보를 요청하고 가져옴 |
| Poller | 데이터 수집 엔진 | 주기적으로 정보를 수집 |
| RRDtool | 시계열 데이터 저장·그래프 생성 | 수집값을 기록하고 그래프로 표현 |
| Cron | 예약 작업 실행 | Poller를 5분마다 실행 |
| Cacti | 통합 관리 도구 | 모니터링 설정 및 결과를 웹에서 관리 |


</details>


<details markdown="1">
<summary>프로세스 모니터링 도구</summary>


프로세스 모니터링 도구 (원본 하위 자료)

glances ,포로메테우스,카티


</details>


<details markdown="1">
<summary>시스템 로그 관리</summary>


시스템 로그 관리 (원본 하위 자료)

모니터링

Metric    (자원)
Event
Log
Trace

messages - 시스템 내부에서 이루어지는 로그들이 담김
cron

RCA = Root Cause Analysis

Amazon CloudWatch 에이전트를 Web Application 적용히여 로그를 Amazon CloudWatch Logs로 Push한다 그래서 Ec2가 죽더라도 에러 로그를 볼수가 있다.

ELK_Filebeat_중앙로그관리_노션실습 (원본 하위 자료)


</details>


<details markdown="1">
<summary>Backup</summary>


Backup (원본 하위 자료)

전략적으로 해야한다.
어떤 백업은 길게 해야하고 어떤거는 짧게 해야하기때문이다.

Tar = tape archive = 묶는다 ⇒ tar.gZ ⇒ 묶어서 압축한다.

DISK = 다이렉트 엑세스 메소드 기법
Tape = 시퀀스 엑세스 메소드 기법

aws Glacier = 테입 장치



tar 옵션 파일명.tar.확장자 대상경로
tar -cvf file.tar   묶음
      -tvf file.tar   묶음보기
      -xvf file.tar   묶음추출
————————————————-
      -cvzf file.tar.gz   묶고 압축 (gzip) gz알고리즘 씀
      -tvzf file.tar.gz   묶고 압축된 파일 보기
      -xvzf file.tar.gz  묶고 압축된 파일 추출 (압축해제)
———————————————————————
      -cvzf
      -tvzf        → gzip 보다 약 10퍼센트 압축률 좋음.   CPU오버헤드가 많이 들음
      -xvzf
—————-
      -uvf   


BCP. 비즈니스 컨티뉴스 플랜  ⇒ 업무 연속성 계획



</details>



Cloud & DevOps Portfolio | 더비즈온 8기 (원본 하위 자료)

---

[과목 목차로 돌아가기](/library/monitoring/)
