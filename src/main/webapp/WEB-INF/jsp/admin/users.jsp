<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>회원 관리 - MovieReview</title>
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
	<h1 style="margin-bottom:2rem;">👥 회원 관리</h1>

	<div class="admin-filter-bar">
		<input type="search" id="filter-keyword" class="form-input" placeholder="아이디, 닉네임으로 검색">
		<select id="filter-role" class="form-input">
			<option value="">전체 역할</option>
			<option value="ADMIN">관리자</option>
			<option value="USER">일반</option>
		</select>
		<select id="filter-face" class="form-input">
			<option value="">얼굴등록 전체</option>
			<option value="Y">등록됨</option>
			<option value="N">미등록</option>
		</select>
		<span class="admin-filter-count" id="filter-count"></span>
	</div>

	<table class="admin-table">
		<thead>
			<tr>
				<th>번호</th>
				<th>아이디</th>
				<th>닉네임</th>
				<th>얼굴등록</th>
				<th>역할</th>
				<th>가입일</th>
				<th>관리</th>
			</tr>
		</thead>
		<tbody id="user-tbody">
			<c:forEach items="${userList}" var="user">
				<tr data-keyword="<c:out value='${user.username}'/> <c:out value='${user.nickname}'/>"
					data-role="${user.role}"
					data-face="${user.faceRegistered}">
					<td>${user.no}</td>
					<td><c:out value="${user.username}" /></td>
					<td><c:out value="${user.nickname}" /></td>
					<td>${user.faceRegistered}</td>
					<td><span class="role-badge ${user.role == 'ADMIN' ? 'admin' : ''}">${user.role == 'ADMIN' ? '관리자' : '일반'}</span></td>
					<td>${user.regDate}</td>
					<td>
						<c:if test="${user.role != 'ADMIN'}">
							<button class="btn btn-danger btn-sm" onclick="deleteUser(${user.no})">삭제</button>
						</c:if>
					</td>
				</tr>
			</c:forEach>
		</tbody>
	</table>
</div>

<script type="text/javascript">
	function initUserFilters() {
		const rows = Array.from(document.querySelectorAll('#user-tbody tr'));
		const keywordInput = document.getElementById('filter-keyword');
		const roleSelect = document.getElementById('filter-role');
		const faceSelect = document.getElementById('filter-face');

		function applyFilters() {
			const keyword = keywordInput.value.trim().toLowerCase();
			const role = roleSelect.value;
			const face = faceSelect.value;
			let visible = 0;
			rows.forEach(row => {
				const matchKeyword = !keyword || row.dataset.keyword.toLowerCase().includes(keyword);
				const matchRole = !role || row.dataset.role === role;
				const matchFace = !face || row.dataset.face === face;
				const show = matchKeyword && matchRole && matchFace;
				row.classList.toggle('admin-row-hidden', !show);
				if (show) visible++;
			});
			document.getElementById('filter-count').textContent = visible + ' / ' + rows.length + '건';
		}

		keywordInput.addEventListener('input', applyFilters);
		roleSelect.addEventListener('change', applyFilters);
		faceSelect.addEventListener('change', applyFilters);
		applyFilters();
	}
	initUserFilters();

	async function deleteUser(userNo) {
		if (!confirm('정말 이 회원을 삭제하시겠습니까?')) return;
		const res = await fetch('${pageContext.request.contextPath}/admin/users/' + userNo, { method: 'DELETE' });
		const result = await res.json();
		alert(result.message);
		if (result.success) location.reload();
	}
</script>

<jsp:include page="/WEB-INF/jsp/common/footer.jsp" />
</body>
</html>
