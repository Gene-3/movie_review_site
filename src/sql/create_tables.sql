-- 영화 리뷰 사이트 테이블 생성 스크립트

-- 시퀀스 생성
CREATE SEQUENCE seq_t_movie_no START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE seq_t_review_no START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE seq_t_user_no START WITH 1 INCREMENT BY 1;

-- 회원 테이블
CREATE TABLE t_user (
    no          NUMBER PRIMARY KEY,
    username    VARCHAR2(50) UNIQUE NOT NULL,
    nickname    VARCHAR2(50) NOT NULL,
    face_registered CHAR(1) DEFAULT 'N',
    face_encoding   CLOB,
    reg_date    DATE DEFAULT SYSDATE
);

-- 영화 테이블
CREATE TABLE t_movie (
    no              NUMBER PRIMARY KEY,
    title           VARCHAR2(200) NOT NULL,
    original_title  VARCHAR2(200),
    korean_title    VARCHAR2(200),
    release_year    NUMBER(4),
    avg_rating      NUMBER(3,1) DEFAULT 0,
    review_count    NUMBER DEFAULT 0
);

-- 리뷰 테이블
CREATE TABLE t_review (
    no          NUMBER PRIMARY KEY,
    movie_no    NUMBER NOT NULL,
    user_no     NUMBER,
    rating      NUMBER(3,1) NOT NULL,
    content     CLOB,
    reg_date    DATE DEFAULT SYSDATE,
    CONSTRAINT fk_review_movie FOREIGN KEY (movie_no) REFERENCES t_movie(no),
    CONSTRAINT fk_review_user FOREIGN KEY (user_no) REFERENCES t_user(no)
);


-- 샘플 영화 데이터
INSERT INTO t_movie(no, title, original_title, korean_title, release_year, avg_rating, review_count)
  VALUES(seq_t_movie_no.nextval, 'The Apartment', 'The Apartment', 'The Apartment', 1960, 9.6, 3);
INSERT INTO t_movie(no, title, original_title, korean_title, release_year, avg_rating, review_count)
  VALUES(seq_t_movie_no.nextval, 'Interstellar', 'Interstellar', '인터스텔라', 2014, 9.5, 3);
INSERT INTO t_movie(no, title, original_title, korean_title, release_year, avg_rating, review_count)
  VALUES(seq_t_movie_no.nextval, 'Parasite', 'Parasite', '기생충', 2019, 9.2, 3);
INSERT INTO t_movie(no, title, original_title, korean_title, release_year, avg_rating, review_count)
  VALUES(seq_t_movie_no.nextval, 'The Shawshank Redemption', 'The Shawshank Redemption', '쇼생크 탈출', 1994, 9.8, 3);
INSERT INTO t_movie(no, title, original_title, korean_title, release_year, avg_rating, review_count)
  VALUES(seq_t_movie_no.nextval, 'Spirited Away', '千と千尋の神隠し', '센과 치히로의 행방불명', 2001, 9.4, 3);
INSERT INTO t_movie(no, title, original_title, korean_title, release_year, avg_rating, review_count)
  VALUES(seq_t_movie_no.nextval, 'The Dark Knight', 'The Dark Knight', '다크 나이트', 2008, 9.3, 3);
INSERT INTO t_movie(no, title, original_title, korean_title, release_year, avg_rating, review_count)
  VALUES(seq_t_movie_no.nextval, 'Oldboy', 'Oldboy', '올드보이', 2003, 9.1, 3);
INSERT INTO t_movie(no, title, original_title, korean_title, release_year, avg_rating, review_count)
  VALUES(seq_t_movie_no.nextval, 'Inception', 'Inception', '인셉션', 2010, 9.0, 3);
INSERT INTO t_movie(no, title, original_title, korean_title, release_year, avg_rating, review_count)
  VALUES(seq_t_movie_no.nextval, 'Whiplash', 'Whiplash', '위플래쉬', 2014, 9.2, 3);
INSERT INTO t_movie(no, title, original_title, korean_title, release_year, avg_rating, review_count)
  VALUES(seq_t_movie_no.nextval, 'The Godfather', 'The Godfather', '대부', 1972, 9.7, 3);

