---
title: "07. 컨테이너 자원 제한, 볼륨과 Dockerfile"
date: 2026-12-03 00:00:00 +0900
categories: [Docker]
tags: [cgroups, volume, dockerfile]
study_order: 70
---

## 자원 제한
| 옵션 | 역할 |
|---|---|
| --cpus=0.5 | CPU 0.5개 분량의 사용 시간 제한 |
| --memory=512m | 메모리 제한 |
| --cpu-shares | CPU 경합 시 상대 가중치 |
| --device-read-iops | 장치 읽기 횟수 제한 |
| --device-read-bps | 장치 읽기 데이터량 제한 |

~~~bash
docker run -d --name limited-web --cpus=0.5 --memory=512m nginx
docker stats
docker update --cpus=1 --memory=1g limited-web
~~~

I/O 제한은 실제 블록 장치와 cgroup 지원 여부를 확인한다.

## 저장 공간
이미지 레이어, 컨테이너 쓰기 레이어, volume, bind mount를 구분한다. 컨테이너 삭제 후 쓰기 레이어는 사라지지만 별도로 관리한 volume은 유지할 수 있다.

~~~bash
docker volume create app-data
docker volume inspect app-data
docker run --rm -v app-data:/data alpine ls -l /data
~~~

## Python Crawler + MongoDB
실습에서는 Dockerfile로 크롤러 이미지를 빌드하고 MongoDB와 사용자 정의 bridge로 연결했다.

~~~dockerfile
FROM python:3.12-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY crawler.py .
CMD ["python", "crawler.py"]
~~~

DB 계정은 이미지에 포함하지 않고 런타임에 안전하게 전달한다. COPY는 빌드 컨텍스트에서 파일을 가져오며 상대 목적지는 WORKDIR의 영향을 받는다.

## 백업 구분
docker save/load는 이미지, volume 및 DB 덤프는 데이터 백업이다. 이미지 복원만으로 DB가 복원되지는 않는다.

기록 출처: Docker 3일차 자원 제어·크롤러·백업 실습.
