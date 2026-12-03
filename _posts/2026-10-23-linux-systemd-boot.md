---
title: "06. Linux 부팅 과정과 systemd 서비스"
date: 2026-10-23 00:00:00 +0900
categories: [Linux]
tags: [systemd, boot]
study_order: 60
---

## 부팅 흐름

~~~text
Power On → BIOS/UEFI → Bootloader (GRUB2)
  → Linux Kernel + initramfs → root filesystem
  → systemd (PID 1) → target / services → login
~~~

원본 필기에는 SysV init의 runlevel과 /etc/inittab도 정리되어 있었다. Rocky Linux의 현대적인 운영 환경은 systemd target을 사용한다.

| SysV 개념 | systemd 대응 |
|---|---|
| runlevel 0 | poweroff.target |
| runlevel 1 | rescue.target |
| runlevel 3 | multi-user.target |
| runlevel 5 | graphical.target |
| runlevel 6 | reboot.target |

## 서비스 관리

~~~bash
systemctl get-default
systemctl list-units --type=service
systemctl status httpd
systemctl is-enabled httpd
journalctl -b -p err
journalctl -u httpd -n 50 --no-pager
systemd-analyze blame
~~~

start는 현재 실행, enable은 다음 부팅 시 자동 실행을 설정한다. enable --now는 둘을 함께 요청한다. 설정 변경 후 reload가 지원되면 재시작 대신 활용할 수 있다. unit 변경 후에는 daemon-reload가 필요하다.

## 종료와 장애 복구
shutdown, reboot, poweroff는 서비스 중단을 수반한다. 실습에서는 Rescue Mode 개념도 다뤘다. 운영 서버에서는 장애 원인과 영향 범위를 확인하고 변경한다.

KVM은 Linux 커널의 하드웨어 가상화 기능으로, VM 자체의 독립된 커널 실행과 컨테이너 격리의 차이를 이해하는 데 연결된다.

기록 출처: 시스템 Booting & shutdown.
