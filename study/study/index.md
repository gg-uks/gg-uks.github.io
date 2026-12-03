---
layout: page
title: "전체 학습 목차"
permalink: /study/study/
toc: false
---

{% include portfolio-style.html %}
<div class="pf-hero">
<div class="pf-eyebrow"><a href="{{ '/study/' | relative_url }}">← 전체 학습 목차</a> / Study</div>
<p>교육 과정 개요</p>
</div>
{% assign entries = site.categories["Study"] | sort: "study_order" %}
<div class="pf-section"><h2>전체 단원</h2><span class="pf-meta">{{ entries | size }}개</span></div>
{% for post in entries %}
<div class="pf-study-row"><a href="{{ post.url | relative_url }}">{{ post.title }}</a><time>{{ post.date | date: "%Y.%m.%d" }}</time></div>
{% endfor %}
