<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>영화 추천 - MovieReview</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/style.css">
</head>
<body>

<header class="navbar">
	<a href="${pageContext.request.contextPath}/movie" class="logo">Movie<span>Review</span></a>
	<nav>
		<a href="${pageContext.request.contextPath}/movie">홈</a>
		<c:choose>
			<c:when test="${sessionScope.loginUser != null}">
				<span class="user-info"><span class="nickname">${sessionScope.loginUser.nickname}</span></span>
				<a href="${pageContext.request.contextPath}/user/mypage" class="btn btn-outline btn-sm">마이페이지</a>
				<a href="${pageContext.request.contextPath}/user/logout" class="btn btn-outline btn-sm">로그아웃</a>
			</c:when>
			<c:otherwise>
				<a href="${pageContext.request.contextPath}/user/login" class="btn btn-primary btn-sm">로그인</a>
			</c:otherwise>
		</c:choose>
	</nav>
</header>

<%-- 히어로 검색 영역 --%>
<div class="rec-hero">
	<div class="rec-hero-inner">
		<h1 class="rec-title">영화 추천</h1>
		<p class="rec-subtitle">좋아하는 영화 제목을 입력하세요 (한국어·영어 모두 가능)</p>
		<div style="position:relative; max-width:560px; margin:0 auto;">
			<div class="rec-searchbox">
				<input type="text" id="recommend-input" placeholder="e.g. Inception, 기생충, The Dark Knight, 올드보이..." spellcheck="false" autocomplete="off">
				<button id="recommend-btn" onclick="getRecommendation()">
					<svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round"><circle cx="11" cy="11" r="8"/><line x1="21" y1="21" x2="16.65" y2="16.65"/></svg>
					추천받기
				</button>
			</div>
			<div id="ac-dropdown" style="
				display:none; position:absolute; top:100%; left:0; right:0;
				background:#1e2030; border:1px solid #3a3f5c; border-radius:8px;
				box-shadow:0 8px 24px rgba(0,0,0,0.5); z-index:9999;
				max-height:320px; overflow-y:auto; margin-top:4px;">
			</div>
		</div>
		<div class="rec-tags">
			<span onclick="quickSearch('Inception')">Inception</span>
			<span onclick="quickSearch('The Dark Knight')">The Dark Knight</span>
			<span onclick="quickSearch('Interstellar')">Interstellar</span>
			<span onclick="quickSearch('Parasite')">Parasite</span>
			<span onclick="quickSearch('기생충')">기생충</span>
			<span onclick="quickSearch('올드보이')">올드보이</span>
			<span onclick="quickSearch('부산행')">부산행</span>
		</div>
	</div>
</div>

<div class="container">

	<%-- 로딩 --%>
	<div id="recommend-loading" class="rec-loading">
		<div class="rec-loading-dots">
			<span></span><span></span><span></span>
		</div>
		<p>비슷한 영화를 찾고 있습니다...</p>
	</div>

	<%-- 에러 --%>
	<div id="recommend-error" class="alert alert-error" style="display:none;"></div>

	<%-- 결과 --%>
	<div id="recommend-results" class="rec-results">
		<div class="rec-results-header">
			<h2><span id="query-echo"></span> 과(와) 비슷한 영화</h2>
			<span id="result-count" class="count-badge"></span>
		</div>
		<div id="recommend-list" class="rec-list"></div>
	</div>

</div>

