<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>MovieReview</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/style.css">
<script type="text/javascript" src="${pageContext.request.contextPath}/resources/js/common.js"></script>
</head>
<body>

<header class="navbar">
	<a href="${pageContext.request.contextPath}/movie" class="logo">Movie<span>Review</span></a>
	<nav>
		<form class="nav-search" action="${pageContext.request.contextPath}/movie" method="get" autocomplete="off">
			<input type="text" name="search" id="searchInput" placeholder="제목 검색..." value="${search}">
			<input type="text" name="actor" placeholder="배우 검색..." value="${actor}" style="display:none;" id="actorInput">
			<button type="submit">🔍</button>
			<div class="autocomplete-list" id="searchAutocomplete"></div>
		</form>
		<a href="${pageContext.request.contextPath}/movie">홈</a>
		<a href="${pageContext.request.contextPath}/recommend">영화 추천</a>
		<c:choose>
			<c:when test="${sessionScope.loginUser != null}">
				<div class="notif-wrap">
					<button class="notif-bell" onclick="toggleNotifDropdown()">
						🔔 <span id="notif-badge" class="notif-badge" style="display:none;">0</span>
					</button>
					<div id="notif-dropdown" class="notif-dropdown"></div>
				</div>
				<span class="user-info"><span class="nickname">${sessionScope.loginUser.nickname}</span></span>
				<c:if test="${sessionScope.loginUser.admin}">
					<a href="${pageContext.request.contextPath}/admin" class="btn btn-outline btn-sm">관리자</a>
				</c:if>
				<a href="${pageContext.request.contextPath}/user/mypage" class="btn btn-outline btn-sm">마이페이지</a>
				<a href="${pageContext.request.contextPath}/user/logout" class="btn btn-outline btn-sm">로그아웃</a>
			</c:when>
			<c:otherwise>
				<a href="${pageContext.request.contextPath}/user/login" class="btn btn-primary btn-sm">로그인</a>
				<a href="${pageContext.request.contextPath}/user/register" class="btn btn-outline btn-sm">회원가입</a>
			</c:otherwise>
		</c:choose>
	</nav>
</header>

<div class="page-wrap">

<%-- ===== 신작 히어로 슬라이드쇼 ===== --%>
<c:if test="${not empty newMovies}">
<div class="hero-slider">
	<c:forEach items="${newMovies}" var="m" varStatus="s">
		<div class="slide ${s.first ? 'active' : ''}">
			<div class="slide-poster-wrap">
				<a href="${pageContext.request.contextPath}/movie/${m.no}">
					<img src="${m.posterUrl}" alt="${m.title}" class="slide-poster-img" />
				</a>
			</div>
			<div class="slide-content">
				<div class="slide-badge">NEW ${m.releaseYear}</div>
				<h2><c:out value="${not empty m.koreanTitle ? m.koreanTitle : m.title}" /></h2>
				<c:if test="${not empty m.koreanTitle and m.koreanTitle != m.title}"><div class="slide-title-en"><c:out value="${m.title}" /></div></c:if>
				<div class="slide-meta">
					<span>★ ${m.avgRating}</span>
					<span class="dot">·</span>
					<span><c:out value="${m.genre}" /></span>
				</div>
				<a href="${pageContext.request.contextPath}/movie/${m.no}" class="btn btn-primary">자세히 보기</a>
			</div>
		</div>
	</c:forEach>
	<button class="slide-btn prev" onclick="moveSlide(-1)">&#8249;</button>
	<button class="slide-btn next" onclick="moveSlide(1)">&#8250;</button>
	<div class="slide-dots">
		<c:forEach items="${newMovies}" var="m" varStatus="s">
			<span class="dot-btn ${s.first ? 'active' : ''}" onclick="goSlide(${s.index})"></span>
		</c:forEach>
	</div>
</div>
</c:if>

