---
layout: archive
title: 기술 노트
permalink: /library/
order: 1
author_profile: true
---
<p>핵심 개념을 한 문장으로 복습하고, 관련 실습과 상세 필기를 찾아볼 수 있습니다.</p>
<div class="entries-list">
{% for g in site.data.library_groups %}
{% assign keys = site.data.library_keywords[g.id] %}
<article class="archive__item study-index-item">
<h2 class="archive__item-title"><a href="{{ g.url | relative_url }}">{{ g.title | escape }}</a></h2>
<p class="archive__item-excerpt">{{ g.description }}{% if keys.size > 0 %} · {{ keys.size }}개 키워드{% endif %}</p>
</article>
{% endfor %}
</div>
