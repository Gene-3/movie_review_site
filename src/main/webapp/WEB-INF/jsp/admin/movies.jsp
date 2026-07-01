<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>영화 관리 - MovieReview</title>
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
		<h1>🎬 영화 관리</h1>
		<button class="btn btn-primary" onclick="openMovieModal()">+ 영화 추가</button>
	</div>

	<div class="admin-filter-bar">
		<input type="search" id="filter-keyword" class="form-input" placeholder="제목, 감독으로 검색">
		<select id="filter-genre" class="form-input">
			<option value="">전체 장르</option>
		</select>
		<select id="filter-year" class="form-input">
			<option value="">전체 연도</option>
		</select>
		<span class="admin-filter-count" id="filter-count"></span>
	</div>

	<table class="admin-table">
		<thead>
			<tr>
				<th>번호</th>
				<th>제목</th>
				<th>개봉년도</th>
				<th>장르</th>
				<th>감독</th>
				<th>평점</th>
				<th>리뷰수</th>
				<th>관리</th>
			</tr>
		</thead>
		<tbody id="movie-tbody">
			<c:forEach items="${movieList}" var="movie">
				<tr data-keyword="<c:out value='${movie.title}'/> <c:out value='${movie.koreanTitle}'/> <c:out value='${movie.director}'/>"
					data-genre='<c:out value="${movie.genre}"/>'
					data-year="${movie.releaseYear}">
					<td>${movie.no}</td>
					<td><a href="${pageContext.request.contextPath}/movie/${movie.no}"><c:out value="${movie.title}" /></a></td>
					<td>${movie.releaseYear}</td>
					<td><c:out value="${movie.genre}" /></td>
					<td><c:out value="${movie.director}" /></td>
					<td>★ ${movie.avgRating}</td>
					<td>${movie.reviewCount}</td>
					<td>
						<button class="btn btn-outline btn-sm"
						data-no="${movie.no}"
						data-title='<c:out value="${movie.title}"/>'
						data-korean='<c:out value="${movie.koreanTitle}"/>'
						data-year="${movie.releaseYear}"
						data-genre='<c:out value="${movie.genre}"/>'
						data-director='<c:out value="${movie.director}"/>'
						data-poster='<c:out value="${movie.posterUrl}"/>'
						onclick="editMovieBtn(this)">수정</button>
						<button class="btn btn-danger btn-sm" onclick="deleteMovie(${movie.no})">삭제</button>
					</td>
				</tr>
			</c:forEach>
		</tbody>
	</table>
</div>

<%-- 영화 추가/수정 모달 --%>
<div id="movieModal" class="modal-overlay">
	<div class="modal-box" style="width:500px;">
		<h3 id="movieModalTitle" style="margin-bottom:1rem;">영화 추가</h3>
		<input type="hidden" id="movie-no">
		<div class="form-group">
			<label>제목 (영문)</label>
			<input type="text" id="movie-title" class="form-input" placeholder="영화 제목 (영문)">
		</div>
		<div class="form-group">
			<label>제목 (한국어)</label>
			<input type="text" id="movie-korean" class="form-input" placeholder="한국어 제목">
		</div>
		<div class="form-group">
			<label>개봉년도</label>
			<input type="text" id="movie-year" class="form-input" placeholder="2024">
		</div>
		<div class="form-group">
			<label>장르</label>
			<input type="text" id="movie-genre" class="form-input" placeholder="드라마, 액션">
		</div>
		<div class="form-group">
			<label>감독</label>
			<input type="text" id="movie-director" class="form-input" placeholder="감독명">
		</div>
		<div class="form-group">
			<label>포스터 URL</label>
			<input type="text" id="movie-poster" class="form-input" placeholder="https://...">
		</div>
		<div class="modal-actions">
			<button class="btn btn-outline" onclick="closeMovieModal()">취소</button>
			<button class="btn btn-primary" onclick="saveMovie()">저장</button>
		</div>
	</div>
</div>

