---
title: "02. 데이터 전처리와 Pandas 집계"
date: 2026-11-23 00:00:00 +0900
categories: [Python]
tags: [pandas, data-cleaning]
study_order: 20
---

## 상품 가격 정제

~~~python
products = [
    {"name": "무선 키보드", "price": "50,000원", "delivery": "무료배송"},
    {"name": "게이밍 마우스", "price": "35,000원", "delivery": "3,000원"}
]
def parse_amount(value):
    if value == "무료배송":
        return 0
    return int(value.replace("원", "").replace(",", ""))

cleaned = [
    {"name": p["name"],
     "price": parse_amount(p["price"]),
     "delivery": parse_amount(p["delivery"])}
    for p in products
]
~~~

문자열로 저장된 금액을 숫자로 변경해야 합계와 평균을 계산할 수 있다.

## DataFrame과 그룹화

~~~python
import pandas as pd
df = pd.DataFrame(cleaned)
df["total"] = df["price"] + df["delivery"]
print(df.sort_values("total"))
print(df["total"].mean())
~~~

실제 프로젝트에서는 SQL에서 집계한 데이터를 DataFrame으로 가져와 to_numeric, fillna, groupby, merge 등으로 처리했다.

~~~python
summary = df.groupby("name", as_index=False).agg(total=("total", "sum"))
~~~

결측값을 무조건 0으로 바꾸면 평균이 왜곡될 수 있다. OMM의 별점 분석에서는 후기 없는 레시피를 별점 비교에서 제외했다.

기록 출처: 상품 전처리 실습, OMM a3_person.py 및 a4_taste.py.
