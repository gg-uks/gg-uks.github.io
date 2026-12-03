# 새 프로젝트 추가 방법

1. `projects/<slug>/index.md` 파일을 작성하고 permalink를 `/projects/<slug>/`로 지정한다.
2. `_data/projects.yml`에 아래 항목을 추가한다. 목록은 최신 프로젝트순으로 관리한다.
3. 코드 링크 및 개인 담당 업무, 실측 근거를 검증하고 공개에 적합한 자료만 포함한다.
4. main 브랜치에 반영한 후 GitHub Actions 배포 상태를 확인한다.

~~~yaml
- id: project-slug
  title: "프로젝트 제목"
  flow: [Client, API, DB]
  period: "YYYY.MM"
  type: "팀/개인 프로젝트 · 분야"
  summary: "프로젝트 목표 한 문장"
  role: "개인 담당 범위"
  stack: [Linux, Docker]
  evidence: "실제 코드 / 검증 자료"
  url: "/projects/project-slug/"
  repo: "https://github.com/OWNER/REPO"
~~~

## 상세 문서 공통 구성

- 개요: 기간, 팀/개인, 목표, 환경, 개인 담당
- 문제와 요구사항
- 아키텍처 (주소·계정·인증정보는 공개용으로 정리)
- 개인 기여와 해당 코드 링크
- 문제 해결 과정 및 기술 선택 이유
- 검증 결과 (실측 조건, 날짜, 팀/개인 구분)
- 한계와 개선할 점
- 원본 저장소 및 관련 문서

실측하지 않은 값, 구현하지 않은 설계, 팀 전체 성과를 개인 성과처럼 표현하지 않는다.
