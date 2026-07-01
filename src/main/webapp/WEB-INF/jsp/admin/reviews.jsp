<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>리뷰 관리 - MovieReview</title>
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
	<div style="display:flex; justify-content:space-between; align-items:center; margin-bottom:2rem;">
		<h1>📝 리뷰 관리</h1>
		<button class="btn btn-primary" onclick="openAddModal()">+ 리뷰 추가</button>
	</div>

	<div class="admin-filter-bar">
		<input type="search" id="filter-keyword" class="form-input" placeholder="영화, 작성자, 내용으로 검색">
		<select id="filter-rating" class="form-input">
			<option value="">전체 평점</option>
			<option value="4">★ 4.0 이상</option>
			<option value="3">★ 3.0 이상</option>
			<option value="2">★ 2.0 이상</option>
			<option value="1">★ 1.0 이상</option>
		</select>
		<span class="admin-filter-count" id="filter-count"></span>
	</div>

	<table class="admin-table">
		<thead>
			<tr>
				<th>번호</th>
				<th>영화</th>
				<th>작성자</th>
				<th>평점</th>
				<th>내용</th>
				<th>좋아요</th>
				<th>싫어요</th>
				<th>작성일</th>
				<th>관리</th>
			</tr>
		</thead>
		<tbody id="review-tbody">
			<c:forEach items="${reviewList}" var="review">
				<tr data-keyword="<c:out value='${review.movieTitle}'/> <c:out value='${review.movieKoreanTitle}'/> <c:out value='${review.nickname}'/> <c:out value='${review.content}'/>"
					data-rating="${review.rating}">
					<td>${review.no}</td>
					<td><a href="${pageContext.request.contextPath}/movie/${review.movieNo}"><c:out value="${review.movieTitle}" /></a></td>
					<td><c:out value="${review.nickname}" /></td>
					<td>★ ${review.rating}</td>
					<td class="truncate"><c:out value="${review.content}" /></td>
					<td>${review.likeCount}</td>
					<td>${review.dislikeCount}</td>
					<td>${review.regDate}</td>
					<td>
						<button class="btn btn-outline btn-sm"
							data-no="${review.no}"
							data-rating="${review.rating}"
							data-content='<c:out value="${review.content}"/>'
							onclick="openEditModal(this)">수정</button>
						<button class="btn btn-danger btn-sm" onclick="deleteReview(${review.no}, ${review.movieNo})">삭제</button>
					</td>
				</tr>
			</c:forEach>
		</tbody>
	</table>
</div>

<%-- 리뷰 추가 모달 --%>
<div id="addReviewModal" class="modal-overlay">
	<div class="modal-box" style="width:480px;">
		<h3 style="margin-bottom:1rem;">리뷰 추가</h3>
		<div class="form-group">
			<label>영화 번호</label>
			<input type="number" id="add-movieNo" class="form-input" placeholder="영화 번호 입력">
		</div>
		<div class="form-group">
			<label>작성자 이름 (익명 리뷰)</label>
			<input type="text" id="add-guestName" class="form-input" placeholder="표시될 이름">
		</div>
		<div class="form-group">
			<label>평점 (0.5 ~ 5.0)</label>
			<input type="number" id="add-rating" class="form-input" step="0.5" min="0.5" max="5" placeholder="4.0">
		</div>
		<div class="form-group">
			<label>리뷰 내용</label>
			<textarea id="add-content" class="form-input" rows="4" placeholder="리뷰 내용을 입력하세요"></textarea>
		</div>
		<div class="modal-actions">
			<button class="btn btn-outline" onclick="closeAddModal()">취소</button>
			<button class="btn btn-primary" onclick="submitAddReview()">추가</button>
		</div>
	</div>
</div>

