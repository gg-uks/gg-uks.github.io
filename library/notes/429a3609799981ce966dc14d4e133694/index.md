---
layout: page
title: "프로젝트 통합 기록"
permalink: /library/notes/429a3609799981ce966dc14d4e133694/
render_with_liquid: false
toc: true
library_group: projects
library_order: 90
library_archive: true
library_empty: false
library_summary: "프로젝트별 실습, OMM, 데이터 설계"
---

[← 기술 서재](/library/) · [과목 목차](/library/projects/)

프로젝트별 실습, OMM, 데이터 설계.

## 핵심 정리

- 팀 프로젝트와 관련 실습을 모아 둔 통합 기록이다.
- 면접용 상세 페이지에는 프로젝트 목적, 개인 기여, 아키텍처 및 확인된 검증 결과를 별도로 정리했다.

## 세부 필기와 실습

## 06. Projects

학습한 기술을 실제 서비스 및 인프라 설계와 연결한 기록이다.

## OMM — 오늘 뭐 먹지

| 항목 | 내용 |
| --- | --- |
| 목표 | 기피 음식과 식사 기록, 냉장고 재료를 활용한 메뉴 추천 |
| 담당 영역 | DB, Elasticsearch, Python 분석 공동 담당 (원본 역할 분담 기준) |
| 기술 설계 | PostgreSQL, MongoDB, Kafka, Redis, HAProxy, 관측 도구 |
| 데이터 설계 | 레시피, 재료, 가격, 냉장고, 영수증, 이벤트 컬렉션 |
| 확인 자료 | 역할 분담, 서버 구성 계획, 데이터 스키마, 발표 준비 |

최종 구현 범위와 성과 수치는 별도 증빙 확인 후 추가한다.

## 프로젝트·실습 바로가기

01. Linux & Network (원본 하위 자료)

04. Docker & Kubernetes (원본 하위 자료)

아래 상세 설계 기록은 기존 필기를 접어서 보관한다.

---

## 상세 학습 자료



<details markdown="1">
<summary>상세 원본 필기</summary>


Python_Project (원본 하위 자료)



<details markdown="1">
<summary>역할분담</summary>


<table>

<tr>
<td>
역할
</td>
<td>
이름
</td>
</tr>
<tr>
<td>
관제, ocr
</td>
<td>
실습자
</td>
</tr>
<tr>
<td>
프론트, 백, 레디스, 카프카, ha 프록시
</td>
<td>
실습자
</td>
</tr>
<tr>
<td>
DB, 엘라스틱서치, 파이썬 분석
</td>
<td>
실습자, 실습자
</td>
</tr>
</table>

<table>

<tr>
<td>
역할
</td>
<td>
담당자
</td>
<td>
주요 업무
</td>
<td>
세부 내용·산출물
</td>
<td>
일정
</td>
<td>
진행 상태
</td>
</tr>
<tr>
<td>
기획+요구사항
</td>
<td></td>
<td></td>
<td>
목표와 일정 정리, 진행 상황 공유
</td>
<td></td>
<td>
예정
</td>
</tr>
<tr>
<td>
프론트
백엔드
레디스
</td>
<td></td>
<td></td>
<td>
문제 정의, 기능 목록 및 우선순위 작성
</td>
<td></td>
<td>
예정
</td>
</tr>
<tr>
<td>
카프카
</td>
<td></td>
<td></td>
<td>
코드 작성, 기능 통합 및 리뷰
</td>
<td></td>
<td>
예정
</td>
</tr>
<tr>
<td>
엘라스틱서치
</td>
<td></td>
<td></td>
<td>
데이터 수집·정제, 알고리즘·주요 기능 개발
</td>
<td></td>
<td>
예정
</td>
</tr>
<tr>
<td></td>
<td></td>
<td></td>
<td>
테스트 케이스 작성, 버그 기록·수정 확인
</td>
<td></td>
<td>
예정
</td>
</tr>
<tr>
<td></td>
<td></td>
<td></td>
<td>
README·사용법 작성, 발표 자료 준비
</td>
<td></td>
<td>
예정
</td>
</tr>
<tr>
<td></td>
<td></td>
<td></td>
<td></td>
<td></td>
<td></td>
</tr>
<tr>
<td></td>
<td></td>
<td></td>
<td></td>
<td></td>
<td></td>
</tr>
</table>


