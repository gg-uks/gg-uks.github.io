---
layout: page
title: "리눅스 서버 운영"
permalink: /study/linux/
toc: false
---

{% include portfolio-style.html %}
<div class="pf-hero">
<div class="pf-eyebrow"><a href="{{ '/study/' | relative_url }}">← 전체 학습 목차</a> / Linux</div>
<p>서버 설치 · 파일 · 프로세스 · 권한 · 저장소</p>
</div>
{% assign entries = site.categories["Linux"] | sort: "study_order" %}
<div class="pf-section"><h2>전체 단원</h2><span class="pf-meta">{{ entries | size }}개</span></div>
{% for post in entries %}
<div class="pf-study-row"><a href="{{ post.url | relative_url }}">{{ post.title }}</a><time>{{ post.date | date: "%Y.%m.%d" }}</time></div>
{% endfor %}
