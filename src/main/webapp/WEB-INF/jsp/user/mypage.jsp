<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>마이페이지 - MovieReview</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/style.css">
</head>
<body>

	<header class="navbar">
		<a href="${pageContext.request.contextPath}/movie" class="logo">Movie<span>Review</span></a>
		<nav>
			<a href="${pageContext.request.contextPath}/movie">홈</a>
			<span class="user-info"><span class="nickname">${sessionScope.loginUser.nickname}</span></span>
			<a href="${pageContext.request.contextPath}/user/logout" class="btn btn-outline btn-sm">로그아웃</a>
		</nav>
	</header>

	<div class="container">
		<div class="mypage-header">
			<div class="avatar-big">👤</div>
			<div>
				<h1>${sessionScope.loginUser.nickname}</h1>
				<p style="color:var(--text-muted);">${sessionScope.loginUser.username}</p>
				<div class="mypage-stats">
					<span>리뷰 <strong>${fn:length(myReviews)}개</strong></span>
					<span>즐겨찾기 <strong>${fn:length(myFavorites)}개</strong></span>
				</div>
				<a href="${pageContext.request.contextPath}/user/profile" class="btn btn-outline btn-sm" style="margin-top:0.8rem;">프로필 설정</a>
			</div>
		</div>

		<%-- 즐겨찾기 영화 --%>
		<c:if test="${not empty myFavorites}">
		<div class="section">
			<div class="section-header"><h2>즐겨찾기 영화</h2></div>
			<div class="movie-row">
				<c:forEach items="${myFavorites}" var="movie">
					<a href="${pageContext.request.contextPath}/movie/${movie.no}" class="movie-card-sm">
						<div class="poster-sm">
							<c:choose>
								<c:when test="${not empty movie.posterUrl}"><img src="${movie.posterUrl}" alt="${movie.title}" /></c:when>
								<c:otherwise>🎬</c:otherwise>
							</c:choose>
						</div>
						<div class="info-sm">
							<div class="title-sm"><c:out value="${not empty movie.koreanTitle ? movie.koreanTitle : movie.title}" /></div>
							<c:if test="${not empty movie.koreanTitle and movie.koreanTitle != movie.title}"><div class="title-sm-en">(<c:out value="${movie.title}" />)</div></c:if>
							<div class="rating-sm">★ ${movie.avgRating}</div>
						</div>
					</a>
				</c:forEach>
			</div>
		</div>
		</c:if>

		<%-- 내 리뷰 목록 --%>
		<div class="section">
			<div class="section-header"><h2>내가 쓴 리뷰 <span class="count-badge">${fn:length(myReviews)}</span></h2></div>
			<c:forEach items="${myReviews}" var="review">
				<div class="review-card">
					<div class="review-header">
						<div class="review-left">
							<span class="review-score">★ ${review.rating}</span>
							<a href="${pageContext.request.contextPath}/movie/${review.movieNo}" class="reviewer">
								<c:out value="${review.movieTitle}" />
							</a>
							<span class="review-date">${review.regDate}</span>
						</div>
					</div>
					<div class="review-text"><c:out value="${review.content}" /></div>
				</div>
			</c:forEach>
			<c:if test="${empty myReviews}">
				<div class="alert alert-info">아직 작성한 리뷰가 없습니다.</div>
			</c:if>
		</div>
	</div>

<jsp:include page="/WEB-INF/jsp/common/footer.jsp" />
</body>
</html>
