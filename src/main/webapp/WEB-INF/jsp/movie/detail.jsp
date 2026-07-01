<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>${movie.title} - MovieReview</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/style.css">
<script type="text/javascript" src="${pageContext.request.contextPath}/resources/js/common.js"></script>
<script type="text/javascript">
	document.addEventListener("DOMContentLoaded", function() {

		initAutocomplete('searchInput', 'searchAutocomplete', '${pageContext.request.contextPath}');

		const reviewForm = document.getElementById('reviewForm');
		if (reviewForm) {
			const stars = document.querySelectorAll('.rating-input .star');
			const ratingField = document.getElementById('rating-value');
			const ratingDisplay = document.getElementById('rating-display');

			function applyActiveStars(val) {
				stars.forEach(function(s, i) {
					if (i < val) {
						s.classList.add('active');
					} else {
						s.classList.remove('active');
					}
				});
			}
			applyActiveStars(parseInt(ratingField.value));

			stars.forEach(function(star) {
				star.addEventListener('click', function() {
					const val = parseInt(this.dataset.value);
					ratingField.value = val;
					ratingDisplay.textContent = val + '/10';
					applyActiveStars(val);
				});
			});

			reviewForm.addEventListener('submit', async function(e) {
				e.preventDefault();
				const movieNo = ${movie.no};
				const reviewNo = reviewForm.dataset.reviewNo;
				const isEdit = !!reviewNo;
				const rating = parseFloat(ratingField.value);
				const content = document.getElementById('reviewContent').value;

				if (!content.trim()) {
					showToast('리뷰 내용을 입력해주세요', 'error');
					return;
				}

				try {
					const url = isEdit
						? '${pageContext.request.contextPath}/review/' + reviewNo
						: '${pageContext.request.contextPath}/review/' + movieNo;
					const response = await fetch(url, {
						method: isEdit ? 'PUT' : 'POST',
						headers: { 'Content-Type': 'application/json' },
						body: JSON.stringify({ rating: rating, content: content })
					});
					const result = await response.json();

					if (result.success) {
						showToast(isEdit ? '리뷰가 수정되었습니다' : '리뷰가 등록되었습니다', 'success');
						setTimeout(function() { location.reload(); }, 800);
					} else {
						showToast(result.message, 'error');
					}
				} catch (error) {
					showToast(isEdit ? '리뷰 수정 실패' : '리뷰 등록 실패', 'error');
				}
			});
		}

		// 알림 폴링
		<c:if test="${sessionScope.loginUser != null}">
		setInterval(loadNotificationCount, 30000);
		loadNotificationCount();
		</c:if>
	});

	function scrollToEditForm() {
		const box = document.getElementById('reviewFormBox');
		if (box) {
			box.scrollIntoView({ behavior: 'smooth', block: 'center' });
		}
	}

	function toggleFavorite(movieNo) {
		fetch('${pageContext.request.contextPath}/favorite/' + movieNo, { method: 'POST' })
		.then(function(r) { return r.json(); })
		.then(function(result) {
			if (result.success) {
				const btn = document.getElementById('favBtn');
				if (result.favorited) {
					btn.textContent = '★ 즐겨찾기 해제';
					btn.className = 'btn btn-fav-on';
				} else {
					btn.textContent = '☆ 즐겨찾기';
					btn.className = 'btn btn-fav-off';
				}
				showToast(result.message, result.favorited ? 'success' : 'info');
			}
		});
	}

	async function deleteReview(reviewNo) {
		const ok = await showConfirm('리뷰를 삭제하시겠습니까?');
		if (!ok) return;

		fetch('${pageContext.request.contextPath}/review/' + reviewNo, {
			method: 'DELETE'
		})
		.then(function(response) { return response.json(); })
		.then(function(result) {
			if (result.success) {
				showToast('삭제되었습니다', 'success');
				setTimeout(function() { location.reload(); }, 800);
			} else {
				showToast(result.message, 'error');
			}
		})
		.catch(function() {
			showToast('삭제 실패', 'error');
		});
	}

	// 좋아요/싫어요
	function toggleReaction(reviewNo, type) {
		fetch('${pageContext.request.contextPath}/review/' + reviewNo + '/reaction', {
			method: 'POST',
			headers: { 'Content-Type': 'application/json' },
			body: JSON.stringify({ type: type })
		})
		.then(function(r) { return r.json(); })
		.then(function(result) {
			if (result.success) {
				const likeBtn = document.getElementById('like-' + reviewNo);
				const dislikeBtn = document.getElementById('dislike-' + reviewNo);
				if (likeBtn) likeBtn.querySelector('.count').textContent = result.likeCount || 0;
				if (dislikeBtn) dislikeBtn.querySelector('.count').textContent = result.dislikeCount || 0;
			} else {
				showToast(result.message, 'error');
			}
		});
	}

	// 신고 모달
	function openReportModal(reviewNo) {
		document.getElementById('report-review-no').value = reviewNo;
		document.getElementById('report-reason').value = '';
		document.getElementById('reportModal').classList.add('show');
	}
	function closeReportModal() {
		document.getElementById('reportModal').classList.remove('show');
	}
	function submitReport() {
		const reviewNo = document.getElementById('report-review-no').value;
		const reason = document.getElementById('report-reason').value.trim();
		if (!reason) { showToast('신고 사유를 입력해주세요', 'error'); return; }

		fetch('${pageContext.request.contextPath}/review/' + reviewNo + '/report', {
			method: 'POST',
			headers: { 'Content-Type': 'application/json' },
			body: JSON.stringify({ reason: reason })
		})
		.then(function(r) { return r.json(); })
		.then(function(result) {
			closeReportModal();
			showToast(result.message, result.success ? 'success' : 'error');
		});
	}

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
		if (dd.classList.contains('show')) {
			dd.classList.remove('show');
			return;
		}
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
</script>
</head>
<body>

	<header class="navbar">
		<a href="${pageContext.request.contextPath}/movie" class="logo">Movie<span>Review</span></a>
		<nav>
			<form class="nav-search" action="${pageContext.request.contextPath}/movie" method="get" autocomplete="off">
				<input type="text" name="search" id="searchInput" placeholder="제목 검색..." value="">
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
					<span class="user-info">
						<span class="nickname">${sessionScope.loginUser.nickname}</span>
					</span>
					<c:if test="${sessionScope.loginUser.admin}">
						<a href="${pageContext.request.contextPath}/admin" class="btn btn-outline btn-sm">관리자</a>
					</c:if>
					<a href="${pageContext.request.contextPath}/user/mypage" class="btn btn-outline btn-sm">마이페이지</a>
					<a href="${pageContext.request.contextPath}/user/logout" class="btn btn-outline btn-sm">로그아웃</a>
				</c:when>
				<c:otherwise>
					<a href="${pageContext.request.contextPath}/user/login" class="btn btn-primary btn-sm">로그인</a>
				</c:otherwise>
			</c:choose>
		</nav>
	</header>

	<div class="container">
		<%-- IMDB 스타일 상단 영역 --%>
		<div class="detail-top">
			<div class="detail-title-row">
				<h1><c:out value="${not empty movie.koreanTitle ? movie.koreanTitle : movie.title}" />
				<c:if test="${not empty movie.koreanTitle and movie.koreanTitle != movie.title}">
					<span class="title-korean" style="display:block;font-size:0.55em;font-weight:400;color:#8892b0;margin-top:4px;">(<c:out value="${movie.title}" />)</span>
				</c:if>
				</h1>
				<div class="detail-rating-box">
					<div class="rating-label">MovieReview 평점</div>
					<div class="rating-big">★ ${movie.avgRating}<span class="rating-max">/10</span></div>
					<div class="rating-count">${movie.reviewCount}개의 리뷰</div>
				</div>
			</div>
			<div class="detail-meta-row">
				<span>${movie.releaseYear}</span>
				<c:if test="${not empty movie.genre}">
					<span class="dot">·</span>
					<span class="detail-genres"><c:forTokens items="${movie.genre}" delims="," var="g"><a href="${pageContext.request.contextPath}/movie?genre=${fn:trim(g)}" class="genre-chip"><c:out value="${not empty genreKo[fn:trim(g)] ? genreKo[fn:trim(g)] : fn:trim(g)}" /></a></c:forTokens></span>
				</c:if>
				<c:if test="${not empty movie.ageRating}">
					<span class="dot">·</span>
					<span class="age-badge"><c:out value="${movie.ageRating}" /></span>
				</c:if>
			</div>
		</div>

		<div class="movie-header">
			<c:choose>
				<c:when test="${not empty movie.posterUrl}">
					<div class="movie-poster-large"><img src="${movie.posterUrl}" alt="${movie.title}" /></div>
				</c:when>
				<c:otherwise>
					<div class="movie-poster-large">🎬</div>
				</c:otherwise>
			</c:choose>
			<div class="movie-info">
				<div class="info-section">
					<div class="info-header-row">
						<h3>영화 정보</h3>
						<c:if test="${sessionScope.loginUser != null}">
							<button id="favBtn" class="btn ${isFavorite ? 'btn-fav-on' : 'btn-fav-off'}"
							        onclick="toggleFavorite(${movie.no})">
								${isFavorite ? '★ 즐겨찾기 해제' : '☆ 즐겨찾기'}
							</button>
						</c:if>
					</div>
					<c:if test="${not empty movie.synopsis}">
						<p class="synopsis"><c:out value="${movie.synopsis}" /></p>
					</c:if>
					<table class="info-table">
						<tr><th>원제</th><td><c:out value="${movie.originalTitle}" /></td></tr>
						<tr><th>개봉</th><td>${movie.releaseYear}년</td></tr>
						<c:if test="${not empty movie.director}">
							<tr><th>감독</th><td>
								<c:url var="directorUrl" value="/movie">
									<c:param name="director" value="${movie.director}" />
								</c:url>
								<a href="${directorUrl}" class="director-link"><c:out value="${movie.director}" /></a>
							</td></tr>
						</c:if>
						<c:if test="${movie.runtime > 0}"><tr><th>러닝타임</th><td>${movie.runtime}분</td></tr></c:if>
						<tr><th>장르</th><td class="detail-genres"><c:forTokens items="${movie.genre}" delims="," var="g"><a href="${pageContext.request.contextPath}/movie?genre=${fn:trim(g)}" class="genre-chip"><c:out value="${not empty genreKo[fn:trim(g)] ? genreKo[fn:trim(g)] : fn:trim(g)}" /></a></c:forTokens></td></tr>
						<c:if test="${not empty movie.ageRating}"><tr><th>관람등급</th><td><c:out value="${movie.ageRating}" /></td></tr></c:if>
						<tr><th>평점</th><td>★ ${movie.avgRating} / 10</td></tr>
						<tr><th>리뷰</th><td>${movie.reviewCount}개</td></tr>
					</table>
				</div>

				<c:if test="${not empty castList}">
					<div class="info-section" style="margin-top:1.5rem;">
						<h3>주요 출연진</h3>
						<div class="cast-list">
							<c:forEach items="${castList}" var="cast">
								<div class="cast-item">
									<c:url var="actorUrl" value="/movie">
										<c:param name="actor" value="${cast.actorName}" />
									</c:url>
									<a href="${actorUrl}" class="actor-link">
										<div class="actor-avatar">👤</div>
										<div class="actor-info">
											<div class="actor-name"><c:out value="${cast.actorName}" /></div>
											<div class="char-name"><c:out value="${cast.charName}" /></div>
										</div>
									</a>
								</div>
							</c:forEach>
						</div>
					</div>
				</c:if>
			</div>
		</div>

		<div class="reviews-section">
			<div class="section-header">
				<h2>사용자 리뷰 <span class="review-total">${movie.reviewCount}</span></h2>
			</div>

			<c:choose>
				<c:when test="${sessionScope.loginUser != null}">
					<div class="review-form" id="reviewFormBox">
						<h3>${alreadyReviewed ? '내 리뷰 수정' : '리뷰 작성'}</h3>
						<form id="reviewForm" data-review-no="${alreadyReviewed ? myReview.no : ''}">
							<div class="rating-select">
								<span class="rating-label-sm">평점 선택:</span>
								<div class="rating-input">
									<span class="star" data-value="1">★</span>
									<span class="star" data-value="2">★</span>
									<span class="star" data-value="3">★</span>
									<span class="star" data-value="4">★</span>
									<span class="star" data-value="5">★</span>
									<span class="star" data-value="6">★</span>
									<span class="star" data-value="7">★</span>
									<span class="star" data-value="8">★</span>
									<span class="star" data-value="9">★</span>
									<span class="star" data-value="10">★</span>
								</div>
								<span id="rating-display" class="rating-display">${alreadyReviewed ? myReview.rating : 5}/10</span>
							</div>
							<input type="hidden" id="rating-value" value="${alreadyReviewed ? myReview.rating : 5}">
							<textarea id="reviewContent" placeholder="이 영화에 대한 생각을 자유롭게 작성해주세요..." required><c:if test="${alreadyReviewed}"><c:out value="${myReview.content}" /></c:if></textarea>
							<button type="submit" class="btn btn-primary">${alreadyReviewed ? '리뷰 수정' : '리뷰 등록'}</button>
						</form>
					</div>
				</c:when>
				<c:otherwise>
					<div class="alert alert-info">
						<a href="${pageContext.request.contextPath}/user/login" style="color:var(--accent);font-weight:600;">로그인</a> 후 리뷰를 작성할 수 있습니다.
					</div>
				</c:otherwise>
			</c:choose>

			<c:forEach items="${reviewList}" var="review">
				<div class="review-card">
					<div class="review-header">
						<div class="review-left">
							<span class="review-score">★ ${review.rating}</span>
							<span class="reviewer"><c:out value="${review.nickname}" /></span>
							<span class="review-date">${review.regDate}</span>
						</div>
						<div class="review-actions">
							<c:if test="${sessionScope.loginUser != null}">
								<button class="reaction-btn" id="like-${review.no}" onclick="toggleReaction(${review.no}, 'LIKE')">
									👍 <span class="count">${review.likeCount}</span>
								</button>
								<button class="reaction-btn" id="dislike-${review.no}" onclick="toggleReaction(${review.no}, 'DISLIKE')">
									👎 <span class="count">${review.dislikeCount}</span>
								</button>
							</c:if>
							<c:if test="${sessionScope.loginUser != null && sessionScope.loginUser.no == review.userNo}">
								<button class="btn btn-outline btn-sm" onclick="scrollToEditForm()">수정</button>
								<button class="btn btn-danger btn-sm" onclick="deleteReview(${review.no})">삭제</button>
							</c:if>
							<c:if test="${sessionScope.loginUser != null && sessionScope.loginUser.no != review.userNo}">
								<button class="btn btn-outline btn-sm btn-report" onclick="openReportModal(${review.no})">신고</button>
							</c:if>
						</div>
					</div>
					<div class="review-text"><c:out value="${review.content}" /></div>
				</div>
			</c:forEach>

			<c:if test="${empty reviewList}">
				<div class="alert alert-info">
					아직 리뷰가 없습니다. 첫 번째 리뷰를 작성해보세요!
				</div>
			</c:if>
		</div>
	</div>

	<%-- 신고 모달 --%>
	<div id="reportModal" class="modal-overlay">
		<div class="modal-box">
			<h3 style="margin-bottom:1rem;">리뷰 신고</h3>
			<input type="hidden" id="report-review-no">
			<div class="form-group">
				<label>신고 사유</label>
				<textarea id="report-reason" placeholder="신고 사유를 입력해주세요..." style="width:100%; min-height:80px; padding:0.7rem; border:1px solid var(--border); border-radius:8px; font-family:inherit; font-size:0.9rem; resize:vertical;"></textarea>
			</div>
			<div class="modal-actions">
				<button class="btn btn-outline" onclick="closeReportModal()">취소</button>
				<button class="btn btn-danger" onclick="submitReport()">신고하기</button>
			</div>
		</div>
	</div>

	<jsp:include page="/WEB-INF/jsp/common/footer.jsp" />

</body>
</html>
