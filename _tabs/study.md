---
layout: page
title: Posts
icon: fas fa-pen-nib
order: 0
toc: false
permalink: /study/
---

<div class="journal-feed">
<div class="journal-feed-head"><strong>전체 글</strong><span>{{ site.posts.size }}개</span></div>
{% for post in site.posts %}
{% include journal-post.html post=post %}
{% endfor %}
</div>
