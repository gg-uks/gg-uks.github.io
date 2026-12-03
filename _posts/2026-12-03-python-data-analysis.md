---
title: "Python 기초와 데이터 분석 실습"
date: 2026-12-03 00:00:00 +0900
categories: [Python]
tags: [python, pandas, matplotlib]
study_order: 0
---

Python 수업에서는 반복문, 함수, 자료구조부터 시작해서 데이터를 정제하고 시각화하는 단계까지 진행했다. 실습 중 자주 사용했던 내용을 다시 볼 수 있도록 정리했다.

## 기본 자료구조

| 종류 | 특징 |
|---|---|
| List | 순서가 있고 변경 가능 |
| Tuple | 순서가 있고 요소 대입 불가 |
| Dictionary | 키와 값의 매핑 |
| Set | 중복 없는 원소 집합 |

## 데이터 전처리

상품 가격에 포함된 쉼표와 원 표시를 제거하고 배송비를 숫자로 변환하는 실습을 했다.

~~~python
def parse_price(value):
    if value == "무료배송":
        return 0
    return int(value.replace(",", "").replace("원", ""))

price = parse_price("50,000원")
delivery = parse_price("3,000원")
print(price + delivery)
~~~

## Pandas와 시각화

~~~python
import pandas as pd
import matplotlib.pyplot as plt

df = pd.DataFrame({
    "ingredient": ["양파", "마늘", "대파"],
    "count": [12, 10, 7]
})
df.plot.bar(x="ingredient", y="count", legend=False)
plt.tight_layout()
plt.show()
~~~

위 수치는 그래프 작성 방법을 설명하기 위한 예시다. 프로젝트에서는 실제 DB에서 집계한 결과를 DataFrame으로 가져왔다.

## 개발 환경에서 겪은 문제

PyCharm과 Jupyter를 함께 사용하면서 설치한 패키지가 다른 Python 환경에 들어가 모듈을 찾지 못하는 문제가 있었다. 어느 인터프리터가 실행 중인지 확인하는 것이 먼저다.

~~~bash
python -c "import sys; print(sys.executable)"
python -m pip show matplotlib
python -m pip install matplotlib
~~~

Windows에서는 IDE가 선택한 가상환경과 터미널의 Python이 일치하는지 확인한다.
