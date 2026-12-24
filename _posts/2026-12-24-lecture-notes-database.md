---
title: "강의 필기 정리 · Database · Oracle SQL과 트랜잭션"
date: 2026-12-24 00:00:00 +0900
categories: [Database]
tags: [lecture-notes, oracle, sql, modeling, null, join, trigger, transaction]
study_order: 5
permalink: /posts/lecture-notes-database/
---

[강의 필기 전체 목차](/posts/bootcamp-study-index/) · [Database 학습 기록](/study/database/) · [기술 서재](/library/database/)

DB 강의 원본을 데이터 활용, 모델링, SQL 조회, DML과 트랜잭션, 주문·재고 트리거로 정리했다. 실제 고객정보와 로그인 정보는 제외했다.

## 1. 데이터 활용과 DBMS

데이터 수집(크롤링·공공데이터 등) → 정제 → 저장 → 조회·분석 → 인사이트. AI 임베딩은 원시 데이터를 벡터 표현으로 변환하는 단계로 모델 학습과 동일하지 않다.

| 기술 | 활용 |
| --- | --- |
| Oracle / MariaDB | 관계형 테이블, SQL, 정형 데이터 및 트랜잭션 |
| Galera | MariaDB 복제 기반 클러스터 구성 |
| MongoDB | BSON 문서 및 Collection |
| Redis | 인메모리 데이터 구조, 캐싱 등 |
| DynamoDB | 관리형 Key-Value 및 Document 데이터베이스 |
| Elasticsearch | 검색·분석 엔진 |
| Snowflake | 데이터 웨어하우스 등 분석 플랫폼 |

DBMS는 디스크와 I/O 자원을 많이 사용할 수 있으므로 운영체제와 데이터 저장소의 경합을 관리한다. 쿼리 실행 계획과 블록 I/O를 확인하고 인덱스를 설계한다. 모든 성능 저하가 쿼리 탓이라고 단정하지 않는다. 인덱스는 읽기 비용을 줄일 수 있으나 쓰기와 저장 공간 비용을 수반한다.

## 2. 데이터 모델링과 정규화

Entity는 관리할 대상, Attribute는 속성, Relationship은 관계를 나타낸다. 1:1, 1:N, N:M을 구분하며 관계형 설계에서 N:M은 연결 테이블로 구현하는 경우가 많다.

~~~text
CUSTOMERS 1 ─ N ORDERS N ─ 1 PRODUCTS
                               │
                               1
                               │
                           INVENTORY
~~~

PK는 행의 고유 식별자, FK는 참조 무결성, UNIQUE는 유일성, NOT NULL은 필수값, CHECK는 값의 범위를 제약한다. 정규화는 중복과 삽입·수정·삭제 이상을 줄이는 설계 과정이다.

## 3. Oracle 접속과 SELECT 구조

Oracle SQL*Plus는 SQL 및 PL/SQL을 실행하는 CLI다. SYSDBA는 강력한 관리 권한이므로 일반 애플리케이션 실습은 최소 권한 계정으로 접속한다.

~~~bash
# 암호는 프롬프트에서 입력하며 호스트와 서비스 이름은 환경에 맞춤
sqlplus labuser@//db.example.test:1521/xe
# 로컬 관리 작업에서 필요한 경우만
# sqlplus / as sysdba
~~~

| 절 | 역할 |
| --- | --- |
| SELECT | 반환할 열·함수·표현식 |
| FROM | 대상 테이블·조인 |
| WHERE | 개별 행의 조건 |
| GROUP BY | 그룹화 |
| HAVING | 그룹화된 결과의 조건 |
| ORDER BY | 결과 정렬 |

논리적 처리 흐름: FROM → WHERE → GROUP BY → HAVING → SELECT → ORDER BY. 물리 실행 순서는 옵티마이저가 결정한다.

### 대출원장 연습

강의에서 대출잔액과 취급지사별로 집계를 연습했다. 일부 행을 재구성한 예시다.

~~~sql
CREATE TABLE loan_ledger (
  account_id CHAR(1) PRIMARY KEY,
  customer_id NUMBER(3),
  balance NUMBER(4),
  branch VARCHAR2(10)
);
INSERT INTO loan_ledger VALUES ('A', 1, 1000, '부산');
INSERT INTO loan_ledger VALUES ('B', 2, 1000, '부산');
INSERT INTO loan_ledger VALUES ('C', 3, 1000, '경남');
INSERT INTO loan_ledger VALUES ('D', 4, 2000, '대구');
INSERT INTO loan_ledger VALUES ('E', 5, 3000, '경남');
COMMIT;