<script type="text/javascript">
	function initMovieFilters() {
		const rows = Array.from(document.querySelectorAll('#movie-tbody tr'));
		const genreSet = new Set();
		const yearSet = new Set();
		rows.forEach(row => {
			(row.dataset.genre || '').split(',').map(g => g.trim()).filter(Boolean).forEach(g => genreSet.add(g));
			if (row.dataset.year) yearSet.add(row.dataset.year);
		});
		const genreSelect = document.getElementById('filter-genre');
		Array.from(genreSet).sort().forEach(g => {
			const opt = document.createElement('option');
			opt.value = g; opt.textContent = g;
			genreSelect.appendChild(opt);
		});
		const yearSelect = document.getElementById('filter-year');
		Array.from(yearSet).sort((a, b) => b - a).forEach(y => {
			const opt = document.createElement('option');
			opt.value = y; opt.textContent = y;
			yearSelect.appendChild(opt);
		});

		function applyFilters() {
			const keyword = document.getElementById('filter-keyword').value.trim().toLowerCase();
			const genre = genreSelect.value;
			const year = yearSelect.value;
			let visible = 0;
			rows.forEach(row => {
				const matchKeyword = !keyword || row.dataset.keyword.toLowerCase().includes(keyword);
				const matchGenre = !genre || (row.dataset.genre || '').split(',').map(g => g.trim()).includes(genre);
				const matchYear = !year || row.dataset.year === year;
				const show = matchKeyword && matchGenre && matchYear;
				row.classList.toggle('admin-row-hidden', !show);
				if (show) visible++;
			});
			document.getElementById('filter-count').textContent = visible + ' / ' + rows.length + '건';
		}

		document.getElementById('filter-keyword').addEventListener('input', applyFilters);
		genreSelect.addEventListener('change', applyFilters);
		yearSelect.addEventListener('change', applyFilters);
		applyFilters();
	}
	initMovieFilters();

	function editMovieBtn(btn) {
		editMovie(btn.dataset.no, btn.dataset.title, btn.dataset.korean, btn.dataset.year, btn.dataset.genre, btn.dataset.director, btn.dataset.poster);
	}
	function openMovieModal() {
		document.getElementById('movieModalTitle').textContent = '영화 추가';
		document.getElementById('movie-no').value = '';
		document.getElementById('movie-title').value = '';
		document.getElementById('movie-korean').value = '';
		document.getElementById('movie-year').value = '';
		document.getElementById('movie-genre').value = '';
		document.getElementById('movie-director').value = '';
		document.getElementById('movie-poster').value = '';
		document.getElementById('movieModal').classList.add('show');
	}
	function editMovie(no, title, korean, year, genre, director, poster) {
		document.getElementById('movieModalTitle').textContent = '영화 수정';
		document.getElementById('movie-no').value = no;
		document.getElementById('movie-title').value = title;
		document.getElementById('movie-korean').value = korean || '';
		document.getElementById('movie-year').value = year;
		document.getElementById('movie-genre').value = genre || '';
		document.getElementById('movie-director').value = director || '';
		document.getElementById('movie-poster').value = poster || '';
		document.getElementById('movieModal').classList.add('show');
	}
	function closeMovieModal() {
		document.getElementById('movieModal').classList.remove('show');
	}
	async function saveMovie() {
		const no = document.getElementById('movie-no').value;
		const data = {
			title: document.getElementById('movie-title').value,
			koreanTitle: document.getElementById('movie-korean').value || null,
			releaseYear: parseInt(document.getElementById('movie-year').value),
			genre: document.getElementById('movie-genre').value,
			director: document.getElementById('movie-director').value,
			posterUrl: document.getElementById('movie-poster').value
		};
		const url = no
			? '${pageContext.request.contextPath}/admin/movies/' + no
			: '${pageContext.request.contextPath}/admin/movies';
		const res = await fetch(url, {
			method: no ? 'PUT' : 'POST',
			headers: { 'Content-Type': 'application/json' },
			body: JSON.stringify(data)
		});
		const result = await res.json();
		alert(result.message);
		if (result.success) location.reload();
	}
	async function deleteMovie(movieNo) {
		if (!confirm('이 영화와 관련 리뷰를 모두 삭제하시겠습니까?')) return;
		const res = await fetch('${pageContext.request.contextPath}/admin/movies/' + movieNo, { method: 'DELETE' });
		const result = await res.json();
		alert(result.message);
		if (result.success) location.reload();
	}
</script>

<jsp:include page="/WEB-INF/jsp/common/footer.jsp" />
</body>
</html>
