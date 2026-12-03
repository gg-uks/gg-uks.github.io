---
title: "04. 가상환경, Jupyter와 Flask·MongoDB 연결"
date: 2026-11-18 00:00:00 +0900
categories: [Python]
tags: [venv, jupyter, flask]
study_order: 40
---

## 인터프리터와 패키지 설치
Windows에서 여러 Python과 PyCharm 가상환경을 사용하면서 matplotlib ModuleNotFoundError와 pymongo ImportError를 다뤘다.

~~~powershell
python -c "import sys; print(sys.executable)"
python -m pip --version
python -m pip show matplotlib pymongo
python -m venv .venv
.\.venv\Scripts\python.exe -m pip install matplotlib pymongo flask
~~~

pip가 설치하는 환경과 IDE가 실행하는 인터프리터가 일치해야 한다. 오래된 pymongo가 최신 Python에서 collections.MutableMapping을 사용해 실패한다면 지원 버전 확인 후 호환되는 패키지를 설치한다.

## Jupyter
지정한 노트북 디렉터리가 실제 존재하는지 확인한다. Bad config 또는 No such directory는 경로를 먼저 점검한다.

## Flask와 MongoDB
Genie 순위 데이터 조회를 웹에서 표시하는 실습을 진행했다.

~~~python
from flask import Flask, render_template
from pymongo import MongoClient

app = Flask(__name__)
client = MongoClient("mongodb://localhost:27017/")
collection = client.genie_chart.top200

@app.route("/")
def index():
    songs = list(collection.find({}).sort("rank", 1))
    return render_template("index.html", songs=songs)

if __name__ == "__main__":
    app.run()
~~~

Flask와 DB가 다른 VM에 있으면 localhost 대신 실제 DB 접속 경로가 필요하다. 인증 및 방화벽, templates/index.html 경로, Flask 수신 포트를 확인한다. 개발 서버는 공개 운영 서버로 사용하지 않는다.

기록 출처: Python 환경 구축, Genie Flask 실습 대화.