SELECT branch, COUNT(*) AS account_count, SUM(balance) AS total_balance
FROM loan_ledger
GROUP BY branch
HAVING SUM(balance) >= 2000
ORDER BY total_balance DESC;
~~~

## 4. NULL과 함수

NULL은 알 수 없거나 값이 없는 상태다. NULL = NULL 또는 NULL <> NULL은 UNKNOWN을 반환하며 NULL 판정은 IS NULL / IS NOT NULL을 사용한다. 수집한 CSV의 공백·잘못된 값·결측 데이터는 구분해 정제한다.

| 함수 | 역할 |
| --- | --- |
| SUBSTR | 문자열 추출 |
| LPAD | 왼쪽을 지정 문자로 채움 |
| TRIM / LTRIM / RTRIM | 지정 문자를 제거 |
| POWER / SQRT | 거듭제곱, 제곱근 |
| NVL | 첫 인자가 NULL이면 대체값 반환 |

~~~sql
SELECT SUBSTR('HelloWorld', 6),
       TRIM('H' FROM 'HelloWorld'),
       POWER(2, 5), SQRT(2)
FROM dual;

SELECT employee_id, NVL(commission_pct, 0) AS commission
FROM employees;

SELECT NVL(hire_date, DATE '1997-01-01')
FROM employees;
~~~

날짜 대체 값은 세션 NLS 설정에 의존하는 문자열 대신 DATE 리터럴 또는 명시적인 TO_DATE 형식을 선택한다.

직무별 임금 인상 예제는 SQL의 CASE 표현식으로 나타낼 수 있다. PL/SQL의 제어 구문은 IF / ELSIF / ELSE / END IF다.

~~~sql
SELECT employee_id, job_id, salary,
       CASE job_id
           WHEN 'IT_PROG' THEN salary * 1.10
           WHEN 'ST_CLERK' THEN salary * 1.15
           WHEN 'SA_REP' THEN salary * 1.20
           ELSE salary
       END AS adjusted_salary
FROM employees;
~~~

## 5. JOIN 및 서브쿼리

수업 문제: HR 예제 테이블에서 200번 사원의 부서, 도시, 국가, 대륙을 조회한다. 원문 WHERE 조인을 ANSI JOIN으로 정리했다.

~~~sql
SELECT e.first_name, d.department_name, l.city,
       c.country_name, r.region_name
FROM employees e
JOIN departments d ON e.department_id = d.department_id
JOIN locations l ON d.location_id = l.location_id
JOIN countries c ON l.country_id = c.country_id
JOIN regions r ON c.region_id = r.region_id
WHERE e.employee_id = 200;
~~~

서브쿼리는 WHERE/HAVING 조건, FROM 인라인 뷰, SELECT 스칼라 표현식 등에서 활용한다. 스칼라 서브쿼리는 하나의 열, 최대 한 행을 반환해야 한다.

~~~sql
SELECT employee_id, salary
FROM employees
WHERE salary > (SELECT AVG(salary) FROM employees);
~~~

## 6. DML과 트랜잭션

~~~sql
DESC loan_ledger;
INSERT INTO loan_ledger (account_id, customer_id, balance, branch)
VALUES ('F', 6, 2000, '부산');
UPDATE loan_ledger SET balance = 2500 WHERE account_id = 'F';
DELETE FROM loan_ledger WHERE account_id = 'F';
ROLLBACK;
~~~

DML 수행 전 열 타입과 제약조건을 확인한다. UPDATE/DELETE의 WHERE 생략은 모든 행에 영향을 줄 수 있다. COMMIT은 확정, ROLLBACK은 취소하며 Oracle DDL의 암묵적 커밋에도 유의한다.

## 7. LAB: 주문·재고를 이용한 Trigger

수업에는 고객, 상품, 재고, 주문 테이블 및 INSERT/UPDATE/DELETE용 AFTER 트리거가 있었다. 아래는 그 흐름을 유지하고 수량 제약 및 동시 주문 시 재고 경쟁 조건을 보완한 별도 복습 예시(미실행)다. 빈 테스트 스키마에서 실행한다.

