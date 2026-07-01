<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>관리자 대시보드 - MovieReview</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/style.css">
</head>
<body>

<header class="navbar">
	<a href="${pageContext.request.contextPath}/movie" class="logo">Movie<span>Review</span></a>
	<nav>
		<a href="${pageContext.request.contextPath}/movie">홈</a>
		<span class="user-info"><span class="nickname">관리자</span></span>
		<a href="${pageContext.request.contextPath}/user/logout" class="btn btn-outline btn-sm">로그아웃</a>
	</nav>
</header>

<div class="container">
	<h1 style="margin-bottom:2rem;">관리자 대시보드</h1>

	<div class="admin-stats">
		<div class="admin-stat-card">
			<div class="stat-number">${userCount}</div>
			<div class="stat-label">전체 회원</div>
		</div>
		<div class="admin-stat-card">
			<div class="stat-number">${movieCount}</div>
			<div class="stat-label">전체 영화</div>
		</div>
		<div class="admin-stat-card">
			<div class="stat-number">${reviewCount}</div>
			<div class="stat-label">전체 리뷰</div>
		</div>
		<div class="admin-stat-card accent">
			<div class="stat-number">${pendingReports}</div>
			<div class="stat-label">대기 중 신고</div>
		</div>
	</div>

	<div class="admin-nav">
		<a href="${pageContext.request.contextPath}/admin/users" class="admin-nav-card">
			<div class="admin-nav-icon">👥</div>
			<div class="admin-nav-title">회원 관리</div>
			<div class="admin-nav-desc">회원 목록 조회 및 삭제</div>
		</a>
		<a href="${pageContext.request.contextPath}/admin/movies" class="admin-nav-card">
			<div class="admin-nav-icon">🎬</div>
			<div class="admin-nav-title">영화 관리</div>
			<div class="admin-nav-desc">영화 추가, 수정, 삭제</div>
		</a>
		<a href="${pageContext.request.contextPath}/admin/reviews" class="admin-nav-card">
			<div class="admin-nav-icon">📝</div>
			<div class="admin-nav-title">리뷰 관리</div>
			<div class="admin-nav-desc">전체 리뷰 조회 및 삭제</div>
		</a>
		<a href="${pageContext.request.contextPath}/admin/reports" class="admin-nav-card">
			<div class="admin-nav-icon">🚨</div>
			<div class="admin-nav-title">신고 관리</div>
			<div class="admin-nav-desc">신고 접수 처리</div>
		</a>
	</div>
</div>

<jsp:include page="/WEB-INF/jsp/common/footer.jsp" />
</body>
</html>
