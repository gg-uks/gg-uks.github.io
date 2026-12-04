---
layout: page
title: "ELK Filebeat 중앙 로그 관리"
permalink: /library/notes/aaba36097999829cbfab01daa4f241ba/
render_with_liquid: false
toc: true
library_group: monitoring
library_order: 5
library_archive: false
library_empty: false
---

[← 기술 서재](/library/) · [과목 목차](/library/monitoring/)

> Notion 원본 학습 필기. 공개용으로 접속 정보·개인정보를 가렸으며 첨부 이미지와 파일은 이전하지 않았습니다. 실습 당시 기록이므로 운영 환경에 적용하기 전에 검토가 필요합니다.

# Filebeat + ELK 중앙 집중식 SSH 보안 로그 관리


<b>실습 환경:</b> Rocky Linux 10.x · Elasticsearch / Kibana / Logstash / Filebeat 7.17.29

<b>실습 일자:</b> 2026-10-30

<b>상태:</b> Filebeat → Logstash → Elasticsearch → Kibana 로그 수집 및 Grok 필드 분리 확인


## 1. 구축 목적

각 Linux 서버에 직접 접속해 <code>/var/log/secure</code>를 확인하는 대신, Filebeat로 로그를 중앙 서버에 전송하고 ELK에서 검색·분석한다.

- SSH 로그인 성공/실패를 중앙 수집
- 계정명(<code>ssh_user</code>), 접속 원본 IP(<code>client_ip</code>), 포트(<code>client_port</code>) 추출
- Kibana Discover에서 검색하고 대시보드로 확장
- 방화벽, 데이터 수집, 파싱 문제 해결 경험 정리

## 2. 실습 환경

| 구성요소 | 서버 | IP/포트 | 역할 |
| --- | --- | --- | --- |
| SSHD / PAM / rsyslog | Server1 | <code>192.0.2.101:22</code> | 인증 수행 및 <code>/var/log/secure</code> 기록 |
| Filebeat 7.17.29 | Server1 | → <code>192.0.2.103:5044</code> | 파일 변경분 수집·전송 |
| Logstash 7.17.29 | Server3 | <code>192.0.2.103:5044</code> | Beats 입력, Grok 분석 |
| Elasticsearch 7.17.29 | Server3 | <code>127.0.0.1:9200</code> | 문서 저장·검색 |
| Kibana 7.17.29 | Server3 | <code>192.0.2.103:5601</code> | 웹 검색·시각화 |
| Windows 관리자 PC | 호스트 | <code>192.0.2.1</code> (실습 시 관찰) | SSH 접속 시도 및 Kibana 접속 |

<b>주의:</b> 이 구성은 격리된 실습망용이다. Elasticsearch 7.x에서 보안 설정을 추가하지 않은 HTTP 구성은 인터넷에 노출하지 않는다. 7.17 계열은 구버전으로 새 운영 환경에는 현재 지원 버전 및 인증/TLS 구성을 권장한다.

## 3. 아키텍처 및 플로우차트

```mermaid
flowchart TD
    A["Windows PC
192.0.2.1"] -->|"SSH :22 로그인 시도"| B["Server1 sshd / PAM
192.0.2.101"]
    B --> C{"인증 성공?"}
[공개 제외: 인증·접속 관련 내용]
[공개 제외: 인증·접속 관련 내용]
    D --> F["Server1
/var/log/secure"]
    E --> F
    F --> G["Filebeat
파일 추가분 읽기"]
    G -->|"TCP 5044 / Push"| H["Server3 Logstash
192.0.2.103"]
    H --> I["Grok 필드 추출
ssh_user, client_ip, client_port"]
    I --> J[("Elasticsearch
sshd-secure-YYYY.MM.dd")]
    J --> K["Kibana :5601
Discover / Dashboard"]
```

### 동작 원리

1. Server1의 SSHD가 인증을 수행하며 PAM 등에서 이벤트가 발생한다.
2. rsyslog 등 시스템 로깅 설정에 따라 <code>/var/log/secure</code>에 로그가 기록된다.
3. Filebeat는 <b>사용자 계정이 아니라 로그 파일</b>을 감시하고 새 로그를 Logstash로 <b>Push</b>한다.
4. Server3의 Logstash가 5044/TCP로 수신하고 Grok 필터로 문자열을 구조화한다.
5. Elasticsearch가 문서를 날짜별 인덱스에 저장한다.
6. Kibana는 Elasticsearch를 조회하여 필드를 표와 그래프로 표시한다.