<div class="container">

	<%-- 장르 필터 바 --%>
	<div class="genre-bar">
		<a href="${pageContext.request.contextPath}/movie" class="${empty genre and empty search and empty actor ? 'active' : ''}">전체</a>
		<a href="${pageContext.request.contextPath}/movie?genre=드라마" class="${genre == '드라마' ? 'active' : ''}">드라마</a>
		<a href="${pageContext.request.contextPath}/movie?genre=액션" class="${genre == '액션' ? 'active' : ''}">액션</a>
		<a href="${pageContext.request.contextPath}/movie?genre=코미디" class="${genre == '코미디' ? 'active' : ''}">코미디</a>
		<a href="${pageContext.request.contextPath}/movie?genre=SF" class="${genre == 'SF' ? 'active' : ''}">SF</a>
		<a href="${pageContext.request.contextPath}/movie?genre=범죄" class="${genre == '범죄' ? 'active' : ''}">범죄</a>
		<a href="${pageContext.request.contextPath}/movie?genre=스릴러" class="${genre == '스릴러' ? 'active' : ''}">스릴러</a>
		<a href="${pageContext.request.contextPath}/movie?genre=로맨스" class="${genre == '로맨스' ? 'active' : ''}">로맨스</a>
		<a href="${pageContext.request.contextPath}/movie?genre=애니메이션" class="${genre == '애니메이션' ? 'active' : ''}">애니메이션</a>
		<a href="${pageContext.request.contextPath}/movie?genre=판타지" class="${genre == '판타지' ? 'active' : ''}">판타지</a>
		<a href="${pageContext.request.contextPath}/movie?genre=공포" class="${genre == '공포' ? 'active' : ''}">공포</a>
		<a href="${pageContext.request.contextPath}/movie?genre=전쟁" class="${genre == '전쟁' ? 'active' : ''}">전쟁</a>
	</div>

	<%-- ===== 메인 페이지 테마 섹션들 ===== --%>
	<c:if test="${not empty topRated}">
	<div class="section">
		<div class="section-header">
			<h2>⭐ 평점 TOP 10</h2>
			<a href="${pageContext.request.contextPath}/movie?view=top" class="see-all">전체보기 →</a>
		</div>
		<div class="movie-row">
			<c:forEach items="${topRated}" var="m">
				<a href="${pageContext.request.contextPath}/movie/${m.no}" class="movie-card-sm">
					<div class="poster-sm">
						<c:choose>
							<c:when test="${not empty m.posterUrl}"><img src="${m.posterUrl}" alt="${m.title}" /></c:when>
							<c:otherwise>🎬</c:otherwise>
						</c:choose>
					</div>
					<div class="info-sm">
						<div class="title-sm"><c:out value="${not empty m.koreanTitle ? m.koreanTitle : m.title}" /></div>
						<c:if test="${not empty m.koreanTitle and m.koreanTitle != m.title}"><div class="title-sm-en">(<c:out value="${m.title}" />)</div></c:if>
						<div class="rating-sm">★ ${m.avgRating}</div>
					</div>
				</a>
			</c:forEach>
		</div>
	</div>
	</c:if>

	<c:if test="${not empty mostReviewed}">
	<div class="section">
		<div class="section-header">
			<h2>💬 많이 리뷰된 영화</h2>
			<a href="${pageContext.request.contextPath}/movie?view=reviewed" class="see-all">전체보기 →</a>
		</div>
		<div class="movie-row">
			<c:forEach items="${mostReviewed}" var="m">
				<a href="${pageContext.request.contextPath}/movie/${m.no}" class="movie-card-sm">
					<div class="poster-sm">
						<c:choose>
							<c:when test="${not empty m.posterUrl}"><img src="${m.posterUrl}" alt="${m.title}" /></c:when>
							<c:otherwise>🎬</c:otherwise>
						</c:choose>
					</div>
					<div class="info-sm">
						<div class="title-sm"><c:out value="${not empty m.koreanTitle ? m.koreanTitle : m.title}" /></div>
						<c:if test="${not empty m.koreanTitle and m.koreanTitle != m.title}"><div class="title-sm-en">(<c:out value="${m.title}" />)</div></c:if>
						<div class="rating-sm">${m.reviewCount}개 리뷰</div>
					</div>
				</a>
			</c:forEach>
		</div>
	</div>
	</c:if>

	<c:if test="${not empty koreanMovies}">
	<div class="section">
		<div class="section-header">
			<h2>🇰🇷 한국 드라마 명작</h2>
			<a href="${pageContext.request.contextPath}/movie?genre=드라마&country=KR" class="see-all">더보기 →</a>
		</div>
		<div class="movie-row">
			<c:forEach items="${koreanMovies}" var="m">
				<a href="${pageContext.request.contextPath}/movie/${m.no}" class="movie-card-sm">
					<div class="poster-sm">
						<c:choose>
							<c:when test="${not empty m.posterUrl}"><img src="${m.posterUrl}" alt="${m.title}" /></c:when>
							<c:otherwise>🎬</c:otherwise>
						</c:choose>
					</div>
					<div class="info-sm">
						<div class="title-sm"><c:out value="${not empty m.koreanTitle ? m.koreanTitle : m.title}" /></div>
						<c:if test="${not empty m.koreanTitle and m.koreanTitle != m.title}"><div class="title-sm-en">(<c:out value="${m.title}" />)</div></c:if>
						<div class="rating-sm">★ ${m.avgRating}</div>
					</div>
				</a>
			</c:forEach>
		</div>
	</div>
	</c:if>

	<c:if test="${not empty actionMovies}">
	<div class="section">
		<div class="section-header">
			<h2>💥 액션 Pick</h2>
			<a href="${pageContext.request.contextPath}/movie?genre=액션" class="see-all">더보기 →</a>
		</div>
		<div class="movie-row">
			<c:forEach items="${actionMovies}" var="m">
				<a href="${pageContext.request.contextPath}/movie/${m.no}" class="movie-card-sm">
					<div class="poster-sm">
						<c:choose>
							<c:when test="${not empty m.posterUrl}"><img src="${m.posterUrl}" alt="${m.title}" /></c:when>
							<c:otherwise>🎬</c:otherwise>
						</c:choose>
					</div>
					<div class="info-sm">
						<div class="title-sm"><c:out value="${not empty m.koreanTitle ? m.koreanTitle : m.title}" /></div>
						<c:if test="${not empty m.koreanTitle and m.koreanTitle != m.title}"><div class="title-sm-en">(<c:out value="${m.title}" />)</div></c:if>
						<div class="rating-sm">★ ${m.avgRating}</div>
					</div>
				</a>
			</c:forEach>
		</div>
	</div>
	</c:if>

	<c:if test="${not empty animeMovies}">
	<div class="section">
		<div class="section-header">
			<h2>🎌 애니메이션 명작</h2>
			<a href="${pageContext.request.contextPath}/movie?genre=애니메이션" class="see-all">더보기 →</a>
		</div>
		<div class="movie-row">
			<c:forEach items="${animeMovies}" var="m">
				<a href="${pageContext.request.contextPath}/movie/${m.no}" class="movie-card-sm">
					<div class="poster-sm">
						<c:choose>
							<c:when test="${not empty m.posterUrl}"><img src="${m.posterUrl}" alt="${m.title}" /></c:when>
							<c:otherwise>🎬</c:otherwise>
						</c:choose>
					</div>
					<div class="info-sm">
						<div class="title-sm"><c:out value="${not empty m.koreanTitle ? m.koreanTitle : m.title}" /></div>
						<c:if test="${not empty m.koreanTitle and m.koreanTitle != m.title}"><div class="title-sm-en">(<c:out value="${m.title}" />)</div></c:if>
						<div class="rating-sm">★ ${m.avgRating}</div>
					</div>
				</a>
			</c:forEach>
		</div>
	</div>
	</c:if>

	<c:if test="${not empty thrillerMovies}">
	<div class="section">
		<div class="section-header">
			<h2>🔪 범죄·스릴러</h2>
			<a href="${pageContext.request.contextPath}/movie?genre=스릴러" class="see-all">더보기 →</a>
		</div>
		<div class="movie-row">
			<c:forEach items="${thrillerMovies}" var="m">
				<a href="${pageContext.request.contextPath}/movie/${m.no}" class="movie-card-sm">
					<div class="poster-sm">
						<c:choose>
							<c:when test="${not empty m.posterUrl}"><img src="${m.posterUrl}" alt="${m.title}" /></c:when>
							<c:otherwise>🎬</c:otherwise>
						</c:choose>
					</div>
					<div class="info-sm">
						<div class="title-sm"><c:out value="${not empty m.koreanTitle ? m.koreanTitle : m.title}" /></div>
						<c:if test="${not empty m.koreanTitle and m.koreanTitle != m.title}"><div class="title-sm-en">(<c:out value="${m.title}" />)</div></c:if>
						<div class="rating-sm">★ ${m.avgRating}</div>
					</div>
				</a>
			</c:forEach>
		</div>
	</div>
	</c:if>

	<%-- ===== 검색/필터 결과 또는 전체 영화 그리드 ===== --%>
	<div class="section">
		<div class="section-header">
			<h2><c:out value="${pageTitle}" />
				<span class="count-badge">
					<c:choose>
						<c:when test="${not empty totalMovieCount}">${totalMovieCount}</c:when>
						<c:otherwise>${movieList.size()}</c:otherwise>
					</c:choose>
				</span>
			</h2>
			<c:if test="${empty genre and empty search and empty actor}">
				<div class="sort-bar">
					<a href="?sort=rating&page=0" class="${sort == 'rating' ? 'active' : ''}">평점순</a>
					<a href="?sort=reviews&page=0" class="${sort == 'reviews' ? 'active' : ''}">리뷰순</a>
					<a href="?sort=year&page=0" class="${sort == 'year' ? 'active' : ''}">최신순</a>
				</div>
			</c:if>
		</div>
		<div class="movie-grid">
			<c:forEach items="${movieList}" var="movie">
				<a href="${pageContext.request.contextPath}/movie/${movie.no}" class="movie-card">
					<c:choose>
						<c:when test="${not empty movie.posterUrl}">
							<div class="poster"><img src="${movie.posterUrl}" alt="${movie.title}" /></div>
						</c:when>
						<c:otherwise>
							<div class="poster">🎬</div>
						</c:otherwise>
					</c:choose>
					<div class="info">
						<div class="title"><c:out value="${not empty movie.koreanTitle ? movie.koreanTitle : movie.title}" /></div>
						<c:if test="${not empty movie.koreanTitle and movie.koreanTitle != movie.title}">
							<div class="title-sub" style="font-size:0.78em;color:#8892b0;margin-top:2px;">(<c:out value="${movie.title}" />)</div>
						</c:if>
						<div class="meta">
							<span>${movie.releaseYear}</span>
							<span class="rating">★ ${movie.avgRating}</span>
						</div>
						<c:if test="${not empty movie.genre}">
							<div class="genre-tags">
								<c:forTokens items="${movie.genre}" delims="," var="g">
									<span class="genre-chip" onclick="event.stopPropagation(); event.preventDefault(); location.href='${pageContext.request.contextPath}/movie?genre=${fn:trim(g)}';"><c:out value="${not empty genreKo[fn:trim(g)] ? genreKo[fn:trim(g)] : fn:trim(g)}" /></span>
								</c:forTokens>
							</div>
						</c:if>
					</div>
				</a>
			</c:forEach>
		</div>
		<c:if test="${empty movieList}">
			<div class="alert alert-info" style="text-align:center; margin-top:2rem;">검색 결과가 없습니다.</div>
		</c:if>

		<c:if test="${empty genre and empty search and empty actor}">
			<div class="pagination-bar">
				<c:if test="${currentPage > 0}">
					<a href="?sort=${sort}&page=${currentPage - 1}" class="page-btn">← 이전</a>
				</c:if>
				<span class="page-info">페이지 ${currentPage + 1}</span>
				<c:if test="${hasMore}">
					<a href="?sort=${sort}&page=${currentPage + 1}" class="page-btn">다음 →</a>
				</c:if>
			</div>
		</c:if>
	</div>
