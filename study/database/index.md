---
layout: page
title: "데이터베이스"
permalink: /study/database/
toc: false
---

{% include portfolio-style.html %}
<div class="pf-hero">
<div class="pf-eyebrow"><a href="{{ '/study/' | relative_url }}">← 전체 학습 목차</a> / Database</div>
<p>SQL · 인덱스 · 복제 · MongoDB · 백업</p>
</div>
{% assign entries = site.categories["Database"] | sort: "study_order" %}
<div class="pf-section"><h2>전체 단원</h2><span class="pf-meta">{{ entries | size }}개</span></div>
{% for post in entries %}
<div class="pf-study-row"><a href="{{ post.url | relative_url }}">{{ post.title }}</a><time>{{ post.date | date: "%Y.%m.%d" }}</time></div>
{% endfor %}