<b>중요:</b> Server3가 Server1에 SSH 접속해 로그를 가져오는 방식이 아니다. Filebeat가 로그를 보내는 방식이다. 방화벽 포트 허용은 포트포워딩(DNAT)이 아니며 목적지 IP/포트를 변경하지 않는다.

## 4. Server3: Elastic 저장소 및 Elasticsearch

### 4.1 저장소 등록

```bash
rpm --import https://artifacts.elastic.co/GPG-KEY-elasticsearch

cat > /etc/yum.repos.d/elasticsearch.repo <<'REPO'
[elasticsearch]
name=Elasticsearch repository for 7.x packages
baseurl=https://artifacts.elastic.co/packages/7.x/yum
gpgcheck=1
gpgkey=https://artifacts.elastic.co/GPG-KEY-elasticsearch
enabled=1
type=rpm-md
REPO

dnf clean all
dnf makecache
```

### 4.2 설치 및 설정

```bash
dnf install -y elasticsearch-7.17.29
cp -a /etc/elasticsearch/elasticsearch.yml /etc/elasticsearch/elasticsearch.yml.bak
vi /etc/elasticsearch/elasticsearch.yml
```

기존 파일에서 아래 키를 <b>중복 없이</b> 설정한다.

```yaml
cluster.name: elk-lab        # 클러스터 이름
node.name: server3           # 노드 이름
network.host:127.0.0.1     # Elasticsearch 외부 노출 금지
http.port:9200             # REST API 포트
discovery.type: single-node # 단일 노드 구성
```

```bash
cat > /etc/sysctl.d/99-elasticsearch.conf <<'EOF_SYS'
vm.max_map_count=262144
EOF_SYS
sysctl --system
systemctl enable --now elasticsearch
systemctl status elasticsearch --no-pager
curl http://127.0.0.1:9200
```

> 실습 당시 Server3 RAM은 약 3.6GiB였고 루트 파일시스템 여유는 약 49GB였다. ELK를 한 서버에서 동시에 운영할 때 RAM 8GB 이상이 권장되며, 자원이 부족하면 각 JVM 설정을 별도로 검토한다.

## 5. Server3: Kibana

```bash
dnf install -y kibana-7.17.29
cp -a /etc/kibana/kibana.yml /etc/kibana/kibana.yml.bak
vi /etc/kibana/kibana.yml
```

```yaml
server.port:5601                                # 웹 UI
server.host:"192.0.2.103"                   # 수신 IP
elasticsearch.hosts:["http://127.0.0.1:9200"] # 같은 서버의 ES
```

```bash
systemctl enable --now kibana
systemctl status kibana --no-pager
ss -nltp | grep 5601

# Windows Host-Only IP에서의 접속만 허용(실제 관리자 IP 확인)
firewall-cmd --permanent --zone=public \
  --add-rich-rule='rule family="ipv4" source address="192.0.2.1/32" port port="5601" protocol="tcp" accept'
firewall-cmd --reload
```

접속: <code>http://192.0.2.103:5601</code> → 초기 화면에서 <b>Explore on my own</b>.

## 6. Server3: Logstash

### 6.1 설치

```bash
dnf install -y logstash-7.17.29
mkdir -p /etc/logstash/conf.d
vi /etc/logstash/conf.d/ssh_secure.conf
```

### 6.2 최종 파이프라인 (<code>/etc/logstash/conf.d/ssh_secure.conf</code>)