<script type="text/javascript">
	const contextPath = '${pageContext.request.contextPath}';

	// ─── 자동완성 ────────────────────────────────────────────────
	let acIndex = -1;
	let acItems = [];
	let acTimer = null;

	const acInput = document.getElementById('recommend-input');
	const acDrop  = document.getElementById('ac-dropdown');

	acInput.addEventListener('input', function() {
		clearTimeout(acTimer);
		const q = this.value.trim();
		if (q.length < 1) { hideAC(); return; }
		acTimer = setTimeout(() => fetchAC(q), 200);
	});

	acInput.addEventListener('keydown', function(e) {
		if (e.key === 'Enter') {
			if (acIndex >= 0 && acItems[acIndex]) {
				selectAC(acItems[acIndex].title);
				e.preventDefault();
			} else {
				hideAC();
				getRecommendation();
			}
			return;
		}
		if (e.key === 'ArrowDown') { e.preventDefault(); moveAC(1); return; }
		if (e.key === 'ArrowUp')   { e.preventDefault(); moveAC(-1); return; }
		if (e.key === 'Escape')    { hideAC(); return; }
	});

	document.addEventListener('click', function(e) {
		if (!acDrop.contains(e.target) && e.target !== acInput) hideAC();
	});

	async function fetchAC(q) {
		try {
			const res = await fetch(contextPath + '/movie/autocomplete?q=' + encodeURIComponent(q));
			const data = await res.json();
			acItems = data || [];
			renderAC();
		} catch(e) { hideAC(); }
	}

	function renderAC() {
		if (!acItems.length) { hideAC(); return; }
		acIndex = -1;
		acDrop.innerHTML = '';
		acItems.forEach(function(m, i) {
			const item = document.createElement('div');
			item.style.cssText = 'display:flex;align-items:center;gap:10px;padding:10px 14px;cursor:pointer;border-bottom:1px solid #2a2f45;transition:background 0.15s;';
			item.dataset.idx = i;

			let html = '';
			if (m.posterUrl) {
				html += '<img src="' + esc(m.posterUrl) + '" style="width:32px;height:46px;object-fit:cover;border-radius:3px;flex-shrink:0;" onerror="this.style.display=\'none\'">';
			} else {
				html += '<div style="width:32px;height:46px;background:#2a2f45;border-radius:3px;flex-shrink:0;"></div>';
			}
			html += '<div style="flex:1;min-width:0;">';
			html += '<div style="font-weight:600;color:#e8eaf6;font-size:14px;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;">' + esc(m.koreanTitle || m.title) + '</div>';
			if (m.koreanTitle && m.koreanTitle !== m.title) {
				html += '<div style="font-size:12px;color:#a5b4fc;margin-top:1px;white-space:nowrap;overflow:hidden;text-overflow:ellipsis;">(' + esc(m.title) + ')</div>';
			}
			if (m.releaseYear) {
				html += '<div style="font-size:11px;color:#8892b0;margin-top:2px;">' + m.releaseYear + (m.avgRating ? ' · ★ ' + m.avgRating : '') + '</div>';
			}
			html += '</div>';

			item.innerHTML = html;
			item.addEventListener('mouseenter', function() { highlightAC(i); });
			item.addEventListener('click', function() { selectAC(m.title); });
			acDrop.appendChild(item);
		});
		acDrop.style.display = 'block';
	}

	function highlightAC(i) {
		acIndex = i;
		Array.from(acDrop.children).forEach(function(el, j) {
			el.style.background = j === i ? '#2a2f45' : '';
		});
	}

	function moveAC(dir) {
		const total = acItems.length;
		if (!total) return;
		acIndex = (acIndex + dir + total) % total;
		highlightAC(acIndex);
	}

	function selectAC(title) {
		acInput.value = title;
		hideAC();
		getRecommendation();
	}

	function hideAC() {
		acDrop.style.display = 'none';
		acIndex = -1;
	}
	// ─────────────────────────────────────────────────────────────

	function quickSearch(title) {
		acInput.value = title;
		hideAC();
		getRecommendation();
	}

	async function getRecommendation() {
		const query = document.getElementById('recommend-input').value.trim();
		if (!query) return;

		const loading = document.getElementById('recommend-loading');
		const results = document.getElementById('recommend-results');
		const errorEl = document.getElementById('recommend-error');

		loading.style.display = 'flex';
		results.style.display = 'none';
		errorEl.style.display = 'none';

		try {
			const res = await fetch(contextPath + '/recommend/search', {
				method: 'POST',
				headers: { 'Content-Type': 'application/json' },
				body: JSON.stringify({ query: query, top_k: 10 })
			});
			const result = await res.json();
			loading.style.display = 'none';

			if (result.success === false) {
				errorEl.textContent = result.message || '추천 실패';
				errorEl.style.display = 'block';
				return;
			}

			const items = result.results || [];
			if (items.length === 0) {
				errorEl.textContent = '추천 결과가 없습니다. 다른 영화를 검색해보세요.';
				errorEl.style.display = 'block';
				return;
			}

			document.getElementById('query-echo').textContent = query;
			document.getElementById('result-count').textContent = items.length + '편';

			const list = document.getElementById('recommend-list');
			list.innerHTML = '';

			items.forEach(function(movie, i) {
				const card = document.createElement('div');
				card.className = 'rec-card';
				card.style.animationDelay = (i * 0.06) + 's';

				// 평점 → 별 개수 (10점 만점 → 5점 스케일)
				const starCount = Math.round((movie.avg_rating || 0) / 2);
				const stars = '★'.repeat(starCount) + '☆'.repeat(5 - starCount);

				// 감성 뱃지 색상
				const negRatio = movie.negative_ratio || 0;
				let sentimentClass = 'positive';
				let sentimentText = '긍정적';
				if (negRatio >= 50) { sentimentClass = 'negative'; sentimentText = '부정적'; }
				else if (negRatio >= 25) { sentimentClass = 'mixed'; sentimentText = '호불호'; }

				var displayTitle = movie.koreanTitle || movie.title || '';
				var subTitle = movie.koreanTitle ? movie.title : '';
				var detailLink = movie.movieNo ? (contextPath + '/movie/' + movie.movieNo) : '';

				let html = '';
				html += '<div class="rec-card-rank">' + (i + 1) + '</div>';

				if (movie.posterUrl) {
					html += '<div class="rec-card-poster">';
					html += '  <img src="' + esc(movie.posterUrl) + '" alt="">';
					html += '</div>';
				}

				html += '<div class="rec-card-body">';
				html += '  <div class="rec-card-top">';
				html += '    <div class="rec-card-info">';
				if (detailLink) {
					html += '  <a href="' + detailLink + '" class="rec-card-title-link">';
					html += '    <h3 class="rec-card-title">' + esc(displayTitle) + '</h3>';
					html += '  </a>';
				} else {
					html += '  <h3 class="rec-card-title">' + esc(displayTitle) + '</h3>';
				}
				if (subTitle) {
					html += '  <span class="rec-card-original">(' + esc(subTitle) + ')</span>';
				}
				html += '      <div class="rec-card-meta">';
				if (movie.year) html += '<span class="rec-year">' + movie.year + '</span>';
				html += '        <span class="rec-stars">' + stars + '</span>';
				html += '        <span class="rec-rating">' + (movie.avg_rating || 0) + '</span>';
				html += '      </div>';
				html += '    </div>';
				html += '    <div class="rec-card-badges">';
				html += '      <span class="rec-badge ' + sentimentClass + '">' + sentimentText + '</span>';
				html += '      <span class="rec-badge reviews">' + (movie.similar_reviews || 0) + '개 유사 리뷰</span>';
				html += '    </div>';
				html += '  </div>';

				if (movie.snippets && movie.snippets.length > 0) {
					html += '<div class="rec-snippets">';
					movie.snippets.forEach(function(s) {
						var labelClass = s.label === '긍정' ? 'pos' : (s.label === '부정' ? 'neg' : 'neu');
						html += '<div class="rec-snippet">';
						html += '  <span class="snippet-label ' + labelClass + '">' + s.label + '</span>';
						html += '  <span class="snippet-text">' + esc(s.text) + '</span>';
						html += '</div>';
					});
					html += '</div>';
				}

				html += '</div>';

				card.innerHTML = html;
				list.appendChild(card);
			});

			results.style.display = 'block';
			results.scrollIntoView({ behavior: 'smooth', block: 'start' });

		} catch (e) {
			loading.style.display = 'none';
			errorEl.textContent = '추천 서버에 연결할 수 없습니다. start_servers.bat를 실행해주세요.';
			errorEl.style.display = 'block';
		}
	}

	function esc(t) {
		var d = document.createElement('div');
		d.textContent = t;
		return d.innerHTML;
	}
</script>

<jsp:include page="/WEB-INF/jsp/common/footer.jsp" />
</body>
</html>