~~~sql
CREATE TABLE customers (
  customer_id NUMBER PRIMARY KEY,
  customer_name VARCHAR2(100) NOT NULL
);
CREATE TABLE products (
  product_id NUMBER PRIMARY KEY,
  product_name VARCHAR2(100) NOT NULL,
  price NUMBER(10,2) CHECK (price >= 0)
);
CREATE TABLE inventory (
  product_id NUMBER PRIMARY KEY REFERENCES products(product_id),
  stock_quantity NUMBER NOT NULL CHECK (stock_quantity >= 0)
);
CREATE TABLE orders (
  order_id NUMBER PRIMARY KEY,
  customer_id NUMBER NOT NULL REFERENCES customers(customer_id),
  product_id NUMBER NOT NULL REFERENCES products(product_id),
  order_date DATE DEFAULT SYSDATE NOT NULL,
  order_quantity NUMBER NOT NULL CHECK (order_quantity > 0)
);

INSERT INTO customers VALUES (101, '테스트 고객');
INSERT INTO products VALUES (202, '마우스', 25000);
INSERT INTO inventory VALUES (202, 100);
COMMIT;
~~~

### INSERT: 주문 삽입 시 재고 차감

~~~sql
CREATE OR REPLACE TRIGGER trg_after_insert_order
AFTER INSERT ON orders
FOR EACH ROW
BEGIN
  UPDATE inventory
  SET stock_quantity = stock_quantity - :NEW.order_quantity
  WHERE product_id = :NEW.product_id
    AND stock_quantity >= :NEW.order_quantity;
  IF SQL%ROWCOUNT <> 1 THEN
    RAISE_APPLICATION_ERROR(-20001, '재고가 부족하거나 재고 행이 없습니다.');
  END IF;
END;
/
~~~

### UPDATE: 변경 수량만큼 재고 조정

이 예제에서 상품 변경은 허용하지 않는다. 실제 상품 변경을 지원하려면 이전 상품의 복구와 새 상품 차감을 한 트랜잭션으로 설계한다.

~~~sql
CREATE OR REPLACE TRIGGER trg_after_update_order
AFTER UPDATE OF order_quantity, product_id ON orders
FOR EACH ROW
BEGIN
  IF :NEW.product_id <> :OLD.product_id THEN
    RAISE_APPLICATION_ERROR(-20002, '상품 변경을 허용하지 않습니다.');
  END IF;
  UPDATE inventory
  SET stock_quantity = stock_quantity -
    (:NEW.order_quantity - :OLD.order_quantity)
  WHERE product_id = :NEW.product_id 
    AND stock_quantity >= (:NEW.order_quantity - :OLD.order_quantity);
  IF SQL%ROWCOUNT <> 1 THEN
    RAISE_APPLICATION_ERROR(-20001, '재고가 부족하거나 재고 행이 없습니다.');
  END IF;
END;
/
~~~

### DELETE: 주문 취소 시 재고 복구

~~~sql
CREATE OR REPLACE TRIGGER trg_after_delete_order
AFTER DELETE ON orders
FOR EACH ROW
BEGIN
  UPDATE inventory
  SET stock_quantity = stock_quantity + :OLD.order_quantity
  WHERE product_id = :OLD.product_id;
  IF SQL%ROWCOUNT <> 1 THEN
    RAISE_APPLICATION_ERROR(-20003, '재고 행이 없습니다.');
  END IF;
END;
/
~~~

| 작업 | :OLD | :NEW |
| --- | --- | --- |
| INSERT | 없음 | 삽입 후 값 |
| UPDATE | 변경 전 값 | 변경 후 값 |
| DELETE | 삭제 전 값 | 없음 |

### 검증

~~~sql
SAVEPOINT before_order_test;

INSERT INTO orders VALUES (306, 101, 202, SYSDATE, 10);
SELECT * FROM inventory WHERE product_id = 202; -- 예상 90
UPDATE orders SET order_quantity = 5 WHERE order_id = 306;
SELECT * FROM inventory WHERE product_id = 202; -- 예상 95
DELETE FROM orders WHERE order_id = 306;
SELECT * FROM inventory WHERE product_id = 202; -- 예상 100

ROLLBACK TO before_order_test;
~~~

트리거와 주문 DML은 같은 트랜잭션에서 처리한다. 재고를 조회 후 별도로 차감하는 원문의 실습은 동시 주문 경쟁 조건을 고려해야 한다. 위 조건부 UPDATE 예제는 추가 복습용이며 예외, 동시성, 롤백 및 실제 복구는 별도로 검증한다.

## 참고

- [Oracle NVL](https://docs.oracle.com/en/database/oracle/oracle-database/19/sqlrf/NVL.html)
- [Oracle CASE Expressions](https://docs.oracle.com/en/database/oracle/oracle-database/21/sqlrf/CASE-Expressions.html)
- [Oracle PL/SQL DML Triggers](https://docs.oracle.com/en/database/oracle/oracle-database/26/lnpls/dml-triggers.html)
- [Database 학습 기록](/study/database/)
