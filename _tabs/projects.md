---
layout: page
title: Projects
icon: fas fa-briefcase
order: 0
---

<style>
.portfolio-intro { margin: .25rem 0 1.5rem; color: var(--text-muted-color, #858585); }
.portfolio-grid { display: grid; grid-template-columns: minmax(0,1fr); gap: 1rem; margin: 1rem 0 2rem; }
.portfolio-card { border: 1px solid var(--main-border-color, #d1d5db); border-radius: 12px; padding: 1.25rem 1.4rem; background: var(--card-bg, transparent); }
.portfolio-card h2 { margin: .35rem 0 .7rem !important; font-size: 1.35rem; }
.portfolio-meta { font-size: .82rem; color: var(--text-muted-color, #858585); }
.portfolio-card p { margin: .45rem 0; }
.portfolio-stack { display: flex; flex-wrap: wrap; gap: .35rem; margin: .8rem 0; }
.portfolio-stack span { border: 1px solid var(--main-border-color, #d1d5db); border-radius: 6px; padding: .1rem .5rem; font-size: .78rem; }
.portfolio-actions { display:flex; flex-wrap:wrap; gap:1rem; margin-top: .95rem; font-weight: 600; }
.portfolio-evidence { border-left: 3px solid #3984b6; padding-left: .7rem; font-size: .9rem; margin-top: .8rem !important; }
.portfolio-count { font-weight: 600; font-size: .92rem; }
</style>

<div class="portfolio-intro">
더비즈온 8기에서 진행한 프로젝트를 정리합니다. 담당 업무와 기술 선택 이유, 검증 기록을 중심으로 작성했으며 팀 전체 구성과 개인 기여는 구분했습니다.
</div>

<div class="portfolio-count">프로젝트 {{ site.data.projects | size }}개 · 최근 프로젝트순</div>

<div class="portfolio-grid">
{% for project in site.data.projects %}
  <article class="portfolio-card">
    <div class="portfolio-meta">{{ project.period }} · {{ project.type }}</div>
    <h2><a href="{{ project.url | relative_url }}">{{ project.title }}</a></h2>
    <p>{{ project.summary }}</p>
    <p><strong>담당 및 실습 범위</strong><br>{{ project.role }}</p>
    <div class="portfolio-stack">
    {% for tech in project.stack %}<span>{{ tech }}</span>{% endfor %}
    </div>
    <p class="portfolio-evidence"><strong>확인할 자료</strong><br>{{ project.evidence }}</p>
    <div class="portfolio-actions">
      <a href="{{ project.url | relative_url }}">프로젝트 상세 보기 →</a>
      <a href="{{ project.repo }}">GitHub 원본</a>
    </div>
  </article>
{% endfor %}
</div>

학습 개념과 명령어 기록은 [Categories]({{ '/categories/' | relative_url }})에서 별도로 관리합니다.
