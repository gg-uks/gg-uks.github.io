---
layout: archive
title: "학습 기록"
permalink: /study/
order: 0
author_profile: true
---

## 강의 필기 정리

- [Linux · 서버 운영](/posts/lecture-notes-linux/)
- [Network · SSH 및 방화벽](/posts/lecture-notes-network/)
- [Database · Oracle SQL 및 트랜잭션](/posts/lecture-notes-database/)
- [Kubernetes · 클러스터 및 운영](/posts/lecture-notes-kubernetes/)
- [Monitoring · 관제 및 백업](/posts/lecture-notes-monitoring/)

## GCP · 클라우드 실습

- [GCP 실습 01 · 프로젝트 구성, GKE 생성 및 Google Cloud CLI 연결](/posts/gcp-gke-setup/)

## 전체 학습 기록

{% assign posts = site.posts %}
<div class="entries-list">
{% for post in posts %}
  {% include archive-single.html type="list" %}
{% endfor %}
</div>
