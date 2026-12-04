---
layout: page
title: "06. PROJECTS"
permalink: /library/projects/
toc: false
---

{% include library-style.html %}
[← 전체 기술 서재](/library/) · [요약 학습 기록](/study/)

프로젝트 설계 및 구축 사례

{% assign notes = site.pages | where: "library_group", "projects" | sort: "library_order" %}
{% assign main_notes = notes | where: "library_archive", false %}
{% assign archived_notes = notes | where: "library_archive", true %}
{% if main_notes.size > 0 %}
<div class="lib-section">원본 개별 학습 자료 ({{ main_notes | size }}개)</div>
{% for note in main_notes %}
<div class="lib-row"><a href="{{ note.url | relative_url }}">{{ note.title }}</a><small>{% if note.library_empty %}본문 없음{% else %}원본 필기{% endif %}</small></div>
{% endfor %}
{% endif %}
{% if archived_notes.size > 0 %}
<div class="lib-section">통합 필기 · 이전 목차 ({{ archived_notes | size }}개)</div>
<p>개별 자료와 중복되는 내용이 있을 수 있습니다.</p>
{% for note in archived_notes %}
<div class="lib-row"><a href="{{ note.url | relative_url }}">{{ note.title }}</a><small>보관본</small></div>
{% endfor %}
{% endif %}

[면접용 프로젝트 포트폴리오](/projects/)

