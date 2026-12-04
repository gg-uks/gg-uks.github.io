---
layout: page
title: Tech Library
icon: fas fa-book
order: 1
toc: false
permalink: /library/
---

{% include docs-style.html %}

<div class="docs-shell"><div class="docs-grid">
{% include docs-nav.html current="home" %}
<aside class="docs-toc"><div class="docs-nav-label">Quick links</div><nav><a href="{{ '/study/' | relative_url }}">모든 기술 글</a><a href="{{ '/library/overview/' | relative_url }}">보관 자료</a><a href="{{ '/projects/' | relative_url }}">프로젝트</a></nav></aside>
<section class="docs-main"><p class="docs-lead">자주 사용하는 기술 개념은 한 문장으로 정리하고, 명령어와 실습 기록은 별도로 연결했습니다.</p>
<div class="docs-start">
{% for g in site.data.library_groups %}
{% unless g.id == "overview" %}
{% assign keys = site.data.library_keywords[g.id] %}
<a href="{{ g.url | relative_url }}"><strong>{{ g.title | escape }}</strong><small>{{ g.description }} · {{ keys.size }}개 키워드</small></a>
{% endunless %}
{% endfor %}
</div></section></div></div>
