---
layout: page
title: Study Notes
icon: fas fa-book-open
order: 2
toc: false
---

{% include portfolio-style.html %}
<div class="pf-hero">
<div class="pf-eyebrow">Engineering notes · {{ site.posts | size }} posts</div>
<div class="pf-heading">기술 학습 기록</div>
<p>더비즈온 8기 수업 필기와 실습, 문제 해결 과정을 과목별로 정리합니다. 프로젝트 포트폴리오와 별도로 관리하며 각 과목을 선택하면 전체 단원 목록을 볼 수 있습니다.</p>
</div>

<p><a href="/library/">Notion 원본 학습 자료는 Tech Library에서 확인 →</a></p>
{% include study-categories.html %}

<div class="pf-section"><h2>과목별 전체 목차</h2></div>
{% for group in site.data.study_groups %}
{% assign entries = site.categories[group.id] | sort: 'study_order' %}
<details class="pf-study-group" id="{{ group.id | downcase }}">
<summary><strong>{{ group.title }}</strong> <span>{{ entries | size }}개</span></summary>
<p>{{ group.description }} · <a href="{{ group.url | relative_url }}">과목 페이지 열기</a></p>
{% for post in entries %}
<div class="pf-study-row"><a href="{{ post.url | relative_url }}">{{ post.title }}</a><time>{{ post.date | date: "%m.%d" }}</time></div>
{% endfor %}
</details>
{% endfor %}

<p class="pf-meta">공개용으로 정리한 학습 기록입니다. 개인 계정, 비밀번호, 실제 접속 정보는 제외했습니다. 명령어 예시와 실측 결과는 구분해 기록합니다.</p>
