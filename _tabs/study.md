---
layout: page
title: Study
icon: fas fa-book-open
order: 1
toc: false
---

{% include portfolio-style.html %}

<div class="pf-hero">
  <div class="pf-eyebrow">Engineering notes</div>
  <div class="pf-heading">기술 학습 기록</div>
  <p>리눅스 운영부터 컨테이너까지, 기술별 실습과 문제 해결 기록을 모았습니다.</p>
</div>

{% include study-categories.html %}

{% assign study_groups = "Linux,Network,Database,Python,Docker,Monitoring,Troubleshooting,Projects,Study" | split: "," %}
{% for name in study_groups %}
<h2 id="{{ name | downcase }}">{{ name }}</h2>
{% assign entries = site.categories[name] %}
{% for post in entries %}
<div class="pf-study-row"><a href="{{ post.url | relative_url }}">{{ post.title }}</a><time>{{ post.date | date: "%Y.%m.%d" }}</time></div>
{% endfor %}
{% endfor %}
