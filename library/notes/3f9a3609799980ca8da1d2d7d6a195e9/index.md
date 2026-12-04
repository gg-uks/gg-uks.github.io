---
layout: page
title: "더비즈온 8기 · NAT 복습 및 학습 목차"
permalink: /library/notes/3f9a3609799980ca8da1d2d7d6a195e9/
render_with_liquid: false
toc: true
library_group: overview
library_order: 1
library_archive: false
library_empty: false
library_summary: "전체 과목과 SNAT/DNAT 복습"
---

[← 기술 서재](/library/) · [과목 목차](/library/overview/)

전체 과목과 SNAT/DNAT 복습.

## 핵심 정리

- SNAT는 요청의 출발지 주소를 변경한다. 내부 PC의 외부 통신 예시를 떠올린다.
- DNAT는 목적지 주소를 변경한다. 외부 요청을 내부 웹 서버로 전달하는 예시와 연결한다.
- 전체 학습 자료는 기술 서재에서 과목별로 찾는다.

## 세부 필기와 실습

[리눅스](/library/notes/3f9a3609799980bb8a4bdcd35ecdd2fd/)

[Database](/library/notes/40da360979998012b1c4e79e5d159e8e/)

[Python](/library/notes/41ba36097999806e861bc477323b9d8e/)

[Docker - 1일차](/library/notes/429a3609799980838e42e79d0f74e352/)

생각안날때 정리 한것

예를 들어 **내부 PC가 네이버에 접속할 때**는:

1. PC가 자신의 내부 IP를 출발지로 해서 요청을 보내.
2. 공유기가 출발지를 **공유기의 공인 IP로 변경**해 보내. → **SNAT**
3. 공유기가 변환 내용을 기억해 둬.
4. 네이버의 응답이 돌아오면 기록을 확인해서 **요청했던 내부 PC로 전달**해.

반대로 **외부 사람이 내부 웹서버에 접속할 때**는:

1. 외부 사람이 `공인IP:8080`으로 요청해.
2. 공유기가 미리 설정된 규칙에 따라 목적지를 `LAB-IP:80`으로 변경해. → **DNAT**
3. 내부 웹서버로 전달해.

즉, **NAT는 주소를 바꾸는 전체 기능이고, SNAT와 DNAT는 ‘출발지를 바꾸느냐, 목적지를 바꾸느냐’에 따른 구분이야.**

[에러 목록 상황 해결한 것들](/library/notes/3ffa3609799980e5a02be7ecad4a9a87/)

[용어정리](/library/notes/401a360979998066b19ede83b6cf1b9f/)

[TECH LIBRARY | 기술 서재](/library/)