</details>


<details markdown="1">
<summary>서버정보</summary>


<table>

<tr>
<td>
서버
</td>
<td>
ip
</td>
<td>
cpu
</td>
<td>
메모리
</td>
<td>
disk
</td>
<td>
pc
</td>
</tr>
<tr>
<td>
mongo1+kafka1+P1
</td>
<td></td>
<td>
2
</td>
<td>
6
</td>
<td>
100
</td>
<td>
1
</td>
</tr>
<tr>
<td>
mongo2+kafka2+R1
</td>
<td></td>
<td>
2
</td>
<td>
6
</td>
<td>
100
</td>
<td>
1
</td>
</tr>
<tr>
<td>
mongo3+kafka3+redis2+postgresql2
</td>
<td></td>
<td>
2
</td>
<td>
8
</td>
<td>
100
</td>
<td>
1
</td>
</tr>
<tr>
<td>
그라파나+프로메테우스+로키+템포
</td>
<td></td>
<td>
1
</td>
<td>
2
</td>
<td>
40
</td>
<td>
1 
</td>
</tr>
<tr>
<td></td>
<td></td>
<td>
2
</td>
<td>
= 22
</td>
<td></td>
<td></td>
</tr>
<tr>
<td>
ha proxy
</td>
<td></td>
<td>
2
</td>
<td>
4
</td>
<td>
40
</td>
<td>
2
</td>
</tr>
<tr>
<td>
web
</td>
<td></td>
<td>
1
</td>
<td>
1
</td>
<td>
40
</td>
<td>
2
</td>
</tr>
<tr>
<td>
web
</td>
<td></td>
<td>
1
</td>
<td>
1
</td>
<td>
40
</td>
<td>
2
</td>
</tr>
<tr>
<td>
back
</td>
<td></td>
<td>
2
</td>
<td>
3
</td>
<td>
40
</td>
<td>
2
</td>
</tr>
<tr>
<td>
back
</td>
<td></td>
<td>
2
</td>
<td>
3
</td>
<td>
40
</td>
<td>
2
</td>
</tr>
<tr>
<td>
OCR + databackup(db file)
</td>
<td></td>
<td>
2
</td>
<td>
6
</td>
<td>
40
</td>
<td>
2
</td>
</tr>
<tr>
<td>
엘라스틱 서치
</td>
<td></td>
<td>
2
</td>
<td>
6
</td>
<td>
40
</td>
<td>
2
</td>
</tr>
<tr>
<td>
=11
</td>
<td></td>
<td></td>
<td>
= 24
</td>
<td></td>
<td></td>
</tr>
</table>



<table>

<tr>
<td>
주소
</td>
<td>
용도
</td>
</tr>
<tr>
<td>
198.51.100.224
</td>
<td></td>
</tr>
<tr>
<td>
198.51.100.225
</td>
<td></td>
</tr>
</table>

<table>

<tr>
<td>
장치
</td>
<td>
마운트
</td>
<td>
파일시스템
</td>
<td>
크기
</td>
</tr>
<tr>
<td>
sda
</td>
<td>
biosboot
</td>
<td>
biosboot
</td>
<td>
1MiB
</td>
</tr>
<tr>
<td>
sda
</td>
<td>
/
</td>
<td>
ext4
</td>
<td>
26GB 
</td>
</tr>
<tr>
<td>
sda
</td>
<td>
/DATA
</td>
<td>
xfs
</td>
<td>
약 8.7GB 
</td>
</tr>
<tr>
<td>
sda
</td>
<td>
/BACKUP
</td>
<td>
ext4
</td>
<td>
약 4.3GB
</td>
</tr>
<tr>
<td>
sdb1
</td>
<td>
swap
</td>
<td>
swap
</td>
<td>
메모리×2
</td>
</tr>
</table>