</div><%-- .container --%>
</div><%-- .page-wrap --%>

<script type="text/javascript">
	// 슬라이드쇼
	let currentSlide = 0;
	const slides = document.querySelectorAll('.slide');
	const dots = document.querySelectorAll('.dot-btn');
	let timer;

	function goSlide(n) {
		slides[currentSlide].classList.remove('active');
		dots[currentSlide].classList.remove('active');
		currentSlide = (n + slides.length) % slides.length;
		slides[currentSlide].classList.add('active');
		dots[currentSlide].classList.add('active');
	}
	function moveSlide(dir) {
		clearInterval(timer);
		goSlide(currentSlide + dir);
		startTimer();
	}
	function startTimer() {
		if (slides.length > 0) {
			timer = setInterval(function() { goSlide(currentSlide + 1); }, 5000);
		}
	}
	startTimer();

	initAutocomplete('searchInput', 'searchAutocomplete', '${pageContext.request.contextPath}');

	// 알림
	function loadNotificationCount() {
		fetch('${pageContext.request.contextPath}/user/notifications/count')
		.then(function(r) { return r.json(); })
		.then(function(result) {
			const badge = document.getElementById('notif-badge');
			if (badge) {
				if (result.count > 0) {
					badge.textContent = result.count;
					badge.style.display = 'inline-block';
				} else {
					badge.style.display = 'none';
				}
			}
		}).catch(function(){});
	}
	function toggleNotifDropdown() {
		const dd = document.getElementById('notif-dropdown');
		if (dd.classList.contains('show')) { dd.classList.remove('show'); return; }
		fetch('${pageContext.request.contextPath}/user/notifications')
		.then(function(r) { return r.json(); })
		.then(function(list) {
			const dd = document.getElementById('notif-dropdown');
			dd.innerHTML = '';
			if (list.length === 0) {
				dd.innerHTML = '<div class="notif-empty">알림이 없습니다</div>';
			} else {
				list.forEach(function(n) {
					const item = document.createElement('div');
					item.className = 'notif-item' + (n.isRead === 'N' ? ' unread' : '');
					item.innerHTML = '<div class="notif-msg">' + n.message + '</div><div class="notif-date">' + n.regDate + '</div>';
					item.onclick = function() {
						fetch('${pageContext.request.contextPath}/user/notifications/' + n.no + '/read', { method: 'POST' });
						item.classList.remove('unread');
					};
					dd.appendChild(item);
				});
				const markAll = document.createElement('div');
				markAll.className = 'notif-mark-all';
				markAll.textContent = '모두 읽음';
				markAll.onclick = function() {
					fetch('${pageContext.request.contextPath}/user/notifications/readAll', { method: 'POST' })
					.then(function() { loadNotificationCount(); dd.querySelectorAll('.unread').forEach(function(el) { el.classList.remove('unread'); }); });
				};
				dd.appendChild(markAll);
			}
			dd.classList.add('show');
		});
	}

	<c:if test="${sessionScope.loginUser != null}">
	setInterval(loadNotificationCount, 30000);
	loadNotificationCount();
	</c:if>
</script>

<jsp:include page="/WEB-INF/jsp/common/footer.jsp" />

</body>
</html>
