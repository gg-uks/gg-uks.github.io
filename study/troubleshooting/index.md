---
layout: page
title: "장애 해결 및 면접"
permalink: /study/troubleshooting/
toc: false
---

{% include portfolio-style.html %}
<div class="pf-hero">
<div class="pf-eyebrow"><a href="{{ '/study/' | relative_url }}">← 전체 학습 목차</a> / Troubleshooting</div>
<p>문제 해결 · 실습 복습</p>
</div>
{% assign entries = site.categories["Troubleshooting"] | sort: "study_order" %}
<div class="pf-section"><h2>전체 단원</h2><span class="pf-meta">{{ entries | size }}개</span></div>
{% for post in entries %}
<div class="pf-study-row"><a href="{{ post.url | relative_url }}">{{ post.title }}</a><time>{{ post.date | date: "%Y.%m.%d" }}</time></div>
{% endfor %}