<table>

<tr>
<td>
장치
</td>
<td>
마운트
</td>
<td>
파일시스템
</td>
<td>
크기
</td>
</tr>
<tr>
<td>
sda
</td>
<td>
biosboot
</td>
<td>
biosboot
</td>
<td>
1MiB
</td>
</tr>
<tr>
<td>
sda
</td>
<td>
/
</td>
<td>
ext4
</td>
<td>
66GB 
</td>
</tr>
<tr>
<td>
sda
</td>
<td>
/DATA
</td>
<td>
xfs
</td>
<td>
22GB 
</td>
</tr>
<tr>
<td>
sda
</td>
<td>
/BACKUP
</td>
<td>
ext4
</td>
<td>
11GB 
</td>
</tr>
<tr>
<td>
sdb1
</td>
<td>
swap
</td>
<td>
swap
</td>
<td>
메모리×2
</td>
</tr>
</table>


</details>


<details markdown="1">
<summary>발표 준비(PPT 30장 이내)</summary>


<ol>
<li>
기능 - 어플리케이션 플로우차트, 흐름도, 사이트맵
</li>
<li>
인프라 - 네트워크 명세 
</li>
<li>
관제 - 트레이스 맵
</li>
<li>
엘라스틱서치 log분석 
</li>
<li>
목업데이터
</li>
</ol>


</details>


<details markdown="1">
<summary>자료(flow chart, sitemap, 명세서, 네트워크 아키텍처)</summary>


</details>



---



<details markdown="1">
<summary>mongoDB</summary>


<table>

