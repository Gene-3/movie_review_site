<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>신고 관리 - MovieReview</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/style.css">
</head>
<body>

<header class="navbar">
	<a href="${pageContext.request.contextPath}/movie" class="logo">Movie<span>Review</span></a>
	<nav>
		<a href="${pageContext.request.contextPath}/admin">대시보드</a>
		<a href="${pageContext.request.contextPath}/user/logout" class="btn btn-outline btn-sm">로그아웃</a>
	</nav>
</header>

<div class="container">
	<h1 style="margin-bottom:2rem;">🚨 신고 관리</h1>

	<c:if test="${empty reportList}">
		<div class="alert alert-info">처리 대기 중인 신고가 없습니다.</div>
	</c:if>

	<c:if test="${not empty reportList}">
		<div class="admin-filter-bar">
			<input type="search" id="filter-keyword" class="form-input" placeholder="신고자, 영화, 사유로 검색">
			<select id="filter-status" class="form-input">
				<option value="">전체 상태</option>
				<option value="PENDING">대기중</option>
				<option value="RESOLVED">처리완료</option>
				<option value="DISMISSED">기각</option>
			</select>
			<span class="admin-filter-count" id="filter-count"></span>
		</div>
	</c:if>

	<div id="report-list">
	<c:forEach items="${reportList}" var="report">
		<div class="report-card"
			data-keyword="<c:out value='${report.reporterNickname}'/> <c:out value='${report.movieTitle}'/> <c:out value='${report.movieKoreanTitle}'/> <c:out value='${report.reason}'/>"
			data-status="${report.status}">
			<div class="report-header">
				<span class="report-status ${report.status == 'PENDING' ? 'pending' : (report.status == 'RESOLVED' ? 'resolved' : 'dismissed')}">
					${report.status == 'PENDING' ? '대기중' : (report.status == 'RESOLVED' ? '처리완료' : '기각')}
				</span>
				<span class="report-date">${report.regDate}</span>
			</div>
			<div class="report-body">
				<div class="report-info">
					<strong>신고자:</strong> <c:out value="${report.reporterNickname}" />
				</div>
				<div class="report-info">
					<strong>영화:</strong>
					<a href="${pageContext.request.contextPath}/movie/${report.reviewMovieNo}"><c:out value="${report.movieTitle}" /></a>
				</div>
				<div class="report-info">
					<strong>신고 사유:</strong> <c:out value="${report.reason}" />
				</div>
				<div class="report-review-content">
					<strong>리뷰 내용:</strong>
					<p><c:out value="${report.reviewContent}" /></p>
				</div>
			</div>
			<c:if test="${report.status == 'PENDING'}">
				<div class="report-actions">
					<button class="btn btn-danger btn-sm" onclick="handleReport(${report.no}, ${report.reviewNo}, 'RESOLVED')">리뷰 삭제 및 처리</button>
					<button class="btn btn-outline btn-sm" onclick="handleReport(${report.no}, ${report.reviewNo}, 'DISMISSED')">기각</button>
				</div>
			</c:if>
		</div>
	</c:forEach>
	</div>
</div>

<script type="text/javascript">
	function initReportFilters() {
		const cards = Array.from(document.querySelectorAll('#report-list .report-card'));
		const keywordInput = document.getElementById('filter-keyword');
		const statusSelect = document.getElementById('filter-status');
		if (!keywordInput || !statusSelect) return;

		function applyFilters() {
			const keyword = keywordInput.value.trim().toLowerCase();
			const status = statusSelect.value;
			let visible = 0;
			cards.forEach(card => {
				const matchKeyword = !keyword || card.dataset.keyword.toLowerCase().includes(keyword);
				const matchStatus = !status || card.dataset.status === status;
				const show = matchKeyword && matchStatus;
				card.style.display = show ? '' : 'none';
				if (show) visible++;
			});
			document.getElementById('filter-count').textContent = visible + ' / ' + cards.length + '건';
		}

		keywordInput.addEventListener('input', applyFilters);
		statusSelect.addEventListener('change', applyFilters);
		applyFilters();
	}
	initReportFilters();

	async function handleReport(reportNo, reviewNo, action) {
		const msg = action === 'RESOLVED' ? '리뷰를 삭제하고 신고를 처리하시겠습니까?' : '이 신고를 기각하시겠습니까?';
		if (!confirm(msg)) return;

		let reason = '';
		if (action === 'RESOLVED') {
			reason = prompt('삭제 사유를 입력해주세요 (리뷰 작성자에게 알림이 발송됩니다):', '커뮤니티 가이드라인 위반');
			if (reason === null) return;
		}

		const res = await fetch('${pageContext.request.contextPath}/admin/reports/' + reportNo, {
			method: 'POST',
			headers: { 'Content-Type': 'application/json' },
			body: JSON.stringify({ action: action, reviewNo: reviewNo, reason: reason })
		});
		const result = await res.json();
		alert(result.message);
		if (result.success) location.reload();
	}
</script>

<jsp:include page="/WEB-INF/jsp/common/footer.jsp" />
</body>
</html>