<%-- 리뷰 수정 모달 --%>
<div id="editReviewModal" class="modal-overlay">
	<div class="modal-box" style="width:480px;">
		<h3 style="margin-bottom:1rem;">리뷰 수정</h3>
		<input type="hidden" id="edit-no">
		<div class="form-group">
			<label>평점 (0.5 ~ 5.0)</label>
			<input type="number" id="edit-rating" class="form-input" step="0.5" min="0.5" max="5">
		</div>
		<div class="form-group">
			<label>리뷰 내용</label>
			<textarea id="edit-content" class="form-input" rows="4"></textarea>
		</div>
		<div class="modal-actions">
			<button class="btn btn-outline" onclick="closeEditModal()">취소</button>
			<button class="btn btn-primary" onclick="submitEditReview()">저장</button>
		</div>
	</div>
</div>

<script type="text/javascript">
	const ctx = '${pageContext.request.contextPath}';

	function initReviewFilters() {
		const rows = Array.from(document.querySelectorAll('#review-tbody tr'));
		const keywordInput = document.getElementById('filter-keyword');
		const ratingSelect = document.getElementById('filter-rating');

		function applyFilters() {
			const keyword = keywordInput.value.trim().toLowerCase();
			const minRating = parseFloat(ratingSelect.value) || 0;
			let visible = 0;
			rows.forEach(row => {
				const matchKeyword = !keyword || row.dataset.keyword.toLowerCase().includes(keyword);
				const matchRating = !minRating || parseFloat(row.dataset.rating) >= minRating;
				const show = matchKeyword && matchRating;
				row.classList.toggle('admin-row-hidden', !show);
				if (show) visible++;
			});
			document.getElementById('filter-count').textContent = visible + ' / ' + rows.length + '건';
		}

		keywordInput.addEventListener('input', applyFilters);
		ratingSelect.addEventListener('change', applyFilters);
		applyFilters();
	}
	initReviewFilters();

	function openAddModal() {
		document.getElementById('add-movieNo').value = '';
		document.getElementById('add-guestName').value = '';
		document.getElementById('add-rating').value = '';
		document.getElementById('add-content').value = '';
		document.getElementById('addReviewModal').classList.add('show');
	}
	function closeAddModal() {
		document.getElementById('addReviewModal').classList.remove('show');
	}
	function openEditModal(btn) {
		document.getElementById('edit-no').value = btn.dataset.no;
		document.getElementById('edit-rating').value = btn.dataset.rating;
		document.getElementById('edit-content').value = btn.dataset.content;
		document.getElementById('editReviewModal').classList.add('show');
	}
	function closeEditModal() {
		document.getElementById('editReviewModal').classList.remove('show');
	}

	async function submitAddReview() {
		const movieNo = parseInt(document.getElementById('add-movieNo').value);
		const guestName = document.getElementById('add-guestName').value.trim();
		const rating = parseFloat(document.getElementById('add-rating').value);
		const content = document.getElementById('add-content').value.trim();
		if (!movieNo || !rating || !content) { alert('영화 번호, 평점, 내용은 필수입니다.'); return; }
		const res = await fetch(ctx + '/admin/reviews', {
			method: 'POST',
			headers: { 'Content-Type': 'application/json' },
			body: JSON.stringify({ movieNo: movieNo, guestName: guestName || null, rating: rating, content: content })
		});
		const result = await res.json();
		alert(result.message);
		if (result.success) location.reload();
	}

	async function submitEditReview() {
		const no = document.getElementById('edit-no').value;
		const rating = parseFloat(document.getElementById('edit-rating').value);
		const content = document.getElementById('edit-content').value.trim();
		if (!rating || !content) { alert('평점과 내용을 입력해주세요.'); return; }
		const res = await fetch(ctx + '/admin/reviews/' + no, {
			method: 'PUT',
			headers: { 'Content-Type': 'application/json' },
			body: JSON.stringify({ rating: rating, content: content })
		});
		const result = await res.json();
		alert(result.message);
		if (result.success) location.reload();
	}

	async function deleteReview(reviewNo, movieNo) {
		if (!confirm('이 리뷰를 삭제하시겠습니까?')) return;
		const res = await fetch(ctx + '/admin/reviews/' + reviewNo + '?movieNo=' + movieNo, { method: 'DELETE' });
		const result = await res.json();
		alert(result.message);
		if (result.success) location.reload();
	}
</script>

<jsp:include page="/WEB-INF/jsp/common/footer.jsp" />
</body>
</html>