<tr>
<td>
컬렉션
</td>
<td>
필드
</td>
<td>
타입
</td>
<td>
설명
</td>
<td>
비고
</td>
</tr>
<tr>
<td>
OMM\_recipes
</td>
<td>
rcp\_seq
</td>
<td>
숫자
</td>
<td>
레시피 일련번호
</td>
<td>
RDB 연결, 고유
</td>
</tr>
<tr>
<td></td>
<td>
menu\_name
</td>
<td>
문자
</td>
<td>
메뉴 이름
</td>
<td></td>
</tr>
<tr>
<td></td>
<td>
dish\_type
</td>
<td>
문자
</td>
<td>
요리종류 (밥, 국&찌개, 반찬, 일품)
</td>
<td></td>
</tr>
<tr>
<td></td>
<td>
kcal
</td>
<td>
숫자
</td>
<td>
열량
</td>
<td></td>
</tr>
<tr>
<td></td>
<td>
protein
</td>
<td>
숫자
</td>
<td>
단백질
</td>
<td></td>
</tr>
<tr>
<td></td>
<td>
sodium
</td>
<td>
숫자
</td>
<td>
나트륨
</td>
<td></td>
</tr>
<tr>
<td></td>
<td>
image\_url
</td>
<td>
문자
</td>
<td>
메뉴 이미지 주소
</td>
<td></td>
</tr>
<tr>
<td></td>
<td>
servings
</td>
<td>
숫자
</td>
<td>
원래 레시피가 몇 인분인지
</td>
<td></td>
</tr>
<tr>
<td></td>
<td>
ingredients
</td>
<td>
배열
</td>
<td>
재료 목록
</td>
<td>
아래 4개 필드
</td>
</tr>
<tr>
<td></td>
<td>
ingredients.raw\_name
</td>
<td>
문자
</td>
<td>
레시피 원문 재료 이름
</td>
<td></td>
</tr>
<tr>
<td></td>
<td>
ingredients.keyword
</td>
<td>
문자
</td>
<td>
검색어(표준 재료 이름)
</td>
<td></td>
</tr>
<tr>
<td></td>
<td>
ingredients.ingredient\_id
</td>
<td>
숫자
</td>
<td>
재료 번호
</td>
<td>
RDB 연결
</td>
</tr>
<tr>
<td></td>
<td>
ingredients.weight\_g
</td>
<td>
숫자
</td>
<td>
1인분 필요량(g)
</td>
<td></td>
</tr>
<tr>
<td></td>
<td>
steps
</td>
<td>
배열
</td>
<td>
조리 단계 (순서, 설명, 단계 이미지)
</td>
<td></td>
</tr>
<tr>
<td>
OMM\_kurly\_products
</td>
<td>
goods\_no
</td>
<td>
숫자
</td>
<td>
컬리 상품번호
</td>
<td>
RDB 연결, 고유
</td>
</tr>
<tr>
<td></td>
<td>
product\_name
</td>
<td>
문자
</td>
<td>
상품 이름
</td>
<td></td>
</tr>
<tr>
<td></td>
<td>
category
</td>
<td>
문자
</td>
<td>
컬리 카테고리 경로
</td>
<td></td>
</tr>
<tr>
<td></td>
<td>
image\_url
</td>
<td>
문자
</td>
<td>
상품 이미지 주소
</td>
<td></td>
</tr>
<tr>
<td></td>
<td>
product\_url
</td>
<td>
문자
</td>
<td>
상품 페이지 주소
</td>
<td></td>
</tr>
<tr>
<td></td>
<td>
keyword
</td>
<td>
문자
</td>
<td>
매핑된 재료 이름
</td>
<td></td>
</tr>
<tr>
<td></td>
<td>
ingredient\_id
</td>
<td>
숫자
</td>
<td>
매핑된 재료 번호
</td>
<td>
RDB 연결
</td>
</tr>
<tr>
<td></td>
<td>
rank
</td>
<td>
숫자
</td>
<td>
그 재료 안에서의 순위 (싼 순)
</td>
<td></td>
</tr>
<tr>
<td>
OMM\_kurly\_prices
</td>
<td>
goods\_no
</td>
<td>
숫자
</td>
<td>
컬리 상품번호
</td>
<td>
RDB 연결
</td>
</tr>
<tr>
<td></td>
<td>
price\_date
</td>
<td>
날짜
</td>
<td>
가격 날짜
</td>
<td>
goods\_no와 함께 고유
</td>
</tr>
<tr>
<td></td>
<td>
price
</td>
<td>
숫자
</td>
<td>
판매가 (할인 적용)
</td>
<td></td>
</tr>
<tr>
<td></td>
<td>
retail\_price
</td>
<td>
숫자
</td>
<td>
정가
</td>
<td></td>
</tr>
<tr>
<td></td>
<td>
discount\_rate
</td>
<td>
숫자
</td>
<td>
할인율(%)
</td>
<td></td>
</tr>
<tr>
<td></td>
<td>
price\_per\_100g
</td>
<td>
숫자
</td>
<td>
단위가격
</td>
<td>
100g당 또는 1개당
</td>
</tr>
<tr>
<td></td>
<td>
unit\_price\_source
</td>
<td>
문자
</td>
<td>
단위가격 기준 (100g(ml)당 / 1개당)
</td>
<td></td>
</tr>
<tr>
<td></td>
<td>
is\_sold\_out
</td>
<td>
참/거짓
</td>
<td>
품절 여부
</td>
<td></td>
</tr>
<tr>
<td></td>
<td>
crawled\_at
</td>
<td>
시각
</td>
<td>
수집 시각
</td>
<td></td>
</tr>
<tr>
<td>
OMM\_menu\_costs
</td>
<td>
rcp\_seq
</td>
<td>
숫자
</td>
<td>
레시피 일련번호
</td>
<td>
RDB 연결
</td>
</tr>
<tr>
<td></td>
<td>
price\_date
</td>
<td>
날짜
</td>
<td>
계산 기준 날짜
</td>
<td>
rcp\_seq와 함께 고유
</td>
</tr>
<tr>
<td></td>
<td>
cart\_price
</td>
<td>
숫자
</td>
<td>
장보기 금액 (실제 사야 하는 상품 합계)
</td>
<td></td>
</tr>
<tr>
<td></td>
<td>
cost\_per\_serving
</td>
<td>
숫자
</td>
<td>
1인분 원가 (필요량 × 단위가격)
</td>
<td></td>
</tr>
<tr>
<td></td>
<td>
items
</td>
<td>
배열
</td>
<td>
재료별로 고른 상품 (keyword, goods\_no, 가격)
</td>
<td></td>
</tr>
<tr>
<td>
OMM\_fridge
</td>
<td>
user\_id
</td>
<td>
숫자
</td>
<td>
회원 번호
</td>
<td>
RDB 연결, 고유
</td>
</tr>
<tr>
<td></td>
<td>
items
</td>
<td>
배열
</td>
<td>
보유 재료 목록
</td>
<td>
아래 6개 필드
</td>
</tr>
<tr>
<td></td>
<td>
items.keyword
</td>
<td>
문자
</td>
<td>
재료 이름
</td>
<td></td>
</tr>
<tr>
<td></td>
<td>
items.ingredient\_id
</td>
<td>
숫자
</td>
<td>
재료 번호
</td>
<td>
RDB 연결
</td>
</tr>
<tr>
<td></td>
<td>
items.goods\_no
</td>
<td>
숫자
</td>
<td>
산 상품번호 (OMM 구매일 때)
</td>
<td></td>
</tr>
<tr>
<td></td>
<td>
items.bought\_at
</td>
<td>
시각
</td>
<td>
들어온 날
</td>
<td></td>
</tr>
<tr>
<td></td>
<td>
items.source
</td>
<td>
문자
</td>
<td>
출처 (OMM 구매 / 영수증 / 캡처)
</td>
<td></td>
</tr>
<tr>
<td></td>
<td>
items.order\_id 또는 receipt\_id
</td>
<td>
문자/숫자
</td>
<td>
어떤 주문·영수증에서 왔는지
</td>
<td>
RDB 연결
</td>
</tr>
<tr>
<td>
OMM\_receipts
</td>
<td>
receipt\_id
</td>
<td>
문자
</td>
<td>
영수증 번호 (몽고에서 만듦)
</td>
<td>
고유, RDB가 참조
</td>
</tr>
<tr>
<td></td>
<td>
user\_id
</td>
<td>
숫자
</td>
<td>
회원 번호
</td>
<td>
RDB 연결
</td>
</tr>
<tr>
<td></td>
<td>
image\_key
</td>
<td>
문자
</td>
<td>
MinIO 안의 이미지 경로
</td>
<td>
화면에 보여줄 때는 이 경로로 MinIO 임시 링크를 만들어서 씀
</td>
</tr>
<tr>
<td></td>
<td>
receipt\_type
</td>
<td>
문자
</td>
<td>
지류 영수증 / 쇼핑몰 캡처 / 카드 결제내역
</td>
<td></td>
</tr>
<tr>
<td></td>
<td>
ocr\_text
</td>
<td>
문자
</td>
<td>
OCR 원문 텍스트
</td>
<td></td>
</tr>
<tr>
<td></td>
<td>
uploaded\_at
</td>
<td>
시각
</td>
<td>
이미지 올린 시각
</td>
<td>
구매 날짜(purchased\_at)와 구분
</td>
</tr>
<tr>
<td></td>
<td>
purchased\_at
</td>
<td>
시각
</td>
<td>
구매 날짜
</td>
<td></td>
</tr>
<tr>
<td></td>
<td>
items
</td>
<td>
배열
</td>
<td>
인식된 품목
</td>
<td>
아래 5개 필드
</td>
</tr>
<tr>
<td></td>
<td>
items.item\_name
</td>
<td>
문자
</td>
<td>
품목 이름
</td>
<td></td>
</tr>
<tr>
<td></td>
<td>
items.amount
</td>
<td>
숫자
</td>
<td>
금액
</td>
<td></td>
</tr>
<tr>
<td></td>
<td>
items.ingredient\_id
</td>
<td>
숫자
</td>
<td>
매칭된 재료 번호
</td>
<td>
RDB 연결
</td>
</tr>
<tr>
<td></td>
<td>
[items.is](http://items.is)\_failed
</td>
<td>
참/거짓
</td>
<td>
인식 실패 여부
</td>
<td></td>
</tr>
<tr>
<td></td>
<td>
items.corrected
</td>
<td>
문자
</td>
<td>
사용자가 고친 값
</td>
<td></td>
</tr>
<tr>
<td>
OMM\_user\_events
</td>
<td>
user\_id
</td>
<td>
숫자
</td>
<td>
회원 번호
</td>
<td>
RDB 연결
</td>
</tr>
<tr>
<td></td>
<td>
event\_type
</td>
<td>
문자
</td>
<td>
행동 종류 (취향 입력, 추천, 클릭, 담기 등)
</td>
<td></td>
</tr>
<tr>
<td></td>
<td>
rcp\_seq
</td>
<td>
숫자
</td>
<td>
관련 메뉴
</td>
<td>
있을 때만
</td>
</tr>
<tr>
<td></td>
<td>
goods\_no
</td>
<td>
숫자
</td>
<td>
관련 상품
</td>
<td>
있을 때만
</td>
</tr>
<tr>
<td></td>
<td>
order\_id
</td>
<td>
숫자
</td>
<td>
관련 주문
</td>
<td>
있을 때만
</td>
</tr>
<tr>
<td></td>
<td>
payload
</td>
<td>
객체
</td>
<td>
행동별 상세 내용 (입력값, 추천 목록 등)
</td>
<td></td>
</tr>
<tr>
<td></td>
<td>
created\_at
</td>
<td>
시각
</td>
<td>
발생 시각
</td>
<td></td>
</tr>
<tr>
<td>
OMM\_ingredient\_dictionary
</td>
<td>
raw\_name
</td>
<td>
문자
</td>
<td>
레시피 원문 재료 이름
</td>
<td>
고유
</td>
</tr>
<tr>
<td></td>
<td>
keyword
</td>
<td>
문자
</td>
<td>
검색어(표준 재료 이름)
</td>
<td></td>
</tr>
<tr>
<td></td>
<td>
ingredient\_id
</td>
<td>
숫자
</td>
<td>
재료 번호
</td>
<td>
RDB 연결
</td>
</tr>
<tr>
<td></td>
<td>
type
</td>
<td>
문자
</td>
<td>
주재료 / 양념 / 제외
</td>
<td></td>
</tr>
<tr>
<td>
OMM\_kurly\_excluded
</td>
<td>
goods\_no
</td>
<td>
숫자
</td>
<td>
제외된 상품번호
</td>
<td></td>
</tr>
<tr>
<td></td>
<td>
keyword
</td>
<td>
문자
</td>
<td>
검색한 재료
</td>
<td></td>
</tr>
<tr>
<td></td>
<td>
product\_name
</td>
<td>
문자
</td>
<td>
상품 이름
</td>
<td></td>
</tr>
<tr>
<td></td>
<td>
category
</td>
<td>
문자
</td>
<td>
컬리 카테고리
</td>
<td></td>
</tr>
<tr>
<td></td>
<td>
reason
</td>
<td>
문자
</td>
<td>
제외 이유
</td>
<td></td>
</tr>
<tr>
<td></td>
<td>
crawled\_at
</td>
<td>
시각
</td>
<td>
수집 시각
</td>
<td></td>
</tr>
</table>


</details>


<details markdown="1">
<summary>엘라스틱서치</summary>



</details>


<details markdown="1">
<summary>세부 필기</summary>



</details>


</details>



Cloud & DevOps Portfolio | 더비즈온 8기 (원본 하위 자료)

---

[과목 목차로 돌아가기](/library/projects/)
