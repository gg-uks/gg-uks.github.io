---
layout: archive
title: 프로젝트
permalink: /projects/
order: 2
author_profile: true
---
<p>더비즈온 8기에서 진행한 팀 프로젝트와 인프라 실습입니다.</p>
<div class="entries-list">
{% for project in site.data.projects %}
{% assign profile = site.data.project_profiles[project.id] %}
<article class="archive__item study-index-item">
<h2 class="archive__item-title"><a href="{{ project.url | relative_url }}">{{ project.title | escape }}</a></h2>
<p class="study-index-meta">{{ project.period }} · {{ project.type }}</p>
<p>{{ project.summary }}</p>
<h3>담당 및 실습 내용</h3>
{% if profile.work %}<ul>{% for task in profile.work %}<li>{{ task | escape }}</li>{% endfor %}</ul>{% else %}<p>{{ project.role }}</p>{% endif %}
<p><strong>사용 기술:</strong> {{ project.stack | join: ', ' }}</p>
<p><strong>구축 및 검증:</strong> {{ project.evidence }}</p>
<p><a href="{{ project.url | relative_url }}">상세 기록</a> · <a href="{{ project.repo }}">GitHub</a></p>
</article>
{% endfor %}
</div>
