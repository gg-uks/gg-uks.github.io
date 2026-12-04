---
layout: archive
title: "학습 기록"
permalink: /study/
order: 0
author_profile: true
---

{% assign posts = site.posts %}
<div class="entries-list">
{% for post in posts %}
  {% include archive-single.html type="list" %}
{% endfor %}
</div>
