---
title: "Linux 서버 운영: 프로세스, 권한, 디스크"
date: 2026-12-03 00:00:00 +0900
categories: [Linux]
tags: [linux, systemd, storage]
study_order: 0
---

서버 운영 수업에서 먼저 정리한 것은 CPU, 메모리, 디스크, 네트워크다. 프로그램을 설치하는 것과 실제로 실행 중인 서비스를 관리하는 것은 별개의 일이라서 상태를 확인하는 명령부터 익혔다.

## 자원 확인

| 확인 대상 | 명령어 |
|---|---|
| CPU 및 프로세스 | `top`, `ps aux` |
| 메모리 | `free -h` |
| 파일시스템 사용량 | `df -h` |
| 디스크와 파티션 | `lsblk -f` |
| 네트워크 인터페이스 | `ip addr` |
| 리스닝 포트 | `ss -lntp` |

## 서비스 관리

~~~bash
systemctl status nginx
sudo systemctl enable --now nginx
journalctl -u nginx -n 50
~~~

서비스가 올라오지 않으면 재설치부터 하기보다 상태와 로그를 먼저 확인한다. 부팅 시 자동 시작되는지와 지금 실행 중인지는 구분해야 한다.

## 권한과 저장소

`ls -ld`로 디렉터리 소유자와 권한을 확인하고, `chmod`와 `chown`으로 접근 권한을 조정한다. 디스크는 파티션과 파일시스템을 만든 뒤 마운트하고, 재부팅 이후에도 유지하려면 `/etc/fstab`을 설정한다.

~~~bash
ls -ld /BACKUP
findmnt /BACKUP
sudo mount -a
~~~

마운트 경로에 파일이 있다고 해서 반드시 별도 디스크에 저장되는 것은 아니다. `findmnt`와 `df -h`로 실제 장치를 확인하는 습관이 필요하다.

## 반복 작업

cron을 이용하면 백업이나 로그 정리 같은 작업을 예약할 수 있다. 예를 들어 매일 오전 4시에 스크립트를 실행하려면 다음과 같이 설정한다.

~~~cron
0 4 * * * /usr/local/bin/backup.sh
~~~

스크립트 자체가 정상 동작하는지 먼저 실행해 보고 등록하는 것이 중요하다. 이 글의 명령어는 복습용 예시다.
