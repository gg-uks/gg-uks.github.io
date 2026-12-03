---
layout: page
title: "프로젝트 학습 기록"
permalink: /study/projects/
toc: false
---

{% include portfolio-style.html %}
<div class="pf-hero">
<div class="pf-eyebrow"><a href="{{ '/study/' | relative_url }}">← 전체 학습 목차</a> / Projects</div>
<p>프로젝트 관련 학습 및 정리</p>
</div>
{% assign entries = site.categories["Projects"] | sort: "study_order" %}
<div class="pf-section"><h2>전체 단원</h2><span class="pf-meta">{{ entries | size }}개</span></div>
{% for post in entries %}
<div class="pf-study-row"><a href="{{ post.url | relative_url }}">{{ post.title }}</a><time>{{ post.date | date: "%Y.%m.%d" }}</time></div>
{% endfor %}
