---
title: "03. Matplotlib, WordCloud와 지도 시각화"
date: 2026-11-25 00:00:00 +0900
categories: [Python]
tags: [matplotlib, folium, wordcloud]
study_order: 30
---

## 막대그래프
~~~python
import pandas as pd
import matplotlib.pyplot as plt

df = pd.DataFrame({"ingredient": ["A", "B", "C"], "count": [12, 8, 5]})
ax = df.plot.bar(x="ingredient", y="count", legend=False)
ax.set_ylabel("Count")
plt.tight_layout()
plt.show()
~~~

예시 값이다. OMM에서는 여러 분석 그래프를 subplot으로 배치하고 bar_label로 수치를 표시했다.

## WordCloud
~~~python
from wordcloud import WordCloud
freq = {"linux": 8, "docker": 6, "network": 4}
wc = WordCloud(width=800, height=400).generate_from_frequencies(freq)
plt.imshow(wc)
plt.axis("off")
plt.show()
~~~

한글 시각화에는 적절한 한글 폰트 설정이 필요하다. 기사 등 외부 문서를 사용할 때는 이용 조건을 확인한다.

## 지도 시각화
Folium 실습에서는 위도·경도 평균을 중심으로 지도를 생성하고 행정구역별 매장 수를 Choropleth에 표현했다. 매장 위치는 CircleMarker, 팝업에는 상호와 주소를 표시했다.

~~~python
import folium
m = folium.Map(location=[37.56, 126.98], zoom_start=11)
folium.CircleMarker([37.56, 126.98], radius=4, popup="Example").add_to(m)
m.save("map.html")
~~~

위 좌표는 시각화 예시다. GeoJSON의 구 이름과 집계 데이터의 키가 일치해야 한다.

기록 출처: Pandas/Matplotlib/Folium 학습 대화.
