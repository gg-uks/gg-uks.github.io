---
title: "01. 자료구조, 반복문과 함수"
date: 2026-11-23 00:00:00 +0900
categories: [Python]
tags: [python, functions]
study_order: 10
---

## 자료구조
| 종류 | 특징 |
|---|---|
| list | 순서 있음, 변경 가능 |
| tuple | 순서 있음, 요소 대입 불가 |
| dict | key → value |
| set | 중복 없는 원소 |

~~~python
names = {"Mary": 10999, "Tom": 20245}
for k in names:
    print(k, names[k])

scores = [76, 23, 88, 34, 90, 56]
for number, score in enumerate(scores, start=1):
    print(number, "합격" if score >= 60 else "불합격")
~~~

딕셔너리를 반복하면 기본적으로 key가 나오고, names[k]로 해당 값을 조회한다.

## 함수와 반복 실습

~~~python
def multiplication_sum(dan):
    total = 0
    for i in range(1, 10):
        total += dan * i
    return total

print(multiplication_sum(2))
~~~

2단 1~9 곱의 합은 90이다. 다른 조건의 과제와 혼동하지 않도록 범위를 먼저 확인한다.

## 지역 변수와 객체
함수 안의 변수는 일반적으로 지역 변수다. 클래스 속성과 인스턴스 속성은 구분된다. _name은 관례상 내부용, __name은 이름 맹글링이며 완전한 접근 차단은 아니다. property는 메서드로 구현한 접근 로직을 속성처럼 사용할 수 있게 한다.

기록 출처: Python 반복문, 구구단, dict, 클래스 학습 대화.