```rb
# ① Filebeat 입력: Server1의 로그를 5044/TCP로 수신
input {
  beats {
    port => 5044
  }
}

# ② 로그 파싱: SSH 인증 로그에서 사용자와 IP 등을 분리
filter {
  # /var/log/secure에서 수집된 파일만 적용
  if [log][file][path] =~ /secure$/ or [path] =~ /secure$/ {

[공개 제외: 인증·접속 관련 내용]
[공개 제외: 인증·접속 관련 내용]
      grok {
        match => {
          "message" => [
            "Failed %{WORD:ssh_method} for (?:invalid user )?%{USERNAME:ssh_user} from %{IP:client_ip} port %{INT:client_port:int} ssh2"
          ]
        }
        tag_on_failure => ["_ssh_failed_grok"]
      }
      mutate { add_field => { "login_result" => "failure" } }
    }

    # 인증 성공 로그
[공개 제외: 인증·접속 관련 내용]
      grok {
        match => {
          "message" => [
            "Accepted %{WORD:ssh_method} for %{USERNAME:ssh_user} from %{IP:client_ip} port %{INT:client_port:int} ssh2"
          ]
        }
        tag_on_failure => ["_ssh_success_grok"]
      }
      mutate { add_field => { "login_result" => "success" } }
    }

    # PAM 인증 실패: 별개 로그가 같은 로그인 시도에서 함께 나올 수 있음
    else if [message] =~ /authentication failure/ {
      mutate {
        add_field => { "login_result" => "failure" "auth_source" => "pam" }
      }
      grok {
        match => { "message" => "user=%{USERNAME:ssh_user}" }
        tag_on_failure => ["_pam_user_grok"]
      }
      grok {
        match => { "message" => "rhost=%{IP:client_ip}" }
        tag_on_failure => ["_pam_ip_grok"]
      }
    }

    # Rocky Linux 10: sshd-session[PID] 또는 sshd[PID] 헤더
    grok {
      match => {
        "message" => [
          "^%{SYSLOGTIMESTAMP:syslog_timestamp} %{HOSTNAME:syslog_host} sshd(?:-session)?\[%{INT:sshd_pid:int}\]:"
        ]
      }
      tag_on_failure => ["_ssh_header_grok"]
    }

    # 원본 로컬 시각을 @timestamp로 변환 (ES 내부 UTC 저장)
    if [syslog_timestamp] {
      date {
        match => ["syslog_timestamp", "MMM  d HH:mm:ss", "MMM dd HH:mm:ss"]
        timezone => "Asia/Seoul"
        target => "@timestamp"
        tag_on_failure => ["_ssh_date_grok"]
      }
    }
  }
}

# ③ 저장/출력
output {
  elasticsearch {
    hosts => ["http://127.0.0.1:9200"]
    index => "sshd-secure-%{+YYYY.MM.dd}"
    ilm_enabled => false
  }
  # 디버깅: 처리 문서를 Logstash 표준 출력으로 기록
  stdout { codec => rubydebug }
}
```

<b>설정 주의사항:</b> <code>date</code> 필터는 연도 없는 syslog 시각을 추정하며, 오래된 로그를 재수집하는 경우 정확한 연도 보정이 필요하다. 성공/실패의 다양한 SSH 포맷은 Grok 패턴을 추가 보완해야 한다. 새 필드는 <b>설정 변경 이후 수집된 문서</b>부터 나타난다.

### 6.3 적용 및 방화벽

```bash
/usr/share/logstash/bin/logstash --path.settings /etc/logstash --config.test_and_exit
systemctl enable --now logstash
systemctl restart logstash
systemctl status logstash --no-pager
ss -nltp | grep 5044

# Server1이 Server3 Logstash 5044에 접근하도록 허용
firewall-cmd --permanent --zone=public \
  --add-rich-rule='rule family="ipv4" source address="192.0.2.101/32" port port="5044" protocol="tcp" accept'
firewall-cmd --reload
firewall-cmd --list-rich-rules
```

## 7. Server1: Filebeat

```bash
# Server1에도 위 Elastic 7.x 저장소를 등록한 뒤 실행
dnf install -y filebeat-7.17.29
cp -a /etc/filebeat/filebeat.yml /etc/filebeat/filebeat.yml.bak
vi /etc/filebeat/filebeat.yml
```

```yaml
# 수집할 파일 지정
filebeat.inputs:
-type: log            # Filebeat 7.17의 기존 log 입력
id: ssh-secure        # 입력 식별자
enabled:true         # 수집 활성화
paths:
- /var/log/secure   # SSH 인증 로그 파일

# 수집한 로그를 Server3 Logstash로 Push
output.logstash:
hosts:["192.0.2.103:5044"]

logging.level: info
```

<code>type: log</code>는 사용 중단 예정인 입력이다. 실무에서는 <code>filestream</code>으로 전환을 검토한다.

```bash
filebeat test config -e
filebeat test output -e
systemctl enable --now filebeat
systemctl status filebeat --no-pager
journalctl -u filebeat -n 50 --no-pager
```

## 8. 전체 흐름 검증

### 8.1 가상 테스트 메시지

<b>Server1:</b>

