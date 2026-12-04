---
layout: page
title: "Backup"
permalink: /library/notes/408a3609799980c9a885dffa2784c7fb/
render_with_liquid: false
toc: true
library_group: monitoring
library_order: 3
library_archive: false
library_empty: false
---

[← 기술 서재](/library/) · [과목 목차](/library/monitoring/)

> Notion 원본 학습 필기. 공개용으로 접속 정보·개인정보를 가렸으며 첨부 이미지와 파일은 이전하지 않았습니다. 실습 당시 기록이므로 운영 환경에 적용하기 전에 검토가 필요합니다.

전략적으로 해야한다.
어떤 백업은 길게 해야하고 어떤거는 짧게 해야하기때문이다.

Tar = tape archive = 묶는다 ⇒ tar.gZ ⇒ 묶어서 압축한다.

DISK = 다이렉트 엑세스 메소드 기법
Tape = 시퀀스 엑세스 메소드 기법

aws Glacier = 테입 장치


<p>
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
</p>

BCP. 비즈니스 컨티뉴스 플랜  ⇒ 업무 연속성 계획

---

[과목 목차로 돌아가기](/library/monitoring/)
