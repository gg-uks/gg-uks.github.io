---
title: "Linux·DevOps 기술 면접 복습 노트"
date: 2026-12-03 00:00:00 +0900
categories: [Troubleshooting]
tags: [interview, troubleshooting]
study_order: 10
---

## 서버가 느려요
CPU 사용률, load average, 메모리 available 및 swap, 디스크 latency/IOPS, 네트워크 연결과 RTT를 확인한다. 파일 전송이 느리다면 송수신 서버뿐 아니라 네트워크 대역폭, 손실, SSH 암호화 및 스토리지 성능도 확인한다.

## 디스크가 가득 찼다면?
df -h, df -i, du -x, lsof +L1로 용량·inode·열린 삭제 파일을 구분한다. 운영 데이터를 임의 삭제하지 않고 보관 정책과 해당 서비스의 로그 회전을 확인한다.

## RAID와 백업의 차이
RAID는 디스크 장애에 대비한 저장소 가용성, 백업은 과거 시점 복구를 위한 사본이다. RAID 10 장애 실습 및 별도 서버 백업 사례를 연결해 설명한다.

## VM과 컨테이너의 차이
VM은 독립된 게스트 커널, Linux 컨테이너는 호스트 커널을 공유하며 namespace와 cgroups로 격리·제어한다. Docker 커널 버전 확인 실습을 근거로 설명한다.

## 로그 수집 장애 대응
Filebeat 설정 검사 → 연결 테스트 → Logstash 리스닝 포트 및 로그 → Elasticsearch 인덱스 → Kibana 필드 확인. 실제 실습에서 쓰기 권한과 방화벽이 원인이었다.

## 클라우드 설계 복습 주제
IAM, NACL, Security Group, ALB/NLB, Public/Private subnet, 하이브리드 및 멀티클라우드는 향후 학습과 면접 준비 주제로 남겨 두었다. 실제 클라우드 구축 경험으로 과장하지 않는다.

기록 출처: 용어정리 면접 질문, 실제 Linux 및 Docker 실습.
