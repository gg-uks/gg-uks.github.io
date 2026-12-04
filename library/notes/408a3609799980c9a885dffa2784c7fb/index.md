---
layout: page
title: "백업 전략과 tar 명령어"
permalink: /library/notes/408a3609799980c9a885dffa2784c7fb/
render_with_liquid: false
toc: true
library_group: monitoring
library_order: 3
library_archive: false
library_empty: false
library_summary: "아카이브, 압축, 보관 주기, BCP"
---

[← 기술 서재](/library/) · [과목 목차](/library/monitoring/)

아카이브, 압축, 보관 주기, BCP.

## 핵심 정리

- tar -cvf는 묶기, -tvf는 목록, -xvf는 추출이다. gzip 압축은 z 옵션을 추가한다.
- 백업 주기는 데이터의 중요도와 변경 빈도에 맞춰 결정한다.
- BCP는 업무 연속성 계획이다. 백업 매체와 복구 방식도 함께 고려한다.

## 세부 필기와 실습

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

---

[과목 목차로 돌아가기](/library/monitoring/)
