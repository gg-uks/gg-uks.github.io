---
layout: page
title: Posts
icon: fas fa-pen-nib
order: 0
toc: false
permalink: /study/
---

{% include blog-style.html %}

<div class="blog-shell">
<p class="blog-subintro">직접 실습하면서 정리한 기술 글입니다. 학습 기록 날짜 순으로 확인하거나 분야별로 찾아볼 수 있습니다.</p>
<div class="blog-links" style="margin-bottom:1.3rem">
{% for group in site.data.study_groups %}{% unless group.id == 'Study' %}<a href="{{ group.url | relative_url }}">{{ group.id }}</a>{% endunless %}{% endfor %}
</div>
{% for post in site.posts %}
{% include blog-post-row.html post=post %}
{% endfor %}
</div>