```bash
logger -p authpriv.notice -t sshd "ELK_LAB_TEST Filebeat Connection Success"
grep ELK_LAB_TEST /var/log/secure
```

<b>Server3:</b>

```bash
curl 'http://127.0.0.1:9200/_cat/indices/sshd-secure-*?v'
curl -G 'http://127.0.0.1:9200/sshd-secure-*/_search' \
  --data-urlencode 'q=ELK_LAB_TEST' \
  --data-urlencode 'pretty=true'
```

실습 관찰: <code>sshd-secure-2026.10.30</code> 인덱스에 <code>ELK_LAB_TEST</code> 1건 검색됨.

### 8.2 실제 SSH 로그인 실패

<b>Server1에서 실습용 계정 준비:</b>

```bash
# 이미 계정이 있다면 재실행하지 않아도 됨
id elk-test || useradd elk-test
[공개 제외: 인증·접속 관련 내용]
```

<b>Windows PowerShell:</b>

```powershell
ssh elk-test@192.0.2.101
[공개 제외: 인증·접속 관련 내용]
```

<b>Server1:</b>

```bash
[공개 제외: 인증·접속 관련 내용]
```

실제 관찰 로그:

```txt
Oct 30 11:45:08 server1 sshd-session[42558]: pam_unix(sshd:auth): authentication failure; logname= uid=0 euid=0 tty=ssh ruser= rhost=192.0.2.1 user=elk-test
[공개 제외: 인증·접속 관련 내용]
```

의미:

| 필드 | 값 | 의미 |
| --- | --- | --- |
| <code>ssh_user</code> | <code>elk-test</code> | 로그인 시도한 계정 |
| <code>client_ip</code> | <code>192.0.2.1</code> | Windows Host-Only 인터페이스에서 들어온 접속으로 추정 |
| <code>client_port</code> | <code>38178</code> | 클라이언트 임시 출발지 포트 (SSH 대상 포트가 아님) |
[공개 제외: 인증·접속 관련 내용]
| <code>login_result</code> | <code>failure</code> | 인증 실패 |

Server1 내부에서 <code>ssh elk-test@127.0.0.1</code>을 실행하면 <code>client_ip=127.0.0.1</code>로 표시된다. <b>Kibana를 보고 있는 PC가 아니라 SSH 요청을 발생시킨 인터페이스의 출발지 IP</b>가 기록된다.

### 8.3 Elasticsearch에서 구조화된 값 확인

```bash
curl -s 'http://127.0.0.1:9200/sshd-secure-*/_search?pretty' \
  -H 'Content-Type: application/json' \
  -d '{
    "size": 5,
    "sort": [{"@timestamp":{"order":"desc"}}],
[공개 제외: 인증·접속 관련 내용]
    "_source": ["@timestamp", "message", "ssh_user", "client_ip", "client_port", "ssh_method", "login_result", "tags"]
  }'
```

실습에서 실제 확인한 파싱 결과:

```json
{
  "ssh_user": "elk-test",
  "client_ip": "127.0.0.1",
  "client_port": 43190,
[공개 제외: 인증·접속 관련 내용]
  "login_result": "failure"
}
```

## 9. Kibana Discover 사용법

1. <code>http://192.0.2.103:5601</code> 접속
2. <b>Stack Management → Index Patterns → Create index pattern</b>
3. 패턴 <code>sshd-secure-*</code>, 시간 필드 <code>@timestamp</code> 선택
4. <b>Analytics → Discover</b>에서 해당 인덱스 패턴 선택
5. 시간 범위(<code>Last 15 minutes</code>, <code>Last 1 hour</code> 등)를 설정하고 Refresh
6. 왼쪽 필드에서 <code>ssh_user</code>, <code>client_ip</code>, <code>login_result</code>를 <code>+</code>로 열에 추가

| 목적 | KQL 검색 |
| --- | --- |
| 테스트 메시지 | <code>message: "ELK_LAB_TEST"</code> |
[공개 제외: 인증·접속 관련 내용]
| 실패로 분류된 로그 | <code>login_result: "failure"</code> |
| 특정 계정 | <code>ssh_user: "elk-test"</code> |
| 특정 원본 IP | <code>client_ip: "192.0.2.1"</code> |
| 계정+실패 필터 | <code>ssh_user: "elk-test" and login_result: "failure"</code> |

새 필드가 안 보이면 <b>Stack Management → Index Patterns → </b><b><code>sshd-secure-*</code></b><b> → Refresh field list</b>.

