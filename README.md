# 영화 리뷰 및 얼굴 인식 로그인 사이트

스프링 MVC 기반의 영화 리뷰 커뮤니티와 Python FastAPI + MediaPipe를 연동한 얼굴인식 로그인 프로젝트입니다.

## 주요 기능
- **회원 관리**: 일반 회원가입, ID/비밀번호 로그인, 마이페이지(닉네임 및 비밀번호 변경)
- **얼굴인식 로그인 및 Liveness 검증**: 
  - 사진이나 화면 캡처 등을 이용한 부정 로그인을 방지하기 위해 정면 얼굴 등록 및 좌우 고개 회전 체크(Liveness) 단계를 거쳐 로그인 처리
- **영화 및 리뷰 서비스**: 영화 목록 및 상세 정보 조회, 별점/한줄평 작성, 악성 리뷰 신고 및 공감(추천) 기능
- **알림 기능**: 작성한 리뷰의 신고 처리 여부 등을 수신할 수 있는 실시간 사용자 알림
- **관리자 기능**: 전체 회원 정보 조회 및 제재, 영화 정보 수정, 신고된 리뷰 승인/반려 관리 및 대시보드 통계 제공

## 파일 구조
```text
movie-review-site/
├── src/
│   ├── main/
│   │   ├── java/kr/ac/kopo/                 # 백엔드 자바 소스 코드
│   │   │   ├── admin/controller/AdminController.java  # 관리자 기능 컨트롤러
│   │   │   ├── movie/                       # 영화 목록/상세 (MovieController, Service, DAO, VO)
│   │   │   ├── review/                      # 리뷰 등록/신고 (ReviewController, Service, DAO, VO)
│   │   │   ├── user/                        # 회원가입/로그인 (UserController, UserService, DAO, VO)
│   │   │   ├── notification/                # 알림 처리 (NotificationService, DAO, VO)
│   │   │   ├── report/                      # 신고 관리 (ReportService, DAO, VO)
│   │   │   ├── favorite/                    # 즐겨찾기 (FavoriteService, DAO, VO)
│   │   │   └── cast/                        # 영화 배우/감독 출연진 정보
│   │   ├── resources/config/                # 환경 설정 및 MyBatis 매퍼
│   │   │   ├── spring/spring-mvc.xml        # DB 접속 정보(BasicDataSource) 및 MVC 설정
│   │   │   ├── mybatis/sqlMapConfig.xml     # MyBatis 설정
│   │   │   └── sqlMap/oracle/               # SQL 매핑 XML 파일
│   │   │       ├── userMapper.xml           # 사용자 관련 SQL (로그인, 회원 등록 등)
│   │   │       ├── movieMapper.xml          # 영화 관련 SQL
│   │   │       ├── reviewMapper.xml         # 리뷰/댓글 관련 SQL
│   │   │       └── ...
│   │   └── webapp/                          # 웹 리소스 및 JSP 화면
│   │       ├── WEB-INF/jsp/                 # JSP 화면 파일
│   │       │   ├── admin/                   # 관리자용 JSP (dashboard.jsp, reports.jsp 등)
│   │       │   ├── movie/                   # 영화 목록 및 상세 JSP (list.jsp, detail.jsp)
│   │       │   ├── user/                    # 회원 정보 JSP (login.jsp, register.jsp, profile.jsp)
│   │       │   └── recommend/               # 맞춤 추천 영화 목록 JSP (index.jsp)
│   │       └── resources/                   # CSS 및 공통 Javascript (style.css, common.js)
│   └── sql/
│       └── create_tables.sql                # 테이블 생성 및 초기 데이터 삽입 SQL 스크립트
├── face-api/                                # 파이썬 얼굴인식 서버
│   ├── main.py                              # FastAPI 서버 실행 코드 (인식, 검증, Liveness API)
│   ├── models/                              # 얼굴 랜드마크 및 감지 사전 학습 모델 (.onnx, .tflite, .task)
│   └── pyproject.toml                       # 파이썬 가상환경 의존성 설정 파일
└── pom.xml                                  # Maven 라이브러리 의존성 파일
```

## 기술 스택
- **Web Backend**: Java 8, Spring Web MVC, MyBatis, Oracle DB, Apache Tomcat 9
- **Face API Backend**: Python 3.10+, FastAPI, OpenCV, Mediapipe
- **Frontend**: JSP, HTML5, CSS3, JavaScript

## 실행 방법
1. **데이터베이스 설정**:
   - Oracle DB에 접속하여 `src/sql/create_tables.sql`에 작성된 테이블 생성 및 초기 영화 데이터를 삽입합니다.
   - `spring-mvc.xml` 내의 `dataSource` 빈 설정을 본인의 로컬 DB 포트 및 계정 정보와 맞춥니다.
2. **FastAPI 서버 구동**:
   - `face-api` 디렉토리로 이동하여 의존성 패키지를 설치합니다 (`pip install -r requirements.txt` 또는 `uv sync` 실행)
   - `python main.py` 명령어로 서버를 구동합니다. (기본 포트: 8000)
3. **웹 프로젝트 실행**:
   - 이클립스 등의 IDE로 프로젝트를 불러온 후 Tomcat 9 서버에 배포하여 실행합니다.
