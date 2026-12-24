---
title: "더비즈온 8기 — 학습 기록 목차"
date: 2026-12-03 00:00:00 +0900
categories: [Study]
tags: [cloud, devops, bootcamp]
study_order: 0
pin: true
---

더존 비즈온 클라우드 교육에서 진행한 실습과 공부 내용을 주제별로 정리했다. 서버 운영에서 시작해서 데이터베이스, 데이터 분석, 컨테이너까지 이어지는 과정을 기록한다.

## 학습 순서

| 구분 | 주요 학습 내용 |
|---|---|
| 01. Linux | VM, 파일시스템, 사용자 권한, 프로세스, 서비스, cron |
| 02. Network | NAT, 방화벽, HAProxy, Nginx, 헬스체크 |
| 03. Database | SQL, 정규화, MySQL, MongoDB, PostgreSQL |
| 04. Python | 자료구조, 함수, 전처리, Pandas, 시각화 |
| 05. Docker | 이미지, 컨테이너, 네트워크, Dockerfile, 백업 |
| 06. [Kubernetes](/study/kubernetes/) | 클러스터 구조, Control Plane, 노드와 Pod, 설치 준비 |
| 07. [GCP](/posts/gcp-gke-setup/) | 프로젝트 구성, GKE API, 클러스터와 Google Cloud CLI 연결 |
| 운영 실습 | 모니터링, 로그 수집, 원격 백업 |
| 프로젝트 | Steam 리뷰 추천, OMM 레시피 추천 |

## 강의 필기 정리

업로드한 강의 원본을 기준으로 개념, 명령어, 실습 및 주의사항을 과목별로 정리했다. 기존 일차별 학습 글과 프로젝트 기록은 별도로 유지한다.

- [Linux · 서버 운영](/posts/lecture-notes-linux/)
- [Network · SSH 및 방화벽](/posts/lecture-notes-network/)
- [Database · Oracle SQL 및 트랜잭션](/posts/lecture-notes-database/)
- [Kubernetes · 클러스터 및 운영](/posts/lecture-notes-kubernetes/)
- [Monitoring · 관제 및 백업](/posts/lecture-notes-monitoring/)

## GCP · 클라우드 실습

- [GCP 실습 01 · 프로젝트 구성, GKE 생성 및 Google Cloud CLI 연결](/posts/gcp-gke-setup/)

## 프로젝트

| 프로젝트 | 정리한 내용 |
|---|---|
| NAT + HAProxy | 외부 요청을 내부 웹 서버로 분산하는 구조 |
| Steam 게임 리뷰 | 정형·문서형 DB, 검색, 캐시, 메시징 |
| OMM | 레시피 데이터 분석, 추천 서비스 및 DB 설계 |

## 글 찾아보기

[전체 과목 및 단원 목록](/study/) · [프로젝트 포트폴리오](/projects/)

각 과목 페이지에서 전체 단원을 순서대로 확인할 수 있다.

- [카테고리별 학습 기록](/categories/)
- [기술별 태그](/tags/)

## 학습 기록의 기준

명령어는 왜 사용하는지, 어떤 오류가 발생했는지, 결과를 어떻게 확인하는지를 중심으로 정리한다. 수업에서 다룬 개념과 직접 수행한 실습, 아직 설계 단계인 내용은 구분한다.

Kubernetes 학습은 [Kubernetes 학습 기록](/study/kubernetes/)에서 일차별로 정리한다. Google Cloud 실습은 [GCP 실습](/posts/gcp-gke-setup/)에서 별도로 정리한다.