### 추천 대시보드

[공개 제외: 인증·접속 관련 내용]
- Bar/Line: <code>@timestamp</code> 기준 시간별 실패 추이
- Bar: <code>ssh_user.keyword</code> 기준 계정별 실패 수
- Bar/Table: <code>client_ip</code> 기준 원본 IP별 실패 수

[공개 제외: 인증·접속 관련 내용]

## 10. 실제 장애 및 해결 기록

| 증상 | 실습 원인 | 조치 |
| --- | --- | --- |
| Logstash 실행 후 5044 미개방 | <code>/var/lib/logstash/queue</code>에 Logstash 쓰기 권한 부족 | 디렉터리 생성 및 소유권/권한 수정 |
| <code>filebeat test output</code>: <code>no route to host</code> | Server3 <code>public</code> zone의 TCP 5044 미허용 | Server1 IP만 허용하는 rich rule 등록 |
| Discover에 사용자명·IP 없음 | <code>login_result</code>만 분류하고 Grok 추출 전 | Logstash Grok 적용 및 새 로그 생성 |
| 일부 행에 <code>-</code> 표시 | 해당 문서에 필드가 없거나 다른 이벤트 포맷 | 메시지 확인·필터 추가·필드 목록 새로고침 |
| Elasticsearch 인덱스 <code>yellow</code> | 단일 노드에서 복제 샤드 미할당 가능 | 상태 원인 확인. 로그 수집 실패와는 별개 |

### 10.1 Logstash 권한 복구 (필요할 때만)

```bash
systemctl stop logstash
mkdir -p /var/lib/logstash/queue /var/log/logstash
chown -R logstash:logstash /var/lib/logstash /var/log/logstash
chmod 750 /var/lib/logstash /var/lib/logstash/queue /var/log/logstash
systemctl start logstash
ss -nltp | grep 5044
```

SELinux도 활성화되어 있다면 쓰기 권한이 해결된 후에도 AVC 거부가 있는지 확인한다. 원인을 보지 않고 SELinux를 끄지 않는다.

### 10.2 방화벽 점검

```bash
firewall-cmd --state
firewall-cmd --get-active-zones
firewall-cmd --list-all
ss -nltp | grep 5044
```

실습에서 <code>enp0s3</code>, <code>enp0s8</code> 모두 <code>public</code> zone에 속했고, 초기 규칙에는 <code>5601</code>만 있었으며 <code>5044</code>는 없었다. 그 결과 Filebeat TCP 연결이 차단됐다.

## 11. 최종 점검 명령

<b>Server1:</b>

```bash
systemctl is-active filebeat
filebeat test config -e
filebeat test output -e
tail -n 15 /var/log/secure
```

<b>Server3:</b>

```bash
systemctl is-active elasticsearch kibana logstash
ss -nltp | grep -E '9200|5601|5044'
curl 'http://127.0.0.1:9200/_cat/indices/sshd-secure-*?v'
journalctl -u logstash -n 50 --no-pager
```

## 12. 배운 점과 확장 방향

- Server1의 Filebeat는 사용자별 감시가 아니라 로그 파일을 감시한다.
- Filebeat는 Push, Logstash는 수신·가공, Elasticsearch는 저장·검색, Kibana는 분석 UI다.
- TCP <code>5044</code> 허용은 <b>방화벽 정책</b>, DNAT 방식의 포트포워딩이 아니다.
- Grok을 추가한 이후 생성된 문서부터 분리 필드가 저장된다. 과거 문서는 자동 재처리되지 않는다.
- <code>@timestamp</code>는 Elasticsearch에서 UTC로 저장하고 Kibana에서 브라우저 시간대로 표시할 수 있다.
- 다음 확장: Server2/Server4에 Filebeat 설치, Apache 로그 수집, IP별 대시보드, Metricbeat/Elastic Agent 기반 CPU·RAM 분석, TLS 및 전용 서비스 계정, 로그 보존 정책.

---

<b>실습 최종 결과:</b> Server1의 SSH 로그인 실패 로그를 Server3에서 중앙 수집하고, Kibana에서 계정·IP·실패 여부를 검색했다. 실제 테스트에서 <code>elk-test</code>, <code>127.0.0.1</code>, <code>192.0.2.1</code> 등 필드 추출을 확인했다.

---

[과목 목차로 돌아가기](/library/monitoring/)
