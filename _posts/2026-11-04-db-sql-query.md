---
title: "01. SQL 조회 문법, NULL과 그룹화"
date: 2026-11-04 00:00:00 +0900
categories: [Database]
tags: [sql, oracle]
study_order: 10
---

## 작성과 논리 실행 순서
SELECT → FROM → WHERE → GROUP BY → HAVING → ORDER BY 순으로 작성한다. 논리 처리 순서는 FROM → WHERE → GROUP BY → HAVING → SELECT → ORDER BY로 이해할 수 있다.

~~~sql
SELECT department_id, COUNT(*) AS cnt, AVG(salary) AS avg_salary
FROM employees
WHERE salary > 0
GROUP BY department_id
HAVING COUNT(*) >= 3
ORDER BY avg_salary DESC;
~~~

| 개념 | 역할 |
|---|---|
| Projection | SELECT로 열 선택 |
| Selection | WHERE로 행 필터링 |
| GROUP BY | 같은 기준으로 묶기 |
| HAVING | 그룹 집계 결과 필터링 |
| ORDER BY | 정렬 |

## NULL과 검색

~~~sql
SELECT * FROM employees WHERE commission_pct IS NULL;
SELECT * FROM employees WHERE last_name LIKE '%b%';
SELECT * FROM employees WHERE last_name LIKE '_o%';
SELECT * FROM employees ORDER BY department_id, salary DESC;
~~~

NULL은 값이 없거나 알 수 없음을 나타내며 = NULL 대신 IS NULL을 사용한다. LIKE에서 %는 임의 길이 문자열, _는 한 글자다. 다중 정렬은 첫 기준이 같은 행에 다음 기준을 적용한다. 문자열은 작은따옴표를 사용하고 식별자 인용 방식은 DBMS에 따라 다르다.

Oracle SQL*Plus의 일반 리스너 기본 포트는 1521이다. 관리자 계정과 일반 업무 계정은 분리한다.

기록 출처: Database 11/04 필기.
