# 🎬 영화 리뷰 및 얼굴인식 로그인 사이트 (Movie Review Site)

Spring MVC 웹 애플리케이션과 Python FastAPI 얼굴 인식 시스템을 융합하여 구현한 **영화 리뷰 제공 및 생체 인식(얼굴 로그인) 기반 웹 서비스**입니다.

---

## 📌 프로젝트 소개
이 프로젝트는 전통적인 회원 관리 기능(ID/PW 로그인)을 바탕으로, **실시간 얼굴 감지 및 인식 기술**을 활용한 생체인증 로그인 시스템을 통합 구현한 프로젝트입니다. 또한, 실시간 로그인 사칭(사진 업로드 등)을 방지하기 위한 **라이브니스 검증(Liveness Check, 정면 및 회전 검사)** 기능이 포함되어 있습니다.

---

## 🛠 기술 스택
### 💻 Web Backend & Frontend
* **Language**: Java 8 (OpenJDK)
* **Framework**: Spring Web MVC (Spring Framework)
* **Database**: Oracle Database Express Edition (XE)
* **ORM**: MyBatis
* **View Technology**: JSP (JavaServer Pages), JSTL, HTML5, CSS3, JavaScript
* **Server**: Apache Tomcat 9

### 🤖 Face Recognition API (AI Backend)
* **Language**: Python 3.10+
* **Framework**: FastAPI
* **Libraries**: OpenCV, Mediapipe (얼굴 특징점 추출 및 Pose Estimation), NumPy

---

## 📂 프로젝트 폴더 구조
```text
movie-review-site/
├── src/
│   ├── main/
│   │   ├── java/kr/ac/kopo/              # Java 소스 코드 (Spring Controller, Service, DAO)
│   │   │   ├── admin/                    # 관리자 페이지 기능 (회원, 영화, 리뷰, 신고 관리)
│   │   │   ├── cast/                     # 영화 출연진 정보 관리
│   │   │   ├── favorite/                 # 즐겨찾기(찜) 기능
│   │   │   ├── movie/                    # 영화 목록 조회 및 상세 정보
│   │   │   ├── notification/             # 알림 서비스 (신고 처리 및 댓글 알림 등)
│   │   │   ├── recommend/                # 사용자 맞춤 영화 추천
│   │   │   ├── report/                   # 악성 리뷰 신고 관리
│   │   │   ├── review/                   # 별점 평가 및 한줄평 리뷰 작성
│   │   │   └── user/                     # 일반/얼굴 로그인, 회원 가입 및 정보 수정
│   │   ├── resources/config/             # 스프링 및 MyBatis 연동 설정 파일
│   │   │   ├── spring/spring-mvc.xml     # 데이터소스(DBCP) 및 빈 등록 설정
│   │   │   ├── mybatis/sqlMapConfig.xml  # MyBatis 설정
│   │   │   └── sqlMap/oracle/            # 테이블별 SQL 쿼리 매퍼 (XML)
│   │   └── webapp/
│   │       ├── WEB-INF/jsp/              # JSP 화면 파일 (사용자, 관리자, 뷰 컴포넌트)
│   │       └── resources/                # 정적 웹 리소스 (CSS, JS, 이미지)
│   └── sql/
│       └── create_tables.sql             # DB 테이블 생성 스크립트 및 샘플 데이터
├── face-api/                             # Python 얼굴인식 API 서버
│   ├── main.py                           # FastAPI 엔드포인트 및 얼굴 매칭 로직
│   ├── models/                           # 랜드마크 및 얼굴 인식 사전 학습 모델 (.onnx, .tflite)
│   └── pyproject.toml / uv.lock          # Python 의존성 관리 설정
├── pom.xml                               # Maven 빌드 및 라이브러리 관리 파일
└── README.md                             # 프로젝트 설명서 (현재 파일)
```

---

## 🔑 주요 기능

### 1. 회원 및 얼굴 인식 서비스
* **통합 회원가입 및 로그인**: ID/비밀번호 기반 회원가입 시 얼굴 등록을 선택적으로 병행할 수 있습니다.
* **얼굴인식 로그인**: 사용자의 이미지를 캡처하여 데이터베이스의 저장된 얼굴 인코딩 데이터와 1:1 대조하여 매칭되는 회원을 로그인 처리합니다.
* **보안 라이브니스 검증(Liveness)**:
  * **1단계 (정면 체크)**: 사용자의 정면 얼굴 및 코 위치의 비율을 측정해 기본 베이스라인을 잡습니다.
  * **2단계 (좌우 회전 체크)**: 지시에 따라 얼굴을 좌우로 올바르게 회전했는지 각도(Pose)를 추적하여 실제 사람임을 검증합니다.

### 2. 영화 리뷰 및 커뮤니티 서비스
* **영화 정보 제공**: 최신/인기 영화 정보 조회 및 상세 줄거리, 평균 평점 확인.
* **리뷰 및 리액션**: 별점 평점 및 코멘트 등록 기능, 유용한 리뷰에 대한 반응 표시.
* **악성 리뷰 신고 및 관리**: 관리자 승인 하에 부적절한 리뷰를 처리하고 해당 회원에게 알림을 발송합니다.
* **개인 맞춤형 추천**: 사용자의 시청 이력과 선호를 기반으로 한 추천 알고리즘 제공.

---

## 🚀 실행 및 빌드 방법

### 1. 데이터베이스 세팅
1. Oracle DB에 접속합니다. (`spring-mvc.xml` 내 기본 설정은 `hr/hr` 계정입니다.)
2. `src/sql/create_tables.sql` 스크립트를 실행하여 필요한 테이블, 시퀀스를 생성하고 초기 영화 데이터를 생성합니다.

### 2. Python 얼굴인식 API 서버 구동
1. Python 3.10 이상 버전을 준비합니다.
2. `face-api/` 폴더로 이동하여 의존성 패키지를 설치합니다.
   ```bash
   cd face-api
   pip install -r requirements.txt  # 혹은 uv sync 실행
   ```
3. FastAPI 서버를 실행합니다. (기본 포트: `8000`)
   ```bash
   python main.py
   ```

### 3. 스프링 웹 서버 구동
1. Eclipse 또는 IntelliJ IDE에 `movie-review-site` 프로젝트를 Import합니다.
2. `src/main/resources/config/spring/spring-mvc.xml` 파일에서 본인의 Oracle DB 접속 환경(호스트, 포트, 계정 정보)과 일치하는지 확인합니다.
3. Apache Tomcat 9 서버를 연동하여 프로젝트를 실행합니다.