-- 샘플 리뷰 데이터
INSERT INTO t_review(no, movie_no, rating, content) VALUES(seq_t_review_no.nextval, 1, 10, 'that''s the way it crumbles, cookie-wise. 완벽한 영화.');
INSERT INTO t_review(no, movie_no, rating, content) VALUES(seq_t_review_no.nextval, 1, 9, 'Billy Wilder의 최고 걸작. 유머와 비극의 완벽한 조화.');
INSERT INTO t_review(no, movie_no, rating, content) VALUES(seq_t_review_no.nextval, 1, 10, '시대를 초월한 명작. 지금 봐도 감동적이다.');
INSERT INTO t_review(no, movie_no, rating, content) VALUES(seq_t_review_no.nextval, 2, 10, '한스 짐머의 음악과 놀란의 연출이 만든 우주적 감동. 인생 영화.');
INSERT INTO t_review(no, movie_no, rating, content) VALUES(seq_t_review_no.nextval, 2, 9, '과학과 감성의 완벽한 조화. IMAX로 봐야 제맛.');
INSERT INTO t_review(no, movie_no, rating, content) VALUES(seq_t_review_no.nextval, 2, 10, '아버지와 딸의 이야기에 눈물이 멈추지 않았다.');
INSERT INTO t_review(no, movie_no, rating, content) VALUES(seq_t_review_no.nextval, 3, 9, '봉준호 감독의 천재성이 빛나는 작품. 계단의 메타포가 인상적.');
INSERT INTO t_review(no, movie_no, rating, content) VALUES(seq_t_review_no.nextval, 3, 10, '한국 영화의 자부심. 오스카 4관왕의 위엄.');
INSERT INTO t_review(no, movie_no, rating, content) VALUES(seq_t_review_no.nextval, 3, 9, '빈부격차를 이렇게 재미있게 풀어낸 영화가 또 있을까.');
INSERT INTO t_review(no, movie_no, rating, content) VALUES(seq_t_review_no.nextval, 4, 10, '희망은 좋은 것이다. 어쩌면 최고의 것일지도. 좋은 것은 사라지지 않는다.');
INSERT INTO t_review(no, movie_no, rating, content) VALUES(seq_t_review_no.nextval, 4, 10, '모건 프리먼의 내레이션만으로도 별 10개. 완벽한 영화.');
INSERT INTO t_review(no, movie_no, rating, content) VALUES(seq_t_review_no.nextval, 4, 9, '자유와 희망에 대한 가장 아름다운 영화.');
INSERT INTO t_review(no, movie_no, rating, content) VALUES(seq_t_review_no.nextval, 5, 10, '미야자키 하야오의 상상력은 정말 경이롭다.');
INSERT INTO t_review(no, movie_no, rating, content) VALUES(seq_t_review_no.nextval, 5, 9, '어린 시절에 봤을 때와 어른이 되어 봤을 때 느낌이 완전히 다르다.');
INSERT INTO t_review(no, movie_no, rating, content) VALUES(seq_t_review_no.nextval, 5, 9, '지브리 최고의 애니메이션. 가오나시가 인상적.');
INSERT INTO t_review(no, movie_no, rating, content) VALUES(seq_t_review_no.nextval, 6, 10, '히스 레저의 조커는 영화사에 길이 남을 연기.');
INSERT INTO t_review(no, movie_no, rating, content) VALUES(seq_t_review_no.nextval, 6, 9, '히어로 영화의 패러다임을 바꿔놓은 작품.');
INSERT INTO t_review(no, movie_no, rating, content) VALUES(seq_t_review_no.nextval, 6, 9, 'Why so serious? 이 대사 하나로 영화사의 한 페이지.');
INSERT INTO t_review(no, movie_no, rating, content) VALUES(seq_t_review_no.nextval, 7, 9, '15년을 감금당한 남자의 복수극. 반전이 충격적.');
INSERT INTO t_review(no, movie_no, rating, content) VALUES(seq_t_review_no.nextval, 7, 10, '박찬욱 감독의 연출력이 폭발한 작품.');
INSERT INTO t_review(no, movie_no, rating, content) VALUES(seq_t_review_no.nextval, 7, 8, '복도 액션씬은 영화사에 길이 남을 명장면.');
INSERT INTO t_review(no, movie_no, rating, content) VALUES(seq_t_review_no.nextval, 8, 9, '꿈 속의 꿈. 크리스토퍼 놀란의 상상력에 감탄.');
INSERT INTO t_review(no, movie_no, rating, content) VALUES(seq_t_review_no.nextval, 8, 9, '마지막 팽이 장면에서 아직도 논쟁 중.');
INSERT INTO t_review(no, movie_no, rating, content) VALUES(seq_t_review_no.nextval, 8, 9, '볼 때마다 새로운 디테일이 보인다.');
INSERT INTO t_review(no, movie_no, rating, content) VALUES(seq_t_review_no.nextval, 9, 10, 'JK 시몬스의 연기가 공포스럽다. Not quite my tempo.');
INSERT INTO t_review(no, movie_no, rating, content) VALUES(seq_t_review_no.nextval, 9, 9, '음악 영화인데 스릴러보다 더 긴장감 넘친다.');
INSERT INTO t_review(no, movie_no, rating, content) VALUES(seq_t_review_no.nextval, 9, 9, '마지막 드럼 솔로 장면은 영화 역사상 최고의 클라이맥스.');
INSERT INTO t_review(no, movie_no, rating, content) VALUES(seq_t_review_no.nextval, 10, 10, '거부할 수 없는 제안. 영화의 교과서 같은 작품.');
INSERT INTO t_review(no, movie_no, rating, content) VALUES(seq_t_review_no.nextval, 10, 10, '말론 브란도의 존재감은 압도적이다.');
INSERT INTO t_review(no, movie_no, rating, content) VALUES(seq_t_review_no.nextval, 10, 9, '패밀리, 권력, 충성의 이야기. 시대를 초월한 명작.');

COMMIT;
